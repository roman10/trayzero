// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get assistantsPlanPhase => 'Phase active';

  @override
  String get assistantsPlanLeaving => 'Retirées des prochaines actions';

  @override
  String get assistantsPlanEntering => 'Ajoutées aux prochaines actions';

  @override
  String get assistantsPlanEnd => 'fin';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get add => 'Ajouter';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Suivant';

  @override
  String get back => 'Retour';

  @override
  String get skip => 'Passer';

  @override
  String get done => 'Terminé';

  @override
  String get undo => 'Annuler';

  @override
  String get retry => 'Réessayer';

  @override
  String get settings => 'Réglages';

  @override
  String get enable => 'Activer';

  @override
  String get none => 'Aucun';

  @override
  String get notSet => 'Non défini';

  @override
  String get search => 'Rechercher';

  @override
  String get select => 'Sélectionner';

  @override
  String get selectItemsHint => 'Touchez les éléments à modifier';

  @override
  String get selectAll => 'Tout';

  @override
  String get selectNone => 'Aucun';

  @override
  String get inbox => 'Boîte de réception';

  @override
  String get projects => 'Projets';

  @override
  String get review => 'Revue';

  @override
  String get more => 'Plus';

  @override
  String get navInbox => 'Boîte';

  @override
  String get navDo => 'Agir';

  @override
  String get navProjects => 'Projets';

  @override
  String get navReview => 'Revue';

  @override
  String get navMore => 'Plus';

  @override
  String get capture => 'Capturer';

  @override
  String get clarify => 'Clarifier';

  @override
  String get organize => 'Organiser';

  @override
  String get reflect => 'Réfléchir';

  @override
  String get engage => 'Agir';

  @override
  String get nextAction => 'Prochaine action';

  @override
  String get waitingFor => 'En attente';

  @override
  String get someday => 'Un jour';

  @override
  String get somedayMaybe => 'Un jour / peut-être';

  @override
  String get reference => 'Référence';

  @override
  String get calendar => 'Agenda';

  @override
  String get project => 'Projet';

  @override
  String get completed => 'Terminé';

  @override
  String get scheduled => 'Planifié';

  @override
  String get needsClarifying => 'À clarifier';

  @override
  String get howGtdWorks => 'Comment fonctionne GTD';

  @override
  String get whatIsGtd => 'Qu\'est-ce que GTD ?';

  @override
  String get onboardingPage1Title => 'Sortez-le de votre tête';

  @override
  String get onboardingPage1Body =>
      'Tout ce qui occupe votre esprit — une tâche, une idée, une inquiétude — va dans la Boîte de réception. L\'objectif est de libérer votre esprit, pas encore d\'organiser.';

  @override
  String get onboardingPage2Title => 'Clarifiez, élément par élément';

  @override
  String get onboardingPage2Body =>
      'Le flux de Traitement passe chaque élément capturé dans l\'arbre de décision GTD : est-ce actionnable ? Moins de deux minutes ? À déléguer ? Un projet ? Une prochaine action ?';

  @override
  String get onboardingPage3Title => 'Agissez quand vous avez le temps';

  @override
  String get onboardingPage3Body =>
      'L\'onglet Agir filtre les prochaines actions par contexte, énergie et temps disponible, pour savoir à tout instant ce que vous pourriez faire.';

  @override
  String get onboardingPage4Title => 'La revue, pour garder confiance';

  @override
  String get onboardingPage4Body =>
      'La Revue Hebdomadaire maintient le système honnête. Une fois par semaine, parcourez chaque liste, videz votre boîte et regardez devant vous.';

  @override
  String get onboardingSeedTitle => 'Vous êtes prêt';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return 'Les contextes par défaut (@téléphone, @ordinateur, @courses, @maison, @bureau, @partout, @en attente) sont déjà préparés. Vous pouvez les modifier dans $more → $contexts.';
  }

  @override
  String get onboardingSeedSampleLabel => 'Ajouter un projet d\'exemple';

  @override
  String get onboardingSeedSampleSubtitle =>
      'Crée un projet de départ et quelques éléments pour que l\'app ne soit pas vide.';

  @override
  String get projectSectionActive => 'Actifs';

  @override
  String get projectSectionUnfiled => 'Non classé';

  @override
  String get projectSectionOnHold => 'En pause';

  @override
  String get projectSectionDropped => 'Abandonnés';

  @override
  String get sampleProjectTitle => 'Tirer le meilleur de GTD';

  @override
  String get sampleProjectOutcome =>
      'Vider la boîte de réception à zéro chaque jour et faire une revue hebdomadaire chaque vendredi.';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return 'Lire « $guide » dans $more';
  }

  @override
  String get sampleItemEmptyEmail => 'Vider ma boîte de réception e-mail ici';

  @override
  String get sampleItemScheduleReview =>
      'Planifier une revue hebdomadaire récurrente le vendredi';

  @override
  String get seedContextPhone => '@téléphone';

  @override
  String get seedContextComputer => '@ordinateur';

  @override
  String get seedContextErrands => '@courses';

  @override
  String get seedContextHome => '@maison';

  @override
  String get seedContextOffice => '@bureau';

  @override
  String get seedContextAnywhere => '@partout';

  @override
  String get seedContextWaiting => '@en attente';

  @override
  String get onboardingFinish => 'C\'est parti';

  @override
  String get inboxEmptyTitle => 'Boîte vide';

  @override
  String get inboxEmptyMessage =>
      'Rien à clarifier. Touchez Capturer pour vider votre tête — vous traiterez plus tard.';

  @override
  String get inboxEmptyMessageDesktop =>
      'Rien à clarifier. Cliquez sur Capturer pour vider votre tête — vous traiterez plus tard.';

  @override
  String get inboxEmptyAction => 'Capturer quelque chose';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments à clarifier',
      one: '$count élément à clarifier',
      zero: 'Aucun élément à clarifier',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => 'Modifier tous les détails';

  @override
  String get processInbox => 'Traiter la boîte';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $count éléments ?',
      one: 'Supprimer $count élément ?',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody =>
      'Cela les supprime définitivement, ainsi que leurs pièces jointes. Impossible à annuler.';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments supprimés.',
      one: '$count élément supprimé.',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments terminés.',
      one: '$count élément terminé.',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments classés dans le projet.',
      one: '$count élément classé dans le projet.',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count éléments liés au projet. Ils restent dans la boîte de réception, à clarifier.',
      one:
          '$count élément lié au projet. Il reste dans la boîte de réception, à clarifier.',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments déplacés vers $destination.',
      one: '$count élément déplacé vers $destination.',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return '$count sélectionnés';
  }

  @override
  String captureShowProjects(int count) {
    return 'Afficher les $count projets';
  }

  @override
  String get captureTitle => 'Vider la tête';

  @override
  String get captureHint => 'Qu\'avez-vous en tête ?';

  @override
  String get captureToInbox => 'Capturer dans la boîte de réception';

  @override
  String get captureNotesHint => 'Notes (facultatif)';

  @override
  String get captureEmptyError => 'Écrivez quelque chose à capturer';

  @override
  String get captureSubmit => 'Ajouter à la boîte';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count à la boîte',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments, un par ligne',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => 'Garder en un seul';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Séparer aux virgules en $count ?',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => 'Séparer';

  @override
  String get captureNotesEachItem => 'Les notes sont ajoutées à chaque élément';

  @override
  String get dictate => 'Dicter';

  @override
  String get stopDictation => 'Arrêter la dictée';

  @override
  String get dictationUnavailable =>
      'La dictée est indisponible. Vous pouvez toujours saisir votre idée.';

  @override
  String get processTitle => 'Traiter la boîte';

  @override
  String get processCompleteTitle => 'Boîte vide !';

  @override
  String get processCompleteNoItems => 'Plus rien à clarifier.';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return 'Vous avez classé $filed, expédié $doneNow en moins de 2 minutes et écarté $trashed. Bien joué.';
  }

  @override
  String processStepCounter(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String processItemsRemaining(int count) {
    return '$count restants';
  }

  @override
  String get previousStepTooltip => 'Étape précédente';

  @override
  String get skipItemTooltip => 'Passer';

  @override
  String get actionableQuestion => 'Cela nécessite-t-il une action ?';

  @override
  String get actionableYes => 'Oui — il y a quelque chose à faire';

  @override
  String get thirdTab => 'Troisième onglet';

  @override
  String get referenceInReview => 'Retrouvez les références dans la revue.';

  @override
  String get projectsInMore => 'Retrouvez les projets dans Plus.';

  @override
  String get referenceRename => 'Renommer la section';

  @override
  String get referenceRemove => 'Supprimer la section';

  @override
  String referenceRemoveTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String referenceRemoveBody(int count) {
    return 'Références qui redeviendront non classées : $count.';
  }

  @override
  String get referenceNameTaken => 'Une section porte déjà ce nom.';

  @override
  String get referenceFindSection => 'Rechercher une section';

  @override
  String get referenceSearchHint =>
      'Rechercher des sections, éléments et notes';

  @override
  String referenceCreateNamed(String name) {
    return 'Créer « $name »';
  }

  @override
  String get referenceNewSectionAction => 'Nouvelle section…';

  @override
  String get actionableReference => 'Non — garder en référence';

  @override
  String get actionableSomeday => 'Non — un jour / peut-être';

  @override
  String get actionableTrash => 'Jeter';

  @override
  String get twoMinQuestion => 'Cela prendra-t-il moins de 2 minutes ?';

  @override
  String get twoMinYes => 'Oui — je le fais tout de suite';

  @override
  String get delegateQuestion => 'Quelqu\'un d\'autre peut-il le faire ?';

  @override
  String get waitingOnPromptTitle => 'Vous attendez après qui ?';

  @override
  String get waitingOnPromptHint => 'Nom ou système';

  @override
  String get recurrencePrompt => 'Récurrence ?';

  @override
  String get recurrenceOff => 'Pas de répétition';

  @override
  String get capturedLabel => 'CAPTURÉ';

  @override
  String get processEditCaptured => 'Modifier le titre et les notes';

  @override
  String get clarifyNotActionable => 'Aucune action requise';

  @override
  String get clarifyActionableLadder =>
      'Action requise : la première question à laquelle tu réponds oui';

  @override
  String get clarifyMultiStepQuestion => 'Faut-il plus d\'une étape ?';

  @override
  String get clarifyDayQuestion => 'Est-ce lié à un jour précis ?';

  @override
  String get clarifyDoItNow => 'Le faire maintenant';

  @override
  String get clarifyKeepAsReference => 'Garder en référence';

  @override
  String get clarifyFileWaiting => 'Déplacer vers En attente';

  @override
  String clarifyCapturedOn(String date) {
    return 'Capturé : $date';
  }

  @override
  String get clarifyMoveHint => 'Passer à un autre élément';

  @override
  String get listKeysMoveHint => 'Naviguer';

  @override
  String get showKeyHints => 'Afficher les indications de touches';

  @override
  String get hideKeyHints => 'Masquer les indications de touches';

  @override
  String get keySpace => 'Espace';

  @override
  String get engageTitle => 'À faire maintenant';

  @override
  String engageUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions à venir',
      one: '$count action à venir',
    );
    return '$_temp0';
  }

  @override
  String engageNextAvailable(String date) {
    return 'Prochaine action disponible le $date.';
  }

  @override
  String get engageViewUpcoming => 'Voir les actions à venir';

  @override
  String get engageUpcomingTitle => 'Actions à venir';

  @override
  String get engageEmptyTitle => 'Pas encore de prochaines actions';

  @override
  String get engageEmptyMessage =>
      'Capturez quelque chose ou traitez votre boîte pour constituer votre liste de prochaines actions.';

  @override
  String get engageInlineEmpty =>
      'Pas encore de prochaines actions — capturez ou traitez votre boîte.';

  @override
  String get engageOpenInbox => 'Ouvrir la boîte';

  @override
  String get engageNoMatchTitle => 'Aucune correspondance';

  @override
  String get hardLandscape => 'Agenda';

  @override
  String get hardLandscapeSubtitle => 'à échéance aujourd\'hui ou en retard';

  @override
  String get filterAllContexts => 'Tous les contextes';

  @override
  String get filterNoContext => 'Sans contexte';

  @override
  String get filterAnyTime => 'Toute durée';

  @override
  String get filterUnder5m => '< 5 min';

  @override
  String get filterUnder15m => '< 15 min';

  @override
  String get filterUnder30m => '< 30 min';

  @override
  String get filterUnder1h => '< 1 h';

  @override
  String get filterAnyEnergy => 'Toute énergie';

  @override
  String get filterTime => 'Durée';

  @override
  String get filterTimeAny => 'Toutes';

  @override
  String get filterEnergyAny => 'Toutes';

  @override
  String get dayLineLabel => 'Calendrier du jour';

  @override
  String dayLineFitButton(String duration, String title) {
    return '$duration avant $title. Afficher ce qui tient';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '$duration avant $title';
  }

  @override
  String dayLineFitActive(String duration) {
    return 'Ce qui tient en $duration';
  }

  @override
  String dayLineNow(String time) {
    return 'Maintenant, $time';
  }

  @override
  String get energyLow => 'Basse';

  @override
  String get energyMedium => 'Moyenne';

  @override
  String get energyHigh => 'Haute';

  @override
  String get projectsTitle => 'Projets';

  @override
  String get newProject => 'Nouveau projet';

  @override
  String get organizeLooseActionsTooltip => 'Organiser les actions isolées';

  @override
  String get projectsEmptyTitle => 'Pas encore de projets';

  @override
  String get projectsEmptyMessage =>
      'Un projet est tout résultat qui demande plus d\'une action. Créez-en un pour regrouper les prochaines actions liées et progresser vers un objectif clair.';

  @override
  String get projectMissingNextAction => 'Pas de prochaine action définie';

  @override
  String get organizeActionsTitle => 'Organiser les actions';

  @override
  String get organizeEmptyTitle => 'Rien d\'isolé';

  @override
  String get organizeEmptyMessage =>
      'Toutes les prochaines actions appartiennent déjà à un projet. Les nouvelles actions non assignées apparaîtront ici pour être organisées.';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Assigner $count à un projet',
      one: 'Assigner $count à un projet',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => 'Ajouter une prochaine action';

  @override
  String get addNextActionHint => 'ex. Envoyer le calendrier à Sara';

  @override
  String projectActionAdded(String title) {
    return 'Ajoutée : $title';
  }

  @override
  String get addExistingActions => 'Ajouter des actions existantes';

  @override
  String get noUnassignedActionsMessage =>
      'Pas de prochaines actions non assignées à rapatrier.';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count',
      one: 'Ajouter $count',
    );
    return '$_temp0';
  }

  @override
  String get editProject => 'Modifier le projet';

  @override
  String get projectName => 'Nom du projet';

  @override
  String get projectNameHint => 'ex. Lancer le nouveau site';

  @override
  String get projectNameRequired => 'Saisissez un nom de projet';

  @override
  String get areaOfFocusOptional => 'Domaine de responsabilité (facultatif)';

  @override
  String get projectDefaultContext =>
      'Contexte par défaut des nouvelles actions';

  @override
  String get unfiledOption => '— Non classé —';

  @override
  String get dueDate => 'Échéance';

  @override
  String get deleteProjectConfirmTitle => 'Supprimer le projet ?';

  @override
  String get deleteProjectWarning =>
      'Les éléments rattachés deviendront orphelins mais ne seront pas supprimés.';

  @override
  String get addActionFab => 'Ajouter une action';

  @override
  String get projectOutcomeHint => 'À quoi ressemble le résultat « fini » ?';

  @override
  String get outcomeSection => 'Résultat visé';

  @override
  String get nextActionsSection => 'Prochaines actions';

  @override
  String get noNextActionsMessage => 'Pas encore de prochaine action.';

  @override
  String get statusTooltip => 'Statut';

  @override
  String get reviewTitle => 'Revue';

  @override
  String get weeklyReviewCardTitle => 'Revue hebdomadaire';

  @override
  String get weeklyReviewCardSubtitle =>
      'Parcourez votre boîte, vos listes et vos projets. Le rituel qui rend le système digne de confiance.';

  @override
  String get calendarEmpty => 'Rien lié à un jour précis.';

  @override
  String get waitingForEmpty => 'Rien de délégué.';

  @override
  String get somedayEmpty => 'Aucun élément pour un jour / peut-être.';

  @override
  String get referenceEmpty => 'Aucun élément de référence pour l\'instant';

  @override
  String get referenceEmptyMessage =>
      'Clarifiez un élément de la boîte de réception en Référence pour le ranger ici, éventuellement dans une section.';

  @override
  String get completedThisWeek => 'Terminé cette semaine';

  @override
  String get completedThisWeekEmpty =>
      'Rien de terminé cette semaine pour l\'instant.';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => 'À redécider';

  @override
  String get calendarTodayAndUpcoming => 'Aujourd’hui et à venir';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments en retard',
      one: '$count élément en retard',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => 'Videz votre tête';

  @override
  String get reviewStep1Body =>
      'Capturez dans la boîte tout ce qui occupe votre esprit, pour que le système reste digne de confiance.';

  @override
  String get reviewStep2Title => 'Traitez la boîte jusqu\'à zéro';

  @override
  String get reviewStep2Body =>
      'Clarifiez chaque élément capturé via l\'arbre de décision jusqu\'à ce que votre boîte soit vide.';

  @override
  String get reviewStep3Title => 'Passez en revue vos prochaines actions';

  @override
  String get reviewStep3Body =>
      'Parcourez chaque action. Faite ? Cochez-la. Périmée ? Modifiez ou supprimez. Toujours d\'actualité ? Laissez.';

  @override
  String get reviewStep4Title => 'Passez en revue votre liste d\'attente';

  @override
  String get reviewStep4Body =>
      'Quelqu\'un a-t-il répondu ? Faut-il relancer ? Actualisez ou retirez.';

  @override
  String get reviewStep5Title => 'Passez en revue chaque projet';

  @override
  String get reviewStep5Body =>
      'Passe en revue chaque résultat. Ajoute une prochaine action aux projets bloqués, mets-les en pause ou marque-les comme terminés. Les tâches en attente et planifiées comptent aussi comme une progression.';

  @override
  String get reviewStep6Title => 'Regardez en arrière et en avant';

  @override
  String get reviewStep6Body =>
      'Y a-t-il un suivi à faire sur l’agenda de la semaine passée ? Pouvez-vous déjà préparer quelque chose pour les deux prochaines semaines ?';

  @override
  String get reviewStep7Title => 'Passez en revue un jour / peut-être';

  @override
  String get reviewStep7Body =>
      'Y a-t-il quelque chose à engager maintenant ? Transformez-le en projet ou en prochaine action.';

  @override
  String reviewStepCounter(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String reviewNextStep(String step) {
    return 'Suivant : $step';
  }

  @override
  String get finishReview => 'Terminer la revue';

  @override
  String get reviewCompleteSnackbar => 'Revue hebdomadaire terminée';

  @override
  String get searchHint => 'Rechercher éléments, notes';

  @override
  String get commandPaletteTitle => 'Recherche et commandes';

  @override
  String get commandPaletteHint =>
      'Cherchez des éléments ou tapez une commande';

  @override
  String get commandPaletteGoTo => 'Aller à';

  @override
  String get commandPaletteActions => 'Actions';

  @override
  String get commandPaletteItems => 'Éléments';

  @override
  String get commandPaletteShowAllInSearch => 'Tout afficher dans la recherche';

  @override
  String get commandPaletteStartReview => 'Démarrer la revue hebdomadaire';

  @override
  String get commandPaletteSelectedItem => 'Élément sélectionné';

  @override
  String get commandPaletteSetDueDate => 'Définir l’échéance';

  @override
  String get searchMinChars => 'Saisissez au moins deux caractères';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String searchNoResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get searchNoMatchTitle => 'Aucune correspondance';

  @override
  String get searchNoMatchMessage =>
      'Aucun résultat ne correspond aux filtres actuels. Élargissez-les ou retirez-les.';

  @override
  String get filterAllProjects => 'Tous les projets';

  @override
  String get filterCompleted => 'Terminés';

  @override
  String get statusInbox => 'Boîte';

  @override
  String get statusNext => 'Suivante';

  @override
  String get statusWaiting => 'En attente';

  @override
  String get statusSomeday => 'Un jour';

  @override
  String get statusReference => 'Référence';

  @override
  String get appearanceSection => 'Apparence';

  @override
  String get themeLabel => 'Thème';

  @override
  String get themeFollowSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get hapticFeedback => 'Retour haptique';

  @override
  String get homeScreenWidgetsSection => 'Widgets de l’écran d’accueil';

  @override
  String get widgetAuto => 'Auto';

  @override
  String get widgetBackground => 'Fond';

  @override
  String get widgetOpacity => 'Opacité du fond';

  @override
  String get widgetForeground => 'Texte et icônes';

  @override
  String get widgetTransparent => 'Transparent';

  @override
  String get widgetSolid => 'Opaque';

  @override
  String get widgetResetColors => 'Réinitialiser les couleurs';

  @override
  String get widgetContrastOverride =>
      'À partir de 75 % d’opacité, le texte et les icônes s’adaptent au fond pour rester lisibles.';

  @override
  String get widgetContrastHint =>
      'Choisissez un texte clair ou sombre qui contraste avec votre fond d’écran.';

  @override
  String get widgetClockLabel => 'Afficher l’heure et la date';

  @override
  String get widgetTextLabel => 'Texte des widgets';

  @override
  String get widgetTextStandard => 'Standard';

  @override
  String get widgetTextCompact => 'Compact';

  @override
  String get widgetTextDescription =>
      'Le mode compact affiche plus de tâches. Les widgets suivent toujours la taille du texte de votre téléphone.';

  @override
  String get languageLabel => 'Langue';

  @override
  String get languageFollowSystem => 'Par défaut du système';

  @override
  String get firstWeekdayLabel => 'Premier jour de la semaine';

  @override
  String get firstWeekdaySystem => 'Automatique';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day, selon la région de l’appareil';
  }

  @override
  String get contextsLabel => 'Contextes';

  @override
  String get areasOfFocusLabel => 'Domaines de responsabilité';

  @override
  String get sidebarActiveProjects => 'Projets actifs';

  @override
  String get widenSidebar => 'Élargir la barre latérale';

  @override
  String get narrowSidebar => 'Rétrécir la barre latérale';

  @override
  String get sidebarWidth => 'Largeur de la barre latérale';

  @override
  String get calendarSyncLabel => 'Synchronisation avec l\'agenda';

  @override
  String get remindersSection => 'Rappels';

  @override
  String get weeklyReviewNudge => 'Rappel de revue hebdomadaire';

  @override
  String get weeklyReviewNudgeDescription =>
      'Un petit rappel chaque vendredi à 16h.';

  @override
  String get remindBeforeDue => 'Me rappeler avant l\'échéance';

  @override
  String get remindBeforeDueOff =>
      'Désactivé · uniquement une alerte à l\'échéance';

  @override
  String get deferSurfaceLabel => 'Les éléments sans heure me rappellent à';

  @override
  String get deferSurfaceDescription =>
      'pour les dates de début, les échéances et les éléments sur toute la journée';

  @override
  String get checkingNotificationStatus =>
      'Vérification de l\'état des notifications…';

  @override
  String exportBackupError(String error) {
    return 'Impossible d\'exporter : $error';
  }

  @override
  String get weeklyBackupReminder => 'Rappel hebdomadaire de sauvegarde';

  @override
  String get weeklyBackupReminderDescription =>
      'Rappelez-moi chaque dimanche matin d\'exporter et de sauvegarder.';

  @override
  String notificationDueTitle(String title) {
    return 'Échéance : $title';
  }

  @override
  String notificationSoonTitle(String title) {
    return 'Bientôt : $title';
  }

  @override
  String notificationReadyTitle(String title) {
    return 'Disponible : $title';
  }

  @override
  String get notificationReadyBody =>
      'Votre élément différé est maintenant disponible.';

  @override
  String get notificationWeeklyReviewTitle =>
      'C\'est l\'heure de la revue hebdomadaire';

  @override
  String get notificationWeeklyReviewBody =>
      'Parcourez votre boîte de réception, vos listes et vos projets pour garder un système fiable.';

  @override
  String get notificationBackupTitle => 'Sauvegardez vos données Trayzero';

  @override
  String notificationBackupBody(String more, String backup) {
    return 'Ouvrez $more → $backup pour enregistrer une copie hors de cet appareil.';
  }

  @override
  String get notificationActionSnooze => 'Rappeler dans 1 jour';

  @override
  String get notificationActionSnooze10Minutes => 'Rappeler dans 10 minutes';

  @override
  String get notificationActionSnooze1Hour => 'Rappeler dans 1 heure';

  @override
  String get notificationActionSnoozeTomorrow => 'Rappeler demain';

  @override
  String get notificationActionDoneShort => 'Terminé';

  @override
  String get notificationActionSnooze1HourShort => 'Dans 1 h';

  @override
  String get notificationActionSnoozeTomorrowShort => 'Demain';

  @override
  String get snoozeRemindsAgain => 'Nouveau rappel';

  @override
  String get snoozeCancel => 'Annuler le nouveau rappel';

  @override
  String get notificationActionDone => 'Marquer comme terminé';

  @override
  String get notificationActionMoveToNextActions =>
      'Déplacer vers Prochaines actions';

  @override
  String get notificationActionStartReview => 'Commencer la revue';

  @override
  String get notificationActionBackUpNow => 'Sauvegarder maintenant';

  @override
  String get notificationChannelName => 'Rappels';

  @override
  String get notificationChannelDescription =>
      'Rappels Trayzero pour les tâches et les revues';

  @override
  String get importConfirmTitle => 'Importer cette sauvegarde ?';

  @override
  String importConfirmBody(String sections) {
    return 'Cela ajoutera ou mettra à jour $sections.\n\nLes entrées existantes portant le même id seront écrasées par la version de la sauvegarde. Impossible à annuler.';
  }

  @override
  String get importButton => 'Importer';

  @override
  String get importFromPasteTitle => 'Coller le JSON';

  @override
  String get importFromPasteDescription =>
      'Collez le texte de la sauvegarde plutôt que de choisir un fichier.';

  @override
  String get pasteBackupHint => 'Collez le JSON ici…';

  @override
  String get crashReports => 'Envoyer les rapports de plantage';

  @override
  String get crashReportsDescription =>
      'Rapports anonymes de plantages et d\'erreurs via Sentry. Aucune donnée personnelle. Désactivé par défaut.';

  @override
  String get crashReportsEnabled =>
      'Les rapports de plantage seront envoyés au prochain lancement';

  @override
  String get crashReportsDisabled => 'Rapports de plantage désactivés';

  @override
  String get showOnboardingAgain => 'Revoir la présentation';

  @override
  String get versionLabel => 'Version';

  @override
  String get settingsFooter =>
      'Local d\'abord. Vos données sont stockées sur cet appareil. Inspiré par la méthode Getting Things Done de David Allen.';

  @override
  String get editTitle => 'Modifier';

  @override
  String get saveError =>
      'Impossible d’enregistrer vos modifications. Réessayez.';

  @override
  String get itemDeletedWhileEditing =>
      'Cet élément a été supprimé : vos dernières modifications n’ont pas été enregistrées.';

  @override
  String get savedIndicator => 'Enregistré';

  @override
  String get inspectorSaving => 'Enregistrement…';

  @override
  String get inspectorNotSaved => 'Non enregistré';

  @override
  String get titleLabel => 'Titre';

  @override
  String get titleRequired => 'Saisissez un titre';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return 'Un titre est obligatoire. En quittant, « $title » est conservé.';
  }

  @override
  String get notesLabel => 'Notes';

  @override
  String get statusSection => 'Statut';

  @override
  String get contextSection => 'Contexte';

  @override
  String get energySection => 'Énergie';

  @override
  String get timeEstimateSection => 'Durée estimée';

  @override
  String get waitingOnSection => 'En attente de';

  @override
  String get waitingOnHint => 'Qui ou quoi attendez-vous ?';

  @override
  String get projectSection => 'Projet';

  @override
  String get datesSection => 'Dates';

  @override
  String get dueLabel => 'Échéance';

  @override
  String get dueByLabel => 'À faire pour le';

  @override
  String dueByDate(String date) {
    return 'À faire pour le $date';
  }

  @override
  String get deadlineBeforeStart =>
      'L’échéance doit être à la date de début ou après.';

  @override
  String get deferUntilLabel => 'Différer jusqu\'à';

  @override
  String get repeatSection => 'Répétition';

  @override
  String get recurrenceNeedsDeferHint =>
      'Ajoutez une date de Report ci-dessus pour activer la répétition — la récurrence décale cette date.';

  @override
  String get recurrenceNeedsDueDateHint =>
      'Ajoutez une date d\'Échéance ou de Report ci-dessus pour activer la répétition — la récurrence décale cette date.';

  @override
  String get recurrenceExplanation =>
      'Quand vous terminerez cet élément, la prochaine occurrence apparaîtra avec ses dates décalées.';

  @override
  String get recurrenceNoDateNextActionError =>
      'Cet élément se répète mais n\'a pas de date de Report : le terminer ne créera pas la prochaine occurrence. Ajoutez une date de Report, ou désactivez la répétition.';

  @override
  String get recurrenceNoDateError =>
      'Cet élément se répète mais n\'a ni Échéance ni Report : le terminer ne créera pas la prochaine occurrence. Ajoutez une date, ou désactivez la répétition.';

  @override
  String get attachmentsSection => 'Pièces jointes';

  @override
  String get markComplete => 'Marquer comme terminé';

  @override
  String get inspectorMove => 'Déplacer…';

  @override
  String get moreDetails => 'Plus de détails';

  @override
  String get reopen => 'Rouvrir';

  @override
  String get deleteItemConfirmTitle => 'Supprimer cet élément ?';

  @override
  String get deleteItemConfirmBody => 'Impossible à annuler.';

  @override
  String get completeError => 'Impossible de terminer cet élément.';

  @override
  String get reopenError => 'Impossible de rouvrir cet élément.';

  @override
  String get remindersBlockedWarning =>
      'Les rappels sont bloqués dans les réglages système — vous ne recevrez pas d\'alerte.';

  @override
  String get remindersOffWarning =>
      'Les rappels sont désactivés — vous ne recevrez pas d\'alerte.';

  @override
  String get preciseReminderOffWarning =>
      'La précision des rappels est désactivée — les rappels courts peuvent arriver en retard.';

  @override
  String get allowExactAlarms => 'Autoriser les alarmes exactes';

  @override
  String get noContextsAvailable =>
      'Pas encore de contextes — ajoutez-en dans les Réglages.';

  @override
  String get noActiveProjects => 'Pas encore de projets actifs.';

  @override
  String get attachmentPhoto => 'Photo';

  @override
  String get attachmentCamera => 'Appareil photo';

  @override
  String get attachmentVoiceMemo => 'Mémo vocal';

  @override
  String get attachmentStop => 'Arrêter';

  @override
  String get remove => 'Supprimer';

  @override
  String get imageViewerClose => 'Fermer';

  @override
  String imageViewerCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String attachmentPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String attachmentAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mémos vocaux',
      one: '$count mémo vocal',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '$count fichier',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => 'Domaine de responsabilité';

  @override
  String get useProjectArea => 'Utiliser le domaine du projet';

  @override
  String projectAreaName(String name) {
    return '$name (du projet)';
  }

  @override
  String get filterNoArea => 'Aucun domaine';

  @override
  String get filterAllAreas => 'Tous les domaines';

  @override
  String get areasUsage =>
      'Attribuez des domaines dans les détails des tâches et des projets. Utilisez le filtre dans les prochaines actions pour changer de domaine.';

  @override
  String get areasTitle => 'Domaines de responsabilité';

  @override
  String get newArea => 'Nouveau domaine';

  @override
  String get renameArea => 'Renommer le domaine';

  @override
  String get areasEmptyMessage =>
      'Créez un domaine comme Maison, Études ou Personnel pour regrouper des tâches et des projets.';

  @override
  String get areaNameHint => 'ex. Santé, Carrière, Famille';

  @override
  String deleteAreaConfirmTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get deleteAreaWarning =>
      'Les tâches et les projets seront conservés. Leurs liens avec ce domaine seront supprimés.';

  @override
  String get contextsTitle => 'Contextes';

  @override
  String get newContext => 'Nouveau contexte';

  @override
  String get editContext => 'Modifier le contexte';

  @override
  String get contextsEmptyMessage =>
      'Pas encore de contextes. Les contextes étiquettent les actions selon où ou avec quoi elles peuvent être faites (@téléphone, @maison, @courses).';

  @override
  String get nameLabel => 'Nom';

  @override
  String get iconLabel => 'Icône';

  @override
  String get colorLabel => 'Couleur';

  @override
  String deleteContextConfirmTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get deleteContextWarning =>
      'Les éléments utilisant ce contexte le perdront.';

  @override
  String get contextNameTaken => 'Un contexte porte déjà ce nom.';

  @override
  String get calendarSyncTitle => 'Synchronisation avec l\'agenda';

  @override
  String get calendarSyncIntro =>
      'Reflétez les éléments à échéance dans l\'agenda du système, et ramenez les événements marqués « #gtd » dans votre boîte Trayzero.';

  @override
  String get enableCalendarSync => 'Activer la synchronisation avec l\'agenda';

  @override
  String get targetCalendar => 'Agenda cible';

  @override
  String get calendarAccessDenied =>
      'L\'accès à l\'agenda est refusé. Accordez-le pour choisir un agenda cible.';

  @override
  String get grantCalendarAccess => 'Accorder l\'accès à l\'agenda';

  @override
  String get noCalendarsAvailable =>
      'Aucun agenda disponible pour le moment. Si vous venez d\'accorder l\'accès, patientez un instant puis réessayez. Vérifiez aussi que la synchronisation est activée pour votre compte dans les réglages système.';

  @override
  String get mirrorOutAction => 'Refléter les éléments → agenda';

  @override
  String get importInAction => 'Importer les événements #gtd → boîte';

  @override
  String mirrorOutSuccess(int written) {
    return '$written éléments reflétés';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return '$written éléments reflétés, $removed obsolètes retirés';
  }

  @override
  String importInSuccess(int count) {
    return '$count événements d\'agenda importés';
  }

  @override
  String get mirroringProgress => 'Reflet en cours…';

  @override
  String get importingProgress => 'Import en cours…';

  @override
  String get calendarSyncTip =>
      'Astuce : tapez « #gtd » n\'importe où dans le titre d\'un événement d\'agenda et il apparaîtra dans votre boîte Trayzero à la prochaine synchronisation.';

  @override
  String get gtdDiagramTitle => 'Comment fonctionne GTD';

  @override
  String get gtdDiagramSubtitle =>
      'Cinq étapes pour sortir chaque boucle ouverte de votre tête et la placer dans un système digne de confiance. Touchez une liste mise en valeur pour y accéder directement.';

  @override
  String get gtdDiagramSubtitleDesktop =>
      'Cinq étapes pour sortir chaque boucle ouverte de votre tête et la placer dans un système digne de confiance. Cliquez sur une liste mise en valeur pour y accéder directement.';

  @override
  String get gtdAttribution => 'Méthode de David Allen · gettingthingsdone.com';

  @override
  String get youAreHere => 'Vous êtes ici';

  @override
  String get gtdStage1Body =>
      'Jetez dans la Boîte tout ce qui occupe votre esprit — tâches, idées, inquiétudes. Sans filtrer ni organiser, pas encore.';

  @override
  String get captureHomeScreenTitle => 'Capturer depuis l’écran d’accueil';

  @override
  String get captureAndroidWidgetHelp =>
      'Ajoutez le widget de la boîte pour noter une idée et revenir à l’écran d’accueil. Pour afficher aussi les titres, choisissez Liste de réception dans la galerie de widgets.';

  @override
  String get captureWidgetManual =>
      'Touchez et maintenez l’écran d’accueil, puis choisissez Widgets → Trayzero → Boîte Trayzero.';

  @override
  String get captureAddWidget => 'Ajouter le widget de la boîte';

  @override
  String get captureIosWidgetHelp =>
      'Touchez et maintenez l’écran d’accueil, puis touchez Modifier → Ajouter un widget, recherchez Trayzero et choisissez le widget de la boîte. Pour afficher aussi les titres, choisissez Liste de réception dans la galerie de widgets.';

  @override
  String get capturePinShortcutHelp =>
      'Pour un accès en un geste, créez un raccourci avec l’action « Ajouter à la boîte » de Trayzero. Pour Texte, choisissez « Demander à chaque fois », puis « Sur l’écran d’accueil » dans le menu du raccourci.';

  @override
  String get captureShortcutsHelp =>
      'Dans Raccourcis, recherchez Trayzero et lancez « Ajouter à la boîte » pour saisir du texte sans ouvrir Trayzero.';

  @override
  String get captureOpenShortcuts => 'Ouvrir Raccourcis';

  @override
  String get gtdStage2Body =>
      'Prenez un élément à la fois et décidez de ce qu\'il est. Le flux de Traitement passe chaque élément dans cet arbre de décision :';

  @override
  String get gtdStage3Body =>
      'Le résultat atterrit sur la bonne liste, pour que plus rien ne reste dans votre tête.';

  @override
  String get gtdStage3Footnote =>
      'En attente / Agenda / Un jour / Référence se trouvent dans Revue.';

  @override
  String get gtdStage4Body =>
      'Passez vos listes en revue régulièrement — surtout la Revue Hebdomadaire — pour que le système reste digne de confiance.';

  @override
  String get gtdStage5Body =>
      'Faites le travail — choisissez les actions selon le contexte, le temps, l\'énergie et la priorité, l\'esprit clair.';

  @override
  String get decisionNotActionableQ => 'Aucune action requise ?';

  @override
  String get decisionNotActionableA => 'Jeter, Un jour/peut-être ou Référence';

  @override
  String get decisionTwoMinQ => 'Moins de 2 minutes ?';

  @override
  String get decisionTwoMinA => 'Faites-le tout de suite';

  @override
  String get decisionDelegateQ => 'Quelqu\'un d\'autre devrait le faire ?';

  @override
  String get decisionDelegateA => 'Déléguer → En attente';

  @override
  String get decisionMultiStepQ => 'Plus d\'une étape ?';

  @override
  String get decisionMultiStepA => 'Faites-en un Projet';

  @override
  String get decisionOtherwiseQ => 'Sinon';

  @override
  String get decisionOtherwiseA => 'Définissez la toute prochaine action';

  @override
  String get supportTitle => 'Soutenir Trayzero';

  @override
  String get supportIntro =>
      'Trayzero est gratuit, avec toutes les fonctionnalités débloquées. S\'il vous est utile, vous pouvez participer : cela garde l\'application indépendante et sans publicité.';

  @override
  String get supportUnavailable =>
      'Les options de soutien sont indisponibles pour le moment.';

  @override
  String get supportTipHeader => 'Laisser un pourboire';

  @override
  String get supportTipSmall => 'Petit pourboire';

  @override
  String get supportTipLarge => 'Grand pourboire';

  @override
  String get supportSupporterYearly => 'Soutien — annuel';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / an · meilleure offre · soutient le développement';
  }

  @override
  String get supportSupporterMonthly => 'Soutien — mensuel';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / mois · annulable à tout moment';
  }

  @override
  String supportOpeningStore(String store) {
    return 'Ouverture de $store…';
  }

  @override
  String get supportRestoring => 'Restauration des achats…';

  @override
  String get supportRestore => 'Restaurer les achats';

  @override
  String get supportRestoreSubtitle =>
      'Déjà soutien ? Restaurez sur cet appareil.';

  @override
  String get supportAutoRenewNote =>
      'Les abonnements se renouvellent automatiquement jusqu\'à leur résiliation dans les Réglages.';

  @override
  String get legalPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get legalTermsOfUse => 'Conditions d\'utilisation';

  @override
  String get supportThanksTip => 'Merci infiniment ! 💙';

  @override
  String get supportThanksSupporter =>
      'Vous êtes désormais soutien — merci ! 💙';

  @override
  String get supportRestored => 'Achats restaurés. Bon retour ! 💙';

  @override
  String get supportRestoreNone => 'Aucun achat précédent trouvé.';

  @override
  String get supportBadgeYearly => 'Soutien · annuel';

  @override
  String get supportBadgeMonthly => 'Soutien · mensuel';

  @override
  String get supportBadgeGeneric => 'Soutien';

  @override
  String get supportBadgeSubtitle => 'Merci de garder Trayzero indépendant.';

  @override
  String get calendarLookupFailed =>
      'Impossible de charger les calendriers. Vérifiez la synchronisation du compte dans votre application Calendrier, puis réessayez.';

  @override
  String get calendarPermissionHelp =>
      'Si la demande ne s’affiche pas, autorisez l’accès au calendrier dans les paramètres de l’application, puis revenez ici.';

  @override
  String get calendarOpenSettings => 'Ouvrir les paramètres';

  @override
  String get calendarSettingsFailed =>
      'Ouvrez les paramètres de votre appareil et autorisez Trayzero à accéder au calendrier.';

  @override
  String get calendarSelectionUnavailable =>
      'Le calendrier sélectionné n’est plus disponible. Choisissez un autre calendrier.';

  @override
  String get dockIconAmber => 'Ambre';

  @override
  String get dockIconSystem => 'Système';

  @override
  String get dockIcon => 'Icône du Dock';

  @override
  String get dockIconDescription =>
      'Choisissez l’icône de Trayzero dans le Dock quand l’app est ouverte. Ce choix reste sur ce Mac après les mises à jour.';

  @override
  String get finderIcon =>
      'Utiliser cette icône dans le Finder et la recherche';

  @override
  String get finderIconInstructions =>
      'Copiez l’icône et ouvrez le Finder. Avec Trayzero sélectionné, appuyez sur ⌘I, cliquez sur la petite icône en haut à gauche, puis appuyez sur ⌘V. Il faudra parfois recommencer après une mise à jour.';

  @override
  String get finderIconCopyFailed => 'Impossible de copier l’icône. Réessayez.';

  @override
  String get copyIconAndOpenFinder => 'Copier l’icône et ouvrir le Finder';

  @override
  String get appIcon => 'Icône de l’application';

  @override
  String get appIconAndroidDescription =>
      'Choisissez une icône d’accueil indépendamment de la couleur de l’app. Le lanceur peut prendre un moment pour l’actualiser ou appliquer sa propre teinte.';

  @override
  String get appIconDescription =>
      'Choisissez une icône indépendamment de la couleur de l’app. Votre appareil peut appliquer sa propre teinte. iOS affiche une alerte lors du changement.';

  @override
  String get appIconChangeFailed =>
      'Impossible de changer l’icône. Réessayez avec Trayzero ouvert.';

  @override
  String get textSizeLabel => 'Taille du texte';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return 'Agrandit ou réduit le texte et les icônes sur cet ordinateur. Vous pouvez aussi appuyer sur $bigger et $smaller.';
  }

  @override
  String get textSizeBigger => 'Texte plus grand';

  @override
  String get textSizeSmaller => 'Texte plus petit';

  @override
  String get textSizeDefault => 'Taille du texte par défaut';

  @override
  String get textSizeReset => 'Réinitialiser';

  @override
  String get textSizeSearchTerms => 'zoom, agrandir, réduire, police';

  @override
  String get appColor => 'Couleur de l’app';

  @override
  String get appColorDescription =>
      'Fonctionne en mode clair et sombre. Les couleurs des listes GTD gardent leur signification.';

  @override
  String get paletteAmber => 'Ambre Trayzero — Par défaut';

  @override
  String get paletteBlue => 'Bleu';

  @override
  String get paletteCyan => 'Cyan';

  @override
  String get paletteTeal => 'Bleu canard';

  @override
  String get paletteGreen => 'Vert';

  @override
  String get paletteViolet => 'Violet';

  @override
  String get paletteRose => 'Rose';

  @override
  String get appIconNotificationNote =>
      'Les notifications Android utilisent la couleur de l’icône d’application sélectionnée lors de la programmation des rappels. Les notifications existantes sont actualisées lors de leur reprogrammation. Certains appareils peuvent afficher l’icône d’origine.';

  @override
  String get appearanceSaveFailed =>
      'Impossible d’enregistrer l’apparence. Le réglage précédent a été rétabli.';

  @override
  String mirrorOutPendingCleanup(int count) {
    return 'Il reste $count événements à supprimer du calendrier. Relancez la synchronisation.';
  }

  @override
  String get weeklyReviewResume => 'Reprendre la revue hebdomadaire';

  @override
  String get weeklyReviewStartOver => 'Recommencer';

  @override
  String get weeklyReviewStartOverTitle =>
      'Recommencer la revue hebdomadaire ?';

  @override
  String get weeklyReviewStartOverBody =>
      'Votre progression dans cette revue sera effacée et vous reprendrez à la première étape. Les modifications déjà apportées aux éléments et aux projets sont conservées.';

  @override
  String get weeklyReviewProgressSaved =>
      'Votre progression est conservée quand vous quittez.';

  @override
  String get weeklyReviewSaveError =>
      'Impossible d’enregistrer votre progression. Réessayez.';

  @override
  String get weeklyReviewActionError =>
      'Impossible d’enregistrer cette modification. Réessayez.';

  @override
  String get weeklyReviewListEmpty => 'Rien à revoir ici.';

  @override
  String get weeklyReviewProjectAwaiting =>
      'Le travail en attente ou planifié fait avancer ce projet.';

  @override
  String get weeklyReviewProjectMoving => 'Prochaine action définie';

  @override
  String get weeklyReviewOpenProject => 'Ouvrir le projet';

  @override
  String get processTwoMinNo => 'Non — continuer à clarifier';

  @override
  String get twoMinRule =>
      'La règle des deux minutes : si agir prend moins de temps que de noter la tâche, faites-la maintenant.';

  @override
  String get delegateYes => 'Oui — déléguer et attendre un retour';

  @override
  String get delegateNo => 'Non — c\'est à moi de le faire';

  @override
  String get singleStepQuestion => 'Est-ce une seule action concrète ?';

  @override
  String get singleStepYes => 'Oui — une seule prochaine action';

  @override
  String get singleStepProject => 'Non — c\'est un projet';

  @override
  String get processCreateAndSetUpProject => 'Créer et configurer le projet';

  @override
  String get processCreateProjectAndContinue => 'Créer et continuer';

  @override
  String get processBackToInbox =>
      'Reprendre le traitement de la boîte de réception';

  @override
  String get projectOriginalCapture => 'Capture d’origine';

  @override
  String get projectRule =>
      'Un projet est un résultat qui nécessite plusieurs actions et peut être atteint en moins d\'un an.';

  @override
  String get deferQuestion => 'Quand peux-tu le faire ?';

  @override
  String get deferAsap => 'Disponible maintenant';

  @override
  String get deferCalendar => 'Un jour ou à une heure précis';

  @override
  String get deferChooseDate => 'Reporter à une date';

  @override
  String get processDetailsTitle => 'Ajouter des détails';

  @override
  String get processFileNextAction => 'Classer comme prochaine action';

  @override
  String get processFileCalendar => 'Classer dans le calendrier';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String minutesCompact(int minutes) {
    return '$minutes min';
  }

  @override
  String deferredUntilSummary(String date) {
    return 'Reporté au $date';
  }

  @override
  String get recurrenceDaily => 'Chaque jour';

  @override
  String get recurrenceWeekly => 'Chaque semaine';

  @override
  String get recurrenceMonthly => 'Chaque mois';

  @override
  String get recurrenceYearly => 'Chaque année';

  @override
  String get createProject => 'Créer';

  @override
  String get projectPickerTitle => 'Déplacer vers un projet';

  @override
  String get projectMoved => 'Déplacé vers un projet.';

  @override
  String get projectDetached => 'Retiré du projet.';

  @override
  String get noProject => 'Aucun projet';

  @override
  String repeatNumberRangeError(int minimum) {
    return 'Saisissez un nombre entre $minimum et 999.';
  }

  @override
  String get decreaseRepeatInterval => 'Réduire l’intervalle de répétition';

  @override
  String get increaseRepeatInterval => 'Augmenter l’intervalle de répétition';

  @override
  String get decreaseRepeatCount => 'Réduire le nombre de répétitions';

  @override
  String get increaseRepeatCount => 'Augmenter le nombre de répétitions';

  @override
  String get repeatOn => 'Répéter le';

  @override
  String get repeatMonthlyOn => 'Le';

  @override
  String get repeatDayOfMonth => 'Jour du mois';

  @override
  String repeatOnDayNumber(int day) {
    return 'Le $day';
  }

  @override
  String get repeatLastDay => 'Dernier jour';

  @override
  String repeatDatesPreview(String dates) {
    return 'Dates : $dates';
  }

  @override
  String get repeatDayOfWeek => 'Jour de la semaine';

  @override
  String get repeatFirst => 'Premier';

  @override
  String get repeatSecond => 'Deuxième';

  @override
  String get repeatThird => 'Troisième';

  @override
  String get repeatFourth => 'Quatrième';

  @override
  String get repeatFifth => 'Cinquième';

  @override
  String get repeatLast => 'Dernier';

  @override
  String get repeatEnds => 'Se termine';

  @override
  String get repeatNever => 'Jamais';

  @override
  String get repeatOnDate => 'À une date';

  @override
  String get repeatAfterCount => 'Après un nombre de fois';

  @override
  String get weekdayListSeparator => ', ';

  @override
  String get dueToday => 'À faire aujourd’hui';

  @override
  String get reschedule => 'Replanifier';

  @override
  String get complete => 'Terminer';

  @override
  String get drop => 'Abandonner';

  @override
  String get trash => 'Corbeille';

  @override
  String itemEnergyLabel(String energy) {
    return 'Énergie : $energy';
  }

  @override
  String waitingOnPerson(String person) {
    return 'En attente de $person';
  }

  @override
  String dueOverdueDays(int days) {
    return 'En retard · $days j';
  }

  @override
  String dueTodayAt(String time) {
    return 'À faire aujourd’hui, $time';
  }

  @override
  String get itemRowToday => 'Aujourd’hui';

  @override
  String get itemRowTomorrow => 'Demain';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day, toute la journée';
  }

  @override
  String get itemRowOpenProject => 'Ouvrir le projet';

  @override
  String selectItem(String title) {
    return 'Sélectionner $title';
  }

  @override
  String markItemDone(String title) {
    return 'Marquer $title comme terminé';
  }

  @override
  String repeatLastOnDate(String date) {
    return 'Dernière fois le $date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Après $count occurrences',
      one: 'Après $count occurrence',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · jusqu’au $date';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$pattern · $count occurrences',
      one: '$pattern · $count occurrence',
    );
    return '$_temp0';
  }

  @override
  String recurrenceOnWeekdays(String cadence, String weekdays) {
    return '$cadence : $weekdays';
  }

  @override
  String recurrenceOnNthWeekday(
    String cadence,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'first': 'premier',
      'second': 'deuxième',
      'third': 'troisième',
      'fourth': 'quatrième',
      'fifth': 'cinquième',
      'other': 'dernier',
    });
    return '$cadence, le $_temp0 $weekday';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadence, le dernier jour';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tous les $count jours',
      one: 'Chaque jour',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toutes les $count semaines',
      one: 'Chaque semaine',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tous les $count mois',
      one: 'Chaque mois',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tous les $count ans',
      one: 'Chaque année',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => 'Ajouter et continuer';

  @override
  String captureAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments ajoutés à la boîte de réception',
      one: '$count élément ajouté à la boîte de réception',
    );
    return '$_temp0';
  }

  @override
  String get folderBackupChoose => 'Choisir le dossier de sauvegarde';

  @override
  String get folderBackupSaving => 'Sauvegarde en cours…';

  @override
  String get folderBackupOff =>
      'Les sauvegardes automatiques sont désactivées.';

  @override
  String get folderBackupNever => 'Aucune sauvegarde réussie pour le moment.';

  @override
  String folderBackupLastSuccess(String date) {
    return 'Dernière sauvegarde : $date';
  }

  @override
  String get folderBackupFailed =>
      'Échec de la sauvegarde. Vérifiez l’accès au dossier et l’espace libre, puis réessayez.';

  @override
  String get folderBackupHistoryWarning =>
      'Sauvegarde enregistrée, mais les anciennes sauvegardes n’ont pas pu être supprimées.';

  @override
  String get folderBackupNow => 'Sauvegarder maintenant';

  @override
  String get doViewToday => 'Aujourd’hui';

  @override
  String get doViewNextActions => 'Prochaines actions';

  @override
  String get todayPlanCardTitle => 'Planifiez votre journée';

  @override
  String get todayPlanCardBody =>
      'Choisissez ce sur quoi vous vous concentrerez aujourd’hui. Cela prend environ deux minutes.';

  @override
  String get todayPlanAction => 'Planifier aujourd’hui';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments d’avant demandent une décision',
      one: '$count élément d’avant demande une décision',
    );
    return '$_temp0';
  }

  @override
  String get todayFocusHeader => 'Focus';

  @override
  String todayDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terminés aujourd’hui',
      one: '$count terminé aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return 'Estimation : environ $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sans estimation',
      one: '$count sans estimation',
    );
    return '$_temp0';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationHoursCompact(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours heures',
      one: '$hours heure',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '$minutes minute',
    );
    return '$_temp0';
  }

  @override
  String get todayEmptyTitle => 'Rien en focus pour l’instant';

  @override
  String get todayEmptyMessage =>
      'Ajoutez une étoile aux prochaines actions pour vous y engager aujourd’hui, ou planifiez votre journée.';

  @override
  String get focusAddTooltip => 'Ajouter à Aujourd’hui';

  @override
  String get focusRemoveTooltip => 'Retirer d’Aujourd’hui';

  @override
  String focusAddItem(String title) {
    return 'Ajouter $title à Aujourd’hui';
  }

  @override
  String focusRemoveItem(String title) {
    return 'Retirer $title d’Aujourd’hui';
  }

  @override
  String get focusError =>
      'Impossible de mettre à jour Aujourd’hui. Réessayez.';

  @override
  String get planTodayIntro =>
      'Ajoutez une étoile à ce que vous vous engagez à faire aujourd’hui. Restez bref : tout le reste reste dans vos listes.';

  @override
  String get planSectionCarryOver => 'Des jours précédents';

  @override
  String get planCarryOverHint =>
      'Les éléments que vous ne gardez pas retournent dans leurs listes quand vous commencez votre journée.';

  @override
  String get planKeepAll => 'Tout garder';

  @override
  String get planSectionCalendar => 'Agenda';

  @override
  String get planOnToday => 'Dans Aujourd’hui';

  @override
  String get planSectionWaiting => 'Relances en attente';

  @override
  String get planSectionAvailable => 'Disponibles dès aujourd’hui';

  @override
  String get planEmpty =>
      'Rien à planifier pour l’instant. Traitez votre boîte de réception pour créer des prochaines actions.';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en focus aujourd’hui',
      one: '$count en focus aujourd’hui',
      zero: 'Rien en focus pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => 'Commencer ma journée';

  @override
  String get planDoneSnackbar => 'Votre journée est planifiée';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Journée planifiée · $count éléments de retour dans leurs listes',
      one: 'Journée planifiée · $count élément de retour dans sa liste',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError => 'Impossible d’enregistrer votre plan. Réessayez.';

  @override
  String get captureTipDates =>
      'Astuce : ajoutez @contexte, #projet, +étiquette ou une date en anglais comme « tomorrow ».';

  @override
  String get captureTipSigils =>
      'Astuce : ajoutez @contexte, #projet ou +étiquette.';

  @override
  String startsOnDate(String date) {
    return 'Débute $date';
  }

  @override
  String dueOnDate(String date) {
    return 'Échéance $date';
  }

  @override
  String captureChipProject(String name) {
    return 'Projet : $name';
  }

  @override
  String get captureKeepAsText => 'Garder comme texte';

  @override
  String get captureRecognized => 'Détails reconnus';

  @override
  String deferUseStartDate(String date) {
    return 'Commencer le $date';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return 'Aucune activité depuis $days+ jours';
  }

  @override
  String get weeklyReviewMarkReviewed => 'Marquer comme revu';

  @override
  String get weeklyReviewReviewed => 'Revu';

  @override
  String weeklyReviewLastReviewed(String date) {
    return 'Revu pour la dernière fois le $date';
  }

  @override
  String get weeklyReviewNeverReviewed => 'Pas encore revu';

  @override
  String get weeklyReviewLastFinishedToday =>
      'Dernière revue terminée aujourd’hui';

  @override
  String get weeklyReviewLastFinishedYesterday =>
      'Dernière revue terminée hier';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Dernière revue terminée il y a $_temp0';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return '$done sur $total revus';
  }

  @override
  String get importFromApp => 'Importer depuis une autre app';

  @override
  String get importSourcePlainText => 'Texte brut / TaskPaper';

  @override
  String get importHintTodoist =>
      'Menu du projet › Exporter comme modèle › CSV, ou un ZIP de sauvegarde depuis Paramètres › Sauvegardes.';

  @override
  String get importHintTickTick =>
      'Sur le site web TickTick : Paramètres › Compte › Sauvegarde et importation › Générer une sauvegarde (CSV).';

  @override
  String get importHintNirvana =>
      'Dans l’app web Nirvana, exportez vos données en CSV ou JSON.';

  @override
  String get importHintOmniFocus =>
      'Sélectionnez des projets, puis Édition › Copier en TaskPaper. Collez ici ou enregistrez un fichier.';

  @override
  String get importHintPlainText =>
      'Things : copiez les tâches et collez-les ici, une par ligne. Import de texte simple uniquement ; les exports de base de données Things ne sont pas pris en charge.';

  @override
  String get importChooseFile => 'Choisir un fichier';

  @override
  String get importPasteText => 'Coller du texte';

  @override
  String get importPasteTitle => 'Coller des tâches';

  @override
  String get importPasteHint =>
      'Une tâche par ligne. Indentez des tâches sous une ligne finissant par « : » pour créer un projet.';

  @override
  String get importPasteContinue => 'Aperçu';

  @override
  String get importPreviewNothingYet => 'Rien n’a encore été ajouté.';

  @override
  String get importPreviewProjects => 'Projets';

  @override
  String get importProjectNew => 'Nouveau';

  @override
  String get importProjectExisting => 'Complète l’existant';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions',
      one: '$count action',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return 'Nouveaux : $names';
  }

  @override
  String importContextsExisting(String names) {
    return 'Déjà présents : $names';
  }

  @override
  String get importGoodToKnow => 'Bon à savoir';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches terminées ou abandonnées ignorées',
      one: '$count tâche terminée ou abandonnée ignorée',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions avec échéance vont dans le Calendrier',
      one: '$count action avec échéance va dans le Calendrier',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dates illisibles sont conservées dans les notes',
      one: '$count date illisible est conservée dans les notes',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count règles de répétition sont conservées dans les notes',
      one: '$count règle de répétition est conservée dans les notes',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sous-tâches deviennent des actions distinctes',
      one: '$count sous-tâche devient une action distincte',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches notent leur section dans leurs notes',
      one: '$count tâche note sa section dans ses notes',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tâches avaient une priorité, un drapeau ou un responsable non importé',
      one:
          '$count tâche avait une priorité, un drapeau ou un responsable non importé',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes sans titre ignorées',
      one: '$count ligne sans titre ignorée',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dans $count projets mêlant sections séquentielles et parallèles, toutes les sections suivent désormais l’ordre',
      one:
          'Dans $count projet mêlant sections séquentielles et parallèles, toutes les sections suivent désormais l’ordre',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches ajoutées',
      one: '$count tâche ajoutée',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => 'Dernier import';

  @override
  String get importUndoConfirmTitle => 'Annuler cet import ?';

  @override
  String get importUndoHint =>
      'Annuler l’import supprime les tâches restées inchangées depuis l’import. Les tâches que vous avez modifiées sont conservées.';

  @override
  String importUndoKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches modifiées ont été conservées.',
      one: '$count tâche modifiée a été conservée.',
    );
    return '$_temp0';
  }

  @override
  String get importDoneBody =>
      'Changé d’avis ? Annuler retire exactement ce que cet import a ajouté, rien d’autre.';

  @override
  String get importPrioritiesTurnedOn =>
      'Les priorités d’actions sont maintenant activées pour afficher celles importées. Vous pouvez les désactiver dans Plus › Flux de travail.';

  @override
  String get importUndo => 'Annuler l’import';

  @override
  String get importFinish => 'Terminé';

  @override
  String get importUndoneTitle => 'Import annulé';

  @override
  String get importUndoneBody =>
      'Tout ce que cet import avait ajouté a été retiré.';

  @override
  String get importRemindersBlockedBody =>
      'Activez les notifications pour recevoir des rappels pour les tâches importées.';

  @override
  String get importRemindersFailed =>
      'Certains rappels n’ont pas encore pu être programmés. Ils le seront à la prochaine ouverture de l’app.';

  @override
  String importErrorUnrecognized(String source) {
    return 'Ceci ne ressemble pas à un export $source. Vérifiez les étapes et réessayez.';
  }

  @override
  String get importErrorNoTasks => 'Aucune tâche ouverte à importer.';

  @override
  String get importErrorUnreadable =>
      'Impossible de lire ce fichier. Choisissez un export texte, CSV ou ZIP.';

  @override
  String get importErrorInvalidJson =>
      'Ce fichier Mindwtr est endommagé ou incomplet. Exportez à nouveau la sauvegarde, puis réessayez.';

  @override
  String get importErrorEncrypted =>
      'Ce fichier Mindwtr est chiffré, Trayzero ne peut donc pas le lire. Dans Mindwtr, choisissez Paramètres → Données → Exporter la sauvegarde (JSON) plutôt que le fichier de synchronisation.';

  @override
  String get importErrorWrite => 'L’import a échoué. Rien n’a été ajouté.';

  @override
  String get importErrorUndo => 'Impossible d’annuler l’import. Réessayez.';

  @override
  String get tagsAndPeopleLabel => 'Étiquettes et personnes';

  @override
  String get tagsEmptyMessage =>
      'Les étiquettes marquent des éléments dans toutes les listes. Marquez une étiquette comme personne pour tenir un agenda des sujets à aborder avec elle. Astuce : tapez +étiquette lors de la capture.';

  @override
  String get newTag => 'Nouvelle étiquette';

  @override
  String get editTag => 'Modifier l’étiquette';

  @override
  String get tagPersonSwitch => 'Personne';

  @override
  String get tagPersonSwitchHint => 'Tient un agenda des sujets à aborder';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments ouverts',
      one: '$count élément ouvert',
      zero: 'Aucun élément ouvert',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count éléments ouverts l’utilisent. Ils sont conservés ; seule l’étiquette est retirée.',
      one:
          '$count élément ouvert l’utilise. Il est conservé ; seule l’étiquette est retirée.',
      zero: 'Aucun élément ouvert ne l’utilise.',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => 'Fusionner les étiquettes ?';

  @override
  String tagMergeBody(String source, String target) {
    return '« $target » existe déjà. Fusionner « $source » avec elle ?';
  }

  @override
  String get tagMergeAction => 'Fusionner';

  @override
  String get addTag => 'Ajouter une étiquette';

  @override
  String get tagPickerHint => 'Chercher ou créer une étiquette';

  @override
  String tagCreate(String name) {
    return 'Créer « $name »';
  }

  @override
  String tagCreatePerson(String name) {
    return 'Créer la personne « $name »';
  }

  @override
  String get tagsSection => 'Étiquettes';

  @override
  String tagChipSemantics(String name) {
    return 'Étiquette : $name';
  }

  @override
  String personChipSemantics(String name) {
    return 'Personne : $name';
  }

  @override
  String removeTagTooltip(String name) {
    return 'Retirer $name';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres étiquettes',
      one: '$count autre étiquette',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => 'Étiquette';

  @override
  String get filterAnyTag => 'Toutes les étiquettes';

  @override
  String get agendasTitle => 'Agendas';

  @override
  String agendasPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '$count personne',
    );
    return '$_temp0';
  }

  @override
  String agendaAddHint(String name) {
    return 'Ajouter un sujet à aborder avec $name';
  }

  @override
  String get agendaAddTooltip => 'Ajouter à l’agenda';

  @override
  String agendaEmpty(String name) {
    return 'Rien à aborder avec $name pour l’instant.';
  }

  @override
  String get agendaNotFound => 'Cette personne n’existe plus.';

  @override
  String captureChipNewTag(String name) {
    return 'Nouvelle étiquette : $name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › sélectionnez Tasks › exportez en JSON. Décompressez le téléchargement et choisissez Tasks.json. Les listes restent dans les notes ; les tâches terminées vont dans Terminé.';

  @override
  String get importDuplicateWarning =>
      'Ces mêmes données ont déjà été importées sur cet appareil. Les importer à nouveau créera des doublons. Annulez si vous ne souhaitez pas une autre copie.';

  @override
  String get importHintThings =>
      'Choisissez main.sqlite ou un ZIP du dossier de la base Things 3 exportée. iPhone/iPad : Réglages › Général › Diagnostics › Saisir un code › 491348 › Envoyer la base. Enregistrez dans Fichiers, décompressez .aar puis compressez le dossier en ZIP. Mac : quittez Things avant la copie. Recréez répétitions et rappels.';

  @override
  String importWarnDetailsInNotes(int count) {
    return 'Les notes de $count tâches conservent des détails supplémentaires';
  }

  @override
  String get importWarnThingsRecurrence =>
      'Les répétitions Things ne sont pas importées. Les modèles sont ignorés ; recréez les répétitions des tâches importées.';

  @override
  String importWarnSourceReminders(int count) {
    return '$count réglages de rappels de la source ne sont pas importés';
  }

  @override
  String get importAppleHint =>
      'Choisissez des listes de rappels sur cet appareil. Seuls les rappels non terminés sont importés.';

  @override
  String get importAppleChooseLists => 'Choisir des listes';

  @override
  String get importAppleReloadLists => 'Recharger les listes';

  @override
  String get importAppleNoLists =>
      'Aucune liste de rappels n’est disponible sur cet appareil.';

  @override
  String get importAppleDenied =>
      'L’accès aux rappels est désactivé. Autorisez Trayzero dans les Réglages iOS, puis réessayez.';

  @override
  String get importAppleUnavailable =>
      'Impossible de lire les rappels Apple. Réessayez.';

  @override
  String get importAppleListsChanged =>
      'Une liste sélectionnée n’est plus disponible. Rechargez les listes et sélectionnez à nouveau.';

  @override
  String get importAppleLimits =>
      'Vos rappels Apple restent inchangés. Les tags Apple, drapeaux, pièces jointes, structure des sous-tâches, priorités et alertes d’origine ne sont pas copiés. Un nouvel import peut créer des doublons.';

  @override
  String get importHintMicrosoftTodo =>
      'Connectez-vous pour copier vos listes et tâches en cours. Vérifiez avant d’importer ; un nouvel import peut créer des doublons.';

  @override
  String get importMicrosoftUnavailable =>
      'L’import depuis Microsoft To Do n’est pas disponible dans cette version.';

  @override
  String get importMicrosoftSignInError =>
      'La connexion Microsoft a échoué ou a expiré. Veuillez vous reconnecter.';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft a refusé l’accès à vos tâches. Vérifiez les autorisations ou contactez votre organisation.';

  @override
  String get importMicrosoftNetworkError =>
      'Impossible de lire toutes les tâches Microsoft. Rien n’a été importé. Vérifiez votre connexion et réessayez.';

  @override
  String importWarnSourceDetails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tâches comportent des pièces jointes, des réglages de rappel ou des statuts qui ne sont pas importés',
      one:
          '$count tâche comporte des pièces jointes, des réglages de rappel ou un statut qui ne sont pas importés',
    );
    return '$_temp0';
  }

  @override
  String get moreGroupOrganize => 'Organiser';

  @override
  String get moreGroupPreferences => 'Préférences';

  @override
  String get skipDelegationTitle =>
      'Ignorer la délégation pendant la clarification';

  @override
  String get skipDelegationDescription =>
      'Passez directement à la question sur l’action unique après l’étape des deux minutes.';

  @override
  String get todaySettingTitle => 'Aujourd’hui et planification du jour';

  @override
  String get todaySettingDescription =>
      'Ajoute une vue Aujourd’hui à Agir : marquez d’une étoile ce sur quoi vous vous concentrez et planifiez chaque matin. Facultatif : GTD fonctionne sans.';

  @override
  String get moreGroupData => 'Données';

  @override
  String get moreGroupWorkflow => 'Flux de travail';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rappels activés',
      one: '$count rappel activé',
      zero: 'Tous désactivés',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => 'Activé';

  @override
  String get moreOff => 'Désactivé';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => 'Les rappels sont bloqués';

  @override
  String get moreRemindersBlockedBody =>
      'Les notifications sont désactivées : les rappels ne peuvent pas vous alerter.';

  @override
  String get moreBackupFailedTitle => 'Échec de la sauvegarde';

  @override
  String get moreBackupFailedBody =>
      'La sauvegarde automatique n\'a pas pu être enregistrée. Vérifiez le dossier et l\'espace libre.';

  @override
  String get moreFix => 'Corriger';

  @override
  String get moreBackupRestore => 'Sauvegarde et restauration';

  @override
  String get moreBackupSubtitleOff =>
      'La sauvegarde automatique est désactivée';

  @override
  String get moreBackupSubtitleFailed => 'Échec de la sauvegarde';

  @override
  String get moreImportSources => 'Todoist, TickTick, OmniFocus et plus';

  @override
  String get moreSupportTrailing => 'Facultatif';

  @override
  String get moreSupportTrailingSupporter => 'Soutien';

  @override
  String get moreAboutPrivacy => 'À propos et confidentialité';

  @override
  String get moreHowGtdWorks => 'Comment fonctionne GTD';

  @override
  String get moreNudgesGroup => 'Rappels récurrents';

  @override
  String get moreTimingGroup => 'Horaires';

  @override
  String get moreLeadOff => 'Désactivé';

  @override
  String get moreLead10 => '10 minutes avant';

  @override
  String get moreLead30 => '30 minutes avant';

  @override
  String get moreLead60 => '1 heure avant';

  @override
  String get moreLead1440 => '1 jour avant';

  @override
  String moreLeadOther(int minutes) {
    return '$minutes minutes avant';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées restaurées',
      one: '$count entrée restaurée',
    );
    return '$_temp0.';
  }

  @override
  String get moreBackupEmpty =>
      'Cette sauvegarde ne contient aucune entrée à restaurer.';

  @override
  String get moreCouldntOpenLink => 'Impossible d\'ouvrir le lien';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version (compilation $build)';
  }

  @override
  String get supportBestValue => 'Meilleure offre';

  @override
  String get importListIntro =>
      'Choisissez où se trouvent vos tâches. Vous verrez un aperçu avant tout ajout.';

  @override
  String get importGroupDirect => 'Connexion directe';

  @override
  String get importGroupFile => 'Depuis un fichier d\'export';

  @override
  String get importGroupOther => 'Autre chose';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'Modèle CSV ou ZIP de sauvegarde';

  @override
  String get importSubThings => 'ZIP de la base ou main.sqlite';

  @override
  String get importSubTickTick => 'CSV de sauvegarde';

  @override
  String importMindwtrRepeatedRows(int count) {
    return 'Lignes en double ignorées dans ce fichier : $count.';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return 'Déjà importées : $count. Ces tâches seront ignorées.';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    return 'Tâches à importer : $imported sur $total';
  }

  @override
  String importArchivedTask(String title) {
    return '« $title » est archivée et sera ignorée.';
  }

  @override
  String importArchivedTasks(int count) {
    return '$count tâches archivées seront ignorées';
  }

  @override
  String importCancelledTask(String title) {
    return '« $title » est annulée et sera ignorée.';
  }

  @override
  String importCancelledTasks(int count) {
    return '$count tâches annulées seront ignorées';
  }

  @override
  String importOneTimeTask(String title) {
    return '« $title » sera importée sans répétition.';
  }

  @override
  String importOneTimeTasks(int count) {
    return '$count tâches seront importées sans répétition';
  }

  @override
  String get importStepMindwtr =>
      'Dans Mindwtr, ouvrez Paramètres → Données → Exporter la sauvegarde (JSON). L’export CSV fonctionne aussi.';

  @override
  String get importNoteMindwtr =>
      'Le premier contexte devient celui de la tâche. Les autres deviennent des étiquettes.';

  @override
  String get importSubNirvana => 'Export CSV ou JSON';

  @override
  String get importSubOmniFocus => 'Fichier TaskPaper ou collage';

  @override
  String get importSubPlainText => 'Collez une liste, une tâche par ligne';

  @override
  String get importSubApple => 'Choisissez des listes sur cet appareil';

  @override
  String get importSubMicrosoft => 'Listes et tâches ouvertes';

  @override
  String get importChipOnDevice => 'Sur l\'appareil';

  @override
  String get importChipSignIn => 'Connexion';

  @override
  String get importBackupFooter => 'Restaurer une sauvegarde Trayzero ?';

  @override
  String get importBackupFooterLink => 'Sauvegarde et restauration';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => 'Copier le code';

  @override
  String get importCodeCopied => 'Code copié';

  @override
  String get importConnect => 'Connecter';

  @override
  String get importStepGoogleTasks1 =>
      'Ouvrez Google Takeout et sélectionnez uniquement Tasks.';

  @override
  String get importStepGoogleTasks2 =>
      'Exportez, puis téléchargez le ZIP quand Google vous envoie l’e-mail.';

  @override
  String get importStepGoogleTasks3 =>
      'Choisissez le ZIP ci-dessous. Inutile de le décompresser.';

  @override
  String get importOpenTakeout => 'Ouvrir Google Takeout';

  @override
  String importOpenLinkFailed(String host) {
    return 'Impossible d’ouvrir la page. Allez sur $host dans votre navigateur.';
  }

  @override
  String get importSubSplendo => 'Via Google Tasks';

  @override
  String get importStepSplendo1 =>
      'Dans SplenDO, activez la synchronisation avec Google Tasks et attendez qu’elle se termine.';

  @override
  String get importNoteSplendo =>
      'Les heures et les répétitions peuvent ne pas être reprises. Vérifiez ces tâches après l’importation. Les listes restent dans les notes ; les tâches terminées vont dans Terminé.';

  @override
  String get importNoteGoogleTasks =>
      'Les listes restent dans les notes ; les tâches terminées vont dans Terminé.';

  @override
  String get importStepTodoist1 =>
      'Ouvrez le menu d\'un projet et choisissez Exporter comme modèle (CSV).';

  @override
  String get importStepTodoist2 =>
      'Ou enregistrez un ZIP de sauvegarde depuis Réglages › Sauvegardes.';

  @override
  String get importStepTodoist3 => 'Choisissez le fichier ci-dessous.';

  @override
  String get importStepTickTick1 =>
      'Sur le site TickTick, ouvrez Paramètres › Compte.';

  @override
  String get importStepTickTick2 =>
      'Ouvrez Sauvegarde et import, puis touchez Générer une sauvegarde (CSV).';

  @override
  String get importStepTickTick3 => 'Choisissez le CSV ci-dessous.';

  @override
  String get importStepNirvana1 =>
      'Dans l\'application web Nirvana, exportez vos données en CSV ou JSON.';

  @override
  String get importStepNirvana2 => 'Choisissez le fichier ci-dessous.';

  @override
  String get importStepOmniFocus1 =>
      'Dans OmniFocus, sélectionnez vos projets.';

  @override
  String get importStepOmniFocus2 =>
      'Choisissez Édition › Copier comme TaskPaper.';

  @override
  String get importStepOmniFocus3 =>
      'Collez le texte ci-dessous, ou enregistrez-le en fichier et choisissez-le.';

  @override
  String get importStepPlainText1 =>
      'Copiez vos tâches depuis n\'importe quelle app, une tâche par ligne.';

  @override
  String get importStepPlainText2 =>
      'Touchez Coller le texte ci-dessous et collez-les.';

  @override
  String get importStepPlainText2Desktop =>
      'Cliquez sur Coller le texte ci-dessous et collez-les.';

  @override
  String get importNotePlainText =>
      'Import de texte basique uniquement. Les exports de base de données d\'autres apps ne sont pas pris en charge.';

  @override
  String get importStepApple1 => 'Touchez Choisir des listes ci-dessous.';

  @override
  String get importStepApple2 =>
      'Autorisez l\'accès à Rappels lorsqu\'on vous le demande.';

  @override
  String get importStepApple3 => 'Cochez les listes à importer.';

  @override
  String get importNoteApple =>
      'Seuls les rappels ouverts sont importés. Vos rappels Apple restent inchangés.';

  @override
  String get importStepMicrosoft1 =>
      'Touchez Connecter et connectez-vous à Microsoft.';

  @override
  String get importStepMicrosoft2 =>
      'Trayzero copie vos listes et tâches ouvertes.';

  @override
  String get importStepMicrosoft3 => 'Vérifiez l\'aperçu avant d\'importer.';

  @override
  String get importNoteMicrosoft =>
      'Importer à nouveau peut créer des doublons.';

  @override
  String get importStepThingsIos1 =>
      'Dans Things, ouvrez Réglages › Général › Diagnostics › Saisir le code, puis saisissez :';

  @override
  String get importStepThingsIos2 =>
      'Touchez Envoyer la base de données Things et enregistrez-la dans Fichiers.';

  @override
  String get importStepThingsIos3 =>
      'Dans Fichiers, décompressez le .aar puis compressez le dossier de la base en ZIP.';

  @override
  String get importStepThingsIos4 => 'Choisissez ce ZIP ci-dessous.';

  @override
  String get importStepThingsMac1 => 'Quittez Things sur votre Mac.';

  @override
  String get importStepThingsMac2 =>
      'Copiez Things Database.thingsdatabase depuis le dossier Things, puis compressez la copie en ZIP.';

  @override
  String get importStepThingsMac3 =>
      'Transférez le ZIP (ou son main.sqlite) sur cet appareil et choisissez-le ci-dessous.';

  @override
  String get importNoteThings =>
      'Les répétitions et rappels ne sont pas transférés. Recréez-les après l\'import.';

  @override
  String get importReviewTitle => 'Vérifier l’import';

  @override
  String importFromSource(String source) {
    return 'Depuis $source';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '$count tâche',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer $count tâches',
      one: 'Importer $count tâche',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return '$newCount nouveaux · $existingCount existants';
  }

  @override
  String importShowAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get importChooseTitle => 'Choisir quoi importer';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count tâches cochées',
      one: '$count tâche cochée',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches écartées',
      one: '$count tâche écartée',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => 'Tout cocher';

  @override
  String get importClearAll => 'Tout décocher';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen sur $total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Importer $count tâches sur $total',
      one: 'Importer $count tâche sur $total',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => 'Rien de sélectionné';

  @override
  String get importContextsAndTags => 'Contextes et étiquettes';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count remarques',
      one: '$count remarque',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => 'Rappels activés';

  @override
  String get notificationStatusOnBody =>
      'Les rappels vous alerteront sur cet appareil.';

  @override
  String get notificationStatusOffTitle => 'Rappels désactivés';

  @override
  String get notificationStatusOffBody =>
      'Les rappels sont programmés mais ne vous alerteront pas tant que vous n’aurez pas autorisé les notifications.';

  @override
  String get notificationStatusBlockedTitle => 'Rappels bloqués';

  @override
  String get notificationStatusBlockedBody =>
      'Les notifications sont désactivées pour Trayzero dans les réglages du système. Les rappels ne vous alerteront pas tant que vous ne les aurez pas réactivées là-bas.';

  @override
  String get notificationActionEnable => 'Activer les notifications';

  @override
  String get notificationActionTurnOn => 'Activer';

  @override
  String get notificationActionOpenSettings => 'Ouvrir les Réglages';

  @override
  String get notificationPrimerTitle => 'Activer les rappels ?';

  @override
  String get notificationPrimerBody =>
      'Trayzero vous rappelle les échéances et votre revue hebdomadaire en affichant une notification sur cet appareil. Rien n’est envoyé à un serveur : les rappels sont programmés localement.\n\nVotre appareil va maintenant demander l’autorisation d’afficher des notifications.';

  @override
  String get notificationPrimerNotNow => 'Pas maintenant';

  @override
  String get notificationPrimerContinue => 'Continuer';

  @override
  String get notificationPromptFailed =>
      'Impossible d’ouvrir la demande de notification.';

  @override
  String get notificationAlreadyOn => 'Les rappels sont déjà activés.';

  @override
  String get notificationOpenedSettings =>
      'Réglages système ouverts : activez les notifications pour Trayzero.';

  @override
  String get notificationStayOff =>
      'Les rappels restent désactivés. Vous pouvez les activer à tout moment dans Plus → Rappels.';

  @override
  String get notificationNowOn => 'Les rappels sont activés.';

  @override
  String get notificationBlocked =>
      'Les notifications sont bloquées pour Trayzero.';

  @override
  String get exactAlarmSettingsFailed =>
      'Impossible d’ouvrir les réglages des alarmes exactes.';

  @override
  String get exactAlarmAlreadyOn =>
      'La précision des rappels est déjà activée.';

  @override
  String get exactAlarmNowOn => 'La précision des rappels est activée.';

  @override
  String get exactAlarmStaysOff =>
      'La précision des rappels reste désactivée. Les rappels à court terme peuvent être retardés.';

  @override
  String get attachmentRemoved => 'Pièce jointe supprimée.';

  @override
  String get discardCaptureTitle => 'Abandonner cette capture ?';

  @override
  String get discardCaptureBody => 'Le texte saisi sera perdu.';

  @override
  String get keepEditing => 'Continuer à modifier';

  @override
  String get discard => 'Abandonner';

  @override
  String get processFiledSnackbar => 'Classé.';

  @override
  String get errorLoadTitle => 'Impossible de charger ce contenu';

  @override
  String get errorLoadBody => 'Vos données sont en sécurité. Réessayez.';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments ajoutés à la boîte de réception',
      one: '$count élément ajouté à la boîte de réception',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => 'Filtrer par projet';

  @override
  String get projectStatusActive => 'Actif';

  @override
  String get projectStatusOnHold => 'En pause';

  @override
  String get projectStatusSomeday => 'Un jour';

  @override
  String get projectStatusDone => 'Terminé';

  @override
  String get projectStatusDropped => 'Abandonné';

  @override
  String get projectChangeStatus => 'Changer le statut';

  @override
  String get projectShare => 'Partager une copie…';

  @override
  String get projectShareTitle => 'Partager une copie';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions ouvertes',
      one: '$count action ouverte',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sections',
      one: '$count section',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => 'Inclure les notes';

  @override
  String get projectShareIncludeCompleted => 'Inclure les actions terminées';

  @override
  String get projectShareCopyNote =>
      'Envoie une copie. Les modifications ultérieures ne seront pas synchronisées.';

  @override
  String get projectShareAction => 'Partager';

  @override
  String get projectShareCopy => 'Copier le texte';

  @override
  String projectShareOpenLink(String link) {
    return 'Ouvrir dans Trayzero : $link';
  }

  @override
  String get projectShareCopied =>
      'Copié. Collez-le dans n’importe quel message.';

  @override
  String get projectShareFailed =>
      'Impossible d’ouvrir le partage. Utilisez plutôt Copier le texte.';

  @override
  String get importSharedProjectNotice =>
      'Ce texte partagé est un projet Trayzero. Importez-le comme copie ou gardez le texte comme un seul élément de la boîte de réception.';

  @override
  String get importSharedAddToInbox =>
      'Ajouter comme 1 élément à la boîte de réception';

  @override
  String get projectInactiveBanner =>
      'Ses actions sont masquées dans Agir tant que le projet n’est pas de nouveau actif.';

  @override
  String get projectMakeActive => 'Réactiver';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': 'Le projet est de nouveau actif',
      'onHold': 'Projet mis en pause',
      'someday': 'Projet déplacé dans Un jour',
      'done': 'Projet marqué comme terminé',
      'dropped': 'Projet abandonné',
      'other': 'Statut du projet modifié',
    });
    return '$_temp0';
  }

  @override
  String get projectModePhases => 'Phases';

  @override
  String projectPhaseProgress(int number, int total) {
    return 'Phase $number sur $total';
  }

  @override
  String get projectPhasesHint =>
      'Terminez chaque section avant la suivante. Les actions sans section restent indépendantes.';

  @override
  String get projectAllAtOnce => 'Toutes à la fois';

  @override
  String get projectOneAtATime => 'Une à la fois';

  @override
  String get projectModeParallel => 'En parallèle';

  @override
  String get projectModeSequential => 'Séquentiel';

  @override
  String get projectSequentialHint =>
      'Seule la première étape ouverte apparaît dans Agir. Faites glisser pour changer l’ordre.';

  @override
  String get projectStepNext => 'Suivante';

  @override
  String get projectStepQueued => 'En file';

  @override
  String get projectStepsSection => 'Étapes';

  @override
  String projectProgressDone(int done, int total) {
    return '$done sur $total terminées';
  }

  @override
  String projectDueOn(String date) {
    return 'Échéance $date';
  }

  @override
  String get projectStepWaiting => 'En attente';

  @override
  String get projectNextActionPrompt =>
      'Quelle est la toute prochaine étape concrète ?';

  @override
  String get projectReferenceNote => 'Note';

  @override
  String get projectAddSection => 'Ajouter une section';

  @override
  String get projectSectionNewTitle => 'Nouvelle section';

  @override
  String get projectSectionRename => 'Renommer';

  @override
  String get projectSectionRenameTitle => 'Renommer la section';

  @override
  String get projectSectionNameHint => 'Nom de la section';

  @override
  String get projectSectionMoveUp => 'Monter';

  @override
  String get projectSectionMoveDown => 'Descendre';

  @override
  String get projectSectionDelete => 'Supprimer la section';

  @override
  String projectSectionDeleted(String name) {
    return 'Section « $name » supprimée';
  }

  @override
  String projectSectionAddAction(String name) {
    return 'Ajouter une action à « $name »';
  }

  @override
  String get projectSectionOptions => 'Options de la section';

  @override
  String get projectSequentialSectionsHint =>
      'Chaque section montre sa première étape ouverte dans Agir. Faites glisser pour changer l’ordre ou la section.';

  @override
  String get itemProjectSection => 'Section';

  @override
  String get itemProjectSectionNone => 'Aucune section';

  @override
  String get projectAwaitingTooltip =>
      'En attente : avance via des éléments en attente ou planifiés';

  @override
  String get projectStalledTooltip =>
      'Bloqué : aucune prochaine action, ni élément en attente ou planifié';

  @override
  String get projectStalledBanner =>
      'Bloqué : aucune prochaine action, ni élément en attente ou planifié. Ajoutez une prochaine action pour relancer le projet.';

  @override
  String get projectAwaitingBanner =>
      'Ce projet n’avance que via des éléments en attente ou planifiés. Pensez à ajouter une prochaine action de suivi pour qu’il ne cale pas quand ils seront réglés.';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prochaines actions',
      one: '$count prochaine action',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente',
      one: '$count en attente',
    );
    return '$_temp0';
  }

  @override
  String projectsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actifs',
      one: '$count actif',
      zero: '$count actif',
    );
    return '$_temp0';
  }

  @override
  String get projectsFilterLabel => 'Filtrer les projets';

  @override
  String get projectsFilterAll => 'Tous';

  @override
  String get projectsFilterNoNextAction => 'Sans prochaine action';

  @override
  String get projectsAllMovingTitle => 'Chaque projet actif avance';

  @override
  String get projectsAllMovingMessage =>
      'Chacun a une prochaine action ou attend quelque chose.';

  @override
  String get projectsShowAll => 'Afficher tous les projets';

  @override
  String get projectRowNextActionHint => 'Quelle est la prochaine action ?';

  @override
  String projectAddNextActionFor(String project) {
    return 'Ajouter une prochaine action à « $project »';
  }

  @override
  String get projectEditorOr => 'Ou';

  @override
  String get projectPutOnHold => 'Mettre en pause';

  @override
  String get projectMarkDone => 'Marquer comme terminé';

  @override
  String get projectNextActionSaveHint =>
      'Enregistrer, puis passer au projet suivant sans prochaine action';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En attente de $count éléments',
      one: 'En attente de $count élément',
      zero: 'En attente de $count élément',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => 'Une étape est planifiée dans l\'agenda';

  @override
  String projectMoreSteps(int count) {
    return '$count de plus';
  }

  @override
  String get projectNextActionLater => 'La prochaine action commence plus tard';

  @override
  String engageHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prochaines actions sont masquées par vos filtres',
      one: '$count prochaine action est masquée par vos filtres',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count masquées par les filtres',
      one: '$count masquée par les filtres',
    );
    return '$_temp0';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes de projet en file masquées',
      one: '$count étape de projet en file masquée',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return 'Terminé. Ensuite : $title';
  }

  @override
  String get filterReset => 'Réinitialiser';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez déjà $count projets.',
      one: 'Vous avez déjà $count projet.',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable =>
      'Les achats ne sont pas disponibles pour le moment.';

  @override
  String get purchaseErrProducts =>
      'Impossible de charger les produits. Vérifiez votre connexion et réessayez.';

  @override
  String get purchaseErrOption =>
      'Cette option n’est pas disponible pour le moment.';

  @override
  String get purchaseErrNetwork =>
      'Erreur réseau. Vérifiez votre connexion et réessayez.';

  @override
  String get purchaseErrNotAllowed =>
      'Les achats ne sont pas autorisés sur cet appareil.';

  @override
  String get purchaseErrPending => 'Votre achat est en attente d’approbation.';

  @override
  String get purchaseErrAlreadyOwned =>
      'Vous le possédez déjà : essayez « Restaurer les achats ».';

  @override
  String get purchaseErrStore =>
      'La boutique rencontre un problème. Réessayez plus tard.';

  @override
  String get purchaseErrUnknown =>
      'Un problème est survenu lors de l’achat. Réessayez.';

  @override
  String get backupErrEmpty => 'La sauvegarde est vide : rien à importer.';

  @override
  String get backupErrInvalidJson =>
      'Ce n’est pas un JSON valide. Vérifiez que vous avez choisi un fichier de sauvegarde Trayzero complet et non modifié.';

  @override
  String get backupErrNotBackup =>
      'Ce fichier n’est pas une sauvegarde Trayzero.';

  @override
  String get backupErrNewerVersion =>
      'Cette sauvegarde a été créée par une version plus récente de l’app. Mettez à jour Trayzero, puis réessayez l’import.';

  @override
  String get backupErrUnrecognized =>
      'Ce fichier ne ressemble pas à une sauvegarde Trayzero.';

  @override
  String get backupErrInvalidData =>
      'Cette sauvegarde contient des données invalides et ne peut pas être importée.';

  @override
  String get backupErrReminders =>
      'Vos données ont été restaurées, mais certains rappels n’ont pas pu être actualisés. Relancez l’import pour les actualiser.';

  @override
  String get backupErrRestoreFailed =>
      'Un problème est survenu pendant la restauration. Vos données existantes n’ont pas été modifiées par cette tentative.';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projets',
      one: '$count projet',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contextes',
      one: '$count contexte',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count domaines',
      one: '$count domaine',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pièces jointes',
      one: '$count pièce jointe',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count revues',
      one: '$count revue',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => 'Restaurer depuis le dossier de sauvegarde';

  @override
  String get restoreFolderIntro =>
      'Choisissez le dossier où Trayzero enregistre les sauvegardes, par exemple un dossier géré par iCloud Drive, Google Drive ou Syncthing. La restauration fusionne la sauvegarde avec les données de cet appareil ; rien de ce qui s\'y trouve déjà n\'est supprimé.';

  @override
  String get restoreFolderChoose => 'Choisir le dossier de sauvegarde';

  @override
  String get restoreFolderChange => 'Choisir un autre dossier';

  @override
  String restoreFolderFrom(String name) {
    return 'Dossier : $name';
  }

  @override
  String get restoreFolderEmpty =>
      'Aucune sauvegarde Trayzero trouvée dans ce dossier.';

  @override
  String get restoreFolderFailed =>
      'Impossible d\'ouvrir ce dossier. Vérifiez qu\'il est toujours disponible ou choisissez-le à nouveau.';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => 'Impossible de lire ce fichier';

  @override
  String get restoreFolderReading => 'Lecture…';

  @override
  String get onboardingRestoreAction => 'Restaurer une sauvegarde Trayzero';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Aucune sauvegarde récente depuis $_temp0.';
  }

  @override
  String get folderBackupRepairHint =>
      'Choisissez à nouveau le dossier si les sauvegardes ne fonctionnent plus.';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Aucune sauvegarde récente depuis $_temp0 · touchez pour réparer';
  }

  @override
  String get backupPromptTitle => 'Sauvegardez vos tâches automatiquement';

  @override
  String get backupPromptBody =>
      'Vous avez déjà beaucoup capturé. Choisissez un dossier de votre propre cloud ou application de synchronisation et Trayzero y conservera les 10 dernières sauvegardes. C\'est une sauvegarde, pas une synchronisation.';

  @override
  String get backupPromptAction => 'Choisir un dossier';

  @override
  String get backupPromptDismiss => 'Non merci';

  @override
  String backupCardHealthy(String date) {
    return 'Sauvegardé $date';
  }

  @override
  String get backupCardOffBody =>
      'Activez pour enregistrer une copie dans un dossier après chaque modification.';

  @override
  String get backupCardTurnOn => 'Activer';

  @override
  String get backupCardChooseAgain => 'Rechoisir le dossier';

  @override
  String get backupCardTryAgain => 'Réessayer';

  @override
  String get backupGroupBackUp => 'Sauvegarde';

  @override
  String get backupGroupRestore => 'Restauration';

  @override
  String get backupAutoTitle => 'Sauvegarder automatiquement';

  @override
  String get backupAutoSubtitle => 'Après chaque modification';

  @override
  String get backupFolderTitle => 'Dossier de sauvegarde';

  @override
  String get backupDesktopSave => 'Enregistrer une sauvegarde…';

  @override
  String get backupDesktopSaveSubtitle =>
      'Transférez vos données avec un fichier de sauvegarde';

  @override
  String get backupDesktopOpen => 'Ouvrir une sauvegarde…';

  @override
  String get backupDesktopFootnote =>
      'Pour transférer vos données, enregistrez une sauvegarde sur un appareil et ouvrez-la sur l’autre.';

  @override
  String get backupDesktopReading => 'Ouverture de la sauvegarde…';

  @override
  String get backupDesktopSaving => 'Enregistrement de la sauvegarde…';

  @override
  String get backupDesktopSaved => 'Sauvegarde enregistrée.';

  @override
  String get backupDesktopOpenError =>
      'Impossible de lire le fichier de sauvegarde. Vérifiez qu’il est disponible, puis réessayez.';

  @override
  String get backupDesktopSaveError =>
      'Impossible d’enregistrer le fichier de sauvegarde. Réessayez ou choisissez un autre emplacement.';

  @override
  String get backupDesktopNeverSaved => 'Jamais enregistrée';

  @override
  String get backupDesktopLastSavedToday =>
      'Dernier enregistrement aujourd’hui';

  @override
  String get backupDesktopLastSavedYesterday => 'Dernier enregistrement hier';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Dernier enregistrement il y a $_temp0';
  }

  @override
  String get backupDesktopPromptTitle => 'Sauvegardez vos tâches';

  @override
  String get backupDesktopPromptBody =>
      'Vos tâches sont stockées uniquement sur cet ordinateur. Enregistrez un fichier de sauvegarde en lieu sûr, par exemple dans un dossier cloud ou sur un disque externe.';

  @override
  String get backupDesktopPromptDismiss => 'Plus tard';

  @override
  String get backupExportTitle => 'Exporter une copie';

  @override
  String get backupExportSubtitle =>
      'Partager un fichier de sauvegarde une fois';

  @override
  String get backupRestoreTitle => 'Restaurer une sauvegarde';

  @override
  String get backupRestoreRowSubtitle => 'Depuis votre dossier ou un fichier';

  @override
  String get backupRestoreSheetBody =>
      'Choisissez où se trouve votre sauvegarde. Vous verrez son contenu avant tout changement.';

  @override
  String get backupRestoreFromFolder => 'Depuis le dossier de sauvegarde';

  @override
  String get backupRestoreFromFolderHint =>
      'Recommandé : choisissez une sauvegarde enregistrée';

  @override
  String get backupRestoreFromFile => 'Depuis un fichier';

  @override
  String get backupRestoreFromFileHint => 'Une sauvegarde Trayzero (.json)';

  @override
  String get backupRestorePaste => 'Coller le texte de la sauvegarde';

  @override
  String get backupFootnote =>
      'Sauvegarde, pas synchronisation : votre cloud ou app de synchronisation transporte le dossier d\'un appareil à l\'autre.';

  @override
  String get backupCardJustNow => 'Sauvegardé à l’instant';

  @override
  String backupCardMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '$minutes minute',
    );
    return 'Sauvegardé il y a $_temp0';
  }

  @override
  String backupCardHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours heures',
      one: '$hours heure',
    );
    return 'Sauvegardé il y a $_temp0';
  }

  @override
  String get backupCardYesterday => 'Sauvegardé hier';

  @override
  String get backupHowItWorks => 'Comment ça marche';

  @override
  String get backupHowTitle => 'Comment fonctionne la sauvegarde';

  @override
  String get backupHowSaves =>
      'Après chaque modification, Trayzero enregistre une copie JSON de vos données dans le dossier choisi et conserve les 10 dernières copies.';

  @override
  String get backupHowSync =>
      'Votre cloud ou application de synchronisation (par exemple iCloud Drive, Google Drive ou Syncthing) transmet ce dossier à vos autres appareils. Trayzero n’envoie ni ne synchronise rien lui-même.';

  @override
  String get backupHowMove =>
      'Pour passer à un autre appareil, choisissez « Restaurer une sauvegarde », puis « Depuis le dossier de sauvegarde ».';

  @override
  String get microphoneAccessDenied =>
      'L’accès au microphone est désactivé. Autorisez-le dans les Réglages pour enregistrer un mémo vocal.';

  @override
  String get filterTimeEnergy => 'Durée et énergie';

  @override
  String get clearDate => 'Effacer la date';

  @override
  String get reorderHandle => 'Faire glisser pour réorganiser';

  @override
  String get todayReorderPriorityOff =>
      '« Priorité la plus élevée en premier » est désactivé pour garder votre ordre.';

  @override
  String get calendarConnectionTitle => 'Connexion au calendrier';

  @override
  String get calendarTogether => 'Vos projets, réunis.';

  @override
  String get calendarConnectionIntro =>
      'Retrouvez vos engagements Trayzero aux côtés du reste de votre journée.';

  @override
  String get calendarConnect => 'Connecter un calendrier';

  @override
  String get calendarScope =>
      'Seuls les éléments planifiés du Calendrier Trayzero sont publiés. Les échéances ordinaires restent dans Trayzero.';

  @override
  String get calendarAutomatic => 'Mises à jour automatiques';

  @override
  String get calendarAutomaticHelp =>
      'Mise à jour pendant l’utilisation de Trayzero et à sa réouverture.';

  @override
  String get calendarPaused => 'En pause';

  @override
  String get calendarConnected => 'Connecté';

  @override
  String get calendarNeedsAttention => 'Action requise';

  @override
  String get calendarPauseHelp =>
      'Les événements existants sont conservés. Les modifications attendront la reprise des mises à jour ou le choix de Mettre à jour.';

  @override
  String calendarLinkedCount(int count) {
    return '$count événements liés';
  }

  @override
  String calendarLastUpdated(String when) {
    return 'Dernière mise à jour : $when';
  }

  @override
  String get calendarChangesWaiting => 'Modifications en attente';

  @override
  String get calendarUpdateNow => 'Mettre à jour';

  @override
  String get calendarManage => 'Gérer la connexion';

  @override
  String get calendarWorking => 'Mise à jour de la connexion…';

  @override
  String get calendarRestoreAccess => 'Rétablir l’accès';

  @override
  String get calendarUpdateFailed =>
      'Certaines modifications n’ont pas pu être appliquées. La dernière mise à jour réussie apparaît ci-dessus. Réessayez.';

  @override
  String get calendarRemovalPending => 'Suppression en attente';

  @override
  String calendarRemoveFailed(int count) {
    return '$count événements n’ont pas pu être supprimés. Les mises à jour automatiques sont arrêtées. Réessayez ou déconnectez en conservant les événements restants.';
  }

  @override
  String get calendarSaveFailed =>
      'Impossible d’enregistrer cette modification. Vérifiez les paramètres de connexion et réessayez.';

  @override
  String get calendarNoWritable =>
      'Aucun calendrier modifiable disponible. Ajoutez-en un dans les réglages de calendrier de votre appareil, puis réessayez.';

  @override
  String get calendarChangeDestination => 'Changer de destination';

  @override
  String get calendarChooseDestination => 'Choisir un calendrier';

  @override
  String get calendarMoveHelp =>
      'Les événements liés seront déplacés vers le nouveau calendrier. Les autres resteront en place. Le réglage actuel des mises à jour automatiques sera conservé.';

  @override
  String calendarSetupCount(int count) {
    return '$count éléments planifiés seront publiés. Les liens existants seront réutilisés si possible.';
  }

  @override
  String get calendarMoveEvents => 'Déplacer les événements liés';

  @override
  String get calendarConnectAndAdd => 'Connecter et ajouter les événements';

  @override
  String get calendarDisconnect => 'Déconnecter le calendrier';

  @override
  String get calendarDisconnectQuestion => 'Déconnecter le calendrier ?';

  @override
  String get calendarDisconnectHelp =>
      'Choisissez le sort des événements liés. Vos éléments Trayzero et les autres événements seront conservés.';

  @override
  String get calendarKeepEvents =>
      'Conserver les événements dans mon calendrier';

  @override
  String get calendarKeepHelp =>
      'Arrêter les mises à jour et conserver les événements. Une reconnexion peut réutiliser ces liens.';

  @override
  String calendarRemoveEvents(int count) {
    return 'Supprimer $count événements liés';
  }

  @override
  String get calendarRemoveHelp =>
      'Supprimer uniquement les événements liés à cette connexion. Les suppressions échouées restent disponibles pour réessayer.';

  @override
  String get calendarHowItWorks => 'Fonctionnement des événements liés';

  @override
  String get calendarRules =>
      'Trayzero publie les éléments planifiés du Calendrier dans le calendrier choisi de votre appareil. Les échéances ordinaires sont exclues.\n\nModifiez les titres, notes, horaires et répétitions dans Trayzero. Une mise à jour peut remplacer les modifications de votre application de calendrier. Les événements durent actuellement une heure.\n\nTerminer, mettre à la corbeille ou retirer un élément du Calendrier supprime son événement à la prochaine mise à jour. Une série récurrente passe à l’occurrence suivante.\n\nLa pause conserve les événements et leurs liens. La déconnexion permet de conserver ou supprimer les événements liés. Elle ne supprime jamais les éléments Trayzero.\n\nLes éléments marqués « Simple présence » conservent leur événement une fois passés.';

  @override
  String get calendarBringEvents => 'Importer des événements dans Trayzero';

  @override
  String get calendarImportCopies =>
      'Choisissez des événements à copier dans votre Boîte de réception ou Calendrier. Les copies ne suivent pas les modifications ultérieures des originaux. Les originaux restent inchangés.';

  @override
  String get calendarChooseEvents => 'Choisir des événements';

  @override
  String get calendarImportSource => 'Choisir le calendrier source';

  @override
  String get calendarImportDestination =>
      'Ajouter les événements sélectionnés à';

  @override
  String calendarAddSelected(int count) {
    return 'Ajouter $count événements';
  }

  @override
  String get calendarNoImportEvents =>
      'Aucun nouvel événement à importer. Ceux déjà ajoutés ou liés à Trayzero sont exclus. Période : les 7 derniers jours et l’année à venir.';

  @override
  String get calendarImportFailed =>
      'Impossible d’importer les événements. Vérifiez l’accès au calendrier et réessayez.';

  @override
  String get calendarDeviceHelp =>
      'Utilise le calendrier de l’appareil. Aucun compte Trayzero requis. Un calendrier partagé peut être visible par les autres personnes qui y ont accès.';

  @override
  String planFollowUpOnDate(String date) {
    return 'Relancer le $date';
  }

  @override
  String planScheduledOnDate(String date) {
    return 'Prévu le $date';
  }

  @override
  String get rateTrayzero => 'Noter Trayzero';

  @override
  String get sendFeedback => 'Envoyer des commentaires';

  @override
  String get feedbackEmailSubject => 'Commentaires sur Trayzero';

  @override
  String get referenceBrowse => 'Tout parcourir';

  @override
  String referenceBrowseCount(int count) {
    return 'Parcourir les $count références';
  }

  @override
  String get referenceNewSection => 'Nouvelle section';

  @override
  String get referenceFile => 'Choisir une section';

  @override
  String get referenceSectionLabel => 'Section';

  @override
  String get referenceAll => 'Toutes les références';

  @override
  String get referenceUnfiled => 'Non classées';

  @override
  String get referenceLoadError => 'Impossible de charger les références.';

  @override
  String backupReferenceSections(int count) {
    return 'Sections de référence ($count)';
  }

  @override
  String get somedayNoSection => 'Aucune section';

  @override
  String get somedayMoveToSection => 'Déplacer vers une section';

  @override
  String get somedayMoveToSectionAction => 'Déplacer vers une section…';

  @override
  String get somedayOpenList => 'Ouvrir Un jour / peut-être';

  @override
  String somedaySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sections',
      one: '$count section',
    );
    return '$_temp0';
  }

  @override
  String somedayRemoveSectionBody(int count) {
    return 'Éléments qui n’auront plus de section : $count.';
  }

  @override
  String get somedaySectionLabel => 'Section Un jour';

  @override
  String backupSomedaySections(int count) {
    return 'Sections Un jour / peut-être ($count)';
  }

  @override
  String get prioritySection => 'Priorité';

  @override
  String get actionPriorities => 'Utiliser les priorités des actions';

  @override
  String get actionPrioritiesDescription =>
      'Attribuez une priorité lors de la clarification et triez les prochaines actions par importance.';

  @override
  String get highestPriorityFirst => 'Priorité la plus élevée en premier';

  @override
  String get usualOrder => 'Ordre habituel';

  @override
  String get priorityLow => 'Basse';

  @override
  String get priorityMedium => 'Moyenne';

  @override
  String get priorityHigh => 'Haute';

  @override
  String priorityLabel(String level) {
    return 'Priorité : $level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return 'Quelle est la suite pour $project ?';
  }

  @override
  String get nextStepPromptMessage =>
      'C’était la dernière étape ouverte de ce projet. Ajoutez la prochaine action pour le faire avancer.';

  @override
  String get nextStepPromptCompleteProject => 'Marquer le projet comme terminé';

  @override
  String get nextStepPromptNotNow => 'Pas maintenant';

  @override
  String get projectAddReference => 'Ajouter une référence';

  @override
  String projectReferenceCount(int count) {
    return 'Référence ($count)';
  }

  @override
  String projectShowAllReferences(int count) {
    return 'Afficher toutes les références ($count)';
  }

  @override
  String get projectShowFewerReferences => 'Afficher moins de références';

  @override
  String get projectRemoveReference => 'Retirer du projet';

  @override
  String get projectReferenceRemoved =>
      'Retirée du projet et conservée dans Référence.';

  @override
  String get projectDeleteReference => 'Supprimer la référence';

  @override
  String get projectDeleteReferenceTitle => 'Supprimer la référence ?';

  @override
  String get projectDeleteReferenceBody =>
      'La référence et toutes ses pièces jointes seront définitivement supprimées.';

  @override
  String get trayzeroHelp => 'Aide de Trayzero';

  @override
  String get appointmentSwitch => 'Simple présence';

  @override
  String get appointmentSwitchHelp => 'Terminé une fois passé';

  @override
  String get clarifyAppointmentDoor =>
      'Rendez-vous ou événement auquel assister';

  @override
  String get clarifyAppointmentQuestion =>
      'Est-ce un rendez-vous ou un événement auquel assister ?';

  @override
  String get clarifyAppointment => 'Rendez-vous';

  @override
  String get calendarLengthOther => 'Autre';

  @override
  String get calendarLengthOtherTitle => 'Durée en minutes';

  @override
  String calendarLengthOtherError(int max) {
    return 'Saisissez de 1 à $max minutes';
  }

  @override
  String get allDaySwitch => 'Toute la journée';

  @override
  String get allDaySwitchHelp => 'Pour un jour, pas une heure';

  @override
  String get unscheduleTooltip => 'Retirer du calendrier';

  @override
  String get unscheduledSnackbar =>
      'Retiré du calendrier. Déplacé vers Prochaines actions.';

  @override
  String get calendarLengthHint =>
      'Fixe aussi sa durée. 1 heure si non renseigné.';

  @override
  String get reviewCalendarLookBack => '7 derniers jours : un suivi à faire ?';

  @override
  String get reviewCalendarAhead => 'En cours et à venir';

  @override
  String get shareLinkBroken =>
      'Ce lien de liste partagée est incomplet ou nécessite une version plus récente de Trayzero.';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments planifiés ou à échéance',
      one: '$count élément planifié ou à échéance',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count de plus',
      one: 'Afficher $count de plus',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => 'Afficher moins';

  @override
  String get datePickerAddTime => 'Ajouter une heure';

  @override
  String datePickerNoTimeHelp(String time) {
    return 'Sans heure, le rappel arrive à $time';
  }

  @override
  String get datePickerRemoveTime => 'Retirer l\'heure';

  @override
  String get projectSetupFirstActionHint =>
      'Ajoutez la première prochaine action. Chaque étape peut avoir sa propre date « À faire pour le ».';

  @override
  String get syncTitle => 'Synchroniser les appareils';

  @override
  String get syncRowOn => 'Activée';

  @override
  String get syncNeedsAttention => 'À vérifier';

  @override
  String get syncIntro =>
      'Gardez Trayzero identique sur votre téléphone, votre tablette et votre ordinateur. Les modifications transitent par un dossier de votre choix, par exemple un dossier que Syncthing tient à jour, chiffrées pour que seuls vos appareils puissent les lire. Rien ne passe par les serveurs de Trayzero.';

  @override
  String get syncDeviceNameLabel => 'Nom de cet appareil';

  @override
  String get syncChooseFolder => 'Choisir le dossier de synchronisation';

  @override
  String get syncChooseFolderHelp =>
      'Choisissez un dossier vide pour commencer, ou le dossier avec lequel vos autres appareils se synchronisent déjà.';

  @override
  String get syncCreateTitle => 'Commencer à synchroniser ici ?';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzero va préparer « $folder » pour la synchronisation et y ajouter les listes de cet appareil. Ajoutez vos autres appareils en choisissant le même dossier sur chacun.';
  }

  @override
  String get syncCreateAction => 'Commencer la synchronisation';

  @override
  String get syncKeySavePrompt =>
      'La synchronisation est activée. Conservez votre clé de synchronisation en lieu sûr : elle permet à un appareil de rejoindre quand aucun autre n\'est à portée.';

  @override
  String get syncJoinTitle => 'Rejoindre vos appareils';

  @override
  String get syncJoinWaiting =>
      'Ouvrez Trayzero sur l\'un de vos autres appareils et allez dans Plus → Synchroniser les appareils. Il vous demandera s\'il faut laisser entrer cet appareil.';

  @override
  String get syncJoinCompareCode =>
      'Vérifiez que votre autre appareil affiche ce même code, puis approuvez-le là-bas.';

  @override
  String get syncJoinDeclined =>
      'Votre autre appareil a refusé. Vous pouvez réessayer.';

  @override
  String get syncJoined =>
      'Cet appareil se synchronise désormais avec vos autres appareils.';

  @override
  String get syncJoinWithKey => 'Utiliser plutôt une clé de synchronisation';

  @override
  String get syncKeyFieldLabel => 'Clé de synchronisation';

  @override
  String get syncKeyInvalid =>
      'Ce n\'est pas une clé de synchronisation Trayzero. Vérifiez qu\'il n\'y a pas de faute de frappe.';

  @override
  String get syncKeyWrong =>
      'Cette clé n\'ouvre pas la synchronisation de ce dossier.';

  @override
  String get syncJoinAction => 'Rejoindre';

  @override
  String get syncNewerFormat =>
      'Un autre appareil utilise une version plus récente de Trayzero. Mettez d\'abord à jour Trayzero sur cet appareil.';

  @override
  String get syncSyncing => 'Synchronisation…';

  @override
  String syncLastSynced(String time) {
    return 'Dernière synchronisation : $time';
  }

  @override
  String get syncNotYet => 'Pas encore synchronisé';

  @override
  String get syncSyncedJustNow => 'Synchronisé à l’instant';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return 'Synchronisé il y a $minutes min';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours heures',
      one: '$hours heure',
    );
    return 'Synchronisé il y a $_temp0';
  }

  @override
  String get syncSidebarNeedsAttention => 'Synchronisation à vérifier';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '« $device » synchronisé pour la dernière fois le $date';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appareils non synchronisés depuis un moment',
      one: '$count appareil non synchronisé depuis un moment',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return 'Des modifications de « $device » depuis le $date peuvent manquer.';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Des modifications récentes de $count appareils peuvent manquer.',
      one: 'Des modifications récentes de $count appareil peuvent manquer.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Synchroniser maintenant';

  @override
  String get syncFolderLabel => 'Dossier';

  @override
  String get syncChooseFolderAgain => 'Choisir à nouveau le dossier';

  @override
  String get syncDevices => 'Appareils';

  @override
  String get syncThisDevice => 'Cet appareil';

  @override
  String syncLastSeen(String time) {
    return 'Vu pour la dernière fois : $time';
  }

  @override
  String syncRequestTitle(String name) {
    return '« $name » demande à rejoindre';
  }

  @override
  String get syncRequestReview => 'Examiner';

  @override
  String syncApproveTitle(String name) {
    return 'Laisser entrer « $name » ?';
  }

  @override
  String syncApproveWaiting(String name) {
    return 'En attente de l\'affichage du code par « $name »…';
  }

  @override
  String syncApproveCompare(String name) {
    return 'N\'approuvez que si « $name » affiche ce même code.';
  }

  @override
  String get syncApprove => 'Approuver';

  @override
  String get syncDecline => 'Refuser';

  @override
  String get syncApproveElsewhere =>
      'Un autre de vos appareils a déjà répondu.';

  @override
  String syncApproveWithdrawn(String name) {
    return '« $name » a annulé sa demande.';
  }

  @override
  String syncApproved(String name) {
    return '« $name » peut maintenant se synchroniser.';
  }

  @override
  String get syncShowKey => 'Afficher la clé de synchronisation';

  @override
  String get syncKeyExplain =>
      'Avec cette clé, un appareil peut rejoindre même quand aucun autre n\'est à portée. Gardez-la privée : quiconque la possède avec le dossier peut lire vos listes.';

  @override
  String get syncCopyKey => 'Copier la clé';

  @override
  String get syncKeyCopied => 'Clé de synchronisation copiée';

  @override
  String get syncLeave => 'Arrêter la synchronisation sur cet appareil';

  @override
  String get syncLeaveBody =>
      'Vos listes restent sur cet appareil, et vos autres appareils continuent de se synchroniser sans lui. Pour resynchroniser, rejoignez à nouveau.';

  @override
  String get syncLeaveAction => 'Arrêter la synchronisation';

  @override
  String get syncReidentified =>
      'Cet appareil a été restauré à partir d\'une copie : il se synchronise donc désormais comme un nouvel appareil.';

  @override
  String get syncIssueLocation =>
      'Trayzero ne peut pas accéder au dossier de synchronisation. Il a peut-être été déplacé, ou l\'accès a été retiré.';

  @override
  String get syncIssueMissingKey =>
      'Cet appareil n\'a plus la clé de synchronisation, par exemple après une restauration. Arrêtez la synchronisation ici, puis rejoignez à nouveau.';

  @override
  String get syncIssueDifferentSpace =>
      'Le dossier contient maintenant une autre synchronisation. Choisissez à nouveau votre dossier de synchronisation.';

  @override
  String get syncIssueDamaged =>
      'Un fichier du dossier de synchronisation n\'est pas encore lisible. Si le dossier est encore en cours de copie, cela se résoudra tout seul.';

  @override
  String get syncIssueFailed =>
      'La dernière synchronisation ne s\'est pas terminée. Trayzero réessaiera.';

  @override
  String get syncActionFailed => 'Cela n\'a pas fonctionné. Réessayez.';

  @override
  String get syncWrongFolder =>
      'Ce dossier contient une autre synchronisation.';

  @override
  String get syncDeviceNameAndroid => 'Téléphone Android';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'PC Windows';

  @override
  String get syncDeviceNameLinux => 'Ordinateur Linux';

  @override
  String get syncRenameTitle => 'Renommer cet appareil';

  @override
  String get syncKeyQrHint =>
      'Un appareil qui se joint peut scanner ce code au lieu de saisir la clé.';

  @override
  String get syncKeyQrLabel => 'Code QR de votre clé de synchronisation';

  @override
  String get syncScanKey => 'Scanner le code QR';

  @override
  String get syncScanTitle => 'Scanner la clé de synchronisation';

  @override
  String get syncScanHint =>
      'Pointez la caméra vers le code QR qu’affiche « Afficher la clé de synchronisation » sur un appareil qui se synchronise déjà.';

  @override
  String get syncScanNotKey =>
      'Ce code QR n’est pas une clé de synchronisation Trayzero.';

  @override
  String get syncScanDenied =>
      'Trayzero a besoin d’accéder à la caméra pour scanner le code. Autorisez-le dans les réglages de l’appareil, ou saisissez la clé.';

  @override
  String get syncScanUnavailable =>
      'La caméra n’est pas disponible. Saisissez la clé.';

  @override
  String get syncScanType => 'Saisir la clé';

  @override
  String get syncJoinHasData =>
      'Cet appareil a déjà ses propres listes. Que faire d’elles lorsqu’il rejoint vos autres appareils ?';

  @override
  String get syncJoinMerge => 'Fusionner';

  @override
  String get syncJoinMergeHelp =>
      'Ajoutez ce qui est ici aux listes de vos autres appareils. S\'ils ont déjà le même élément, leur version est conservée. Les éléments créés séparément sur chaque appareil restent distincts. Une sauvegarde est enregistrée d’abord.';

  @override
  String get syncJoinReplace => 'Remplacer les données de cet appareil';

  @override
  String get syncJoinReplaceHelp =>
      'Supprime ce qui se trouve sur cet appareil et utilise à la place les listes de vos autres appareils. Une sauvegarde est enregistrée d’abord.';

  @override
  String get syncReplaceTitle => 'Remplacer les données de cet appareil ?';

  @override
  String get syncReplaceBody =>
      'Tout ce que Trayzero contient sur cet appareil (éléments, projets, contextes, étiquettes et pièces jointes) sera supprimé et remplacé par les listes de vos autres appareils. Les réglages, les préférences de rappels et les choix de calendrier de cet appareil sont conservés.';

  @override
  String syncReplaceBackupFolder(String folder) {
    return 'Avant toute suppression, Trayzero enregistre une sauvegarde de cet appareil dans votre dossier de sauvegarde « $folder ».';
  }

  @override
  String get syncReplaceBackupShare =>
      'Avant toute suppression, Trayzero ouvre la feuille de partage pour que vous enregistriez une sauvegarde de cet appareil en lieu sûr. Si vous la fermez sans enregistrer, rien n’est modifié.';

  @override
  String get syncReplaceBackupFile =>
      'Avant toute suppression, Trayzero demande où enregistrer une sauvegarde de cet appareil. Si vous annulez, rien n’est modifié.';

  @override
  String get syncReplaceAction => 'Sauvegarder et remplacer';

  @override
  String syncReplacedInFolder(String folder) {
    return 'Cet appareil a maintenant les listes de vos autres appareils. Ses données précédentes sont sauvegardées dans votre dossier de sauvegarde « $folder ». Plus → Sauvegarde et restauration peut les rétablir.';
  }

  @override
  String get syncReplacedSaved =>
      'Cet appareil a maintenant les listes de vos autres appareils. Gardez la sauvegarde que vous venez d’enregistrer : Plus → Sauvegarde et restauration peut rétablir les données précédentes.';

  @override
  String get syncReplaceNothing =>
      'Vos autres appareils n’ont pas encore synchronisé de listes : il n’y a rien pour remplacer les données de cet appareil. Laissez-en un se synchroniser d’abord, ou choisissez Fusionner.';

  @override
  String get syncReplaceNotReady =>
      'Vos autres appareils préparent encore leurs données. Rien n’a été modifié. Réessayez dans quelques minutes.';

  @override
  String get syncReplaceNoBackup =>
      'La sauvegarde n’a pas été enregistrée, donc rien n’a été modifié.';

  @override
  String get syncReplaceSavedTitle => 'La sauvegarde est-elle enregistrée ?';

  @override
  String get syncReplaceSavedBody =>
      'Le menu de partage ne peut pas dire si le fichier a été conservé. Le remplacement supprime les données de cet appareil : ne continuez que si vous avez enregistré la sauvegarde et pouvez la rouvrir.';

  @override
  String get syncReplaceSavedNo => 'Non enregistrée';

  @override
  String get syncReplaceSavedYes => 'Oui, elle est enregistrée';

  @override
  String get syncReplaceChanged =>
      'Quelque chose a été modifié sur cet appareil après la sauvegarde, donc rien n\'a été changé. Réessayez pour faire une nouvelle sauvegarde.';

  @override
  String syncSafetyBackupFolder(String folder) {
    return 'La sauvegarde va dans votre dossier de sauvegarde « $folder ».';
  }

  @override
  String get syncSafetyBackupShare =>
      'Trayzero ouvre la feuille de partage pour que vous enregistriez la sauvegarde en lieu sûr. Si vous la fermez sans enregistrer, rien n’est modifié.';

  @override
  String get syncSafetyBackupStillGood =>
      'La sauvegarde que vous venez d’enregistrer est toujours à jour : inutile d’en faire une autre.';

  @override
  String get syncSafetyBackupFile =>
      'Trayzero demande où enregistrer la sauvegarde. Si vous annulez, rien n’est modifié.';

  @override
  String get syncSafetyBackupSavedBody =>
      'Le menu de partage ne peut pas dire si le fichier a été conservé. Ne continuez que si vous avez enregistré la sauvegarde et pouvez la rouvrir.';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count éléments de cet appareil ont été ajoutés aux listes de vos autres appareils.',
      one:
          '$count élément de cet appareil a été ajouté aux listes de vos autres appareils.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count éléments ici étaient différents sur vos autres appareils : ils ont maintenant leur version.',
      one:
          '$count élément ici était différent sur vos autres appareils : il a maintenant leur version.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return 'Une sauvegarde faite avant de rejoindre vos appareils se trouve dans votre dossier de sauvegarde « $folder ». Plus → Sauvegarde et restauration peut la rétablir.';
  }

  @override
  String get syncMergeBackupSaved =>
      'Gardez la sauvegarde enregistrée avant de rejoindre vos appareils : Plus → Sauvegarde et restauration peut la rétablir.';

  @override
  String get syncRestoreAllDevices =>
      'La synchronisation est activée : cette restauration s’applique à tous vos appareils synchronisés, et la version de chaque élément dans la sauvegarde remplace la leur. Une sauvegarde de cet appareil est enregistrée d’abord.';

  @override
  String get syncSetupIntro =>
      'Synchronisez vos listes Trayzero sur vos appareils. Choisissez comment les connecter.';

  @override
  String get syncSharedFolder => 'Dossier partagé';

  @override
  String get syncLanTitle => 'Wi-Fi local';

  @override
  String get syncBluetoothFallback => 'Bluetooth en secours';

  @override
  String get syncBluetoothHostHelp =>
      'Utiliser le Bluetooth quand les appareils à proximité ne peuvent pas joindre ce Mac en Wi-Fi.';

  @override
  String get syncBluetoothHostFailed =>
      'Activez le Bluetooth et autorisez Trayzero dans les Réglages Système du Mac, puis réessayez.';

  @override
  String get syncBluetoothPermissionHelp =>
      'Autorisez l’accès Bluetooth pour que Trayzero se synchronise avec votre Mac, ou connectez les deux appareils au même Wi-Fi.';

  @override
  String get syncBluetoothOffHelp =>
      'Activez le Bluetooth sur les deux appareils ou reconnectez-les au même Wi-Fi.';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero n’a pas pu vérifier l’identité de ce Mac. Vérifiez que vous vous connectez au Mac associé.';

  @override
  String get syncBluetoothQrHelp =>
      'Le Wi-Fi n’est pas disponible. Gardez l’appareil mobile près de ce Mac, Bluetooth activé.';

  @override
  String get syncBluetoothRunning => 'Synchronisation via Bluetooth';

  @override
  String get syncBluetoothSynced => 'Synchronisé via Bluetooth';

  @override
  String get syncLanHost => 'Héberger la synchronisation sur ce Mac';

  @override
  String get syncLanHostHelp =>
      'Associez un appareil mobile connecté au même réseau Wi-Fi.';

  @override
  String get syncLanScan => 'Scanner le code QR d’association';

  @override
  String get syncLanScanHint =>
      'Sur le même réseau Wi-Fi, scannez le code d’association affiché par Trayzero sur votre Mac.';

  @override
  String get syncLanScanInvalid =>
      'Ce code QR n’est pas un code d’association Wi-Fi de Trayzero.';

  @override
  String get syncLanCameraDenied =>
      'Autorisez Trayzero à accéder à l’appareil photo dans les paramètres système pour scanner le code d’association.';

  @override
  String get syncLanCameraUnavailable =>
      'Trayzero n’a pas pu ouvrir l’appareil photo. Fermez les autres applications qui l’utilisent et réessayez.';

  @override
  String get syncLanPairDevice => 'Associer un appareil mobile';

  @override
  String get syncLanQrHint =>
      'Scannez le code avec l’appareil photo Android ou WeChat. Vous pouvez aussi ouvrir Synchroniser les appareils dans Trayzero et appuyer sur Se connecter à un Mac.';

  @override
  String get syncLanQrLegacy =>
      'Afficher le code pour les anciennes versions de Trayzero';

  @override
  String get syncLanQrLegacyHint =>
      'Sur votre appareil mobile, ouvrez Synchroniser les appareils dans Trayzero et appuyez sur Se connecter à un Mac pour scanner ce code.';

  @override
  String get syncLanQrLabel => 'Code QR d’association Wi-Fi de Trayzero';

  @override
  String get syncLanNewCode => 'Nouveau code';

  @override
  String get syncLanJoinTitle =>
      'Rejoindre l’espace de synchronisation du Mac ?';

  @override
  String get syncLanJoinFailed =>
      'Impossible de rejoindre le Mac. Laissez Trayzero ouvert sur le Mac, vérifiez que les deux appareils sont sur le même réseau Wi-Fi et essayez un nouveau code d’association.';

  @override
  String get syncLanHostStatus =>
      'Laissez ce Mac éveillé et Trayzero ouvert pendant la synchronisation de vos appareils.';

  @override
  String get syncLanHostUnavailable =>
      'Impossible de démarrer la synchronisation Wi-Fi sur ce Mac. Vérifiez sa connexion et autorisez Trayzero à accéder au réseau local dans Réglages Système.';

  @override
  String get syncLanAccessRevoked =>
      'Cet appareil Android n’a plus accès. Arrêtez la synchronisation ici, puis scannez un nouveau code d’association sur votre Mac.';

  @override
  String get syncLanRetryWifi => 'Réessayer en Wi-Fi';

  @override
  String get syncLanReconnect => 'Reconnecter avec un code QR';

  @override
  String get syncLanReconnectFailed =>
      'Impossible de rétablir la connexion. Utilisez un nouveau code du Mac d’origine et vérifiez que les deux appareils sont sur le même réseau Wi-Fi.';

  @override
  String get syncLanNoPeers => 'Aucun appareil mobile associé';

  @override
  String syncLanRemove(String device) {
    return 'Retirer « $device »';
  }

  @override
  String get syncLanRemoveHelp =>
      'Cet appareil ne pourra plus accéder à la synchronisation Wi-Fi de ce Mac. Il conservera ses listes.';

  @override
  String get syncLanStopHostingHelp =>
      'Les appareils mobiles ne se synchroniseront plus avec ce Mac. Chaque appareil conservera ses listes.';

  @override
  String get syncLanDevicesHeading => 'Synchroniser avec vos appareils mobiles';

  @override
  String get syncLanMacHeading => 'Synchroniser avec votre Mac';

  @override
  String get syncLanConnectMac => 'Se connecter à un Mac';

  @override
  String get syncLanRequirements =>
      'Gardez votre Mac éveillé et Trayzero ouvert. Utilisez le même Wi-Fi ou restez à proximité avec le Bluetooth activé.';

  @override
  String get syncLanLinuxRequirements =>
      'Gardez cet ordinateur éveillé et Trayzero ouvert. Utilisez le même Wi-Fi ou réseau local. Si un pare-feu est actif, autorisez le port TCP 43871.';

  @override
  String get syncLanLinuxHostStatus =>
      'Laissez cet ordinateur éveillé et Trayzero ouvert pendant la synchronisation de vos appareils.';

  @override
  String get syncLanLinuxHostUnavailable =>
      'Impossible de démarrer la synchronisation Wi-Fi sur cet ordinateur. Vérifiez sa connexion réseau, puis réessayez.';

  @override
  String get syncLanLinuxRemoveHelp =>
      'Cet appareil ne pourra plus accéder à la synchronisation Wi-Fi de cet ordinateur. Il conservera ses listes.';

  @override
  String get syncLanPhoneSetupHint =>
      'Sur votre Mac, ouvrez Trayzero → Réglages → Données → Synchroniser les appareils, puis choisissez Associer un appareil mobile ou Ajouter un appareil.';

  @override
  String get syncLanScanMac => 'Scannez le code sur votre Mac';

  @override
  String get syncLanScanWithDevice => 'Scannez avec votre appareil mobile';

  @override
  String get syncLanConnecting => 'Connexion à votre Mac…';

  @override
  String get syncLanFirstSync => 'Première synchronisation';

  @override
  String get syncLanFirstSyncHelp =>
      'Gardez Trayzero ouvert pendant que votre appareil mobile et votre Mac échangent leurs listes.';

  @override
  String get syncLanMergeHelp =>
      'Gardez les listes des deux appareils et synchronisez-les ensemble. Si les deux ont le même élément, la version de l\'autre appareil est conservée. Les éléments créés séparément restent séparés. Une sauvegarde de cet appareil est enregistrée d’abord.';

  @override
  String get syncMergeKeepsAwayChanges =>
      'Les modifications faites ici depuis que cet appareil a cessé de synchroniser sont conservées lorsqu\'elles sont plus récentes.';

  @override
  String get syncLanPairAndSync => 'Associer et synchroniser';

  @override
  String get syncLanPairIssue => 'Impossible de se connecter au Mac';

  @override
  String get syncLanScanAgain => 'Scanner un nouveau code';

  @override
  String get syncLanOpenSettings => 'Ouvrir les réglages de l’app';

  @override
  String get syncLanCodeExpired => 'Code d’association expiré';

  @override
  String get syncLanCodeExpiredHelp =>
      'Sur le Mac, renouvelez le code d’association, puis scannez le nouveau ici.';

  @override
  String get syncLanHostExpiredHelp =>
      'Renouvelez le code pour donner une nouvelle invitation à votre appareil mobile.';

  @override
  String syncLanCodeCountdown(String time) {
    return 'Le code expire dans $time';
  }

  @override
  String syncLanPeerPaired(String device) {
    return '« $device » associé';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '« $device » a terminé sa première synchronisation';
  }

  @override
  String get syncLanPairMoreHelp =>
      'Vous pouvez fermer cette fenêtre ou ajouter un autre appareil.';

  @override
  String get syncProgressConnected => 'Connecté';

  @override
  String get syncProgressSending => 'Envoi de vos listes';

  @override
  String get syncProgressReceiving => 'Réception des modifications';

  @override
  String get syncProgressFiles => 'Pièces jointes';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mises à jour',
      one: '$count mise à jour',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '$count fichier',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      'Aucune nouvelle de l’autre appareil depuis un moment. Vérifiez que Trayzero y est toujours ouvert et que l’écran est allumé.';

  @override
  String syncProgressTook(String duration) {
    return 'Durée : $duration';
  }

  @override
  String get syncProgressDoneTitle => 'Vos listes sont synchronisées';

  @override
  String get syncLanAddDevice => 'Ajouter un appareil';

  @override
  String get syncLanReady => 'Prêt à synchroniser';

  @override
  String syncLanWaitingForMac(String device) {
    return 'En attente de « $device »';
  }

  @override
  String syncLanSyncedWith(String device) {
    return 'Listes synchronisées avec « $device »';
  }

  @override
  String get syncLanWaitingHelp =>
      'Gardez votre Mac éveillé avec Trayzero ouvert. Connectez-vous au même Wi-Fi ou rapprochez les deux appareils, Bluetooth activé.';

  @override
  String syncLanAccessTitle(String device) {
    return 'Autorisez l’accès pour synchroniser avec « $device »';
  }

  @override
  String get syncLanAccessTitleAny => 'Autorisez l’accès pour synchroniser';

  @override
  String syncLanAccessHelp(String device) {
    return 'Android a besoin de votre accord pour que Trayzero puisse joindre « $device » en Wi-Fi.';
  }

  @override
  String get syncLanAccessHostHelp =>
      'Android a besoin de votre accord pour que vos autres appareils puissent joindre celui-ci en Wi-Fi.';

  @override
  String get syncLanAccessBlockedHelp =>
      'Activez Appareils à proximité pour Trayzero dans les réglages.';

  @override
  String get syncLanAllowAccess => 'Autoriser l’accès';

  @override
  String get syncLanAccessHintMac =>
      'Android vous interrogera sur les appareils à proximité. Trayzero s’en sert pour joindre votre Mac en Wi-Fi.';

  @override
  String get syncLanAccessHintDevice =>
      'Android vous interrogera sur les appareils à proximité. Trayzero s’en sert pour joindre l’autre appareil en Wi-Fi.';

  @override
  String get syncLanNeedsAccess => 'Accès requis';

  @override
  String get syncLanNoWifiTitle => 'Connectez-vous au Wi-Fi pour synchroniser';

  @override
  String syncLanNoWifiHelp(String device) {
    return 'Utilisez le même Wi-Fi que « $device ». La synchronisation démarre d’elle-même une fois la connexion établie.';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      'Connectez-vous au Wi-Fi, ou activez le partage de connexion de cet appareil et connectez-y vos autres appareils. La synchronisation démarrera ensuite d’elle-même.';

  @override
  String get syncLanNoWifiHostStartHelp =>
      'Connectez-vous au Wi-Fi, ou activez le partage de connexion de cet appareil et connectez-y l’autre appareil.';

  @override
  String get syncLanNoWifiPairHelp =>
      'Utilisez le même Wi-Fi que l’appareil qui affiche le code.';

  @override
  String get syncLanOpenWifiSettings => 'Ouvrir les réglages Wi-Fi';

  @override
  String syncLanNotFound(String device) {
    return '« $device » est introuvable';
  }

  @override
  String get syncLanNotFoundHelp =>
      'Ouvrez-y Trayzero et vérifiez que l’appareil est sur le même Wi-Fi. Cet appareil continue de chercher tant que Trayzero est ouvert.';

  @override
  String syncLanLookingFor(String device) {
    return 'Recherche de « $device »…';
  }

  @override
  String get syncLanTryAgain => 'Réessayer';

  @override
  String get syncLanBluetoothAllowHelp =>
      'Vous pouvez aussi autoriser l’accès Bluetooth pour synchroniser sans Wi-Fi.';

  @override
  String get syncLanBluetoothOffHelp =>
      'Vous pouvez aussi activer le Bluetooth sur les deux appareils pour synchroniser sans Wi-Fi.';

  @override
  String get syncLanOpenBluetoothSettings => 'Ouvrir les réglages Bluetooth';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Ce téléphone a été déconnecté',
      'other': 'Cet appareil a été déconnecté',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Vos listes sont toujours sur ce téléphone.',
      'other': 'Vos listes sont toujours sur cet appareil.',
    });
    return 'Il a été retiré sur « $device ». $_temp0';
  }

  @override
  String get syncLanWrongCodeTitle => 'Ce code vient d’un autre appareil';

  @override
  String syncLanWrongCodeHelp(String device) {
    return 'Scannez le code affiché sur « $device ».';
  }

  @override
  String get syncLanScanSameAgain => 'Scanner à nouveau';

  @override
  String get syncLanChangesSaved =>
      'Vos modifications sont enregistrées sur cet appareil.';

  @override
  String get syncLanDisconnected => 'Déconnecté du Mac';

  @override
  String get syncLanPairAgain => 'Associer à nouveau';

  @override
  String get syncLanPairAgainHelp =>
      'Vos listes restent sur cet appareil. Ouvrez la configuration pour scanner un nouveau code depuis votre Mac.';

  @override
  String get syncLanReturnToSetup => 'Ouvrir la configuration';

  @override
  String syncLanManagePeer(String device) {
    return 'Gérer « $device »';
  }

  @override
  String get syncLanNoPeerReport =>
      'Pas encore de confirmation de synchronisation';

  @override
  String get syncSetUp => 'Configurer';

  @override
  String get assistantsTitle => 'Assistants IA';

  @override
  String get assistantsRowOn => 'Activé';

  @override
  String get assistantsIntro =>
      'Laissez Claude Code, Codex, Claude Desktop et d\'autres apps d\'IA de cet ordinateur lire vos listes, capturer dans votre Boîte de réception et, si vous l\'autorisez, modifier des éléments.';

  @override
  String get assistantsSwitch => 'Utiliser les assistants IA';

  @override
  String get assistantsCardLocalTitle => 'Fonctionne sur cet ordinateur';

  @override
  String get assistantsCardLocalBody =>
      'Les assistants se connectent à Trayzero ici, pas à un serveur. Aucun compte Trayzero, rien n\'est envoyé à Trayzero.';

  @override
  String get assistantsCardProviderTitle =>
      'Le fournisseur de votre assistant voit ce qu\'il lit';

  @override
  String get assistantsCardProviderBody =>
      'Les tâches lues par un assistant partent vers son service d\'IA, comme Anthropic ou OpenAI.';

  @override
  String get assistantsCardApproveTitle => 'Vous approuvez chaque app';

  @override
  String get assistantsCardApproveBody =>
      'Chaque app demande une fois et reçoit son propre niveau d\'accès. Déconnectez-la quand vous voulez.';

  @override
  String get assistantsCanDoHeading => 'Ce qu\'un assistant peut faire';

  @override
  String get assistantsCanRead => 'Lire';

  @override
  String get assistantsCanReadBody =>
      'Boîte de réception, prochaines actions, Aujourd\'hui, projets, En attente, Un jour, recherche et un résumé de revue.';

  @override
  String get assistantsCanCapture => 'Capturer';

  @override
  String get assistantsCanCaptureBody =>
      'Ajouter des éléments à votre Boîte de réception, nulle part ailleurs. Vous les clarifiez toujours vous-même.';

  @override
  String get assistantsNever =>
      'Les assistants ne suppriment jamais rien et ne voient jamais vos sauvegardes ni votre clé de synchronisation.';

  @override
  String get assistantsUnavailable =>
      'Les assistants IA ne peuvent pas être activés dans cette version de Trayzero.';

  @override
  String get assistantsReasonNotOfficial =>
      'Cette copie de Trayzero n\'est pas une version officielle. Installez la version officielle pour utiliser les assistants IA.';

  @override
  String get assistantsReasonIncomplete =>
      'Il manque une partie de Trayzero. Réinstallez Trayzero pour utiliser les assistants IA.';

  @override
  String get assistantsReasonMoveApp =>
      'Déplacez Trayzero dans le dossier Applications et rouvrez-le pour utiliser les assistants IA.';

  @override
  String get assistantsReasonPathTooLong =>
      'Le chemin de votre dossier de départ est trop long pour la connexion locale utilisée par les assistants IA.';

  @override
  String get assistantsReasonPackage =>
      'Les autres applications ne peuvent pas accéder à Trayzero lorsqu\'il est installé en Flatpak, Snap ou AppImage. Installez le paquet .deb pour utiliser les assistants IA.';

  @override
  String get assistantsNotOnThisDesktop =>
      'Les assistants IA ne sont pas encore disponibles sur cet ordinateur.';

  @override
  String get assistantsStartFailed =>
      'Trayzero n\'a pas pu commencer à écouter les assistants. Désactivez puis réactivez les assistants IA.';

  @override
  String get assistantsConnectHeading => 'Connecter une app';

  @override
  String get assistantsConnectIntro =>
      'Choisissez l\'app que vous utilisez. Elle demande l\'accès à Trayzero lors de sa première connexion.';

  @override
  String get assistantsOtherApp => 'Autre app';

  @override
  String get assistantsStepRunInTerminal => 'Exécutez ceci dans votre terminal';

  @override
  String get assistantsStepAddConfig =>
      'Ajoutez ceci aux réglages MCP de l\'app';

  @override
  String get assistantsHintClaudeCode =>
      '--scope user rend Trayzero disponible dans tous les projets.';

  @override
  String get assistantsHintCodex =>
      'Fonctionne dans Codex CLI, l\'extension Codex pour IDE et l\'app de bureau ChatGPT, qui partagent ces réglages.';

  @override
  String get assistantsHintClaudeDesktop =>
      'Dans Claude Desktop, ouvrez Réglages, Développeur, Modifier la configuration. Ajoutez ceci à claude_desktop_config.json et redémarrez Claude Desktop.';

  @override
  String get assistantsHintCursor => 'Ajoutez ceci à ~/.cursor/mcp.json.';

  @override
  String get assistantsHintOther =>
      'Toute app qui exécute des serveurs MCP locaux. ChatGPT et Claude sur le web et sur téléphone ne le peuvent pas.';

  @override
  String get assistantsCopy => 'Copier';

  @override
  String get assistantsCopied => 'Copié';

  @override
  String get assistantsStepAsk => 'Posez-lui une question';

  @override
  String get assistantsStepAskBody =>
      'Par exemple : \"Qu\'y a-t-il dans ma Boîte de réception Trayzero ?\" ou \"Ajoute \'renouveler le passeport\' à ma Boîte de réception.\"';

  @override
  String get assistantsStepApprove => 'Approuvez-la ici';

  @override
  String get assistantsStepApproveBody =>
      'Trayzero indique quelle app demande et vous laisse choisir son accès.';

  @override
  String get assistantsNoHelper =>
      'Le programme auxiliaire trayzero-mcp est introuvable dans cette version, il n\'y a donc encore rien à copier.';

  @override
  String assistantsSetupAdd(String app) {
    return 'Ajouter Trayzero à $app';
  }

  @override
  String get assistantsInstallClaudeDesktop => 'Installer dans Claude Desktop';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      'Choisissez où enregistrer le fichier de configuration. Claude Desktop l\'ouvre ensuite et vous propose de l\'installer.';

  @override
  String get assistantsAddToCursor => 'Ajouter à Cursor';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor s\'ouvre et vous demande de confirmer. Les versions récentes de Cursor s\'appellent Grok Build.';

  @override
  String assistantsSetupFinish(String app) {
    return '$app s\'ouvre. Confirmez-y l\'ajout pour terminer.';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return '$app est introuvable sur cet ordinateur. Installez l\'app et réessayez, ou configurez-la à la main.';
  }

  @override
  String get assistantsSetupNotSaved =>
      'Impossible d\'enregistrer le fichier de configuration. Essayez un autre dossier ou faites la configuration à la main.';

  @override
  String get assistantsSetupNotOpened =>
      'Le fichier de configuration est enregistré, mais Claude Desktop n\'a pas pu l\'ouvrir. Faites-le glisser sur la page Extensions des réglages de Claude Desktop, ou faites la configuration à la main.';

  @override
  String get assistantsSetupByHand => 'Configurer à la main';

  @override
  String get assistantsSetupMoved =>
      'Si vous déplacez Trayzero dans un autre dossier, configurez à nouveau vos apps.';

  @override
  String get assistantsSetupHelp => 'Aide à la configuration et dépannage';

  @override
  String get assistantsConnectedHeading => 'Apps connectées';

  @override
  String get assistantsNoApps =>
      'Aucune app pour l\'instant. Chaque app apparaît ici une fois autorisée.';

  @override
  String get assistantsAccessRead => 'Lecture seule';

  @override
  String get assistantsAccessReadBody => 'Voir vos listes et y chercher.';

  @override
  String get assistantsAccessCapture => 'Lire et capturer';

  @override
  String get assistantsAccessCaptureBody =>
      'Ajouter aussi des éléments à votre Boîte de réception. Recommandé.';

  @override
  String get assistantsConnectedNow => 'Connectée';

  @override
  String assistantsLastUsed(String when) {
    return 'Dernière utilisation : $when';
  }

  @override
  String get assistantsNeverUsed => 'Pas encore utilisée';

  @override
  String get assistantsDisconnect => 'Déconnecter';

  @override
  String assistantsDisconnected(String app) {
    return '$app est déconnectée. Elle redemandera à sa prochaine connexion.';
  }

  @override
  String assistantsAccessFor(String app) {
    return 'Accès pour $app';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app veut utiliser Trayzero';
  }

  @override
  String assistantsApproveFrom(String path) {
    return 'Lancée par $path';
  }

  @override
  String get assistantsApproveQuestion => 'Que peut-elle faire ?';

  @override
  String get assistantsApproveWarning =>
      'N\'autorisez que les apps que vous venez de configurer. Une demande inattendue peut venir d\'un autre programme de cet ordinateur.';

  @override
  String get assistantsAllow => 'Autoriser';

  @override
  String get assistantsDontAllow => 'Ne pas autoriser';

  @override
  String get assistantsPhoneHeadline =>
      'Parlez à vos listes depuis Claude ou Codex';

  @override
  String get assistantsPhoneLead =>
      'Demandez ce qui vous attend ou capturez des tâches depuis une conversation. Les apps d\'IA se connectent à Trayzero sur votre ordinateur, et ce qu\'elles ajoutent se synchronise avec ce téléphone.';

  @override
  String get assistantsPhoneStepsHeading => 'Trois étapes pour commencer';

  @override
  String get assistantsPhoneStepInstall =>
      'Installez Trayzero sur votre ordinateur';

  @override
  String get assistantsPhoneStepInstallBody =>
      'Mac ou Linux, en préversion gratuite.';

  @override
  String get assistantsPhoneStepTurnOn => 'Activez-y les assistants IA';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      'Ouvrez Réglages, puis Assistants IA. Trayzero indique les étapes pour votre app.';

  @override
  String get assistantsPhoneStepSync => 'Synchronisez avec ce téléphone';

  @override
  String get assistantsPhoneStepSyncBody =>
      'Pour que ce qu\'un assistant ajoute arrive ici.';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return 'Synchronisé avec $device';
  }

  @override
  String get assistantsPhoneSyncOn => 'La synchronisation est activée';

  @override
  String get assistantsPhoneSetUpSync => 'Configurer la synchronisation';

  @override
  String get assistantsPhoneSendLink => 'Envoyer le lien à mon ordinateur';

  @override
  String assistantsPhoneShareText(String url) {
    return 'Configurer les assistants IA pour Trayzero : $url';
  }

  @override
  String get assistantsPhoneShareSubject =>
      'Configurer les assistants IA de Trayzero';

  @override
  String get assistantsPhoneOpenGuide => 'Ouvrir le guide';

  @override
  String get assistantsPhoneShareFailed =>
      'Impossible de partager le lien. Ouvrez plutôt le guide.';

  @override
  String get assistantsPhoneLabel =>
      'Les éléments ajoutés par un assistant affichent son nom jusqu\'à ce que vous les clarifiiez.';

  @override
  String addedByLabel(String app) {
    return 'Ajouté par $app';
  }

  @override
  String get assistantsAccessChange => 'Lire et modifier';

  @override
  String get assistantsAccessChangeBody =>
      'Modifier aussi des éléments et ajouter des projets. Vous vérifiez d’abord chaque modification.';

  @override
  String get assistantsCanChange => 'Modifier';

  @override
  String get assistantsCanChangeBody =>
      'Terminer, déplacer, dater et modifier des éléments, et ajouter des projets, si vous l’autorisez. Vous vérifiez d’abord chaque modification, sauf si vous désactivez cela.';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app veut faire $count modifications',
      one: '$app veut faire $count modification',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app dit';
  }

  @override
  String get assistantsReviewHint =>
      'Rien ne change avant que vous l’appliquiez. Sans réponse pendant 2 minutes, les modifications sont refusées.';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Appliquer $count modifications',
      one: 'Appliquer $count modification',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => 'Tout refuser';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field : de $from à $to';
  }

  @override
  String get assistantsReviewShowAll => 'Tout afficher';

  @override
  String get assistantsReviewShowLess => 'Afficher moins';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications appliquées.',
      one: '$count modification appliquée.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications n’ont pas pu être appliquées.',
      one: '$count modification n’a pas pu être appliquée.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications conservées : vous les avez changées depuis.',
      one: '$count modification conservée : vous l’avez changée depuis.',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · utilisé par $apps';
  }

  @override
  String get assistantsMenuOpen => 'Ouvrir Trayzero';

  @override
  String get assistantsMenuQuit => 'Quitter Trayzero';

  @override
  String get quickCaptureSettingsGroup => 'Capturer depuis n’importe où';

  @override
  String get showInMenuBar => 'Afficher dans la barre des menus';

  @override
  String get showInMenuBarDescription =>
      'Capturez depuis l’icône de la barre des menus. Fermer la fenêtre laisse Trayzero ouvert à cet endroit.';

  @override
  String get captureShortcut => 'Raccourci de capture';

  @override
  String captureShortcutDescription(String shortcut) {
    return '$shortcut ouvre la zone de capture depuis n’importe quelle app';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut est utilisé par une autre app. Choisissez un autre raccourci.';
  }

  @override
  String get changeCaptureShortcut => 'Modifier le raccourci…';

  @override
  String get recordShortcutTitle => 'Nouveau raccourci de capture';

  @override
  String get recordShortcutBody =>
      'Appuyez sur le nouveau raccourci, avec ⌘, ⌥ ou ⌃. Échap pour annuler.';

  @override
  String get useDefaultShortcut => 'Utiliser le raccourci par défaut';

  @override
  String get quickCaptureAdded => 'Ajouté à la boîte de réception';

  @override
  String get openTrayzero => 'Ouvrir Trayzero';

  @override
  String get quitTrayzero => 'Quitter Trayzero';

  @override
  String get batchSetContext => 'Définir le contexte…';

  @override
  String get batchMoveToSomeday => 'Déplacer vers Un jour / peut-être';

  @override
  String get batchMoveToNextActions => 'Déplacer vers Prochaines actions';

  @override
  String get batchClearSelection => 'Effacer la sélection';

  @override
  String get batchDeleteConfirmBody =>
      'Ils vont à la corbeille. Vous pourrez annuler juste après.';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments retirés de leurs projets.',
      one: '$count élément retiré de son projet.',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Contexte défini pour $count éléments.',
      one: 'Contexte défini pour $count élément.',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments différés.',
      one: '$count élément différé.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments replanifiés ($date).',
      one: '$count élément replanifié ($date).',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments replanifiés ($date). Heures conservées.',
      one: '$count élément replanifié ($date). Heure conservée.',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Actions pour $count éléments sélectionnés',
      one: 'Actions pour $count élément sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => 'Rechercher des mises à jour…';

  @override
  String get menuFile => 'Fichier';

  @override
  String get menuEdit => 'Édition';

  @override
  String get menuView => 'Présentation';

  @override
  String get menuGo => 'Aller';

  @override
  String get menuWindow => 'Fenêtre';

  @override
  String get menuHelp => 'Aide';

  @override
  String get menuSpeech => 'Parole';

  @override
  String get menuCloseWindow => 'Fermer la fenêtre';

  @override
  String get menuRedo => 'Rétablir';

  @override
  String get menuCut => 'Couper';

  @override
  String get menuCopy => 'Copier';

  @override
  String get menuPaste => 'Coller';

  @override
  String get menuSelectAll => 'Tout sélectionner';

  @override
  String get syncLanNearby => 'Synchroniser à proximité';

  @override
  String get syncLanNearbyHelp =>
      'Connectez vos téléphones ou un Mac sur le même Wi-Fi. Gardez Trayzero ouvert sur les deux appareils pendant la synchronisation.';

  @override
  String get syncLanShowQr => 'Afficher un code QR';

  @override
  String get syncLanShowQrHelp =>
      'Commencez sur le téléphone que vous garderez ouvert pour la synchronisation.';

  @override
  String get syncLanScanQr => 'Scanner un code QR';

  @override
  String get syncLanUseSharedFolder => 'Utiliser un dossier partagé';

  @override
  String get syncLanNearbyScanHint =>
      'Pointez l’appareil photo vers le code d’association affiché dans Trayzero sur l’autre appareil.';

  @override
  String get syncLanNearbyConnecting => 'Connexion à l’autre appareil…';

  @override
  String get syncLanSavingBackup => 'Enregistrement d’une sauvegarde d’abord…';

  @override
  String get syncLanNearbyConnectHelp =>
      'Gardez Trayzero ouvert sur l’appareil qui affiche le code.';

  @override
  String get syncLanNearbyFirstSyncHelp =>
      'Gardez Trayzero ouvert sur les deux appareils pendant qu’ils échangent leurs listes.';

  @override
  String get syncLanNearbyExpiredHelp =>
      'Renouvelez le code sur l’appareil qui l’affiche, puis scannez le nouveau code.';

  @override
  String get syncLanNearbyJoinFailed =>
      'Gardez Trayzero ouvert sur l’appareil qui affiche le code et vérifiez que les deux appareils sont sur le même Wi-Fi. Autorisez l’accès au réseau local si on vous le demande, puis essayez un nouveau code.';

  @override
  String get syncLanNearbyPairIssue =>
      'Impossible de se connecter à l’autre appareil';

  @override
  String get syncLanPhoneQrHint =>
      'Sur l’autre téléphone, ouvrez Trayzero → Synchroniser les appareils et touchez Scanner un code QR. Gardez Trayzero ouvert ici chaque fois que vos appareils doivent se synchroniser.';

  @override
  String get syncLanMacQrHint =>
      'Sur l’autre appareil, ouvrez Trayzero → Synchroniser les appareils, puis touchez Scanner un code QR ou Se connecter à un Mac. Sur Android, vous pouvez aussi scanner avec l’appareil photo.';

  @override
  String get syncLanPhoneHostUnavailable =>
      'Impossible de démarrer la synchronisation Wi-Fi sur ce téléphone. Connectez-vous au Wi-Fi et autorisez Trayzero à utiliser le réseau local dans les réglages de l’app.';

  @override
  String get syncLanPhoneHostStatus =>
      'Gardez Trayzero ouvert sur ce téléphone chaque fois que vos appareils doivent se synchroniser.';

  @override
  String get syncLanOtherPhone => 'téléphone qui affiche le code d’association';

  @override
  String get syncLanPhoneRemoveHelp =>
      'Cet appareil ne se synchronisera plus via ce téléphone. Il garde les listes qu’il a déjà.';

  @override
  String get syncLanNearbyPairAgainHelp =>
      'Vos listes restent sur cet appareil. Ouvrez la configuration pour scanner un nouveau code depuis l’appareil avec lequel vous voulez synchroniser.';

  @override
  String get syncLanNearbyStopHostingHelp =>
      'Les autres appareils ne se synchroniseront plus via cet appareil. Chaque appareil garde ses listes.';

  @override
  String get syncLanNearbyReconnectFailed =>
      'Utilisez un nouveau code d’association de l’appareil associé à l’origine et vérifiez que les deux appareils sont sur le même Wi-Fi.';

  @override
  String get assistantsLimitsHeading => 'Limites pour toutes les apps';

  @override
  String get assistantsHiddenAreas => 'Domaines masqués';

  @override
  String get assistantsHiddenAreasNone =>
      'Aucun. Les apps d’IA voient tous les domaines.';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return 'Masqués pour les apps d’IA : $areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas =>
      'Vous n’avez pas encore de domaines.';

  @override
  String get assistantsHiddenAreasBody =>
      'Les apps d’IA ne voient rien des domaines cochés ici : ni éléments, ni projets, ni notes, ni Référence. Les éléments et projets sans domaine restent visibles.';

  @override
  String assistantsHiddenAreaLost(String area) {
    return 'Le domaine masqué « $area » a été supprimé ou remplacé : son contenu n’a peut-être plus de domaine. Pour qu’il reste privé, les apps d’IA ne voient rien de ce qui n’a pas son propre domaine.';
  }

  @override
  String get assistantsHiddenAreaLostShow =>
      'Afficher ce qui n’a pas de domaine';

  @override
  String get assistantsHiddenAreaDelete =>
      'Ce domaine est masqué pour les apps d’IA. Une fois supprimé, elles ne verront rien sans domaine propre tant que vous ne changez pas cela dans Assistants IA.';

  @override
  String get assistantsAskFirst => 'Demander avant les modifications';

  @override
  String get assistantsAskFirstOn =>
      'Vous vérifiez les modifications avant qu’elles soient faites.';

  @override
  String assistantsAskFirstSome(String apps) {
    return 'Vous vérifiez les modifications avant qu’elles soient faites, sauf celles de $apps.';
  }

  @override
  String get assistantsAskFirstOff =>
      'Les modifications sont faites aussitôt. Vous pouvez les annuler dans Activité récente.';

  @override
  String get assistantsAskFirstNoApps =>
      'Vous vérifiez les modifications avant qu’elles soient faites. Aucune app connectée ne peut modifier d’éléments pour l’instant.';

  @override
  String assistantsAskFirstApp(String app) {
    return 'Demander avant les modifications de $app';
  }

  @override
  String get assistantsAskOffTitle => 'Faire les modifications sans demander ?';

  @override
  String assistantsAskOffTitleApp(String app) {
    return 'Laisser $app faire des modifications sans demander ?';
  }

  @override
  String get assistantsAskOffBody =>
      'Les éléments sont modifiés et les projets ajoutés aussitôt, sans que vous le voyiez avant. Si l’assistant se trompe, ou suit des instructions cachées dans un texte qu’il a lu, vous le découvrez après. Tout figure dans Activité récente, où vous pouvez l’annuler pendant 30 jours. Les apps d’IA ne peuvent toujours rien supprimer, et une app connectée plus tard demandera d’abord.';

  @override
  String get assistantsAskOffConfirm => 'Ne pas demander';

  @override
  String assistantsDontAskAgain(String app) {
    return 'Ne plus demander pour $app';
  }

  @override
  String get assistantsDontAskAgainBody =>
      'Désormais, ses modifications sont faites aussitôt, sans que vous les voyiez avant. Vous pouvez les annuler dans Activité récente et réactiver la demande dans Assistants IA.';

  @override
  String get assistantsIncludeNotes => 'Inclure les notes';

  @override
  String get assistantsIncludeNotesOn =>
      'Les apps d’IA peuvent lire et rechercher les notes, les résultats visés des projets et les noms des pièces jointes.';

  @override
  String get assistantsIncludeNotesOff =>
      'Les apps d’IA reçoivent les titres, dates, contextes et projets, mais pas les notes, les résultats visés ni les noms des pièces jointes.';

  @override
  String assistantsApproveHidden(String areas) {
    return 'Elle ne verra pas ces domaines masqués : $areas.';
  }

  @override
  String get assistantsApproveNoneHidden =>
      'Aucun domaine n’est masqué. Vous pouvez en masquer dans les réglages, sous Assistants IA.';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app a fait $count modifications.',
      one: '$app a fait $count modification.',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => 'Activité récente';

  @override
  String get assistantsActivityBody =>
      'Ce que les apps d’IA ont lu et modifié. Conservé 30 jours, sur cet ordinateur uniquement.';

  @override
  String get assistantsActivityEmpty => 'Rien pour l’instant.';

  @override
  String get assistantsActivityAll => 'Afficher toute l’activité';

  @override
  String get assistantsActivityClear => 'Effacer l’activité';

  @override
  String get assistantsActivityClearTitle => 'Effacer l’activité ?';

  @override
  String get assistantsActivityClearBody =>
      'La liste sera vidée. Vos éléments restent tels quels, et les modifications des apps d’IA ne pourront plus être annulées ici.';

  @override
  String assistantsActivityRead(String list) {
    return 'Lu : $list';
  }

  @override
  String get assistantsActivityReviewSummary => 'Résumé de revue';

  @override
  String assistantsActivitySearch(String query) {
    return 'Recherche de « $query »';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recherches',
      one: '$count recherche',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projets',
      one: '$count projet',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return '« $title » capturé';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments capturés',
      one: '$count élément capturé',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return '« $title » modifié';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications faites',
      one: '$count modification faite',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return 'Projet « $title » ajouté';
  }

  @override
  String assistantsActivityWanted(String title) {
    return 'Voulait modifier « $title »';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voulait faire $count modifications',
      one: 'Voulait faire $count modification',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return 'Voulait ajouter le projet « $title »';
  }

  @override
  String get assistantsActivityDeclined => 'Refusé par vous';

  @override
  String get assistantsActivityTimedOut =>
      'Pas de réponse à temps, rien n’a changé';

  @override
  String get assistantsActivityWithdrawn =>
      'Retiré avant votre réponse, rien n’a changé';

  @override
  String get assistantsActivityNotApplied => 'N’a pas pu être appliqué';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return '$applied sur $total appliquées';
  }

  @override
  String get assistantsActivityUndone => 'Annulé';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Annulé en partie : $count conservées, modifiées depuis',
      one: 'Annulé en partie : $count conservée, modifiée depuis',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois',
      one: '$count fois',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return 'Annuler : $what';
  }

  @override
  String get assistantsActivityCantUndo => 'Ceci ne peut plus être annulé.';

  @override
  String get projectsFindHint => 'Trouver un projet';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions',
      one: '$count action',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => 'Récents';

  @override
  String projectPickerCreateNamed(String name) {
    return 'Créer le projet « $name »';
  }

  @override
  String get projectPickerNotActive => 'Non actifs';

  @override
  String get projectPickerNotActiveHint =>
      'Réactivez un projet pour y déplacer des éléments.';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres éléments, de $start à $end',
      one: '$count autre élément, de $start à $end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments · $start–$end',
      one: '$count élément · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => 'Ouvrir dans l’Agenda';

  @override
  String dayLineNotDone(String time) {
    return '$time · pas fait';
  }

  @override
  String get doDueGroupTitle => 'Échéances';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en retard',
      one: '$count en retard',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de retard',
      one: '$count jour de retard',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return 'Manqué depuis le $date';
  }

  @override
  String get dueSinceYesterday => 'depuis hier';

  @override
  String dueSinceTime(String time) {
    return 'depuis $time';
  }

  @override
  String get doPinnedNow => 'Maintenant';

  @override
  String doPinnedNowUntil(String time) {
    return 'Maintenant, jusqu’à $time';
  }

  @override
  String doPinnedNextIn(String duration) {
    return 'dans $duration';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions',
      one: '$count action',
      zero: 'Aucune action',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à échéance',
      one: '$count à échéance',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle =>
      'Rechercher les mises à jour automatiquement';

  @override
  String get updatesAutomaticSubtitle =>
      'Une fois par jour, Trayzero demande à trayzero.app la dernière version. Rien sur vous ni sur vos listes n’est envoyé.';

  @override
  String get updatesCheckNow => 'Rechercher les mises à jour';

  @override
  String get updatesChecking => 'Vérification…';

  @override
  String get updatesUpToDate => 'Trayzero est à jour';

  @override
  String get updatesCheckFailed =>
      'Impossible de rechercher les mises à jour. Réessayez plus tard.';

  @override
  String updateAvailableTitle(String version) {
    return 'Trayzero $version est disponible';
  }

  @override
  String get updateAvailableBody =>
      'Téléchargez la nouvelle version, puis ouvrez-la pour l’installer.';

  @override
  String get updateCriticalBody =>
      'Cette mise à jour corrige un problème important. Installez-la rapidement.';

  @override
  String get updateDownload => 'Télécharger';

  @override
  String get updateSkipVersion => 'Ignorer cette version';

  @override
  String get updateLater => 'Plus tard';

  @override
  String get updateReleaseNotes => 'Notes de version';

  @override
  String get filterContextAll => 'Tous';

  @override
  String get filterClearContext => 'Retirer le filtre de contexte';

  @override
  String get filterArea => 'Domaine';

  @override
  String get filterAreaAll => 'Tous';

  @override
  String filterShownOfTotal(int shown, int total) {
    return 'Affichage : $shown sur $total';
  }

  @override
  String get filterAddedBy => 'Ajouté par';

  @override
  String filterAddedByValue(String who) {
    return 'Ajouté par : $who';
  }

  @override
  String get filterAddedByAnyone => 'Tout le monde';

  @override
  String get filterAddedByMe => 'Moi';

  @override
  String get filterAddedByAssistants => 'Assistants';

  @override
  String get filterShowAll => 'Tout afficher';

  @override
  String get filterNothingAddedByYou => 'Vous n\'avez rien ajouté ici';

  @override
  String get inboxSelectThese => 'Sélectionner ces éléments';

  @override
  String engageUpcomingStarts(String date) {
    return 'débute le $date';
  }

  @override
  String get itemRowNoEstimate => 'Pas de durée estimée';

  @override
  String get projectsSortTooltip => 'Trier les projets';

  @override
  String projectsSortButton(String order) {
    return 'Trier : $order';
  }

  @override
  String get projectsSortName => 'Nom';

  @override
  String get projectsSortRecent => 'Modifiés récemment';

  @override
  String get checklistTitle => 'Checklist';

  @override
  String checklistProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get checklistAdd => 'Ajouter une checklist';

  @override
  String get checklistAddItem => 'Ajouter un élément';

  @override
  String get checklistNewItem => 'Nouvel élément';

  @override
  String get checklistRemoveItem => 'Retirer l’élément';

  @override
  String get checklistItemRemoved => 'Élément retiré.';

  @override
  String get checklistUntickAll => 'Tout décocher';

  @override
  String get checklistDelete => 'Supprimer la checklist';

  @override
  String get checklistDeleted => 'Checklist supprimée.';

  @override
  String get checklistTurnIntoProject => 'Transformer en projet';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Transformé en projet avec $count actions.',
      one: 'Transformé en projet avec $count action.',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Transformer $count lignes en checklist',
      one: 'Transformer $count ligne en checklist',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone => 'Déplacé des notes vers la checklist.';

  @override
  String get checklistAllTicked => 'Tout est coché.';

  @override
  String get checklistShow => 'Afficher la checklist';

  @override
  String get checklistHide => 'Masquer la checklist';
}
