import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../l10n/strings.dart';
import '../models/active_timer.dart';
import '../theme/tempopo_colors.dart';

/// Notifications de Tempopo (Android).
///
/// - Une notification « en cours » par minuteur, avec compte à rebours natif.
/// - Une notification d'alerte par minuteur (fin d'étape ou de recette),
///   jouée sur le canal ALARME : elle sonne même en mode silencieux.
///
/// Identifiants : chaque minuteur reçoit un numéro pair stable (notification
/// « en cours ») ; son alerte utilise le numéro impair suivant.
class TempopoNotifications {
  TempopoNotifications._();

  static final TempopoNotifications instance = TempopoNotifications._();

  // Android fige le son d'un canal à sa création : pour changer un son,
  // créer un nouveau canal (_v2) plutôt que modifier celui-ci.
  static const String runningChannelId = 'tempopo_running_v1';
  static const String stepChannelId = 'tempopo_alarm_step_v2';
  static const String endChannelId = 'tempopo_alarm_end_v2';

  static const String _icon = 'ic_stat_tempopo';
  static const String _stepSound = 'tempopo_etape';
  static const String _endSound = 'tempopo_fin';

  static final Int64List _vibrationPattern =
      Int64List.fromList(<int>[0, 500, 250, 500, 250, 500]);

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  AndroidFlutterLocalNotificationsPlugin? _android;

  S _s = S.forLanguage('en');
  bool _ready = false;

  /// Les opérations sont faites l'une après l'autre, dans l'ordre.
  Future<void> _queue = Future<void>.value();

  /// Dernière liste reçue (pour réafficher après l'autorisation).
  List<ActiveTimer> _lastTimers = const <ActiveTimer>[];

  /// Minuteurs (mode automatique) dont l'alerte doit rester affichée
  /// pendant l'étape suivante.
  final Set<String> _autoAlerts = <String>{};

  // ---------- Démarrage et autorisation ----------

  Future<void> init({required String languageCode}) async {
    _s = S.forLanguage(languageCode);
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings(_icon),
        ),
      );
      _android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await _createChannels();
      _ready = true;
    } catch (error) {
      debugPrint('Tempopo : notifications indisponibles ($error)');
    }
  }

  Future<void> _createChannels() async {
    final android = _android;
    if (android == null) return;

    // Anciens canaux créés sans son (premier build 3a) : supprimés.
    for (final old in const ['tempopo_alarm_step_v1', 'tempopo_alarm_end_v1']) {
      try {
        await android.deleteNotificationChannel(old);
      } catch (_) {}
    }

    await android.createNotificationChannel(
      AndroidNotificationChannel(
        runningChannelId,
        _s.channelRunningName,
        description: _s.channelRunningDescription,
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      ),
    );
    await android.createNotificationChannel(
      AndroidNotificationChannel(
        stepChannelId,
        _s.channelStepName,
        description: _s.channelStepDescription,
        importance: Importance.max,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound(_stepSound),
        enableVibration: true,
        vibrationPattern: _vibrationPattern,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
    );
    await android.createNotificationChannel(
      AndroidNotificationChannel(
        endChannelId,
        _s.channelEndName,
        description: _s.channelEndDescription,
        importance: Importance.max,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound(_endSound),
        enableVibration: true,
        vibrationPattern: _vibrationPattern,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
    );
  }

  /// Demande l'autorisation d'afficher des notifications (Android 13+).
  /// Android ne pose la question qu'une fois ; sinon, il ne se passe rien.
  Future<void> requestPermission() async {
    final android = _android;
    if (!_ready || android == null) return;
    try {
      final granted = await android.requestNotificationsPermission();
      if (granted == true) await sync(_lastTimers);
    } catch (error) {
      debugPrint('Tempopo : demande d\'autorisation impossible ($error)');
    }
  }

  // ---------- Synchronisation avec les minuteurs ----------

  /// Met à jour toutes les notifications d'après la liste des minuteurs.
  Future<void> sync(List<ActiveTimer> timers) {
    final snapshot = List<ActiveTimer>.of(timers);
    _lastTimers = snapshot;
    return _enqueue(() => _sync(snapshot));
  }

  Future<void> _sync(List<ActiveTimer> timers) async {
    if (!_ready) return;

    final presentIds = <int>{};
    final presentTimers = <String>{};

    for (final timer in timers) {
      final base = _baseId(timer.id);
      presentIds.add(base);
      presentTimers.add(timer.id);

      final body = _ongoingBody(timer);
      await _plugin.show(
        base,
        timer.displayName,
        body,
        _ongoingDetails(timer, body),
      );

      // L'alerte reste tant que le minuteur attend une action
      // (ou pendant l'étape suivante en mode automatique).
      final keepAlert = timer.status == TimerStatus.awaitingConfirmation ||
          timer.status == TimerStatus.finished ||
          _autoAlerts.contains(timer.id);
      if (!keepAlert) await _plugin.cancel(base + 1);
    }

    _autoAlerts.removeWhere((id) => !presentTimers.contains(id));

    // Ménage : notifications de minuteurs qui n'existent plus.
    final android = _android;
    if (android == null) return;
    final active = await android.getActiveNotifications();
    for (final notification in active) {
      final id = notification.id;
      if (id == null) continue;
      final channel = notification.channelId;
      if (channel == runningChannelId && !presentIds.contains(id)) {
        await _plugin.cancel(id);
      } else if ((channel == stepChannelId || channel == endChannelId) &&
          !presentIds.contains(id - 1)) {
        await _plugin.cancel(id);
      }
    }
  }

  // ---------- Alertes (fin d'étape, fin de recette) ----------

  /// Alerte immédiate, à appeler quand une fin d'étape est vécue en direct.
  /// L'état du minuteur indique de quelle alerte il s'agit.
  Future<void> showAlert(ActiveTimer timer) {
    final end = timer.status == TimerStatus.finished;
    final awaiting = timer.status == TimerStatus.awaitingConfirmation;
    if (!end && !awaiting) _autoAlerts.add(timer.id);
    return _enqueue(() => _showAlert(timer, end: end, awaiting: awaiting));
  }

  Future<void> _showAlert(
    ActiveTimer timer, {
    required bool end,
    required bool awaiting,
  }) async {
    if (!_ready) return;
    final s = _s;
    final steps = timer.recipe.steps;

    final String title;
    final String body;
    if (end) {
      final message = timer.recipe.endMessage.trim();
      title = s.alertEndTitle(timer.displayName);
      body = message.isEmpty ? s.readyDefault : message;
    } else if (awaiting) {
      final reminder = timer.currentStep.reminder.trim();
      title = s.alertStepTitle(timer.displayName);
      body = reminder.isEmpty ? s.nextStepReady : reminder;
    } else {
      // Mode automatique : l'étape suivante a déjà démarré ;
      // le rappel est celui de l'étape qui vient de finir.
      final previous = timer.stepIndex > 0
          ? steps[timer.stepIndex - 1].reminder.trim()
          : '';
      title = s.alertStepTitle(timer.displayName);
      body = previous.isEmpty
          ? s.stepStarted(s.stepOf(timer.stepIndex + 1, steps.length))
          : previous;
    }

    final details = AndroidNotificationDetails(
      end ? endChannelId : stepChannelId,
      end ? s.channelEndName : s.channelStepName,
      channelDescription:
          end ? s.channelEndDescription : s.channelStepDescription,
      icon: _icon,
      color: TempopoColors.tomatoRed,
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound(end ? _endSound : _stepSound),
      enableVibration: true,
      vibrationPattern: _vibrationPattern,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      styleInformation: BigTextStyleInformation(body),
      ticker: title,
    );

    await _plugin.show(
      _baseId(timer.id) + 1,
      title,
      body,
      NotificationDetails(android: details),
    );
  }

  // ---------- Contenu de la notification « en cours » ----------

  String _ongoingBody(ActiveTimer timer) {
    final s = _s;
    final step = timer.currentStep;
    final total = timer.recipe.steps.length;

    switch (timer.status) {
      case TimerStatus.running:
        final parts = <String>[
          if (total > 1) s.stepOf(timer.stepIndex + 1, total),
          if (step.name.isNotEmpty) step.name,
          if (step.temperature.isNotEmpty) step.temperature,
        ];
        return parts.isEmpty ? s.statusRunning : parts.join(' · ');
      case TimerStatus.paused:
        final remaining = s.countdown(timer.remainingAt(DateTime.now()));
        return '${s.statusPaused} · $remaining';
      case TimerStatus.awaitingConfirmation:
        final reminder = step.reminder.trim();
        return '${s.statusAwaiting} · '
            '${reminder.isEmpty ? s.nextStepReady : reminder}';
      case TimerStatus.finished:
        final message = timer.recipe.endMessage.trim();
        return '${s.statusFinished} · '
            '${message.isEmpty ? s.readyDefault : message}';
    }
  }

  NotificationDetails _ongoingDetails(ActiveTimer timer, String body) {
    final endsAt = timer.stepEndsAt;
    final countdown = timer.status == TimerStatus.running && endsAt != null;

    return NotificationDetails(
      android: AndroidNotificationDetails(
        runningChannelId,
        _s.channelRunningName,
        channelDescription: _s.channelRunningDescription,
        icon: _icon,
        color: TempopoColors.tomatoRed,
        importance: Importance.low,
        priority: Priority.low,
        playSound: false,
        enableVibration: false,
        onlyAlertOnce: true,
        ongoing: true,
        autoCancel: false,
        showWhen: countdown,
        when: countdown ? endsAt!.millisecondsSinceEpoch : null,
        usesChronometer: countdown,
        chronometerCountDown: countdown,
        visibility: NotificationVisibility.public,
        styleInformation: BigTextStyleInformation(body),
      ),
    );
  }

  // ---------- Outils ----------

  Future<void> _enqueue(Future<void> Function() action) {
    _queue = _queue.then((_) => action()).catchError((Object error) {
      debugPrint('Tempopo : erreur de notification ($error)');
    });
    return _queue;
  }

  /// Numéro pair stable, calculé à partir de l'identifiant du minuteur
  /// (identique d'un lancement de l'application à l'autre).
  static int _baseId(String timerId) {
    var hash = 0x811c9dc5;
    for (final unit in timerId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return (hash & 0x0FFFFFFF) * 2;
  }
}