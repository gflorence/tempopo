import '../models/active_timer.dart';
import 'alarm_scheduler.dart';
import 'tempopo_notifications.dart';

/// Programmateur Android, branché dans main.dart à la place de Noop.
///
/// Phase 3a : met à jour les notifications « en cours » à chaque changement.
/// Phase 3b : programmera aussi les alarmes exactes de fin d'étape.
class NotificationAlarmScheduler implements AlarmScheduler {
  NotificationAlarmScheduler(this.notifications);

  final TempopoNotifications notifications;

  @override
  Future<void> sync(List<ActiveTimer> timers) => notifications.sync(timers);
}