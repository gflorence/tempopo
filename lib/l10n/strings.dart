import 'package:flutter/widgets.dart';
import '../models/catalog.dart';

/// Tous les textes de l'application, en français et en anglais.
class S {
  const S._(this._fr);

  final bool _fr;

  static S of(BuildContext context) =>
      S._(Localizations.localeOf(context).languageCode == 'fr');

  /// Textes utilisés hors des écrans (notifications) :
  /// 'fr' → français, sinon anglais.
  factory S.forLanguage(String languageCode) => S._(languageCode == 'fr');

  String _t(String fr, String en) => _fr ? fr : en;

  // Général
  String get appTitle => 'Tempopo';
  String get tagline => _t('La cuisine a son tempo.', 'Cooking has a rhythm.');
  String get cancel => _t('Annuler', 'Cancel');
  String get save => _t('Enregistrer', 'Save');
  String get validate => _t('Valider', 'OK');
  String get undo => _t('Annuler', 'Undo');
  String get moreOptions => _t('Plus d’options', 'More options');

  // Bibliothèque de recettes
  String get myRecipes => _t('Mes recettes', 'My recipes');
  String recipeCount(int n) => _fr
      ? (n <= 1 ? '$n recette' : '$n recettes')
      : (n == 1 ? '1 recipe' : '$n recipes');
  String get newRecipe => _t('Nouvelle recette', 'New recipe');
  String get noRecipes => _t(
        'Aucune recette pour l’instant.\nTouchez « Nouvelle recette » pour commencer.',
        'No recipes yet.\nTap “New recipe” to get started.',
      );
  String get edit => _t('Modifier', 'Edit');
  String get duplicate => _t('Dupliquer', 'Duplicate');
  String get delete => _t('Supprimer', 'Delete');
  String get copySuffix => _t('(copie)', '(copy)');
  String deleteRecipeTitle(String name) =>
      _t('Supprimer « $name » ?', 'Delete “$name”?');
  String get deleteRecipeBody =>
      _t('Cette action est définitive.', 'This cannot be undone.');
  String recipeDeleted(String name) =>
      _t('« $name » supprimée', '“$name” deleted');
  String recipeDuplicated(String name) =>
      _t('« $name » créée', '“$name” created');
  String recipeSaved(String name) =>
      _t('« $name » enregistrée', '“$name” saved');

  // Lancement (phase 2)
  String get startCooking => _t('Lancer la cuisson', 'Start cooking');
  String launchRecipe(String name) =>
      _t('Lancer « $name »', 'Start “$name”');
  String get launchComingSoon => _t(
        'Le lancement des minuteurs arrive à la phase 2 🙂',
        'Timers are coming in phase 2 🙂',
      );

  // Détail d'une recette
  String get cookingScore => _t('Partition de cuisson', 'Cooking score');
  String get reminder => _t('Rappel', 'Reminder');
  String get toFinish => _t('Pour finir', 'To finish');
  String get readyDefault => _t('C’est prêt !', 'Ready!');

  // Éditeur de recette
  String get editRecipe => _t('Modifier la recette', 'Edit recipe');
  String get recipeName => _t('Nom de la recette', 'Recipe name');
  String get recipeNameHint => _t('ex. Poulet rôti', 'e.g. Roast chicken');
  String get nameRequired =>
      _t('Donnez un nom à la recette', 'Please name the recipe');
  String get steps => _t('Étapes', 'Steps');
  String get noStepsYet => _t(
        'Aucune étape pour l’instant. Ajoutez-en une ci-dessous.',
        'No steps yet. Add one below.',
      );
  String get stepsRequired =>
      _t('Ajoutez au moins une étape', 'Add at least one step');
  String get reorderHint => _t(
        'Maintenez ≡ pour déplacer une étape. Glissez-la vers la gauche pour la supprimer.',
        'Hold ≡ to move a step. Swipe it left to delete it.',
      );
  String get addStep => _t('Ajouter une étape', 'Add a step');
  String get addReminder => _t('Ajouter un rappel', 'Add a reminder');
  String get stepDeleted => _t('Étape supprimée', 'Step deleted');
  String get endMessage =>
      _t('Message de fin (facultatif)', 'End message (optional)');
  String get endMessageHint =>
      _t('ex. Laisser reposer 10 min', 'e.g. Let rest for 10 min');
  String get discardTitle =>
      _t('Abandonner les modifications ?', 'Discard changes?');
  String get discardBody => _t(
        'Les modifications non enregistrées seront perdues.',
        'Unsaved changes will be lost.',
      );
  String get discard => _t('Abandonner', 'Discard');
  String get keepEditing => _t('Continuer', 'Keep editing');

  // Fenêtre d'édition d'une étape
  String stepNumber(int n) => _t('Étape $n', 'Step $n');
  String get stepName => _t('Nom de l’étape (facultatif)', 'Step name (optional)');
  String get stepNameHint => _t('ex. Saisie', 'e.g. Searing');
  String get temperature => _t('Température (facultatif)', 'Temperature (optional)');
  String get temperatureHint =>
      _t('ex. 210 °C, feu doux', 'e.g. 210 °C, low heat');
  String get reminderAfterStep => _t(
        'Rappel à la fin de l’étape (facultatif)',
        'Reminder at the end of the step (optional)',
      );
  String get reminderHint =>
      _t('ex. Baisser le four à 190 °C', 'e.g. Lower the oven to 190 °C');
  String get durationRequired => _t(
        'La durée doit être supérieure à 0',
        'Duration must be greater than 0',
      );

  // Illustrations et types d'étapes (éditeur)
  String get illustration => _t('Illustration', 'Illustration');
  String get suggestedIllustration => _t(
        'Choisie d’après le nom — touchez-en une autre pour changer',
        'Picked from the name — tap another one to change it',
      );
  String illustrationName(RecipeIllustration item) => switch (item) {
        RecipeIllustration.casserole => _t('Casserole', 'Saucepan'),
        RecipeIllustration.oeuf => _t('Œuf', 'Egg'),
        RecipeIllustration.poulet => _t('Poulet', 'Chicken'),
        RecipeIllustration.riz => _t('Bol de riz', 'Rice bowl'),
        RecipeIllustration.ramen => _t('Ramen', 'Ramen'),
        RecipeIllustration.cocotte => _t('Cocotte', 'Dutch oven'),
        RecipeIllustration.poisson => _t('Poisson', 'Fish'),
        RecipeIllustration.legumes => _t('Légumes', 'Vegetables'),
        RecipeIllustration.ustensiles => _t('Ustensiles', 'Utensils'),
        RecipeIllustration.minuteur => _t('Minuteur', 'Timer'),
      };
  String get stepType => _t('Type d’étape', 'Step type');
  String get suggestedType =>
      _t('Proposé automatiquement', 'Suggested automatically');
  String stepKindName(StepKind kind) => switch (kind) {
        StepKind.oven => _t('Four', 'Oven'),
        StepKind.fire => _t('Feu', 'Stove'),
        StepKind.water => _t('Eau', 'Water'),
        StepKind.rest => _t('Repos', 'Rest'),
        StepKind.other => _t('Autre', 'Other'),
      };

  // Navigation
  String get recipesTab => _t('Recettes', 'Recipes');
  String get runningTab => _t('En cours', 'Running');

  // Lancement et choix du mode
  String get launchModeQuestion =>
      _t('Comment enchaîner les étapes ?', 'How should the steps follow on?');
  String get modeAutoTitle => _t('Automatique', 'Automatic');
  String get modeAutoBody => _t(
        'Les étapes s’enchaînent seules. Les rappels s’affichent au bon moment.',
        'Steps follow on by themselves. Reminders show up at the right time.',
      );
  String get modeConfirmTitle => _t('Avec confirmation', 'With confirmation');
  String get modeConfirmBody => _t(
        'Je valide chaque étape avant de passer à la suivante.',
        'I confirm each step before moving on.',
      );

  // Minuteur rapide
  String get quickTimer => _t('Minuteur rapide', 'Quick timer');
  String get quickTimerName => _t('Nom (facultatif)', 'Name (optional)');
  String get quickTimerNameHint => _t('ex. Pâtes', 'e.g. Pasta');
  String get start => _t('Lancer', 'Start');

  // Écran « En cours »
  String get runningTitle => _t('En cours', 'Cooking now');
  String get noRunning => _t(
        'Rien sur le feu pour l’instant.\nLancez une recette avec ▶ ou un minuteur rapide.',
        'Nothing on the stove yet.\nStart a recipe with ▶ or a quick timer.',
      );
  String get statusRunning => _t('En cours', 'Running');
  String get statusPaused => _t('En pause', 'Paused');
  String get statusAwaiting => _t('À confirmer', 'Your turn');
  String get statusFinished => _t('Terminée', 'Done');
  String stepOf(int current, int total) =>
      _t('Étape $current/$total', 'Step $current/$total');
  String endsAt(String time, {required bool estimate}) => estimate
      ? _t('Fin ≈ $time', 'Ends ≈ $time')
      : _t('Fin à $time', 'Ends at $time');
  String next(String what) => _t('Ensuite : $what', 'Next: $what');
  String get nextStepReady =>
      _t('Prêt pour l’étape suivante', 'Ready for the next step');
  String get pause => _t('Pause', 'Pause');
  String get resume => _t('Reprendre', 'Resume');
  String get minusOneMinute => _t('−1 minute', '−1 minute');
  String get plusOneMinute => _t('+1 minute', '+1 minute');
  String get nextStep => _t('Étape suivante', 'Next step');
  String get stop => _t('Arrêter', 'Stop');
  String stopTitle(String name) =>
      _t('Arrêter « $name » ?', 'Stop “$name”?');
  String get stopBody => _t(
        'La cuisson en cours sera arrêtée.',
        'The current cooking will be stopped.',
      );
  String get done => _t('C’est fait !', 'Done!');
  String get finish => _t('Terminé', 'Finish');

  /// Compte à rebours : « 14:59 » ou « 1:04:59 » (secondes arrondies au-dessus).
  String countdown(Duration remaining) {
    final total = (remaining.inMilliseconds + 999) ~/ 1000;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final sec = total % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
  }

  /// Résumé d'une étape : « 25 min · 190 °C ».
  String stepSummary(int durationSeconds, String temperature) =>
      temperature.isEmpty
          ? duration(durationSeconds)
          : '${duration(durationSeconds)} · $temperature';

  // Écran du minuteur actif
  String get upNext => _t('Ensuite', 'Up next');
  String get lastStep => _t('Dernière étape', 'Last step');

  // Notifications et alarmes (phase 3)
  String get channelRunningName => _t('Minuteurs en cours', 'Running timers');
  String get channelRunningDescription => _t(
        'Compte à rebours de chaque cuisson en cours (silencieux).',
        'Countdown for each timer in progress (silent).',
      );
  String get channelStepName => _t('Alarme de fin d’étape', 'Step alarm');
  String get channelStepDescription => _t(
        'Sonne à la fin de chaque étape, même en mode silencieux.',
        'Rings at the end of each step, even in silent mode.',
      );
  String get channelEndName =>
      _t('Alarme de fin de recette', 'Recipe end alarm');
  String get channelEndDescription => _t(
        'Sonne quand la recette est terminée, même en mode silencieux.',
        'Rings when the recipe is done, even in silent mode.',
      );
  String alertStepTitle(String name) =>
      _t('C’est le moment ! · $name', 'Time’s up! · $name');
  String alertEndTitle(String name) =>
      _t('À table ! · $name', 'That’s a wrap! · $name');
  String stepStarted(String step) => _t('$step lancée', '$step started');

  // Nombres et durées
  String stepCount(int n) => _fr
      ? (n <= 1 ? '$n étape' : '$n étapes')
      : (n == 1 ? '1 step' : '$n steps');

  /// Exemples : « 6 min », « 6 min 30 s », « 1 h 05 », « 45 s ».
  String duration(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final sec = totalSeconds % 60;
    if (h > 0) {
      if (m == 0 && sec == 0) return '$h h';
      final mm = m.toString().padLeft(2, '0');
      return sec == 0 ? '$h h $mm' : '$h h $mm min $sec s';
    }
    if (m > 0) return sec == 0 ? '$m min' : '$m min $sec s';
    return '$sec s';
  }
}