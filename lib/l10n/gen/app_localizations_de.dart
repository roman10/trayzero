// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get assistantsPlanPhase => 'Aktive Phase';

  @override
  String get assistantsPlanLeaving => 'Nicht mehr unter Nächste Aktionen';

  @override
  String get assistantsPlanEntering => 'Neu unter Nächste Aktionen';

  @override
  String get assistantsPlanEnd => 'Ende';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get add => 'Hinzufügen';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Weiter';

  @override
  String get back => 'Zurück';

  @override
  String get skip => 'Überspringen';

  @override
  String get done => 'Fertig';

  @override
  String get undo => 'Rückgängig';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get enable => 'Aktivieren';

  @override
  String get none => 'Keine';

  @override
  String get notSet => 'Nicht gesetzt';

  @override
  String get search => 'Suchen';

  @override
  String get select => 'Auswählen';

  @override
  String get selectItemsHint =>
      'Tippe auf die Einträge, die du ändern möchtest';

  @override
  String get selectAll => 'Alle';

  @override
  String get selectNone => 'Keine';

  @override
  String get inbox => 'Posteingang';

  @override
  String get projects => 'Projekte';

  @override
  String get review => 'Review';

  @override
  String get more => 'Mehr';

  @override
  String get navInbox => 'Eingang';

  @override
  String get navDo => 'Erledigen';

  @override
  String get navProjects => 'Projekte';

  @override
  String get navReview => 'Review';

  @override
  String get navMore => 'Mehr';

  @override
  String get capture => 'Sammeln';

  @override
  String get clarify => 'Klären';

  @override
  String get organize => 'Organisieren';

  @override
  String get reflect => 'Review';

  @override
  String get engage => 'Erledigen';

  @override
  String get nextAction => 'Nächster Schritt';

  @override
  String get waitingFor => 'Warten auf';

  @override
  String get someday => 'Irgendwann';

  @override
  String get somedayMaybe => 'Irgendwann / Vielleicht';

  @override
  String get reference => 'Referenz';

  @override
  String get calendar => 'Kalender';

  @override
  String get project => 'Projekt';

  @override
  String get completed => 'Abgeschlossen';

  @override
  String get scheduled => 'Geplant';

  @override
  String get needsClarifying => 'Noch zu klären';

  @override
  String get howGtdWorks => 'GTD-Workflow';

  @override
  String get whatIsGtd => 'Was ist GTD?';

  @override
  String get onboardingPage1Title => 'Raus aus dem Kopf';

  @override
  String get onboardingPage1Body =>
      'Alles, was deine Aufmerksamkeit beansprucht — eine Aufgabe, eine Idee, eine Sorge — kommt in den Posteingang. Ziel ist es, den Kopf frei zu bekommen, nicht schon zu sortieren.';

  @override
  String get onboardingPage2Title => 'Kläre eins nach dem anderen';

  @override
  String get onboardingPage2Body =>
      'Der Prozess führt dich durch jedes gesammelte Element: Ist es überhaupt zu erledigen? Dauert es unter zwei Minuten? Delegieren? Ein Projekt? Ein nächster Schritt?';

  @override
  String get onboardingPage3Title => 'Erledigen mit System';

  @override
  String get onboardingPage3Body =>
      'Der \'Erledigen\'-Tab filtert nächste Schritte nach Kontext, Energie und Zeit. So weißt du immer, was du genau jetzt tun kannst.';

  @override
  String get onboardingPage4Title => 'Review für volles Vertrauen';

  @override
  String get onboardingPage4Body =>
      'Der Wöchentliche Rückblick hält dein System aktuell. Einmal pro Woche gehst du alle Listen durch, leerst den Eingang und planst voraus.';

  @override
  String get onboardingSeedTitle => 'Bereit für den Start';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return 'Standard-Kontexte (@Telefon, @Computer, @Besorgungen, @Zuhause, @Büro, @Überall, @Warten) sind bereits angelegt. Du kannst sie unter $more → $contexts anpassen.';
  }

  @override
  String get onboardingSeedSampleLabel => 'Beispielprojekt anlegen';

  @override
  String get onboardingSeedSampleSubtitle =>
      'Erstellt ein Starter-Projekt mit ein paar Aufgaben, damit die App nicht leer ist.';

  @override
  String get projectSectionActive => 'Aktiv';

  @override
  String get projectSectionUnfiled => 'Ohne Bereich';

  @override
  String get projectSectionOnHold => 'Pausiert';

  @override
  String get projectSectionDropped => 'Verworfen';

  @override
  String get sampleProjectTitle => 'Das Beste aus GTD herausholen';

  @override
  String get sampleProjectOutcome =>
      'Täglich den Posteingang auf null bringen und jeden Freitag einen wöchentlichen Rückblick machen.';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return '„$guide“ unter $more lesen';
  }

  @override
  String get sampleItemEmptyEmail => 'Meinen E-Mail-Posteingang hierher leeren';

  @override
  String get sampleItemScheduleReview =>
      'Einen wiederkehrenden wöchentlichen Rückblick für Freitag einplanen';

  @override
  String get seedContextPhone => '@Telefon';

  @override
  String get seedContextComputer => '@Computer';

  @override
  String get seedContextErrands => '@Besorgungen';

  @override
  String get seedContextHome => '@Zuhause';

  @override
  String get seedContextOffice => '@Büro';

  @override
  String get seedContextAnywhere => '@Überall';

  @override
  String get seedContextWaiting => '@Warten';

  @override
  String get onboardingFinish => 'Los geht\'s';

  @override
  String get inboxEmptyTitle => 'Inbox Zero';

  @override
  String get inboxEmptyMessage =>
      'Nichts mehr zu klären. Tippe auf Sammeln, um den Kopf zu leeren — verarbeitet wird später.';

  @override
  String get inboxEmptyMessageDesktop =>
      'Nichts mehr zu klären. Klicke auf Sammeln, um den Kopf zu leeren — verarbeitet wird später.';

  @override
  String get inboxEmptyAction => 'Etwas sammeln';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben zu klären',
      one: '$count Aufgabe zu klären',
      zero: 'Keine Aufgaben zu klären',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => 'Alle Details bearbeiten';

  @override
  String get processInbox => 'Posteingang leeren';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge löschen?',
      one: '$count Eintrag löschen?',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody =>
      'Diese werden mit allen Anhängen dauerhaft entfernt. Das kann nicht rückgängig gemacht werden.';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge gelöscht.',
      one: '$count Eintrag gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge abgeschlossen.',
      one: '$count Eintrag abgeschlossen.',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge ins Projekt einsortiert.',
      one: '$count Eintrag ins Projekt einsortiert.',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Einträge mit dem Projekt verknüpft. Sie bleiben zum Klären im Posteingang.',
      one:
          '$count Eintrag mit dem Projekt verknüpft. Er bleibt zum Klären im Posteingang.',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge nach $destination verschoben.',
      one: '$count Eintrag nach $destination verschoben.',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return '$count ausgewählt';
  }

  @override
  String captureShowProjects(int count) {
    return 'Alle $count Projekte anzeigen';
  }

  @override
  String get captureTitle => 'Kopf leeren';

  @override
  String get captureHint => 'Was geht dir gerade durch den Kopf?';

  @override
  String get captureToInbox => 'In den Posteingang sammeln';

  @override
  String get captureNotesHint => 'Notizen (optional)';

  @override
  String get captureEmptyError => 'Gib etwas zum Sammeln ein';

  @override
  String get captureSubmit => 'In den Posteingang';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in den Posteingang',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge, einer pro Zeile',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => 'Als einen Eintrag behalten';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An den Kommas in $count teilen?',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => 'Teilen';

  @override
  String get captureNotesEachItem => 'Notizen werden jedem Eintrag hinzugefügt';

  @override
  String get dictate => 'Diktieren';

  @override
  String get stopDictation => 'Diktat stoppen';

  @override
  String get dictationUnavailable =>
      'Diktieren ist nicht verfügbar. Du kannst deine Gedanken weiterhin eintippen.';

  @override
  String get processTitle => 'Posteingang klären';

  @override
  String get processCompleteTitle => 'Inbox Zero!';

  @override
  String get processCompleteNoItems => 'Alles erledigt.';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return 'Du hast $filed einsortiert, $doneNow in unter 2 Minuten erledigt und $trashed gelöscht. Saubere Arbeit.';
  }

  @override
  String processStepCounter(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String processItemsRemaining(int count) {
    return 'Noch $count';
  }

  @override
  String get previousStepTooltip => 'Vorheriger Schritt';

  @override
  String get skipItemTooltip => 'Überspringen';

  @override
  String get actionableQuestion => 'Ist eine Aktion erforderlich?';

  @override
  String get actionableYes => 'Ja — es gibt etwas zu tun';

  @override
  String get thirdTab => 'Dritter Tab';

  @override
  String get referenceInReview => 'Referenz findest du unter „Review“.';

  @override
  String get projectsInMore => 'Projekte findest du unter „Mehr“.';

  @override
  String get referenceRename => 'Abschnitt umbenennen';

  @override
  String get referenceRemove => 'Abschnitt entfernen';

  @override
  String referenceRemoveTitle(String name) {
    return '„$name“ entfernen?';
  }

  @override
  String referenceRemoveBody(int count) {
    return 'Referenzen, die nach „Nicht abgelegt“ verschoben werden: $count.';
  }

  @override
  String get referenceNameTaken =>
      'Ein Abschnitt mit diesem Namen existiert bereits.';

  @override
  String get referenceFindSection => 'Abschnitt suchen';

  @override
  String get referenceSearchHint => 'Abschnitte, Einträge und Notizen suchen';

  @override
  String referenceCreateNamed(String name) {
    return '„$name“ erstellen';
  }

  @override
  String get referenceNewSectionAction => 'Neuer Abschnitt…';

  @override
  String get actionableReference => 'Nein — als Referenz behalten';

  @override
  String get actionableSomeday => 'Nein — irgendwann / vielleicht';

  @override
  String get actionableTrash => 'Löschen';

  @override
  String get twoMinQuestion => 'Dauert es unter 2 Minuten?';

  @override
  String get twoMinYes => 'Ja — ich mach\'s sofort';

  @override
  String get delegateQuestion => 'Kann das jemand anderes tun?';

  @override
  String get waitingOnPromptTitle => 'Auf wen wartest du?';

  @override
  String get waitingOnPromptHint => 'Person oder System';

  @override
  String get recurrencePrompt => 'Wiederholen?';

  @override
  String get recurrenceOff => 'Keine Wiederholung';

  @override
  String get capturedLabel => 'GESAMMELT';

  @override
  String get processEditCaptured => 'Titel und Notizen bearbeiten';

  @override
  String get clarifyNotActionable => 'Keine Aktion erforderlich';

  @override
  String get clarifyActionableLadder =>
      'Aktion erforderlich: die erste Frage, die du mit Ja beantwortest';

  @override
  String get clarifyMultiStepQuestion => 'Braucht es mehr als einen Schritt?';

  @override
  String get clarifyDayQuestion => 'Gehört es zu einem bestimmten Tag?';

  @override
  String get clarifyDoItNow => 'Sofort erledigen';

  @override
  String get clarifyKeepAsReference => 'Als Referenz behalten';

  @override
  String get clarifyFileWaiting => 'Nach „Warten auf“ verschieben';

  @override
  String clarifyCapturedOn(String date) {
    return 'Gesammelt: $date';
  }

  @override
  String get clarifyMoveHint => 'Zu einer anderen Aufgabe springen';

  @override
  String get listKeysMoveHint => 'Navigieren';

  @override
  String get showKeyHints => 'Tastenhinweise einblenden';

  @override
  String get hideKeyHints => 'Tastenhinweise ausblenden';

  @override
  String get keySpace => 'Leertaste';

  @override
  String get engageTitle => 'Jetzt tun';

  @override
  String engageUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anstehende Aktionen',
      one: '$count anstehende Aktion',
    );
    return '$_temp0';
  }

  @override
  String engageNextAvailable(String date) {
    return 'Als Nächstes verfügbar am $date.';
  }

  @override
  String get engageViewUpcoming => 'Anstehende Aktionen ansehen';

  @override
  String get engageUpcomingTitle => 'Anstehende Aktionen';

  @override
  String get engageEmptyTitle => 'Keine nächsten Schritte';

  @override
  String get engageEmptyMessage =>
      'Sammle etwas oder kläre deinen Posteingang, um deine Liste zu füllen.';

  @override
  String get engageInlineEmpty =>
      'Keine nächsten Schritte — sammle etwas oder kläre deinen Posteingang.';

  @override
  String get engageOpenInbox => 'Posteingang öffnen';

  @override
  String get engageNoMatchTitle => 'Keine Treffer';

  @override
  String get hardLandscape => 'Kalender';

  @override
  String get hardLandscapeSubtitle => 'Heute fällig & überfällig';

  @override
  String get filterAllContexts => 'Alle Kontexte';

  @override
  String get filterNoContext => 'Ohne Kontext';

  @override
  String get filterAnyTime => 'Beliebige Dauer';

  @override
  String get filterUnder5m => '< 5 Min.';

  @override
  String get filterUnder15m => '< 15 Min.';

  @override
  String get filterUnder30m => '< 30 Min.';

  @override
  String get filterUnder1h => '< 1 Std.';

  @override
  String get filterAnyEnergy => 'Beliebige Energie';

  @override
  String get filterTime => 'Zeit';

  @override
  String get filterTimeAny => 'Beliebig';

  @override
  String get filterEnergyAny => 'Beliebig';

  @override
  String get dayLineLabel => 'Kalender von heute';

  @override
  String dayLineFitButton(String duration, String title) {
    return '$duration bis $title. Zeig, was passt';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '$duration bis $title';
  }

  @override
  String dayLineFitActive(String duration) {
    return 'Zeigt, was in $duration passt';
  }

  @override
  String dayLineNow(String time) {
    return 'Jetzt, $time';
  }

  @override
  String get energyLow => 'Niedrig';

  @override
  String get energyMedium => 'Mittel';

  @override
  String get energyHigh => 'Hoch';

  @override
  String get projectsTitle => 'Projekte';

  @override
  String get newProject => 'Neues Projekt';

  @override
  String get organizeLooseActionsTooltip => 'Lose Aufgaben sortieren';

  @override
  String get projectsEmptyTitle => 'Noch keine Projekte';

  @override
  String get projectsEmptyMessage =>
      'Ein Projekt ist jedes Ziel, das mehr als einen Schritt erfordert. Erstelle eines, um Aufgaben zu bündeln.';

  @override
  String get projectMissingNextAction => 'Kein nächster Schritt definiert';

  @override
  String get organizeActionsTitle => 'Aufgaben sortieren';

  @override
  String get organizeEmptyTitle => 'Nichts mehr lose';

  @override
  String get organizeEmptyMessage =>
      'Alle Aufgaben sind bereits Projekten zugeordnet. Neue lose Aufgaben erscheinen hier.';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count einem Projekt zuordnen',
      one: '$count einem Projekt zuordnen',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => 'Nächsten Schritt hinzufügen';

  @override
  String get addNextActionHint => 'z. B. Email an Sara wegen Zeitplan';

  @override
  String projectActionAdded(String title) {
    return 'Hinzugefügt: $title';
  }

  @override
  String get addExistingActions => 'Bestehende Aufgaben hinzufügen';

  @override
  String get noUnassignedActionsMessage =>
      'Keine losen Aufgaben zum Übernehmen.';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hinzufügen',
      one: '$count hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String get editProject => 'Projekt bearbeiten';

  @override
  String get projectName => 'Projektname';

  @override
  String get projectNameHint => 'z. B. Launch der neuen Website';

  @override
  String get projectNameRequired => 'Gib einen Projektnamen ein';

  @override
  String get areaOfFocusOptional => 'Fokusbereich (optional)';

  @override
  String get projectDefaultContext => 'Standardkontext für neue Aufgaben';

  @override
  String get unfiledOption => '— Ohne Bereich —';

  @override
  String get dueDate => 'Fälligkeit';

  @override
  String get deleteProjectConfirmTitle => 'Projekt löschen?';

  @override
  String get deleteProjectWarning =>
      'Zugeordnete Aufgaben verlieren ihr Projekt, werden aber nicht gelöscht.';

  @override
  String get addActionFab => 'Aufgabe hinzufügen';

  @override
  String get projectOutcomeHint => 'Was ist das gewünschte Ergebnis?';

  @override
  String get outcomeSection => 'Ergebnis';

  @override
  String get nextActionsSection => 'Nächste Schritte';

  @override
  String get noNextActionsMessage => 'Noch keine nächsten Schritte.';

  @override
  String get statusTooltip => 'Status';

  @override
  String get reviewTitle => 'Review';

  @override
  String get weeklyReviewCardTitle => 'Wöchentlicher Rückblick';

  @override
  String get weeklyReviewCardSubtitle =>
      'Geh deinen Eingang, deine Listen und Projekte durch. Das Ritual für ein vertrauenswürdiges System.';

  @override
  String get calendarEmpty => 'Nichts für einen bestimmten Tag geplant.';

  @override
  String get waitingForEmpty => 'Nichts delegiert.';

  @override
  String get somedayEmpty => 'Keine \'Irgendwann/Vielleicht\'-Einträge.';

  @override
  String get referenceEmpty => 'Noch keine Referenzen';

  @override
  String get referenceEmptyMessage =>
      'Kläre einen Eingangskorb-Eintrag als Referenz, um ihn hier abzulegen, optional in einem Bereich.';

  @override
  String get completedThisWeek => 'Diese Woche abgeschlossen';

  @override
  String get completedThisWeekEmpty => 'Noch nichts abgeschlossen diese Woche.';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => 'Neu entscheiden';

  @override
  String get calendarTodayAndUpcoming => 'Heute und demnächst';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge überfällig',
      one: '$count Eintrag überfällig',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => 'Kopf leeren';

  @override
  String get reviewStep1Body =>
      'Sammle alles, was dich beschäftigt, in den Posteingang, um den Kopf frei zu bekommen.';

  @override
  String get reviewStep2Title => 'Posteingang leeren';

  @override
  String get reviewStep2Body =>
      'Kläre jedes gesammelte Element anhand des Entscheidungsbaums, bis der Eingang leer ist.';

  @override
  String get reviewStep3Title => 'Nächste Schritte prüfen';

  @override
  String get reviewStep3Body =>
      'Gehe alle Schritte durch. Erledigt? Abhaken. Veraltet? Bearbeiten oder löschen. Immer noch aktuell? So belassen.';

  @override
  String get reviewStep4Title => 'Warten-auf-Liste prüfen';

  @override
  String get reviewStep4Body =>
      'Gibt es Rückmeldungen? Musst du nachhaken? Aktualisieren oder entfernen.';

  @override
  String get reviewStep5Title => 'Projekte prüfen';

  @override
  String get reviewStep5Body =>
      'Prüfe jedes Ergebnis. Gib stockenden Projekten einen nächsten Schritt, pausiere sie oder markiere sie als erledigt. Wartende und geplante Aufgaben zählen als Fortschritt.';

  @override
  String get reviewStep6Title => 'Zurück- und vorausblicken';

  @override
  String get reviewStep6Body =>
      'Gibt es aus dem Kalender der letzten Woche etwas nachzufassen? Kannst du für die nächsten zwei Wochen schon etwas vorbereiten?';

  @override
  String get reviewStep7Title => 'Irgendwann / Vielleicht durchsehen';

  @override
  String get reviewStep7Body =>
      'Lohnt sich etwas davon jetzt? Mach ein Projekt oder einen nächsten Schritt daraus.';

  @override
  String reviewStepCounter(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String reviewNextStep(String step) {
    return 'Weiter: $step';
  }

  @override
  String get finishReview => 'Review abschließen';

  @override
  String get reviewCompleteSnackbar => 'Wöchentlicher Rückblick abgeschlossen';

  @override
  String get searchHint => 'Suche nach Aufgaben, Notizen';

  @override
  String get commandPaletteTitle => 'Suche und Befehle';

  @override
  String get commandPaletteHint => 'Aufgaben suchen oder Befehl eingeben';

  @override
  String get commandPaletteGoTo => 'Gehe zu';

  @override
  String get commandPaletteActions => 'Aktionen';

  @override
  String get commandPaletteItems => 'Aufgaben';

  @override
  String get commandPaletteShowAllInSearch => 'Alle in der Suche anzeigen';

  @override
  String get commandPaletteStartReview => 'Wöchentlichen Rückblick starten';

  @override
  String get commandPaletteSelectedItem => 'Ausgewählte Aufgabe';

  @override
  String get commandPaletteSetDueDate => 'Fälligkeit festlegen';

  @override
  String get searchMinChars => 'Mindestens zwei Zeichen';

  @override
  String get clearFilters => 'Filter zurücksetzen';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String searchNoResults(String query) {
    return 'Keine Treffer für „$query“';
  }

  @override
  String get searchNoMatchTitle => 'Keine Treffer';

  @override
  String get searchNoMatchMessage =>
      'Nichts passt zu den Filtern. Lockere die Filter oder lösche sie.';

  @override
  String get filterAllProjects => 'Alle Projekte';

  @override
  String get filterCompleted => 'Abgeschlossen';

  @override
  String get statusInbox => 'Eingang';

  @override
  String get statusNext => 'Nächste';

  @override
  String get statusWaiting => 'Warten';

  @override
  String get statusSomeday => 'Irgendwann';

  @override
  String get statusReference => 'Referenz';

  @override
  String get appearanceSection => 'Darstellung';

  @override
  String get themeLabel => 'Design';

  @override
  String get themeFollowSystem => 'Systemeinstellung';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get hapticFeedback => 'Haptisches Feedback';

  @override
  String get homeScreenWidgetsSection => 'Widgets auf dem Home-Bildschirm';

  @override
  String get widgetAuto => 'Auto';

  @override
  String get widgetBackground => 'Hintergrund';

  @override
  String get widgetOpacity => 'Deckkraft des Hintergrunds';

  @override
  String get widgetForeground => 'Text und Symbole';

  @override
  String get widgetTransparent => 'Transparent';

  @override
  String get widgetSolid => 'Deckend';

  @override
  String get widgetResetColors => 'Farben zurücksetzen';

  @override
  String get widgetContrastOverride =>
      'Ab 75 % Deckkraft passen sich Text und Symbole für besseren Kontrast an den Hintergrund an.';

  @override
  String get widgetContrastHint =>
      'Wähle hellen oder dunklen Text passend zum Hintergrundbild.';

  @override
  String get widgetClockLabel => 'Uhrzeit und Datum anzeigen';

  @override
  String get widgetTextLabel => 'Widget-Text';

  @override
  String get widgetTextStandard => 'Standard';

  @override
  String get widgetTextCompact => 'Kompakt';

  @override
  String get widgetTextDescription =>
      'Kompakt zeigt mehr Aufgaben. Widgets folgen weiterhin der Textgröße deines Telefons.';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get languageFollowSystem => 'Systemstandard';

  @override
  String get firstWeekdayLabel => 'Erster Tag der Woche';

  @override
  String get firstWeekdaySystem => 'Automatisch';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day, nach der Region deines Geräts';
  }

  @override
  String get contextsLabel => 'Kontexte';

  @override
  String get areasOfFocusLabel => 'Fokusbereiche';

  @override
  String get sidebarActiveProjects => 'Aktive Projekte';

  @override
  String get widenSidebar => 'Seitenleiste verbreitern';

  @override
  String get narrowSidebar => 'Seitenleiste verschmälern';

  @override
  String get sidebarWidth => 'Breite der Seitenleiste';

  @override
  String get calendarSyncLabel => 'Kalender-Sync';

  @override
  String get remindersSection => 'Erinnerungen';

  @override
  String get weeklyReviewNudge => 'Erinnerung: Wöchentlicher Rückblick';

  @override
  String get weeklyReviewNudgeDescription =>
      'Eine sanfte Erinnerung jeden Freitag um 16:00 Uhr.';

  @override
  String get remindBeforeDue => 'Erinnerung vor Fälligkeit';

  @override
  String get remindBeforeDueOff => 'Aus · nur Hinweis zur Fälligkeit';

  @override
  String get deferSurfaceLabel => 'Hinweis für Aufgaben ohne Uhrzeit um';

  @override
  String get deferSurfaceDescription =>
      'für Startdaten, Fälligkeiten und ganztägige Termine';

  @override
  String get checkingNotificationStatus =>
      'Benachrichtigungsstatus wird geprüft…';

  @override
  String exportBackupError(String error) {
    return 'Fehler beim Export: $error';
  }

  @override
  String get weeklyBackupReminder => 'Wöchentliche Backup-Erinnerung';

  @override
  String get weeklyBackupReminderDescription =>
      'Erinnere mich jeden Sonntagmorgen an das Backup.';

  @override
  String notificationDueTitle(String title) {
    return 'Fällig: $title';
  }

  @override
  String notificationSoonTitle(String title) {
    return 'Bald fällig: $title';
  }

  @override
  String notificationReadyTitle(String title) {
    return 'Bereit: $title';
  }

  @override
  String get notificationReadyBody =>
      'Deine aufgeschobene Aufgabe ist jetzt verfügbar.';

  @override
  String get notificationWeeklyReviewTitle => 'Zeit für den Wochenrückblick';

  @override
  String get notificationWeeklyReviewBody =>
      'Geh Eingang, Listen und Projekte durch, damit dein System verlässlich bleibt.';

  @override
  String get notificationBackupTitle => 'Sichere deine Trayzero-Daten';

  @override
  String notificationBackupBody(String more, String backup) {
    return 'Öffne $more → $backup, um eine Kopie außerhalb dieses Geräts zu speichern.';
  }

  @override
  String get notificationActionSnooze => '1 Tag schlummern';

  @override
  String get notificationActionSnooze10Minutes => '10 Minuten schlummern';

  @override
  String get notificationActionSnooze1Hour => '1 Stunde schlummern';

  @override
  String get notificationActionSnoozeTomorrow => 'Bis morgen schlummern';

  @override
  String get notificationActionDoneShort => 'Erledigt';

  @override
  String get notificationActionSnooze1HourShort => 'In 1 Std.';

  @override
  String get notificationActionSnoozeTomorrowShort => 'Morgen';

  @override
  String get snoozeRemindsAgain => 'Erinnert erneut';

  @override
  String get snoozeCancel => 'Schlummern beenden';

  @override
  String get notificationActionDone => 'Als erledigt markieren';

  @override
  String get notificationActionMoveToNextActions =>
      'Zu Nächste Schritte verschieben';

  @override
  String get notificationActionStartReview => 'Rückblick starten';

  @override
  String get notificationActionBackUpNow => 'Jetzt sichern';

  @override
  String get notificationChannelName => 'Erinnerungen';

  @override
  String get notificationChannelDescription =>
      'Trayzero-Erinnerungen für Aufgaben und Rückblicke';

  @override
  String get importConfirmTitle => 'Dieses Backup importieren?';

  @override
  String importConfirmBody(String sections) {
    return 'Es werden $sections hinzugefügt oder aktualisiert.\n\nBestehende Einträge mit gleicher ID werden überschrieben. Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String get importButton => 'Importieren';

  @override
  String get importFromPasteTitle => 'JSON einfügen';

  @override
  String get importFromPasteDescription => 'Backup-Text direkt hier einfügen.';

  @override
  String get pasteBackupHint => 'JSON hier einfügen…';

  @override
  String get crashReports => 'Absturzberichte senden';

  @override
  String get crashReportsDescription =>
      'Anonyme Absturz- und Fehlerberichte via Sentry. Keine persönlichen Daten. Standardmäßig aus.';

  @override
  String get crashReportsEnabled =>
      'Absturzberichte werden beim nächsten Start gesendet';

  @override
  String get crashReportsDisabled => 'Absturzberichte deaktiviert';

  @override
  String get showOnboardingAgain => 'Einführung erneut anzeigen';

  @override
  String get versionLabel => 'Version';

  @override
  String get settingsFooter =>
      'Local-first. Deine Daten sind auf diesem Gerät gespeichert. Inspiriert von David Allens Getting-Things-Done-Methode.';

  @override
  String get editTitle => 'Bearbeiten';

  @override
  String get saveError =>
      'Deine Änderungen konnten nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get itemDeletedWhileEditing =>
      'Dieser Eintrag wurde gelöscht. Deine letzten Änderungen wurden nicht gespeichert.';

  @override
  String get savedIndicator => 'Gespeichert';

  @override
  String get inspectorSaving => 'Wird gespeichert…';

  @override
  String get inspectorNotSaved => 'Nicht gespeichert';

  @override
  String get titleLabel => 'Titel';

  @override
  String get titleRequired => 'Gib einen Titel ein';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return 'Ein Titel ist erforderlich. Beim Verlassen bleibt „$title“.';
  }

  @override
  String get notesLabel => 'Notizen';

  @override
  String get statusSection => 'Status';

  @override
  String get contextSection => 'Kontext';

  @override
  String get energySection => 'Energie';

  @override
  String get timeEstimateSection => 'Zeitaufwand';

  @override
  String get waitingOnSection => 'Warten auf';

  @override
  String get waitingOnHint => 'Auf wen oder was wartest du?';

  @override
  String get projectSection => 'Projekt';

  @override
  String get datesSection => 'Daten';

  @override
  String get dueLabel => 'Fällig';

  @override
  String get dueByLabel => 'Fällig bis';

  @override
  String dueByDate(String date) {
    return 'Fällig bis $date';
  }

  @override
  String get deadlineBeforeStart =>
      'Die Frist darf nicht vor dem Startdatum liegen.';

  @override
  String get deferUntilLabel => 'Aufschieben bis';

  @override
  String get repeatSection => 'Wiederholung';

  @override
  String get recurrenceNeedsDeferHint =>
      'Setze ein \'Aufschieben bis\' Datum, um Wiederholung zu aktivieren.';

  @override
  String get recurrenceNeedsDueDateHint =>
      'Setze ein Datum, um Wiederholung zu aktivieren.';

  @override
  String get recurrenceExplanation =>
      'Nach Abschluss erscheint die nächste Instanz mit neuen Daten.';

  @override
  String get recurrenceNoDateNextActionError =>
      'Wiederholung braucht ein \'Aufschieben bis\' Datum, sonst wird kein Folge-Eintrag erzeugt.';

  @override
  String get recurrenceNoDateError =>
      'Wiederholung braucht ein Datum, sonst wird kein Folge-Eintrag erzeugt.';

  @override
  String get attachmentsSection => 'Anhänge';

  @override
  String get markComplete => 'Erledigen';

  @override
  String get inspectorMove => 'Verschieben…';

  @override
  String get moreDetails => 'Weitere Details';

  @override
  String get reopen => 'Wieder öffnen';

  @override
  String get deleteItemConfirmTitle => 'Eintrag löschen?';

  @override
  String get deleteItemConfirmBody =>
      'Das kann nicht rückgängig gemacht werden.';

  @override
  String get completeError => 'Konnte nicht abgeschlossen werden.';

  @override
  String get reopenError => 'Konnte nicht wieder geöffnet werden.';

  @override
  String get remindersBlockedWarning =>
      'Mitteilungen sind im System blockiert.';

  @override
  String get remindersOffWarning => 'Mitteilungen sind aus.';

  @override
  String get preciseReminderOffWarning => 'Präzise Erinnerungen sind aus.';

  @override
  String get allowExactAlarms => 'Exakte Alarme erlauben';

  @override
  String get noContextsAvailable => 'Noch keine Kontexte angelegt.';

  @override
  String get noActiveProjects => 'Noch keine aktiven Projekte.';

  @override
  String get attachmentPhoto => 'Foto';

  @override
  String get attachmentCamera => 'Kamera';

  @override
  String get attachmentVoiceMemo => 'Sprachnotiz';

  @override
  String get attachmentStop => 'Stopp';

  @override
  String get remove => 'Entfernen';

  @override
  String get imageViewerClose => 'Schließen';

  @override
  String imageViewerCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String attachmentPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '$count Foto',
    );
    return '$_temp0';
  }

  @override
  String attachmentAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sprachnotizen',
      one: '$count Sprachnotiz',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '$count Datei',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => 'Lebensbereich';

  @override
  String get useProjectArea => 'Bereich des Projekts verwenden';

  @override
  String projectAreaName(String name) {
    return '$name (vom Projekt)';
  }

  @override
  String get filterNoArea => 'Kein Bereich';

  @override
  String get filterAllAreas => 'Alle Bereiche';

  @override
  String get areasUsage =>
      'Weise Bereiche in den Aufgaben- und Projektdetails zu. Wechsle in den nächsten Schritten mit dem Bereichsfilter zwischen ihnen.';

  @override
  String get areasTitle => 'Fokusbereiche';

  @override
  String get newArea => 'Neuer Bereich';

  @override
  String get renameArea => 'Bereich umbenennen';

  @override
  String get areasEmptyMessage =>
      'Erstelle einen Bereich wie Zuhause, Schule oder Persönliches, um Aufgaben und Projekte zu gruppieren.';

  @override
  String get areaNameHint => 'z. B. Gesundheit, Karriere, Familie';

  @override
  String deleteAreaConfirmTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get deleteAreaWarning =>
      'Aufgaben und Projekte bleiben erhalten. Zuordnungen zu diesem Bereich werden entfernt.';

  @override
  String get contextsTitle => 'Kontexte';

  @override
  String get newContext => 'Neuer Kontext';

  @override
  String get editContext => 'Kontext bearbeiten';

  @override
  String get contextsEmptyMessage =>
      'Noch keine Kontexte. Kontexte sagen dir, wo oder womit etwas erledigt werden kann (@Telefon, @Home).';

  @override
  String get nameLabel => 'Name';

  @override
  String get iconLabel => 'Icon';

  @override
  String get colorLabel => 'Farbe';

  @override
  String deleteContextConfirmTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get deleteContextWarning =>
      'Zugeordnete Aufgaben verlieren diesen Kontext.';

  @override
  String get contextNameTaken =>
      'Ein Kontext mit diesem Namen existiert bereits.';

  @override
  String get calendarSyncTitle => 'Kalender-Sync';

  @override
  String get calendarSyncIntro =>
      'Spiegle fällige Aufgaben in deinen Kalender und hole „#gtd“ Events in deinen Posteingang.';

  @override
  String get enableCalendarSync => 'Kalender-Sync aktivieren';

  @override
  String get targetCalendar => 'Zielkalender';

  @override
  String get calendarAccessDenied => 'Kalenderzugriff verweigert.';

  @override
  String get grantCalendarAccess => 'Zugriff erlauben';

  @override
  String get noCalendarsAvailable => 'Keine Kalender verfügbar.';

  @override
  String get mirrorOutAction => 'Aufgaben → Kalender';

  @override
  String get importInAction => '„#gtd“ Events → Posteingang';

  @override
  String mirrorOutSuccess(int written) {
    return '$written Aufgaben gespiegelt';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return '$written Aufgaben gespiegelt, $removed alte entfernt';
  }

  @override
  String importInSuccess(int count) {
    return '$count Kalender-Events importiert';
  }

  @override
  String get mirroringProgress => 'Spiegelung läuft…';

  @override
  String get importingProgress => 'Import läuft…';

  @override
  String get calendarSyncTip =>
      'Tipp: Schreibe „#gtd“ in den Titel eines Kalender-Events, um es automatisch zu importieren.';

  @override
  String get gtdDiagramTitle => 'GTD-Workflow';

  @override
  String get gtdDiagramSubtitle =>
      'Fünf Schritte, um den Kopf frei zu bekommen. Tippe auf eine Liste, um dorthin zu springen.';

  @override
  String get gtdDiagramSubtitleDesktop =>
      'Fünf Schritte, um den Kopf frei zu bekommen. Klicke auf eine Liste, um dorthin zu springen.';

  @override
  String get gtdAttribution =>
      'Methode von David Allen · gettingthingsdone.com';

  @override
  String get youAreHere => 'Du bist hier';

  @override
  String get gtdStage1Body =>
      'Wirf alles in den Posteingang — Aufgaben, Ideen, Sorgen. Noch nicht sortieren.';

  @override
  String get captureHomeScreenTitle => 'Vom Home-Bildschirm erfassen';

  @override
  String get captureAndroidWidgetHelp =>
      'Mit dem Eingangs-Widget kannst du einen Gedanken erfassen und zum Home-Bildschirm zurückkehren. Wähle die Eingangsliste in der Widget-Auswahl, um auch die Titel zu sehen.';

  @override
  String get captureWidgetManual =>
      'Halte den Home-Bildschirm gedrückt und wähle Widgets → Trayzero → Trayzero-Eingang.';

  @override
  String get captureAddWidget => 'Eingangs-Widget hinzufügen';

  @override
  String get captureIosWidgetHelp =>
      'Halte den Home-Bildschirm gedrückt, tippe auf Bearbeiten → Widget hinzufügen, suche nach Trayzero und wähle den Trayzero-Eingang. Wähle die Eingangsliste in der Widget-Auswahl, um auch die Titel zu sehen.';

  @override
  String get capturePinShortcutHelp =>
      'Erstelle für den Schnellzugriff einen Kurzbefehl mit Trayzeros Aktion „Zum Eingang hinzufügen“. Stelle „Text“ auf „Jedes Mal fragen“ und wähle im Menü „Zum Home-Bildschirm“.';

  @override
  String get captureShortcutsHelp =>
      'Suche in der Kurzbefehle-App nach Trayzero und führe „Zum Eingang hinzufügen“ aus, um Text zu erfassen, ohne Trayzero zu öffnen.';

  @override
  String get captureOpenShortcuts => 'Kurzbefehle öffnen';

  @override
  String get gtdStage2Body =>
      'Nimm eins nach dem anderen und entscheide: Was ist es? Der Prozess führt dich durch diese Fragen:';

  @override
  String get gtdStage3Body =>
      'Das Ergebnis landet auf der passenden Liste. Nichts bleibt mehr im Kopf.';

  @override
  String get gtdStage3Footnote =>
      'Warten / Kalender / Irgendwann / Referenz findest du unter Review.';

  @override
  String get gtdStage4Body =>
      'Prüfe deine Listen regelmäßig — besonders beim Wöchentlichen Rückblick.';

  @override
  String get gtdStage5Body =>
      'Einfach tun — wähle Aufgaben nach Kontext, Zeit und Energie.';

  @override
  String get decisionNotActionableQ => 'Keine Aktion erforderlich?';

  @override
  String get decisionNotActionableA =>
      'Löschen, Irgendwann/Vielleicht oder Referenz';

  @override
  String get decisionTwoMinQ => 'Unter 2 Minuten?';

  @override
  String get decisionTwoMinA => 'Sofort erledigen';

  @override
  String get decisionDelegateQ => 'Jemand anderes?';

  @override
  String get decisionDelegateA => 'Delegieren → Warten auf';

  @override
  String get decisionMultiStepQ => 'Mehr als ein Schritt?';

  @override
  String get decisionMultiStepA => 'Projekt erstellen';

  @override
  String get decisionOtherwiseQ => 'Sonst';

  @override
  String get decisionOtherwiseA => 'Nächsten Schritt definieren';

  @override
  String get supportTitle => 'Trayzero unterstützen';

  @override
  String get supportIntro =>
      'Trayzero ist kostenlos und alle Funktionen sind freigeschaltet. Wenn es dir hilft, kannst du etwas beisteuern – so bleibt die App unabhängig und werbefrei.';

  @override
  String get supportUnavailable =>
      'Unterstützungsoptionen sind gerade nicht verfügbar.';

  @override
  String get supportTipHeader => 'Trinkgeld geben';

  @override
  String get supportTipSmall => 'Kleines Trinkgeld';

  @override
  String get supportTipLarge => 'Großes Trinkgeld';

  @override
  String get supportSupporterYearly => 'Unterstützer — jährlich';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / Jahr · bestes Angebot · unterstützt die Entwicklung';
  }

  @override
  String get supportSupporterMonthly => 'Unterstützer — monatlich';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / Monat · jederzeit kündbar';
  }

  @override
  String supportOpeningStore(String store) {
    return '$store wird geöffnet…';
  }

  @override
  String get supportRestoring => 'Käufe werden wiederhergestellt…';

  @override
  String get supportRestore => 'Käufe wiederherstellen';

  @override
  String get supportRestoreSubtitle =>
      'Schon Unterstützer? Auf diesem Gerät wiederherstellen.';

  @override
  String get supportAutoRenewNote =>
      'Abos verlängern sich automatisch, bis du sie in den Einstellungen kündigst.';

  @override
  String get legalPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get legalTermsOfUse => 'Nutzungsbedingungen';

  @override
  String get supportThanksTip => 'Vielen herzlichen Dank! 💙';

  @override
  String get supportThanksSupporter => 'Du bist jetzt Unterstützer – danke! 💙';

  @override
  String get supportRestored =>
      'Käufe wiederhergestellt. Willkommen zurück! 💙';

  @override
  String get supportRestoreNone => 'Keine früheren Käufe gefunden.';

  @override
  String get supportBadgeYearly => 'Unterstützer · jährlich';

  @override
  String get supportBadgeMonthly => 'Unterstützer · monatlich';

  @override
  String get supportBadgeGeneric => 'Unterstützer';

  @override
  String get supportBadgeSubtitle =>
      'Danke, dass du Trayzero unabhängig hältst.';

  @override
  String get calendarLookupFailed =>
      'Kalender konnten nicht geladen werden. Prüfe die Kontosynchronisierung in der Kalender-App und versuche es erneut.';

  @override
  String get calendarPermissionHelp =>
      'Wenn keine Berechtigungsabfrage erscheint, erlaube den Kalenderzugriff in den App-Einstellungen und kehre zurück.';

  @override
  String get calendarOpenSettings => 'App-Einstellungen öffnen';

  @override
  String get calendarSettingsFailed =>
      'Öffne die Geräteeinstellungen und erlaube Trayzero den Kalenderzugriff.';

  @override
  String get calendarSelectionUnavailable =>
      'Der bisher ausgewählte Kalender ist nicht mehr verfügbar. Wähle einen anderen Kalender.';

  @override
  String get dockIconAmber => 'Bernstein';

  @override
  String get dockIconSystem => 'System';

  @override
  String get dockIcon => 'Dock-Symbol';

  @override
  String get dockIconDescription =>
      'Wähle das Dock-Symbol für die geöffnete App. Die Auswahl bleibt auf diesem Mac auch nach Updates erhalten.';

  @override
  String get finderIcon => 'Symbol in Finder und Suche verwenden';

  @override
  String get finderIconInstructions =>
      'Kopiere das Symbol und öffne den Finder. Drücke bei ausgewähltem Trayzero ⌘I, klicke oben links auf das kleine Symbol und drücke ⌘V. Nach einem Update musst du dies eventuell wiederholen.';

  @override
  String get finderIconCopyFailed =>
      'Das Symbol konnte nicht kopiert werden. Versuche es erneut.';

  @override
  String get copyIconAndOpenFinder => 'Symbol kopieren und Finder öffnen';

  @override
  String get appIcon => 'App-Symbol';

  @override
  String get appIconAndroidDescription =>
      'Wähle ein Startbildschirm-Symbol unabhängig von der App-Farbe. Der Launcher braucht möglicherweise einen Moment zum Aktualisieren oder wendet eine eigene Farbe an.';

  @override
  String get appIconDescription =>
      'Wähle ein Symbol unabhängig von der App-Farbe. Dein Gerät kann es selbst einfärben. iOS zeigt beim Ändern einen Bestätigungshinweis.';

  @override
  String get appIconChangeFailed =>
      'Das App-Symbol konnte nicht geändert werden. Versuche es erneut, während Trayzero geöffnet ist.';

  @override
  String get textSizeLabel => 'Textgröße';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return 'Macht Text und Symbole auf diesem Computer größer oder kleiner. Du kannst auch $bigger und $smaller drücken.';
  }

  @override
  String get textSizeBigger => 'Text größer';

  @override
  String get textSizeSmaller => 'Text kleiner';

  @override
  String get textSizeDefault => 'Standardtextgröße';

  @override
  String get textSizeReset => 'Zurücksetzen';

  @override
  String get textSizeSearchTerms =>
      'zoom, vergrößern, verkleinern, schriftgröße';

  @override
  String get appColor => 'App-Farbe';

  @override
  String get appColorDescription =>
      'Funktioniert im hellen und dunklen Modus. Die Farben der GTD-Listen behalten ihre Bedeutung.';

  @override
  String get paletteAmber => 'Trayzero-Bernstein — Standard';

  @override
  String get paletteBlue => 'Blau';

  @override
  String get paletteCyan => 'Cyan';

  @override
  String get paletteTeal => 'Petrol';

  @override
  String get paletteGreen => 'Grün';

  @override
  String get paletteViolet => 'Violett';

  @override
  String get paletteRose => 'Rosa';

  @override
  String get appIconNotificationNote =>
      'Android-Benachrichtigungen verwenden beim Planen von Erinnerungen die ausgewählte App-Symbolfarbe. Bestehende Benachrichtigungen werden beim erneuten Planen aktualisiert. Manche Geräte zeigen möglicherweise das ursprüngliche App-Symbol.';

  @override
  String get appearanceSaveFailed =>
      'Die Darstellung konnte nicht gespeichert werden. Die vorherige Einstellung wurde wiederhergestellt.';

  @override
  String mirrorOutPendingCleanup(int count) {
    return '$count Kalenderereignisse müssen noch entfernt werden. Synchronisiere erneut.';
  }

  @override
  String get weeklyReviewResume => 'Wochenrückblick fortsetzen';

  @override
  String get weeklyReviewStartOver => 'Neu beginnen';

  @override
  String get weeklyReviewStartOverTitle => 'Wochenrückblick neu beginnen?';

  @override
  String get weeklyReviewStartOverBody =>
      'Deine Position in diesem Rückblick wird verworfen und du beginnst wieder beim ersten Schritt. Änderungen an Aufgaben und Projekten bleiben erhalten.';

  @override
  String get weeklyReviewProgressSaved =>
      'Dein Fortschritt bleibt beim Verlassen gespeichert.';

  @override
  String get weeklyReviewSaveError =>
      'Dein Fortschritt konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get weeklyReviewActionError =>
      'Die Änderung konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get weeklyReviewListEmpty => 'Hier gibt es nichts zu überprüfen.';

  @override
  String get weeklyReviewProjectAwaiting =>
      'Ausstehende oder geplante Arbeit bringt dieses Projekt voran.';

  @override
  String get weeklyReviewProjectMoving => 'Nächster Schritt festgelegt';

  @override
  String get weeklyReviewOpenProject => 'Projekt öffnen';

  @override
  String get processTwoMinNo => 'Nein — weiter klären';

  @override
  String get twoMinRule =>
      'Die Zwei-Minuten-Regel: Wenn das Erledigen kürzer dauert als das Erfassen, erledige es sofort.';

  @override
  String get delegateYes => 'Ja — delegieren und auf Rückmeldung warten';

  @override
  String get delegateNo => 'Nein — das mache ich selbst';

  @override
  String get singleStepQuestion => 'Ist das eine einzelne konkrete Aktion?';

  @override
  String get singleStepYes => 'Ja — ein einzelner nächster Schritt';

  @override
  String get singleStepProject => 'Nein — das ist ein Projekt';

  @override
  String get processCreateAndSetUpProject => 'Projekt erstellen und einrichten';

  @override
  String get processCreateProjectAndContinue => 'Erstellen und fortfahren';

  @override
  String get processBackToInbox => 'Zurück zur Verarbeitung des Eingangs';

  @override
  String get projectOriginalCapture => 'Ursprünglicher Eintrag';

  @override
  String get projectRule =>
      'Ein Projekt ist ein Ergebnis, das mehr als eine Aktion erfordert und innerhalb eines Jahres erreicht werden kann.';

  @override
  String get deferQuestion => 'Wann kannst du das erledigen?';

  @override
  String get deferAsap => 'Jetzt verfügbar';

  @override
  String get deferCalendar =>
      'An einem bestimmten Tag oder zu einer bestimmten Uhrzeit';

  @override
  String get deferChooseDate => 'Auf ein Datum verschieben';

  @override
  String get processDetailsTitle => 'Details hinzufügen';

  @override
  String get processFileNextAction => 'Als nächsten Schritt ablegen';

  @override
  String get processFileCalendar => 'Im Kalender ablegen';

  @override
  String minutesShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String minutesCompact(int minutes) {
    return '$minutes Min.';
  }

  @override
  String deferredUntilSummary(String date) {
    return 'Verschoben bis $date';
  }

  @override
  String get recurrenceDaily => 'Täglich';

  @override
  String get recurrenceWeekly => 'Wöchentlich';

  @override
  String get recurrenceMonthly => 'Monatlich';

  @override
  String get recurrenceYearly => 'Jährlich';

  @override
  String get createProject => 'Erstellen';

  @override
  String get projectPickerTitle => 'In ein Projekt verschieben';

  @override
  String get projectMoved => 'In ein Projekt verschoben.';

  @override
  String get projectDetached => 'Aus dem Projekt entfernt.';

  @override
  String get noProject => 'Kein Projekt';

  @override
  String repeatNumberRangeError(int minimum) {
    return 'Gib eine Zahl von $minimum bis 999 ein.';
  }

  @override
  String get decreaseRepeatInterval => 'Wiederholungsintervall verkürzen';

  @override
  String get increaseRepeatInterval => 'Wiederholungsintervall verlängern';

  @override
  String get decreaseRepeatCount => 'Wiederholungsanzahl verringern';

  @override
  String get increaseRepeatCount => 'Wiederholungsanzahl erhöhen';

  @override
  String get repeatOn => 'Wiederholen am';

  @override
  String get repeatMonthlyOn => 'Am';

  @override
  String get repeatDayOfMonth => 'Tag des Monats';

  @override
  String repeatOnDayNumber(int day) {
    return 'Am $day.';
  }

  @override
  String get repeatLastDay => 'Letzter Tag';

  @override
  String repeatDatesPreview(String dates) {
    return 'Termine: $dates';
  }

  @override
  String get repeatDayOfWeek => 'Wochentag';

  @override
  String get repeatFirst => 'Erster';

  @override
  String get repeatSecond => 'Zweiter';

  @override
  String get repeatThird => 'Dritter';

  @override
  String get repeatFourth => 'Vierter';

  @override
  String get repeatFifth => 'Fünfter';

  @override
  String get repeatLast => 'Letzter';

  @override
  String get repeatEnds => 'Endet';

  @override
  String get repeatNever => 'Nie';

  @override
  String get repeatOnDate => 'An einem Datum';

  @override
  String get repeatAfterCount => 'Nach einer Anzahl';

  @override
  String get weekdayListSeparator => ', ';

  @override
  String get dueToday => 'Heute fällig';

  @override
  String get reschedule => 'Neu planen';

  @override
  String get complete => 'Abschließen';

  @override
  String get drop => 'Verwerfen';

  @override
  String get trash => 'Papierkorb';

  @override
  String itemEnergyLabel(String energy) {
    return 'Energie: $energy';
  }

  @override
  String waitingOnPerson(String person) {
    return 'Warten auf $person';
  }

  @override
  String dueOverdueDays(int days) {
    return 'Überfällig · $days T.';
  }

  @override
  String dueTodayAt(String time) {
    return 'Heute fällig, $time';
  }

  @override
  String get itemRowToday => 'Heute';

  @override
  String get itemRowTomorrow => 'Morgen';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day, ganztägig';
  }

  @override
  String get itemRowOpenProject => 'Projekt öffnen';

  @override
  String selectItem(String title) {
    return '$title auswählen';
  }

  @override
  String markItemDone(String title) {
    return '$title als erledigt markieren';
  }

  @override
  String repeatLastOnDate(String date) {
    return 'Zuletzt am $date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nach $count Wiederholungen',
      one: 'Nach $count Wiederholung',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · bis $date';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$pattern · $count Wiederholungen',
      one: '$pattern · $count Wiederholung',
    );
    return '$_temp0';
  }

  @override
  String recurrenceOnWeekdays(String cadence, String weekdays) {
    return '$cadence: $weekdays';
  }

  @override
  String recurrenceOnNthWeekday(
    String cadence,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'first': 'ersten',
      'second': 'zweiten',
      'third': 'dritten',
      'fourth': 'vierten',
      'fifth': 'fünften',
      'other': 'letzten',
    });
    return '$cadence am $_temp0 $weekday';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadence am letzten Tag';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Tage',
      one: 'Jeden Tag',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Wochen',
      one: 'Jede Woche',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Monate',
      one: 'Jeden Monat',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Jahre',
      one: 'Jedes Jahr',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => 'Hinzufügen & weiter';

  @override
  String captureAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge zum Posteingang hinzugefügt',
      one: '$count Eintrag zum Posteingang hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String get folderBackupChoose => 'Sicherungsordner auswählen';

  @override
  String get folderBackupSaving => 'Sicherung läuft…';

  @override
  String get folderBackupOff => 'Automatische Sicherungen sind aus.';

  @override
  String get folderBackupNever => 'Noch keine erfolgreiche Sicherung.';

  @override
  String folderBackupLastSuccess(String date) {
    return 'Letzte Sicherung: $date';
  }

  @override
  String get folderBackupFailed =>
      'Sicherung fehlgeschlagen. Ordnerzugriff und freien Speicher prüfen und erneut versuchen.';

  @override
  String get folderBackupHistoryWarning =>
      'Sicherung gespeichert, aber ältere Sicherungen konnten nicht entfernt werden.';

  @override
  String get folderBackupNow => 'Jetzt sichern';

  @override
  String get doViewToday => 'Heute';

  @override
  String get doViewNextActions => 'Nächste Schritte';

  @override
  String get todayPlanCardTitle => 'Plane deinen Tag';

  @override
  String get todayPlanCardBody =>
      'Wähle aus, worauf du dich heute konzentrierst. Das dauert etwa zwei Minuten.';

  @override
  String get todayPlanAction => 'Heute planen';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge von früher brauchen eine Entscheidung',
      one: '$count Eintrag von früher braucht eine Entscheidung',
    );
    return '$_temp0';
  }

  @override
  String get todayFocusHeader => 'Fokus';

  @override
  String todayDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heute erledigt',
      one: '$count heute erledigt',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return 'Schätzung: etwa $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ohne Schätzung',
      one: '$count ohne Schätzung',
    );
    return '$_temp0';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours Std.';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String durationHoursCompact(int hours) {
    return '$hours Std.';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String durationHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours Stunden',
      one: '$hours Stunde',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten',
      one: '$minutes Minute',
    );
    return '$_temp0';
  }

  @override
  String get todayEmptyTitle => 'Noch nichts im Fokus';

  @override
  String get todayEmptyMessage =>
      'Markiere nächste Schritte mit einem Stern, um dich heute darauf festzulegen, oder plane deinen Tag.';

  @override
  String get focusAddTooltip => 'Zu Heute hinzufügen';

  @override
  String get focusRemoveTooltip => 'Aus Heute entfernen';

  @override
  String focusAddItem(String title) {
    return '$title zu Heute hinzufügen';
  }

  @override
  String focusRemoveItem(String title) {
    return '$title aus Heute entfernen';
  }

  @override
  String get focusError =>
      'Heute konnte nicht aktualisiert werden. Versuche es erneut.';

  @override
  String get planTodayIntro =>
      'Markiere mit einem Stern, worauf du dich heute festlegst. Halte die Liste kurz – alles andere bleibt auf deinen Listen.';

  @override
  String get planSectionCarryOver => 'Von früher';

  @override
  String get planCarryOverHint =>
      'Einträge, die du nicht behältst, kehren auf ihre Listen zurück, sobald du deinen Tag startest.';

  @override
  String get planKeepAll => 'Alle behalten';

  @override
  String get planSectionCalendar => 'Kalender';

  @override
  String get planOnToday => 'Auf Heute';

  @override
  String get planSectionWaiting => 'Nachfassen bei Wartenden';

  @override
  String get planSectionAvailable => 'Ab heute verfügbar';

  @override
  String get planEmpty =>
      'Noch nichts zu planen. Bearbeite deinen Eingang, um nächste Schritte zu erstellen.';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count für heute im Fokus',
      one: '$count für heute im Fokus',
      zero: 'Noch nichts im Fokus',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => 'Tag starten';

  @override
  String get planDoneSnackbar => 'Der Tag ist geplant';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tag geplant · $count Einträge zurück auf ihren Listen',
      one: 'Tag geplant · $count Eintrag zurück auf seiner Liste',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError =>
      'Dein Plan konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get captureTipDates =>
      'Tipp: Füge @Kontext, #Projekt, +Tag oder ein englisches Datum wie „tomorrow“ hinzu.';

  @override
  String get captureTipSigils =>
      'Tipp: Füge @Kontext, #Projekt oder +Tag hinzu.';

  @override
  String startsOnDate(String date) {
    return 'Ab $date';
  }

  @override
  String dueOnDate(String date) {
    return 'Fällig $date';
  }

  @override
  String captureChipProject(String name) {
    return 'Projekt: $name';
  }

  @override
  String get captureKeepAsText => 'Als Text behalten';

  @override
  String get captureRecognized => 'Erkannte Angaben';

  @override
  String deferUseStartDate(String date) {
    return 'Ab $date beginnen';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return 'Seit $days+ Tagen keine Aktivität';
  }

  @override
  String get weeklyReviewMarkReviewed => 'Als geprüft markieren';

  @override
  String get weeklyReviewReviewed => 'Geprüft';

  @override
  String weeklyReviewLastReviewed(String date) {
    return 'Zuletzt geprüft am $date';
  }

  @override
  String get weeklyReviewNeverReviewed => 'Noch nicht geprüft';

  @override
  String get weeklyReviewLastFinishedToday => 'Zuletzt heute abgeschlossen';

  @override
  String get weeklyReviewLastFinishedYesterday =>
      'Zuletzt gestern abgeschlossen';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: '$days Tag',
    );
    return 'Zuletzt vor $_temp0 abgeschlossen';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return '$done von $total geprüft';
  }

  @override
  String get importFromApp => 'Aus anderer App importieren';

  @override
  String get importSourcePlainText => 'Klartext / TaskPaper';

  @override
  String get importHintTodoist =>
      'Projektmenü › Als Vorlage exportieren › CSV, oder ein Backup-ZIP aus Einstellungen › Backups.';

  @override
  String get importHintTickTick =>
      'Auf der TickTick-Website: Einstellungen › Konto › Backup & Import › Backup erstellen (CSV).';

  @override
  String get importHintNirvana =>
      'Exportiere deine Daten in der Nirvana-Web-App als CSV oder JSON.';

  @override
  String get importHintOmniFocus =>
      'Projekte auswählen, dann Bearbeiten › Als TaskPaper kopieren. Hier einfügen oder als Datei sichern.';

  @override
  String get importHintPlainText =>
      'Things: To-dos kopieren und hier einfügen, eine Aufgabe pro Zeile. Nur einfacher Text; Things-Datenbankexporte werden nicht unterstützt.';

  @override
  String get importChooseFile => 'Datei wählen';

  @override
  String get importPasteText => 'Text einfügen';

  @override
  String get importPasteTitle => 'Aufgaben einfügen';

  @override
  String get importPasteHint =>
      'Eine Aufgabe pro Zeile. Rücke Aufgaben unter einer Zeile mit „:“ am Ende ein, um ein Projekt zu bilden.';

  @override
  String get importPasteContinue => 'Vorschau';

  @override
  String get importPreviewNothingYet => 'Bisher wurde nichts hinzugefügt.';

  @override
  String get importPreviewProjects => 'Projekte';

  @override
  String get importProjectNew => 'Neu';

  @override
  String get importProjectExisting => 'Ergänzt bestehendes';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aktionen',
      one: '$count Aktion',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return 'Neu: $names';
  }

  @override
  String importContextsExisting(String names) {
    return 'Bereits vorhanden: $names';
  }

  @override
  String get importGoodToKnow => 'Gut zu wissen';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erledigte oder verworfene Aufgaben übersprungen',
      one: '$count erledigte oder verworfene Aufgabe übersprungen',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aktionen mit Fälligkeitsdatum kommen in den Kalender',
      one: '$count Aktion mit Fälligkeitsdatum kommt in den Kalender',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Daten waren unlesbar und stehen in den Notizen',
      one: '$count Datum war unlesbar und steht in den Notizen',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wiederholungsregeln stehen in den Notizen',
      one: '$count Wiederholungsregel steht in den Notizen',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Unteraufgaben werden eigene Aktionen',
      one: '$count Unteraufgabe wird eine eigene Aktion',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben vermerken ihren Abschnitt in den Notizen',
      one: '$count Aufgabe vermerkt ihren Abschnitt in den Notizen',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Aufgaben hatten Priorität, Markierung oder Zuständige, die nicht übernommen werden',
      one:
          '$count Aufgabe hatte Priorität, Markierung oder Zuständige, die nicht übernommen werden',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen ohne Titel übersprungen',
      one: '$count Zeile ohne Titel übersprungen',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'In $count Projekten mit sequenziellen und parallelen Abschnitten laufen jetzt alle Abschnitte der Reihe nach',
      one:
          'In $count Projekt mit sequenziellen und parallelen Abschnitten laufen jetzt alle Abschnitte der Reihe nach',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben hinzugefügt',
      one: '$count Aufgabe hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => 'Letzter Import';

  @override
  String get importUndoConfirmTitle => 'Diesen Import rückgängig machen?';

  @override
  String get importUndoHint =>
      'Beim Rückgängigmachen werden seit dem Import unveränderte Aufgaben entfernt. Bearbeitete Aufgaben bleiben erhalten.';

  @override
  String importUndoKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bearbeitete Aufgaben wurden beibehalten.',
      one: '$count bearbeitete Aufgabe wurde beibehalten.',
    );
    return '$_temp0';
  }

  @override
  String get importDoneBody =>
      'Doch anders entschieden? Rückgängig entfernt genau das, was dieser Import hinzugefügt hat – sonst nichts.';

  @override
  String get importPrioritiesTurnedOn =>
      'Aufgabenprioritäten sind jetzt aktiviert, damit die importierten Prioritäten sichtbar sind. Du kannst sie unter Mehr › Workflow ausschalten.';

  @override
  String get importUndo => 'Import rückgängig';

  @override
  String get importFinish => 'Fertig';

  @override
  String get importUndoneTitle => 'Import rückgängig gemacht';

  @override
  String get importUndoneBody =>
      'Alles, was dieser Import hinzugefügt hat, wurde entfernt.';

  @override
  String get importRemindersBlockedBody =>
      'Aktiviere Benachrichtigungen, um Erinnerungen für deine importierten Aufgaben zu erhalten.';

  @override
  String get importRemindersFailed =>
      'Einige Erinnerungen konnten noch nicht geplant werden. Sie werden beim nächsten Öffnen der App gesetzt.';

  @override
  String importErrorUnrecognized(String source) {
    return 'Das sieht nicht nach einem $source-Export aus. Prüfe die Schritte und versuche es erneut.';
  }

  @override
  String get importErrorNoTasks =>
      'Keine offenen Aufgaben zum Importieren gefunden.';

  @override
  String get importErrorUnreadable =>
      'Diese Datei kann nicht gelesen werden. Wähle einen Text-, CSV- oder ZIP-Export.';

  @override
  String get importErrorInvalidJson =>
      'Diese Mindwtr-Datei ist beschädigt oder unvollständig. Exportiere die Sicherung erneut und versuche es noch einmal.';

  @override
  String get importErrorEncrypted =>
      'Diese Mindwtr-Datei ist verschlüsselt, daher kann Trayzero sie nicht lesen. Wähle in Mindwtr Einstellungen → Daten → Sicherung exportieren (JSON), statt die Sync-Datei zu verwenden.';

  @override
  String get importErrorWrite =>
      'Der Import ist fehlgeschlagen. Es wurde nichts hinzugefügt.';

  @override
  String get importErrorUndo =>
      'Import konnte nicht rückgängig gemacht werden. Versuche es erneut.';

  @override
  String get tagsAndPeopleLabel => 'Tags & Personen';

  @override
  String get tagsEmptyMessage =>
      'Tags markieren Aufgaben über alle Listen hinweg. Markiere einen Tag als Person, um eine Agenda mit Gesprächspunkten zu führen. Tipp: Tippe beim Erfassen +tag.';

  @override
  String get newTag => 'Neuer Tag';

  @override
  String get editTag => 'Tag bearbeiten';

  @override
  String get tagPersonSwitch => 'Person';

  @override
  String get tagPersonSwitchHint => 'Führt eine Agenda mit Gesprächspunkten';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offene Aufgaben',
      one: '$count offene Aufgabe',
      zero: 'Keine offenen Aufgaben',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count offene Aufgaben nutzen ihn. Sie bleiben; nur der Tag wird entfernt.',
      one:
          '$count offene Aufgabe nutzt ihn. Sie bleibt; nur der Tag wird entfernt.',
      zero: 'Keine offene Aufgabe nutzt ihn.',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => 'Tags zusammenführen?';

  @override
  String tagMergeBody(String source, String target) {
    return '„$target“ gibt es schon. „$source“ damit zusammenführen?';
  }

  @override
  String get tagMergeAction => 'Zusammenführen';

  @override
  String get addTag => 'Tag hinzufügen';

  @override
  String get tagPickerHint => 'Tag suchen oder erstellen';

  @override
  String tagCreate(String name) {
    return '„$name“ erstellen';
  }

  @override
  String tagCreatePerson(String name) {
    return 'Person „$name“ erstellen';
  }

  @override
  String get tagsSection => 'Tags';

  @override
  String tagChipSemantics(String name) {
    return 'Tag: $name';
  }

  @override
  String personChipSemantics(String name) {
    return 'Person: $name';
  }

  @override
  String removeTagTooltip(String name) {
    return '$name entfernen';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Tags',
      one: '$count weiterer Tag',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => 'Tag';

  @override
  String get filterAnyTag => 'Beliebiger Tag';

  @override
  String get agendasTitle => 'Agenden';

  @override
  String agendasPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen',
      one: '$count Person',
    );
    return '$_temp0';
  }

  @override
  String agendaAddHint(String name) {
    return 'Etwas zum Besprechen mit $name hinzufügen';
  }

  @override
  String get agendaAddTooltip => 'Zur Agenda hinzufügen';

  @override
  String agendaEmpty(String name) {
    return 'Noch nichts mit $name zu besprechen.';
  }

  @override
  String get agendaNotFound => 'Diese Person gibt es nicht mehr.';

  @override
  String captureChipNewTag(String name) {
    return 'Neuer Tag: $name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › Tasks auswählen › JSON exportieren. Download entpacken und Tasks.json wählen. Listen bleiben in Notizen; erledigte Aufgaben kommen nach Erledigt.';

  @override
  String get importDuplicateWarning =>
      'Diese Eingabe wurde auf diesem Gerät bereits importiert. Ein erneuter Import erzeugt doppelte Aufgaben. Abbrechen, wenn du keine weitere Kopie möchtest.';

  @override
  String get importHintThings =>
      'Wähle main.sqlite oder eine ZIP des exportierten Things-3-Datenbankordners. iPhone/iPad: Einstellungen › Allgemein › Diagnose › Code eingeben › 491348 › Things-Datenbank senden. In Dateien sichern, .aar entpacken, Ordner als ZIP komprimieren. Mac: Things vor dem Kopieren beenden. Wiederholungen und Erinnerungen neu einrichten.';

  @override
  String importWarnDetailsInNotes(int count) {
    return 'Bei $count Aufgaben bleiben zusätzliche Details in den Notizen';
  }

  @override
  String get importWarnThingsRecurrence =>
      'Things-Wiederholungen werden nicht importiert. Vorlagen werden übersprungen; richte Wiederholungen für importierte Aufgaben neu ein.';

  @override
  String importWarnSourceReminders(int count) {
    return '$count Erinnerungseinstellungen der Quelle werden nicht importiert';
  }

  @override
  String get importAppleHint =>
      'Wähle Erinnerungslisten auf diesem Gerät. Nur offene Erinnerungen werden importiert.';

  @override
  String get importAppleChooseLists => 'Listen auswählen';

  @override
  String get importAppleReloadLists => 'Listen neu laden';

  @override
  String get importAppleNoLists =>
      'Auf diesem Gerät sind keine Erinnerungslisten verfügbar.';

  @override
  String get importAppleDenied =>
      'Der Zugriff auf Erinnerungen ist deaktiviert. Erlaube Trayzero den Zugriff in den iOS-Einstellungen und versuche es erneut.';

  @override
  String get importAppleUnavailable =>
      'Apple Erinnerungen konnten nicht gelesen werden. Versuche es erneut.';

  @override
  String get importAppleListsChanged =>
      'Eine ausgewählte Liste ist nicht mehr verfügbar. Lade die Listen neu und wähle erneut.';

  @override
  String get importAppleLimits =>
      'Deine Apple-Erinnerungen bleiben unverändert. Apple-Tags, Markierungen, Anhänge, Unteraufgabenstruktur, Prioritäten und ursprüngliche Hinweise werden nicht kopiert. Erneutes Importieren kann doppelte Aufgaben erzeugen.';

  @override
  String get importHintMicrosoftTodo =>
      'Melde dich an, um Listen und offene Aufgaben zu kopieren. Prüfe die Vorschau; erneutes Importieren kann Duplikate erzeugen.';

  @override
  String get importMicrosoftUnavailable =>
      'Der Import aus Microsoft To Do ist in dieser Version nicht verfügbar.';

  @override
  String get importMicrosoftSignInError =>
      'Die Microsoft-Anmeldung ist fehlgeschlagen oder abgelaufen. Bitte erneut anmelden.';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft hat den Zugriff auf deine Aufgaben verweigert. Prüfe die Kontoberechtigungen oder kontaktiere deine Organisation.';

  @override
  String get importMicrosoftNetworkError =>
      'Nicht alle Microsoft-Aufgaben konnten gelesen werden. Es wurde nichts importiert. Prüfe die Verbindung und versuche es erneut.';

  @override
  String importWarnSourceDetails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Aufgaben haben Anhänge, Erinnerungseinstellungen oder einen Status, die nicht importiert werden',
      one:
          '$count Aufgabe hat Anhänge, Erinnerungseinstellungen oder einen Status, die nicht importiert werden',
    );
    return '$_temp0';
  }

  @override
  String get moreGroupOrganize => 'Organisieren';

  @override
  String get moreGroupPreferences => 'Einstellungen';

  @override
  String get skipDelegationTitle => 'Delegieren beim Klären überspringen';

  @override
  String get skipDelegationDescription =>
      'Nach der Zwei-Minuten-Frage direkt zur Frage nach der Einzelaktion.';

  @override
  String get todaySettingTitle => 'Heute und Tagesplanung';

  @override
  String get todaySettingDescription =>
      'Fügt „Erledigen“ eine Heute-Ansicht hinzu: Markiere, worauf du dich konzentrierst, und plane jeden Morgen. Optional – GTD funktioniert auch ohne.';

  @override
  String get moreGroupData => 'Daten';

  @override
  String get moreGroupWorkflow => 'Arbeitsablauf';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erinnerungen an',
      one: '$count Erinnerung an',
      zero: 'Alle aus',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => 'An';

  @override
  String get moreOff => 'Aus';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => 'Erinnerungen sind blockiert';

  @override
  String get moreRemindersBlockedBody =>
      'Benachrichtigungen sind aus, daher können Erinnerungen dich nicht benachrichtigen.';

  @override
  String get moreBackupFailedTitle => 'Sicherung fehlgeschlagen';

  @override
  String get moreBackupFailedBody =>
      'Die automatische Sicherung konnte nicht gespeichert werden. Prüfe den Ordner und den freien Speicher.';

  @override
  String get moreFix => 'Beheben';

  @override
  String get moreBackupRestore => 'Sichern & Wiederherstellen';

  @override
  String get moreBackupSubtitleOff => 'Automatische Sicherung ist aus';

  @override
  String get moreBackupSubtitleFailed => 'Sicherung fehlgeschlagen';

  @override
  String get moreImportSources => 'Todoist, TickTick, OmniFocus und mehr';

  @override
  String get moreSupportTrailing => 'Optional';

  @override
  String get moreSupportTrailingSupporter => 'Unterstützer';

  @override
  String get moreAboutPrivacy => 'Info & Datenschutz';

  @override
  String get moreHowGtdWorks => 'So funktioniert GTD';

  @override
  String get moreNudgesGroup => 'Erinnerungen';

  @override
  String get moreTimingGroup => 'Zeitpunkt';

  @override
  String get moreLeadOff => 'Aus';

  @override
  String get moreLead10 => '10 Minuten vorher';

  @override
  String get moreLead30 => '30 Minuten vorher';

  @override
  String get moreLead60 => '1 Stunde vorher';

  @override
  String get moreLead1440 => '1 Tag vorher';

  @override
  String moreLeadOther(int minutes) {
    return '$minutes Minuten vorher';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0 wiederhergestellt.';
  }

  @override
  String get moreBackupEmpty =>
      'Diese Sicherung enthält keine Einträge zum Wiederherstellen.';

  @override
  String get moreCouldntOpenLink => 'Link konnte nicht geöffnet werden';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version (Build $build)';
  }

  @override
  String get supportBestValue => 'Bestes Angebot';

  @override
  String get importListIntro =>
      'Wähle, wo deine Aufgaben jetzt liegen. Du siehst eine Vorschau, bevor etwas hinzugefügt wird.';

  @override
  String get importGroupDirect => 'Direkt verbinden';

  @override
  String get importGroupFile => 'Aus einer Exportdatei';

  @override
  String get importGroupOther => 'Alles andere';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'CSV-Vorlage oder Backup-ZIP';

  @override
  String get importSubThings => 'Datenbank-ZIP oder main.sqlite';

  @override
  String get importSubTickTick => 'Backup-CSV';

  @override
  String importMindwtrRepeatedRows(int count) {
    return 'Übersprungene doppelte Zeilen in dieser Datei: $count.';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return 'Bereits importiert: $count. Diese Aufgaben werden übersprungen.';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Aufgaben',
      one: '$total Aufgabe',
    );
    return 'Zum Import: $imported von $_temp0';
  }

  @override
  String importArchivedTask(String title) {
    return '„$title“ ist archiviert und wird übersprungen.';
  }

  @override
  String importArchivedTasks(int count) {
    return '$count archivierte Aufgaben werden übersprungen';
  }

  @override
  String importCancelledTask(String title) {
    return '„$title“ wurde abgebrochen und wird übersprungen.';
  }

  @override
  String importCancelledTasks(int count) {
    return '$count abgebrochene Aufgaben werden übersprungen';
  }

  @override
  String importOneTimeTask(String title) {
    return '„$title“ wird als einmalige Aufgabe importiert.';
  }

  @override
  String importOneTimeTasks(int count) {
    return '$count Aufgaben werden ohne Wiederholung importiert';
  }

  @override
  String get importStepMindwtr =>
      'Öffne in Mindwtr Einstellungen → Daten → Sicherung exportieren (JSON). Der CSV-Export funktioniert ebenfalls.';

  @override
  String get importNoteMindwtr =>
      'Der erste Kontext wird zum Aufgabenkontext. Weitere Kontexte werden zu Tags.';

  @override
  String get importSubNirvana => 'CSV- oder JSON-Export';

  @override
  String get importSubOmniFocus => 'TaskPaper-Datei oder Einfügen';

  @override
  String get importSubPlainText => 'Liste einfügen, eine Aufgabe pro Zeile';

  @override
  String get importSubApple => 'Listen auf diesem Gerät wählen';

  @override
  String get importSubMicrosoft => 'Listen und offene Aufgaben';

  @override
  String get importChipOnDevice => 'Auf dem Gerät';

  @override
  String get importChipSignIn => 'Anmelden';

  @override
  String get importBackupFooter => 'Trayzero-Backup wiederherstellen?';

  @override
  String get importBackupFooterLink => 'Backup & Wiederherstellung';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => 'Code kopieren';

  @override
  String get importCodeCopied => 'Code kopiert';

  @override
  String get importConnect => 'Verbinden';

  @override
  String get importStepGoogleTasks1 =>
      'Öffne Google Takeout und wähle nur Tasks aus.';

  @override
  String get importStepGoogleTasks2 =>
      'Exportiere und lade die ZIP-Datei herunter, sobald Google dir eine E-Mail schickt.';

  @override
  String get importStepGoogleTasks3 =>
      'Wähle unten die ZIP-Datei aus. Entpacken ist nicht nötig.';

  @override
  String get importOpenTakeout => 'Google Takeout öffnen';

  @override
  String importOpenLinkFailed(String host) {
    return 'Die Seite konnte nicht geöffnet werden. Öffne $host im Browser.';
  }

  @override
  String get importSubSplendo => 'Über Google Tasks';

  @override
  String get importStepSplendo1 =>
      'Schalte in SplenDO die Synchronisierung mit Google Tasks ein und warte, bis sie fertig ist.';

  @override
  String get importNoteSplendo =>
      'Uhrzeiten und Wiederholungen werden möglicherweise nicht übernommen. Prüfe diese Aufgaben nach dem Import. Listen bleiben in den Notizen; erledigte Aufgaben landen in Erledigt.';

  @override
  String get importNoteGoogleTasks =>
      'Listen bleiben in den Notizen; erledigte Aufgaben landen in Erledigt.';

  @override
  String get importStepTodoist1 =>
      'Öffne ein Projektmenü und wähle „Als Vorlage exportieren“ (CSV).';

  @override
  String get importStepTodoist2 =>
      'Oder speichere ein Backup-ZIP unter Einstellungen › Backups.';

  @override
  String get importStepTodoist3 => 'Wähle unten die Datei aus.';

  @override
  String get importStepTickTick1 =>
      'Öffne auf der TickTick-Website Einstellungen › Konto.';

  @override
  String get importStepTickTick2 =>
      'Öffne Backup & Import und tippe auf Backup erstellen (CSV).';

  @override
  String get importStepTickTick3 => 'Wähle unten die CSV-Datei aus.';

  @override
  String get importStepNirvana1 =>
      'Exportiere deine Daten in der Nirvana-Web-App als CSV oder JSON.';

  @override
  String get importStepNirvana2 => 'Wähle unten die Datei aus.';

  @override
  String get importStepOmniFocus1 => 'Wähle in OmniFocus deine Projekte aus.';

  @override
  String get importStepOmniFocus2 =>
      'Wähle Bearbeiten › Als TaskPaper kopieren.';

  @override
  String get importStepOmniFocus3 =>
      'Füge den Text unten ein oder speichere ihn als Datei und wähle sie aus.';

  @override
  String get importStepPlainText1 =>
      'Kopiere deine Aufgaben aus einer beliebigen App, eine Aufgabe pro Zeile.';

  @override
  String get importStepPlainText2 =>
      'Tippe unten auf Text einfügen und füge sie ein.';

  @override
  String get importStepPlainText2Desktop =>
      'Klicke unten auf Text einfügen und füge sie ein.';

  @override
  String get importNotePlainText =>
      'Nur einfacher Textimport. Datenbank-Exporte anderer Apps werden nicht unterstützt.';

  @override
  String get importStepApple1 => 'Tippe unten auf Listen wählen.';

  @override
  String get importStepApple2 =>
      'Erlaube den Zugriff auf Erinnerungen, wenn du gefragt wirst.';

  @override
  String get importStepApple3 =>
      'Hake die Listen an, die du importieren möchtest.';

  @override
  String get importNoteApple =>
      'Nur offene Erinnerungen werden importiert. Deine Apple-Erinnerungen bleiben unverändert.';

  @override
  String get importStepMicrosoft1 =>
      'Tippe auf Verbinden und melde dich bei Microsoft an.';

  @override
  String get importStepMicrosoft2 =>
      'Trayzero kopiert deine Listen und offenen Aufgaben.';

  @override
  String get importStepMicrosoft3 =>
      'Prüfe die Vorschau, bevor du importierst.';

  @override
  String get importNoteMicrosoft =>
      'Erneutes Importieren kann Duplikate erzeugen.';

  @override
  String get importStepThingsIos1 =>
      'Öffne in Things Einstellungen › Allgemein › Diagnose › Code eingeben und gib ein:';

  @override
  String get importStepThingsIos2 =>
      'Tippe auf Things-Datenbank senden und sichere sie in Dateien.';

  @override
  String get importStepThingsIos3 =>
      'Entpacke in Dateien die .aar und komprimiere dann den Datenbankordner zu einer ZIP-Datei.';

  @override
  String get importStepThingsIos4 => 'Wähle unten dieses ZIP aus.';

  @override
  String get importStepThingsMac1 => 'Beende Things auf deinem Mac.';

  @override
  String get importStepThingsMac2 =>
      'Kopiere Things Database.thingsdatabase aus dem Things-Ordner und komprimiere die Kopie zu ZIP.';

  @override
  String get importStepThingsMac3 =>
      'Übertrage das ZIP (oder dessen main.sqlite) auf dieses Gerät und wähle es unten aus.';

  @override
  String get importNoteThings =>
      'Wiederholungen und Erinnerungen werden nicht übernommen. Lege sie nach dem Import neu an.';

  @override
  String get importReviewTitle => 'Import prüfen';

  @override
  String importFromSource(String source) {
    return 'Aus $source';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '$count Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben importieren',
      one: '$count Aufgabe importieren',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return '$newCount neu · $existingCount vorhanden';
  }

  @override
  String importShowAll(int count) {
    return 'Alle $count anzeigen';
  }

  @override
  String get importChooseTitle => 'Auswählen, was importiert wird';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Aufgaben ausgewählt',
      one: '$count Aufgabe ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben ausgelassen',
      one: '$count Aufgabe ausgelassen',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => 'Alle auswählen';

  @override
  String get importClearAll => 'Keine auswählen';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen von $total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$count von $total Aufgaben importieren',
      one: '$count von $total Aufgabe importieren',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => 'Nichts ausgewählt';

  @override
  String get importContextsAndTags => 'Kontexte & Tags';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hinweise',
      one: '$count Hinweis',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => 'Erinnerungen an';

  @override
  String get notificationStatusOnBody =>
      'Erinnerungen benachrichtigen dich auf diesem Gerät.';

  @override
  String get notificationStatusOffTitle => 'Erinnerungen aus';

  @override
  String get notificationStatusOffBody =>
      'Erinnerungen sind geplant, benachrichtigen dich aber erst, wenn du Benachrichtigungen erlaubst.';

  @override
  String get notificationStatusBlockedTitle => 'Erinnerungen blockiert';

  @override
  String get notificationStatusBlockedBody =>
      'Benachrichtigungen sind für Trayzero in den Systemeinstellungen ausgeschaltet. Erinnerungen benachrichtigen dich erst, wenn du sie dort wieder einschaltest.';

  @override
  String get notificationActionEnable => 'Benachrichtigungen aktivieren';

  @override
  String get notificationActionTurnOn => 'Aktivieren';

  @override
  String get notificationActionOpenSettings => 'Einstellungen öffnen';

  @override
  String get notificationPrimerTitle => 'Erinnerungen einschalten?';

  @override
  String get notificationPrimerBody =>
      'Trayzero erinnert dich an Fälligkeitstermine und deinen Wochenrückblick, indem es eine Benachrichtigung auf diesem Gerät anzeigt. Es wird nichts an einen Server gesendet – Erinnerungen werden lokal geplant.\n\nDein Gerät fragt jetzt um Erlaubnis, Benachrichtigungen anzuzeigen.';

  @override
  String get notificationPrimerNotNow => 'Nicht jetzt';

  @override
  String get notificationPrimerContinue => 'Weiter';

  @override
  String get notificationPromptFailed =>
      'Die Benachrichtigungsabfrage konnte nicht geöffnet werden.';

  @override
  String get notificationAlreadyOn => 'Erinnerungen sind bereits an.';

  @override
  String get notificationOpenedSettings =>
      'Systemeinstellungen geöffnet – schalte Benachrichtigungen für Trayzero ein.';

  @override
  String get notificationStayOff =>
      'Erinnerungen bleiben aus. Du kannst sie jederzeit unter Mehr → Erinnerungen aktivieren.';

  @override
  String get notificationNowOn => 'Erinnerungen sind an.';

  @override
  String get notificationBlocked =>
      'Benachrichtigungen sind für Trayzero blockiert.';

  @override
  String get exactAlarmSettingsFailed =>
      'Die Einstellungen für exakte Alarme konnten nicht geöffnet werden.';

  @override
  String get exactAlarmAlreadyOn =>
      'Präzises Erinnerungstiming ist bereits an.';

  @override
  String get exactAlarmNowOn => 'Präzises Erinnerungstiming ist an.';

  @override
  String get exactAlarmStaysOff =>
      'Präzises Erinnerungstiming bleibt aus. Kurzfristige Erinnerungen können sich verzögern.';

  @override
  String get attachmentRemoved => 'Anhang entfernt.';

  @override
  String get discardCaptureTitle => 'Diese Erfassung verwerfen?';

  @override
  String get discardCaptureBody => 'Der eingegebene Text geht verloren.';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get discard => 'Verwerfen';

  @override
  String get processFiledSnackbar => 'Abgelegt.';

  @override
  String get errorLoadTitle => 'Das konnte nicht geladen werden';

  @override
  String get errorLoadBody => 'Deine Daten sind sicher. Versuche es erneut.';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge zum Eingang hinzugefügt',
      one: '$count Eintrag zum Eingang hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => 'Nach Projekt filtern';

  @override
  String get projectStatusActive => 'Aktiv';

  @override
  String get projectStatusOnHold => 'Pausiert';

  @override
  String get projectStatusSomeday => 'Irgendwann';

  @override
  String get projectStatusDone => 'Erledigt';

  @override
  String get projectStatusDropped => 'Verworfen';

  @override
  String get projectChangeStatus => 'Status ändern';

  @override
  String get projectShare => 'Kopie teilen…';

  @override
  String get projectShareTitle => 'Kopie teilen';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offene Aktionen',
      one: '$count offene Aktion',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abschnitte',
      one: '$count Abschnitt',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => 'Notizen einschließen';

  @override
  String get projectShareIncludeCompleted => 'Abgeschlossene einschließen';

  @override
  String get projectShareCopyNote =>
      'Sendet eine Kopie. Spätere Änderungen werden nicht synchronisiert.';

  @override
  String get projectShareAction => 'Teilen';

  @override
  String get projectShareCopy => 'Text kopieren';

  @override
  String projectShareOpenLink(String link) {
    return 'In Trayzero öffnen: $link';
  }

  @override
  String get projectShareCopied =>
      'Kopiert. Füge den Text in eine beliebige Nachricht ein.';

  @override
  String get projectShareFailed =>
      'Teilen konnte nicht geöffnet werden. Nutze stattdessen „Text kopieren“.';

  @override
  String get importSharedProjectNotice =>
      'Dieser geteilte Text ist ein Trayzero-Projekt. Importiere ihn als Kopie oder behalte den Text als einen Eintrag im Posteingang.';

  @override
  String get importSharedAddToInbox => 'Als 1 Eintrag in den Posteingang';

  @override
  String get projectInactiveBanner =>
      'Die Aktionen dieses Projekts sind unter „Erledigen“ ausgeblendet, bis es wieder aktiv ist.';

  @override
  String get projectMakeActive => 'Aktivieren';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': 'Projekt ist wieder aktiv',
      'onHold': 'Projekt pausiert',
      'someday': 'Projekt nach „Irgendwann“ verschoben',
      'done': 'Projekt als erledigt markiert',
      'dropped': 'Projekt verworfen',
      'other': 'Projektstatus geändert',
    });
    return '$_temp0';
  }

  @override
  String get projectModePhases => 'Phasen';

  @override
  String projectPhaseProgress(int number, int total) {
    return 'Phase $number von $total';
  }

  @override
  String get projectPhasesHint =>
      'Schließe jeden Abschnitt vor dem nächsten ab. Aktionen ohne Abschnitt bleiben unabhängig.';

  @override
  String get projectAllAtOnce => 'Alle gleichzeitig';

  @override
  String get projectOneAtATime => 'Eine nach der anderen';

  @override
  String get projectModeParallel => 'Parallel';

  @override
  String get projectModeSequential => 'Nacheinander';

  @override
  String get projectSequentialHint =>
      'Nur der erste offene Schritt erscheint unter „Erledigen“. Ziehe, um die Reihenfolge zu ändern.';

  @override
  String get projectStepNext => 'Als Nächstes';

  @override
  String get projectStepQueued => 'Eingereiht';

  @override
  String get projectStepsSection => 'Schritte';

  @override
  String projectProgressDone(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String projectDueOn(String date) {
    return 'Fällig $date';
  }

  @override
  String get projectStepWaiting => 'Wartet';

  @override
  String get projectNextActionPrompt =>
      'Was ist der allernächste konkrete Schritt?';

  @override
  String get projectReferenceNote => 'Notiz';

  @override
  String get projectAddSection => 'Abschnitt hinzufügen';

  @override
  String get projectSectionNewTitle => 'Neuer Abschnitt';

  @override
  String get projectSectionRename => 'Umbenennen';

  @override
  String get projectSectionRenameTitle => 'Abschnitt umbenennen';

  @override
  String get projectSectionNameHint => 'Name des Abschnitts';

  @override
  String get projectSectionMoveUp => 'Nach oben';

  @override
  String get projectSectionMoveDown => 'Nach unten';

  @override
  String get projectSectionDelete => 'Abschnitt löschen';

  @override
  String projectSectionDeleted(String name) {
    return 'Abschnitt „$name“ gelöscht';
  }

  @override
  String projectSectionAddAction(String name) {
    return 'Aufgabe zu „$name“ hinzufügen';
  }

  @override
  String get projectSectionOptions => 'Abschnittsoptionen';

  @override
  String get projectSequentialSectionsHint =>
      'Jeder Abschnitt zeigt seinen ersten offenen Schritt unter „Erledigen“. Ziehe, um Reihenfolge oder Abschnitt zu ändern.';

  @override
  String get itemProjectSection => 'Abschnitt';

  @override
  String get itemProjectSectionNone => 'Kein Abschnitt';

  @override
  String get projectAwaitingTooltip =>
      'Wartet – in Bewegung durch Wartend- oder geplante Einträge';

  @override
  String get projectStalledTooltip =>
      'Festgefahren – kein nächster Schritt, kein Wartend- oder geplanter Eintrag';

  @override
  String get projectStalledBanner =>
      'Festgefahren – kein nächster Schritt, kein Wartend- oder geplanter Eintrag vorhanden. Füge einen nächsten Schritt hinzu, um das Projekt in Gang zu bringen.';

  @override
  String get projectAwaitingBanner =>
      'Dieses Projekt kommt nur durch Wartend- oder geplante Einträge voran. Füge eine Folgeaktion hinzu, damit es nicht ins Stocken gerät, wenn diese erledigt sind.';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nächste Schritte',
      one: '$count nächster Schritt',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wartend',
      one: '$count wartend',
    );
    return '$_temp0';
  }

  @override
  String projectsActiveCount(int count) {
    return '$count aktiv';
  }

  @override
  String get projectsFilterLabel => 'Projekte filtern';

  @override
  String get projectsFilterAll => 'Alle';

  @override
  String get projectsFilterNoNextAction => 'Ohne nächsten Schritt';

  @override
  String get projectsAllMovingTitle => 'Jedes aktive Projekt kommt voran';

  @override
  String get projectsAllMovingMessage =>
      'Jedes hat einen nächsten Schritt oder wartet auf etwas.';

  @override
  String get projectsShowAll => 'Alle Projekte anzeigen';

  @override
  String get projectRowNextActionHint => 'Was ist der nächste Schritt?';

  @override
  String projectAddNextActionFor(String project) {
    return 'Nächsten Schritt zu „$project“ hinzufügen';
  }

  @override
  String get projectEditorOr => 'Oder';

  @override
  String get projectPutOnHold => 'Pausieren';

  @override
  String get projectMarkDone => 'Als erledigt markieren';

  @override
  String get projectNextActionSaveHint =>
      'Speichern und zum nächsten Projekt ohne nächsten Schritt';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wartet auf $count Einträge',
      one: 'Wartet auf $count Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => 'Ein Schritt ist im Kalender eingeplant';

  @override
  String projectMoreSteps(int count) {
    return '$count weitere';
  }

  @override
  String get projectNextActionLater => 'Nächster Schritt beginnt später';

  @override
  String engageHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nächste Schritte werden durch deine Filter ausgeblendet',
      one: '$count nächster Schritt wird durch deine Filter ausgeblendet',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    return '$count durch Filter ausgeblendet';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eingereihte Projektschritte ausgeblendet',
      one: '$count eingereihter Projektschritt ausgeblendet',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return 'Erledigt. Als Nächstes: $title';
  }

  @override
  String get filterReset => 'Zurücksetzen';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast bereits $count Projekte.',
      one: 'Du hast bereits $count Projekt.',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable => 'Käufe sind derzeit nicht verfügbar.';

  @override
  String get purchaseErrProducts =>
      'Produkte konnten nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get purchaseErrOption => 'Diese Option ist derzeit nicht verfügbar.';

  @override
  String get purchaseErrNetwork =>
      'Netzwerkfehler. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get purchaseErrNotAllowed =>
      'Käufe sind auf diesem Gerät nicht erlaubt.';

  @override
  String get purchaseErrPending => 'Dein Kauf wartet auf Genehmigung.';

  @override
  String get purchaseErrAlreadyOwned =>
      'Du besitzt dies bereits – versuche „Käufe wiederherstellen“.';

  @override
  String get purchaseErrStore =>
      'Der Store hat Probleme. Bitte versuche es später erneut.';

  @override
  String get purchaseErrUnknown =>
      'Beim Kauf ist etwas schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get backupErrEmpty =>
      'Das Backup ist leer – es gibt nichts zu importieren.';

  @override
  String get backupErrInvalidJson =>
      'Das ist kein gültiges JSON. Achte darauf, eine vollständige, unveränderte Trayzero-Backup-Datei auszuwählen.';

  @override
  String get backupErrNotBackup => 'Diese Datei ist kein Trayzero-Backup.';

  @override
  String get backupErrNewerVersion =>
      'Dieses Backup wurde mit einer neueren Version der App erstellt. Aktualisiere Trayzero und versuche den Import dann erneut.';

  @override
  String get backupErrUnrecognized =>
      'Diese Datei sieht nicht wie ein Trayzero-Backup aus.';

  @override
  String get backupErrInvalidData =>
      'Dieses Backup enthält ungültige Daten und kann nicht importiert werden.';

  @override
  String get backupErrReminders =>
      'Deine Daten wurden wiederhergestellt, aber einige Erinnerungen konnten nicht aktualisiert werden. Wiederhole den Import, um sie zu aktualisieren.';

  @override
  String get backupErrRestoreFailed =>
      'Beim Wiederherstellen ist etwas schiefgelaufen. Deine vorhandenen Daten wurden durch diesen Versuch nicht verändert.';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Projekte',
      one: '$count Projekt',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kontexte',
      one: '$count Kontext',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bereiche',
      one: '$count Bereich',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Anhänge',
      one: '$count Anhang',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochenübersichten',
      one: '$count Wochenübersicht',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => 'Aus Sicherungsordner wiederherstellen';

  @override
  String get restoreFolderIntro =>
      'Wähle den Ordner, in dem Trayzero Sicherungen ablegt, z. B. einen Ordner von iCloud Drive, Google Drive oder Syncthing. Beim Wiederherstellen wird die Sicherung mit den Daten auf diesem Gerät zusammengeführt; nichts wird gelöscht.';

  @override
  String get restoreFolderChoose => 'Sicherungsordner auswählen';

  @override
  String get restoreFolderChange => 'Anderen Ordner auswählen';

  @override
  String restoreFolderFrom(String name) {
    return 'Ordner: $name';
  }

  @override
  String get restoreFolderEmpty =>
      'In diesem Ordner wurden keine Trayzero-Sicherungen gefunden.';

  @override
  String get restoreFolderFailed =>
      'Dieser Ordner konnte nicht geöffnet werden. Prüfe, ob er noch verfügbar ist, oder wähle ihn erneut aus.';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => 'Diese Datei kann nicht gelesen werden';

  @override
  String get restoreFolderReading => 'Wird gelesen…';

  @override
  String get onboardingRestoreAction => 'Trayzero-Sicherung wiederherstellen';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: '$days Tag',
    );
    return 'Seit $_temp0 keine neue Sicherung.';
  }

  @override
  String get folderBackupRepairHint =>
      'Wähle den Ordner erneut aus, wenn Sicherungen nicht mehr funktionieren.';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: '$days Tag',
    );
    return 'Seit $_temp0 keine neue Sicherung · zum Reparieren tippen';
  }

  @override
  String get backupPromptTitle => 'Aufgaben automatisch sichern';

  @override
  String get backupPromptBody =>
      'Du hast schon viel erfasst. Wähle einen Ordner in deiner eigenen Cloud oder Sync-App, und Trayzero legt dort die letzten 10 Sicherungen ab. Das ist eine Sicherung, keine Synchronisierung.';

  @override
  String get backupPromptAction => 'Ordner auswählen';

  @override
  String get backupPromptDismiss => 'Nein, danke';

  @override
  String backupCardHealthy(String date) {
    return 'Gesichert $date';
  }

  @override
  String get backupCardOffBody =>
      'Aktiviere es, um nach jeder Änderung eine Kopie in einem Ordner zu speichern.';

  @override
  String get backupCardTurnOn => 'Aktivieren';

  @override
  String get backupCardChooseAgain => 'Ordner erneut wählen';

  @override
  String get backupCardTryAgain => 'Erneut versuchen';

  @override
  String get backupGroupBackUp => 'Sichern';

  @override
  String get backupGroupRestore => 'Wiederherstellen';

  @override
  String get backupAutoTitle => 'Automatisch sichern';

  @override
  String get backupAutoSubtitle => 'Nach jeder Änderung';

  @override
  String get backupFolderTitle => 'Sicherungsordner';

  @override
  String get backupDesktopSave => 'Sicherung speichern…';

  @override
  String get backupDesktopSaveSubtitle =>
      'Daten mit einer Sicherungsdatei übertragen';

  @override
  String get backupDesktopOpen => 'Sicherung öffnen…';

  @override
  String get backupDesktopFootnote =>
      'Speichere eine Sicherung auf einem Gerät und öffne sie auf dem anderen, um deine Daten zu übertragen.';

  @override
  String get backupDesktopReading => 'Sicherung wird geöffnet…';

  @override
  String get backupDesktopSaving => 'Sicherung wird gespeichert…';

  @override
  String get backupDesktopSaved => 'Sicherung gespeichert.';

  @override
  String get backupDesktopOpenError =>
      'Die Sicherungsdatei konnte nicht gelesen werden. Prüfe, ob sie verfügbar ist, und versuche es erneut.';

  @override
  String get backupDesktopSaveError =>
      'Die Sicherungsdatei konnte nicht gespeichert werden. Versuche es erneut oder wähle einen anderen Speicherort.';

  @override
  String get backupDesktopNeverSaved => 'Noch nie gesichert';

  @override
  String get backupDesktopLastSavedToday => 'Zuletzt heute gesichert';

  @override
  String get backupDesktopLastSavedYesterday => 'Zuletzt gestern gesichert';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: '$days Tag',
    );
    return 'Zuletzt vor $_temp0 gesichert';
  }

  @override
  String get backupDesktopPromptTitle => 'Sichere deine Aufgaben';

  @override
  String get backupDesktopPromptBody =>
      'Deine Aufgaben sind nur auf diesem Computer gespeichert. Speichere eine Sicherungsdatei an einem sicheren Ort, etwa in einem Cloud-Ordner oder auf einem externen Laufwerk.';

  @override
  String get backupDesktopPromptDismiss => 'Nicht jetzt';

  @override
  String get backupExportTitle => 'Kopie exportieren';

  @override
  String get backupExportSubtitle => 'Eine Sicherungsdatei einmalig teilen';

  @override
  String get backupRestoreTitle => 'Sicherung wiederherstellen';

  @override
  String get backupRestoreRowSubtitle => 'Aus deinem Ordner oder einer Datei';

  @override
  String get backupRestoreSheetBody =>
      'Wähle, wo deine Sicherung liegt. Du siehst, was darin ist, bevor sich etwas ändert.';

  @override
  String get backupRestoreFromFolder => 'Aus Sicherungsordner';

  @override
  String get backupRestoreFromFolderHint =>
      'Empfohlen – gespeicherte Sicherung auswählen';

  @override
  String get backupRestoreFromFile => 'Aus einer Datei';

  @override
  String get backupRestoreFromFileHint => 'Eine Trayzero-Sicherung (.json)';

  @override
  String get backupRestorePaste => 'Sicherungstext einfügen';

  @override
  String get backupFootnote =>
      'Sicherung, keine Synchronisierung – deine Cloud oder Sync-App überträgt den Ordner zwischen Geräten.';

  @override
  String get backupCardJustNow => 'Gerade eben gesichert';

  @override
  String backupCardMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten',
      one: '$minutes Minute',
    );
    return 'Vor $_temp0 gesichert';
  }

  @override
  String backupCardHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours Stunden',
      one: '$hours Stunde',
    );
    return 'Vor $_temp0 gesichert';
  }

  @override
  String get backupCardYesterday => 'Gestern gesichert';

  @override
  String get backupHowItWorks => 'So funktioniert’s';

  @override
  String get backupHowTitle => 'So funktioniert die Sicherung';

  @override
  String get backupHowSaves =>
      'Nach Änderungen speichert Trayzero eine JSON-Kopie deiner Daten im gewählten Ordner und behält die letzten 10 Kopien.';

  @override
  String get backupHowSync =>
      'Deine Cloud oder Sync-App (z. B. iCloud Drive, Google Drive oder Syncthing) überträgt den Ordner auf deine anderen Geräte. Trayzero selbst lädt nichts hoch und synchronisiert nichts.';

  @override
  String get backupHowMove =>
      'Um auf ein anderes Gerät umzuziehen, wähle „Sicherung wiederherstellen“ und dann „Aus Sicherungsordner“.';

  @override
  String get microphoneAccessDenied =>
      'Der Mikrofonzugriff ist deaktiviert. Erlaube ihn in den Einstellungen, um eine Sprachnotiz aufzunehmen.';

  @override
  String get filterTimeEnergy => 'Zeit & Energie';

  @override
  String get clearDate => 'Datum löschen';

  @override
  String get reorderHandle => 'Zum Sortieren ziehen';

  @override
  String get todayReorderPriorityOff =>
      '„Höchste Priorität zuerst“ ist jetzt aus, damit deine Reihenfolge bleibt.';

  @override
  String get calendarConnectionTitle => 'Kalenderverbindung';

  @override
  String get calendarTogether => 'Deine Pläne an einem Ort.';

  @override
  String get calendarConnectionIntro =>
      'Sieh deine Trayzero-Termine zusammen mit deinen anderen Tagesplänen.';

  @override
  String get calendarConnect => 'Kalender verbinden';

  @override
  String get calendarScope =>
      'Nur geplante Einträge im Trayzero-Kalender werden veröffentlicht. Normale Aufgabenfristen bleiben in Trayzero.';

  @override
  String get calendarAutomatic => 'Automatische Updates';

  @override
  String get calendarAutomaticHelp =>
      'Aktualisiert beim Verwenden und erneuten Öffnen von Trayzero.';

  @override
  String get calendarPaused => 'Pausiert';

  @override
  String get calendarConnected => 'Verbunden';

  @override
  String get calendarNeedsAttention => 'Aktion erforderlich';

  @override
  String get calendarPauseHelp =>
      'Bestehende Kalenderereignisse bleiben erhalten. Änderungen warten, bis du Updates fortsetzt oder „Jetzt aktualisieren“ wählst.';

  @override
  String calendarLinkedCount(int count) {
    return '$count verknüpfte Ereignisse';
  }

  @override
  String calendarLastUpdated(String when) {
    return 'Zuletzt aktualisiert: $when';
  }

  @override
  String get calendarChangesWaiting => 'Änderungen warten auf Aktualisierung';

  @override
  String get calendarUpdateNow => 'Jetzt aktualisieren';

  @override
  String get calendarManage => 'Verbindung verwalten';

  @override
  String get calendarWorking => 'Kalenderverbindung wird aktualisiert…';

  @override
  String get calendarRestoreAccess => 'Zugriff wiederherstellen';

  @override
  String get calendarUpdateFailed =>
      'Einige Änderungen konnten nicht angewendet werden. Oben steht das letzte erfolgreiche Update. Versuche es erneut.';

  @override
  String get calendarRemovalPending => 'Entfernung ausstehend';

  @override
  String calendarRemoveFailed(int count) {
    return '$count Ereignisse konnten nicht entfernt werden. Automatische Updates sind gestoppt. Wiederhole die Entfernung oder trenne die Verbindung und behalte die übrigen Ereignisse.';
  }

  @override
  String get calendarSaveFailed =>
      'Diese Änderung konnte nicht gespeichert werden. Prüfe die Verbindungseinstellungen und versuche es erneut.';

  @override
  String get calendarNoWritable =>
      'Keine beschreibbaren Kalender verfügbar. Füge in den Kalendereinstellungen deines Geräts einen Kalender hinzu und versuche es erneut.';

  @override
  String get calendarChangeDestination => 'Ziel ändern';

  @override
  String get calendarChooseDestination => 'Kalender auswählen';

  @override
  String get calendarMoveHelp =>
      'Verknüpfte Ereignisse werden in den neuen Kalender verschoben. Andere Ereignisse bleiben unverändert. Die aktuelle Einstellung für automatische Updates bleibt erhalten.';

  @override
  String calendarSetupCount(int count) {
    return '$count geplante Einträge werden veröffentlicht. Vorhandene Verknüpfungen werden nach Möglichkeit wiederverwendet.';
  }

  @override
  String get calendarMoveEvents => 'Verknüpfte Ereignisse verschieben';

  @override
  String get calendarConnectAndAdd => 'Verbinden und Ereignisse hinzufügen';

  @override
  String get calendarDisconnect => 'Kalender trennen';

  @override
  String get calendarDisconnectQuestion => 'Kalenderverbindung trennen?';

  @override
  String get calendarDisconnectHelp =>
      'Wähle, was mit den verknüpften Kalenderereignissen geschieht. Deine Trayzero-Einträge und andere Kalenderereignisse bleiben erhalten.';

  @override
  String get calendarKeepEvents => 'Ereignisse im Kalender behalten';

  @override
  String get calendarKeepHelp =>
      'Updates stoppen und Ereignisse behalten. Beim erneuten Verbinden können die Verknüpfungen wiederverwendet werden.';

  @override
  String calendarRemoveEvents(int count) {
    return '$count verknüpfte Ereignisse entfernen';
  }

  @override
  String get calendarRemoveHelp =>
      'Nur Ereignisse dieser Verbindung entfernen. Fehlgeschlagene Entfernungen können wiederholt werden.';

  @override
  String get calendarHowItWorks => 'So funktionieren verknüpfte Ereignisse';

  @override
  String get calendarRules =>
      'Trayzero veröffentlicht geplante Kalendereinträge im gewählten Gerätekalender. Normale Aufgabenfristen sind ausgeschlossen.\n\nBearbeite Titel, Notizen, Zeiten und Wiederholungen in Trayzero. Updates können Änderungen aus deiner Kalender-App überschreiben. Ereignisse dauern derzeit eine Stunde.\n\nBeim Abschließen, Löschen oder Verschieben aus dem Kalender wird das verknüpfte Ereignis beim nächsten Update entfernt. Eine Wiederholungsserie wird auf den nächsten Termin gesetzt.\n\nPausieren behält Ereignisse und Verknüpfungen. Beim Trennen kannst du Ereignisse behalten oder entfernen. Trayzero-Einträge werden dabei nie gelöscht.\n\nEinträge mit „Nur hingehen“ behalten ihr Ereignis, nachdem sie stattgefunden haben.';

  @override
  String get calendarBringEvents => 'Ereignisse in Trayzero übernehmen';

  @override
  String get calendarImportCopies =>
      'Kopiere ausgewählte Ereignisse in deinen Eingang oder Kalender. Kopien übernehmen keine späteren Änderungen der Originale. Originale bleiben unverändert.';

  @override
  String get calendarChooseEvents => 'Ereignisse auswählen';

  @override
  String get calendarImportSource => 'Quellkalender auswählen';

  @override
  String get calendarImportDestination =>
      'Ausgewählte Ereignisse hinzufügen zu';

  @override
  String calendarAddSelected(int count) {
    return '$count Ereignisse hinzufügen';
  }

  @override
  String get calendarNoImportEvents =>
      'Keine neuen Ereignisse zum Importieren. Bereits hinzugefügte oder verknüpfte Ereignisse sind ausgeschlossen. Zeitraum: letzte 7 Tage und nächstes Jahr.';

  @override
  String get calendarImportFailed =>
      'Kalenderereignisse konnten nicht importiert werden. Prüfe den Kalenderzugriff und versuche es erneut.';

  @override
  String get calendarDeviceHelp =>
      'Verwendet den Gerätekalender. Kein Trayzero-Konto nötig. Geteilte Kalender können für andere Personen mit Zugriff sichtbar sein.';

  @override
  String planFollowUpOnDate(String date) {
    return 'Nachfassen am $date';
  }

  @override
  String planScheduledOnDate(String date) {
    return 'Geplant für $date';
  }

  @override
  String get rateTrayzero => 'Trayzero bewerten';

  @override
  String get sendFeedback => 'Feedback senden';

  @override
  String get feedbackEmailSubject => 'Trayzero-Feedback';

  @override
  String get referenceBrowse => 'Alle ansehen';

  @override
  String referenceBrowseCount(int count) {
    return 'Alle $count Referenzen ansehen';
  }

  @override
  String get referenceNewSection => 'Neuer Abschnitt';

  @override
  String get referenceFile => 'Abschnitt auswählen';

  @override
  String get referenceSectionLabel => 'Abschnitt';

  @override
  String get referenceAll => 'Alle Referenzen';

  @override
  String get referenceUnfiled => 'Nicht einsortiert';

  @override
  String get referenceLoadError => 'Referenzen konnten nicht geladen werden.';

  @override
  String backupReferenceSections(int count) {
    return 'Referenzabschnitte ($count)';
  }

  @override
  String get somedayNoSection => 'Kein Abschnitt';

  @override
  String get somedayMoveToSection => 'In Abschnitt verschieben';

  @override
  String get somedayMoveToSectionAction => 'In Abschnitt verschieben…';

  @override
  String get somedayOpenList => '„Irgendwann / Vielleicht“ öffnen';

  @override
  String somedaySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abschnitte',
      one: '$count Abschnitt',
    );
    return '$_temp0';
  }

  @override
  String somedayRemoveSectionBody(int count) {
    return 'Einträge, die danach in keinem Abschnitt sind: $count.';
  }

  @override
  String get somedaySectionLabel => 'Irgendwann-Abschnitt';

  @override
  String backupSomedaySections(int count) {
    return 'Irgendwann-Abschnitte ($count)';
  }

  @override
  String get prioritySection => 'Priorität';

  @override
  String get actionPriorities => 'Aktionsprioritäten verwenden';

  @override
  String get actionPrioritiesDescription =>
      'Beim Klären Prioritäten vergeben und nächste Schritte nach Wichtigkeit sortieren.';

  @override
  String get highestPriorityFirst => 'Höchste Priorität zuerst';

  @override
  String get usualOrder => 'Übliche Reihenfolge';

  @override
  String get priorityLow => 'Niedrig';

  @override
  String get priorityMedium => 'Mittel';

  @override
  String get priorityHigh => 'Hoch';

  @override
  String priorityLabel(String level) {
    return 'Priorität: $level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return 'Wie geht es weiter mit $project?';
  }

  @override
  String get nextStepPromptMessage =>
      'Das war der letzte offene Schritt in diesem Projekt. Lege den nächsten Schritt fest, damit es vorangeht.';

  @override
  String get nextStepPromptCompleteProject => 'Projekt abschließen';

  @override
  String get nextStepPromptNotNow => 'Nicht jetzt';

  @override
  String get projectAddReference => 'Referenz hinzufügen';

  @override
  String projectReferenceCount(int count) {
    return 'Referenz ($count)';
  }

  @override
  String projectShowAllReferences(int count) {
    return 'Alle $count Referenzen anzeigen';
  }

  @override
  String get projectShowFewerReferences => 'Weniger Referenzen anzeigen';

  @override
  String get projectRemoveReference => 'Aus Projekt entfernen';

  @override
  String get projectReferenceRemoved =>
      'Aus dem Projekt entfernt. Bleibt unter Referenz erhalten.';

  @override
  String get projectDeleteReference => 'Referenz löschen';

  @override
  String get projectDeleteReferenceTitle => 'Referenz löschen?';

  @override
  String get projectDeleteReferenceBody =>
      'Die Referenz und alle ihre Anhänge werden dauerhaft gelöscht.';

  @override
  String get trayzeroHelp => 'Trayzero-Hilfe';

  @override
  String get appointmentSwitch => 'Nur hingehen';

  @override
  String get appointmentSwitchHelp => 'Erledigt, sobald es vorbei ist';

  @override
  String get clarifyAppointmentDoor => 'Termin oder Veranstaltung zum Hingehen';

  @override
  String get clarifyAppointmentQuestion =>
      'Ist es ein Termin oder eine Veranstaltung zum Hingehen?';

  @override
  String get clarifyAppointment => 'Termin';

  @override
  String get calendarLengthOther => 'Andere';

  @override
  String get calendarLengthOtherTitle => 'Dauer in Minuten';

  @override
  String calendarLengthOtherError(int max) {
    return '1 bis $max Minuten eingeben';
  }

  @override
  String get allDaySwitch => 'Ganztägig';

  @override
  String get allDaySwitchHelp => 'Für einen Tag, nicht eine Uhrzeit';

  @override
  String get unscheduleTooltip => 'Aus dem Kalender nehmen';

  @override
  String get unscheduledSnackbar =>
      'Aus dem Kalender genommen. Jetzt unter Nächste Schritte.';

  @override
  String get calendarLengthHint =>
      'Legt auch die Dauer fest. Ohne Angabe 1 Stunde.';

  @override
  String get reviewCalendarLookBack => 'Letzte 7 Tage: etwas nachzufassen?';

  @override
  String get reviewCalendarAhead => 'Offen und demnächst';

  @override
  String get shareLinkBroken =>
      'Dieser Link zur geteilten Liste ist unvollständig oder erfordert eine neuere Version von Trayzero.';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge geplant oder fällig',
      one: '$count Eintrag geplant oder fällig',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere anzeigen',
      one: '$count weiteren anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => 'Weniger anzeigen';

  @override
  String get datePickerAddTime => 'Uhrzeit hinzufügen';

  @override
  String datePickerNoTimeHelp(String time) {
    return 'Ohne Uhrzeit wirst du um $time erinnert';
  }

  @override
  String get datePickerRemoveTime => 'Uhrzeit entfernen';

  @override
  String get projectSetupFirstActionHint =>
      'Füge den ersten nächsten Schritt hinzu. Jeder Schritt kann sein eigenes „Fällig bis“ haben.';

  @override
  String get syncTitle => 'Geräte synchronisieren';

  @override
  String get syncRowOn => 'An';

  @override
  String get syncNeedsAttention => 'Braucht Aufmerksamkeit';

  @override
  String get syncIntro =>
      'Halte Trayzero auf Handy, Tablet und Computer auf demselben Stand. Änderungen wandern über einen Ordner deiner Wahl, etwa einen, den Syncthing abgleicht, verschlüsselt, sodass nur deine Geräte sie lesen können. Nichts läuft über die Server von Trayzero.';

  @override
  String get syncDeviceNameLabel => 'Name dieses Geräts';

  @override
  String get syncChooseFolder => 'Sync-Ordner auswählen';

  @override
  String get syncChooseFolderHelp =>
      'Wähle zum Start einen leeren Ordner oder den Ordner, mit dem deine anderen Geräte bereits synchronisieren.';

  @override
  String get syncCreateTitle => 'Hier mit dem Sync starten?';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzero richtet „$folder“ für die Synchronisierung ein und legt die Listen dieses Geräts darin ab. Füge deine anderen Geräte hinzu, indem du dort denselben Ordner auswählst.';
  }

  @override
  String get syncCreateAction => 'Sync starten';

  @override
  String get syncKeySavePrompt =>
      'Der Sync ist aktiv. Bewahre deinen Sync-Schlüssel sicher auf: Damit kann ein Gerät beitreten, wenn kein anderes zur Hand ist.';

  @override
  String get syncJoinTitle => 'Deinen Geräten beitreten';

  @override
  String get syncJoinWaiting =>
      'Öffne Trayzero auf einem deiner anderen Geräte und gehe zu Mehr → Geräte synchronisieren. Dort wirst du gefragt, ob dieses Gerät hinein darf.';

  @override
  String get syncJoinCompareCode =>
      'Prüfe, ob dein anderes Gerät denselben Code zeigt, und bestätige dort.';

  @override
  String get syncJoinDeclined =>
      'Dein anderes Gerät hat abgelehnt. Du kannst es erneut versuchen.';

  @override
  String get syncJoined =>
      'Dieses Gerät synchronisiert jetzt mit deinen anderen.';

  @override
  String get syncJoinWithKey => 'Stattdessen Sync-Schlüssel verwenden';

  @override
  String get syncKeyFieldLabel => 'Sync-Schlüssel';

  @override
  String get syncKeyInvalid =>
      'Das ist kein Trayzero-Sync-Schlüssel. Prüfe ihn auf Tippfehler.';

  @override
  String get syncKeyWrong =>
      'Dieser Schlüssel öffnet den Sync in diesem Ordner nicht.';

  @override
  String get syncJoinAction => 'Beitreten';

  @override
  String get syncNewerFormat =>
      'Ein anderes Gerät nutzt ein neueres Trayzero. Aktualisiere zuerst Trayzero auf diesem Gerät.';

  @override
  String get syncSyncing => 'Synchronisiere…';

  @override
  String syncLastSynced(String time) {
    return 'Zuletzt synchronisiert: $time';
  }

  @override
  String get syncNotYet => 'Noch nicht synchronisiert';

  @override
  String get syncSyncedJustNow => 'Gerade eben synchronisiert';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return 'Vor $minutes Min. synchronisiert';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours Stunden',
      one: '$hours Stunde',
    );
    return 'Vor $_temp0 synchronisiert';
  }

  @override
  String get syncSidebarNeedsAttention => 'Sync braucht Aufmerksamkeit';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '„$device“ zuletzt am $date synchronisiert';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Geräte haben länger nicht synchronisiert',
      one: '$count Gerät hat länger nicht synchronisiert',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return 'Änderungen von „$device“ seit dem $date fehlen möglicherweise.';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Neuere Änderungen von $count Geräten fehlen möglicherweise.',
      one: 'Neuere Änderungen von $count Gerät fehlen möglicherweise.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get syncFolderLabel => 'Ordner';

  @override
  String get syncChooseFolderAgain => 'Ordner erneut auswählen';

  @override
  String get syncDevices => 'Geräte';

  @override
  String get syncThisDevice => 'Dieses Gerät';

  @override
  String syncLastSeen(String time) {
    return 'Zuletzt gesehen: $time';
  }

  @override
  String syncRequestTitle(String name) {
    return '„$name“ möchte beitreten';
  }

  @override
  String get syncRequestReview => 'Prüfen';

  @override
  String syncApproveTitle(String name) {
    return '„$name“ hereinlassen?';
  }

  @override
  String syncApproveWaiting(String name) {
    return 'Warte darauf, dass „$name“ seinen Code anzeigt…';
  }

  @override
  String syncApproveCompare(String name) {
    return 'Bestätige nur, wenn „$name“ denselben Code zeigt.';
  }

  @override
  String get syncApprove => 'Bestätigen';

  @override
  String get syncDecline => 'Ablehnen';

  @override
  String get syncApproveElsewhere =>
      'Eines deiner anderen Geräte hat bereits geantwortet.';

  @override
  String syncApproveWithdrawn(String name) {
    return '„$name“ hat die Anfrage zurückgezogen.';
  }

  @override
  String syncApproved(String name) {
    return '„$name“ kann jetzt synchronisieren.';
  }

  @override
  String get syncShowKey => 'Sync-Schlüssel anzeigen';

  @override
  String get syncKeyExplain =>
      'Mit diesem Schlüssel kann ein Gerät auch beitreten, wenn kein anderes zur Hand ist. Halte ihn privat: Wer ihn und den Ordner hat, kann deine Listen lesen.';

  @override
  String get syncCopyKey => 'Schlüssel kopieren';

  @override
  String get syncKeyCopied => 'Sync-Schlüssel kopiert';

  @override
  String get syncLeave => 'Sync auf diesem Gerät beenden';

  @override
  String get syncLeaveBody =>
      'Deine Listen bleiben auf diesem Gerät, und deine anderen Geräte synchronisieren weiter ohne es. Um wieder zu synchronisieren, tritt erneut bei.';

  @override
  String get syncLeaveAction => 'Sync beenden';

  @override
  String get syncReidentified =>
      'Dieses Gerät wurde aus einer Kopie wiederhergestellt und synchronisiert deshalb jetzt als neues Gerät.';

  @override
  String get syncIssueLocation =>
      'Trayzero erreicht den Sync-Ordner nicht. Er wurde möglicherweise verschoben oder der Zugriff wurde entfernt.';

  @override
  String get syncIssueMissingKey =>
      'Auf diesem Gerät fehlt der Sync-Schlüssel, zum Beispiel nach einer Wiederherstellung. Beende hier den Sync und tritt dann erneut bei.';

  @override
  String get syncIssueDifferentSpace =>
      'Der Ordner enthält jetzt einen anderen Sync. Wähle deinen Sync-Ordner erneut aus.';

  @override
  String get syncIssueDamaged =>
      'Eine Datei im Sync-Ordner kann noch nicht gelesen werden. Wird der Ordner gerade noch kopiert, löst sich das von selbst.';

  @override
  String get syncIssueFailed =>
      'Der letzte Sync wurde nicht abgeschlossen. Trayzero versucht es erneut.';

  @override
  String get syncActionFailed => 'Das hat nicht geklappt. Versuche es erneut.';

  @override
  String get syncWrongFolder => 'Dieser Ordner enthält einen anderen Sync.';

  @override
  String get syncDeviceNameAndroid => 'Android-Smartphone';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'Windows-PC';

  @override
  String get syncDeviceNameLinux => 'Linux-Computer';

  @override
  String get syncRenameTitle => 'Dieses Gerät umbenennen';

  @override
  String get syncKeyQrHint =>
      'Ein Gerät, das beitritt, kann diesen Code scannen, statt den Schlüssel einzutippen.';

  @override
  String get syncKeyQrLabel => 'QR-Code deines Sync-Schlüssels';

  @override
  String get syncScanKey => 'QR-Code scannen';

  @override
  String get syncScanTitle => 'Sync-Schlüssel scannen';

  @override
  String get syncScanHint =>
      'Richte die Kamera auf den QR-Code, den „Sync-Schlüssel anzeigen“ auf einem Gerät zeigt, das bereits synchronisiert.';

  @override
  String get syncScanNotKey =>
      'Dieser QR-Code ist kein Trayzero-Sync-Schlüssel.';

  @override
  String get syncScanDenied =>
      'Trayzero braucht Zugriff auf die Kamera, um den Code zu scannen. Erlaube ihn in den Einstellungen deines Geräts oder tippe den Schlüssel stattdessen ein.';

  @override
  String get syncScanUnavailable =>
      'Die Kamera ist nicht verfügbar. Tippe den Schlüssel stattdessen ein.';

  @override
  String get syncScanType => 'Schlüssel stattdessen eintippen';

  @override
  String get syncJoinHasData =>
      'Dieses Gerät hat bereits eigene Listen. Was soll mit ihnen geschehen, wenn es deinen anderen Geräten beitritt?';

  @override
  String get syncJoinMerge => 'Zusammenführen';

  @override
  String get syncJoinMergeHelp =>
      'Was hier ist, kommt zu den Listen deiner anderen Geräte dazu. Haben sie denselben Eintrag schon, bleibt ihre Version erhalten. Einträge, die du auf den Geräten getrennt angelegt hast, bleiben getrennt. Zuvor wird eine Sicherung gespeichert.';

  @override
  String get syncJoinReplace => 'Daten dieses Geräts ersetzen';

  @override
  String get syncJoinReplaceHelp =>
      'Löscht, was auf diesem Gerät ist, und verwendet stattdessen die Listen deiner anderen Geräte. Zuvor wird eine Sicherung gespeichert.';

  @override
  String get syncReplaceTitle => 'Daten dieses Geräts ersetzen?';

  @override
  String get syncReplaceBody =>
      'Alles in Trayzero auf diesem Gerät (Einträge, Projekte, Kontexte, Tags und Anhänge) wird gelöscht und durch die Listen deiner anderen Geräte ersetzt. Einstellungen, Erinnerungsvorgaben und Kalenderauswahl auf diesem Gerät bleiben erhalten.';

  @override
  String syncReplaceBackupFolder(String folder) {
    return 'Bevor etwas gelöscht wird, speichert Trayzero eine Sicherung dieses Geräts in deinem Sicherungsordner „$folder“.';
  }

  @override
  String get syncReplaceBackupShare =>
      'Bevor etwas gelöscht wird, öffnet Trayzero das Teilen-Menü, damit du eine Sicherung dieses Geräts an einem sicheren Ort speichern kannst. Wenn du es schließt, ohne zu speichern, bleibt alles unverändert.';

  @override
  String get syncReplaceBackupFile =>
      'Bevor etwas gelöscht wird, fragt Trayzero, wo die Sicherung dieses Geräts gespeichert werden soll. Wenn du abbrichst, bleibt alles unverändert.';

  @override
  String get syncReplaceAction => 'Sichern und ersetzen';

  @override
  String syncReplacedInFolder(String folder) {
    return 'Dieses Gerät hat jetzt die Listen deiner anderen Geräte. Die früheren Daten sind in deinem Sicherungsordner „$folder“ gesichert. Unter Mehr → Sichern & Wiederherstellen kannst du sie zurückholen.';
  }

  @override
  String get syncReplacedSaved =>
      'Dieses Gerät hat jetzt die Listen deiner anderen Geräte. Bewahre die soeben gespeicherte Sicherung auf: Unter Mehr → Sichern & Wiederherstellen holst du die früheren Daten zurück.';

  @override
  String get syncReplaceNothing =>
      'Deine anderen Geräte haben noch keine Listen synchronisiert, daher gibt es nichts, womit die Daten dieses Geräts ersetzt werden könnten. Lass zuerst eines davon synchronisieren oder wähle „Zusammenführen“.';

  @override
  String get syncReplaceNotReady =>
      'Deine anderen Geräte bereiten ihre Daten noch vor. Es wurde nichts geändert. Versuche es in ein paar Minuten erneut.';

  @override
  String get syncReplaceNoBackup =>
      'Die Sicherung wurde nicht gespeichert, daher wurde nichts geändert.';

  @override
  String get syncReplaceSavedTitle => 'Ist das Backup gesichert?';

  @override
  String get syncReplaceSavedBody =>
      'Das Teilen-Menü kann nicht sagen, ob die Datei behalten wurde. Beim Ersetzen werden die Daten dieses Geräts entfernt. Fahre nur fort, wenn du das Backup gesichert hast und es wieder öffnen kannst.';

  @override
  String get syncReplaceSavedNo => 'Nicht gesichert';

  @override
  String get syncReplaceSavedYes => 'Ja, es ist gesichert';

  @override
  String get syncReplaceChanged =>
      'Auf diesem Gerät wurde nach dem Backup etwas bearbeitet, deshalb wurde nichts geändert. Versuche es erneut, um ein neues Backup zu erstellen.';

  @override
  String syncSafetyBackupFolder(String folder) {
    return 'Die Sicherung kommt in deinen Sicherungsordner „$folder“.';
  }

  @override
  String get syncSafetyBackupShare =>
      'Trayzero öffnet das Teilen-Menü, damit du die Sicherung an einem sicheren Ort speichern kannst. Wenn du es schließt, ohne zu speichern, bleibt alles unverändert.';

  @override
  String get syncSafetyBackupStillGood =>
      'Die gerade gespeicherte Sicherung ist noch aktuell. Du brauchst keine weitere.';

  @override
  String get syncSafetyBackupFile =>
      'Trayzero fragt, wo die Sicherung gespeichert werden soll. Wenn du abbrichst, bleibt alles unverändert.';

  @override
  String get syncSafetyBackupSavedBody =>
      'Das Teilen-Menü kann nicht sagen, ob die Datei behalten wurde. Fahre nur fort, wenn du die Sicherung gespeichert hast und sie wieder öffnen kannst.';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Einträge von diesem Gerät sind jetzt auch in den Listen deiner anderen Geräte.',
      one:
          '$count Eintrag von diesem Gerät ist jetzt auch in den Listen deiner anderen Geräte.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Einträge hier waren auf deinen anderen Geräten anders und haben jetzt deren Version.',
      one:
          '$count Eintrag hier war auf deinen anderen Geräten anders und hat jetzt deren Version.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return 'Eine Sicherung von vor dem Beitritt liegt in deinem Sicherungsordner „$folder“. Unter Mehr → Sichern & Wiederherstellen kannst du sie zurückholen.';
  }

  @override
  String get syncMergeBackupSaved =>
      'Bewahre die Sicherung auf, die du vor dem Beitritt gespeichert hast: Unter Mehr → Sichern & Wiederherstellen kannst du sie zurückholen.';

  @override
  String get syncRestoreAllDevices =>
      'Die Synchronisierung ist an, daher wirkt diese Wiederherstellung auf allen synchronisierten Geräten: Die Version jedes Eintrags aus der Sicherung ersetzt ihre. Zuvor wird eine Sicherung dieses Geräts gespeichert.';

  @override
  String get syncSetupIntro =>
      'Halte deine Trayzero-Listen auf mehreren Geräten aktuell. Wähle, wie sich deine Geräte verbinden.';

  @override
  String get syncSharedFolder => 'Freigegebener Ordner';

  @override
  String get syncLanTitle => 'Lokales WLAN';

  @override
  String get syncBluetoothFallback => 'Bluetooth als Ausweichweg';

  @override
  String get syncBluetoothHostHelp =>
      'Bluetooth verwenden, wenn Geräte in der Nähe diesen Mac nicht über WLAN erreichen.';

  @override
  String get syncBluetoothHostFailed =>
      'Schalte Bluetooth ein und erlaube Trayzero in den Systemeinstellungen des Mac, dann versuche es erneut.';

  @override
  String get syncBluetoothPermissionHelp =>
      'Erlaube Trayzero den Bluetooth-Zugriff, um mit deinem Mac zu synchronisieren, oder verbinde beide Geräte mit demselben WLAN.';

  @override
  String get syncBluetoothOffHelp =>
      'Schalte Bluetooth auf beiden Geräten ein oder verbinde sie wieder mit demselben WLAN.';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero konnte die Identität dieses Mac nicht prüfen. Stelle sicher, dass du dich mit dem gekoppelten Mac verbindest.';

  @override
  String get syncBluetoothQrHelp =>
      'WLAN ist nicht verfügbar. Halte das Mobilgerät mit eingeschaltetem Bluetooth in der Nähe dieses Mac.';

  @override
  String get syncBluetoothRunning => 'Synchronisiere über Bluetooth';

  @override
  String get syncBluetoothSynced => 'Über Bluetooth synchronisiert';

  @override
  String get syncLanHost => 'Synchronisierung auf diesem Mac hosten';

  @override
  String get syncLanHostHelp => 'Kopple ein Mobilgerät im selben WLAN.';

  @override
  String get syncLanScan => 'Kopplungs-QR-Code scannen';

  @override
  String get syncLanScanHint =>
      'Scanne im selben WLAN den Kopplungscode, den Trayzero auf deinem Mac anzeigt.';

  @override
  String get syncLanScanInvalid =>
      'Dieser QR-Code ist kein WLAN-Kopplungscode für Trayzero.';

  @override
  String get syncLanCameraDenied =>
      'Erlaube Trayzero in den Systemeinstellungen den Kamerazugriff, um den Kopplungscode zu scannen.';

  @override
  String get syncLanCameraUnavailable =>
      'Trayzero konnte die Kamera nicht öffnen. Schließe andere Apps, die sie verwenden, und versuche es erneut.';

  @override
  String get syncLanPairDevice => 'Mobilgerät koppeln';

  @override
  String get syncLanQrHint =>
      'Scanne den Code mit der Android-Kamera oder WeChat. Du kannst auch in Trayzero „Geräte synchronisieren“ öffnen und auf „Mit einem Mac verbinden“ tippen.';

  @override
  String get syncLanQrLegacy => 'Code für ältere Trayzero-Versionen anzeigen';

  @override
  String get syncLanQrLegacyHint =>
      'Öffne auf iOS / Android in Trayzero „Geräte synchronisieren“ und tippe zum Scannen auf „Mit einem Mac verbinden“.';

  @override
  String get syncLanQrLabel => 'Trayzero-QR-Code für die WLAN-Kopplung';

  @override
  String get syncLanNewCode => 'Neuer Code';

  @override
  String get syncLanJoinTitle =>
      'Dem Synchronisierungsbereich des Macs beitreten?';

  @override
  String get syncLanJoinFailed =>
      'Die Verbindung zum Mac ist fehlgeschlagen. Lass Trayzero auf dem Mac geöffnet, prüfe, ob beide Geräte im selben WLAN sind, und versuche es mit einem neuen Kopplungscode.';

  @override
  String get syncLanHostStatus =>
      'Lass diesen Mac eingeschaltet und Trayzero geöffnet, während deine Geräte synchronisieren.';

  @override
  String get syncLanHostUnavailable =>
      'Die WLAN-Synchronisierung konnte auf diesem Mac nicht gestartet werden. Prüfe die Netzwerkverbindung und erlaube Trayzero in den Systemeinstellungen den Zugriff auf das lokale Netzwerk.';

  @override
  String get syncLanAccessRevoked =>
      'Dieses Android-Gerät hat keinen Zugriff mehr. Beende hier die Synchronisierung und scanne einen neuen Kopplungscode auf deinem Mac.';

  @override
  String get syncLanRetryWifi => 'WLAN erneut versuchen';

  @override
  String get syncLanReconnect => 'Mit QR-Code erneut verbinden';

  @override
  String get syncLanReconnectFailed =>
      'Die Verbindung konnte nicht wiederhergestellt werden. Verwende einen neuen Kopplungscode vom ursprünglich gekoppelten Mac und prüfe, ob beide Geräte im selben WLAN sind.';

  @override
  String get syncLanNoPeers => 'Noch keine Mobilgeräte gekoppelt';

  @override
  String syncLanRemove(String device) {
    return '„$device“ entfernen';
  }

  @override
  String get syncLanRemoveHelp =>
      'Dieses Gerät verliert den Zugriff auf die WLAN-Synchronisierung dieses Macs. Seine vorhandenen Listen bleiben erhalten.';

  @override
  String get syncLanStopHostingHelp =>
      'Mobilgeräte werden nicht mehr mit diesem Mac synchronisiert. Jedes Gerät behält seine vorhandenen Listen.';

  @override
  String get syncLanDevicesHeading => 'Mit deinen Mobilgeräten synchronisieren';

  @override
  String get syncLanMacHeading => 'Mit deinem Mac synchronisieren';

  @override
  String get syncLanConnectMac => 'Mit einem Mac verbinden';

  @override
  String get syncLanRequirements =>
      'Lass deinen Mac wach und Trayzero geöffnet. Nutze dasselbe WLAN oder bleib mit eingeschaltetem Bluetooth in der Nähe.';

  @override
  String get syncLanLinuxRequirements =>
      'Lass diesen Computer wach und Trayzero geöffnet. Nutze dasselbe WLAN oder lokale Netzwerk. Falls eine Firewall aktiv ist, gib den TCP-Port 43871 frei.';

  @override
  String get syncLanLinuxHostStatus =>
      'Lass diesen Computer eingeschaltet und Trayzero geöffnet, während deine Geräte synchronisieren.';

  @override
  String get syncLanLinuxHostUnavailable =>
      'Die WLAN-Synchronisierung konnte auf diesem Computer nicht gestartet werden. Prüfe die Netzwerkverbindung und versuche es erneut.';

  @override
  String get syncLanLinuxRemoveHelp =>
      'Dieses Gerät verliert den Zugriff auf die WLAN-Synchronisierung dieses Computers. Seine vorhandenen Listen bleiben erhalten.';

  @override
  String get syncLanPhoneSetupHint =>
      'Öffne auf deinem Mac Trayzero → Einstellungen → Daten → Geräte synchronisieren und wähle dann „Mobilgerät koppeln“ oder „Gerät hinzufügen“.';

  @override
  String get syncLanScanMac => 'Scanne den Code auf deinem Mac';

  @override
  String get syncLanScanWithDevice => 'Mit deinem Mobilgerät scannen';

  @override
  String get syncLanConnecting => 'Verbinde mit deinem Mac …';

  @override
  String get syncLanFirstSync => 'Erste Synchronisierung';

  @override
  String get syncLanFirstSyncHelp =>
      'Lass Trayzero geöffnet, während dein Mobilgerät und dein Mac ihre Listen austauschen.';

  @override
  String get syncLanMergeHelp =>
      'Die Listen beider Geräte bleiben erhalten und werden zusammen synchronisiert. Haben beide denselben Eintrag, bleibt die Version des anderen Geräts erhalten. Getrennt erstellte Einträge bleiben getrennt. Zuvor wird eine Sicherung dieses Geräts gespeichert.';

  @override
  String get syncMergeKeepsAwayChanges =>
      'Änderungen, die du hier gemacht hast, seit dieses Gerät nicht mehr synchronisiert, bleiben erhalten, wo sie neuer sind.';

  @override
  String get syncLanPairAndSync => 'Koppeln und synchronisieren';

  @override
  String get syncLanPairIssue => 'Keine Verbindung zum Mac möglich';

  @override
  String get syncLanScanAgain => 'Neuen Code scannen';

  @override
  String get syncLanOpenSettings => 'App-Einstellungen öffnen';

  @override
  String get syncLanCodeExpired => 'Kopplungscode abgelaufen';

  @override
  String get syncLanCodeExpiredHelp =>
      'Erneuere den Kopplungscode auf dem Mac und scanne dann hier den neuen.';

  @override
  String get syncLanHostExpiredHelp =>
      'Erneuere den Code, um deinem Mobilgerät eine neue Einladung zu geben.';

  @override
  String syncLanCodeCountdown(String time) {
    return 'Code läuft ab in $time';
  }

  @override
  String syncLanPeerPaired(String device) {
    return '„$device“ gekoppelt';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '„$device“ hat die erste Synchronisierung abgeschlossen';
  }

  @override
  String get syncLanPairMoreHelp =>
      'Du kannst dieses Fenster schließen oder ein weiteres Gerät hinzufügen.';

  @override
  String get syncProgressConnected => 'Verbunden';

  @override
  String get syncProgressSending => 'Deine Listen werden gesendet';

  @override
  String get syncProgressReceiving => 'Änderungen werden empfangen';

  @override
  String get syncProgressFiles => 'Anhänge';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aktualisierungen',
      one: '$count Aktualisierung',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '$count Datei',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      'Vom anderen Gerät kommt seit einer Weile nichts. Prüfe, ob Trayzero dort noch geöffnet und der Bildschirm an ist.';

  @override
  String syncProgressTook(String duration) {
    return 'Dauer: $duration';
  }

  @override
  String get syncProgressDoneTitle => 'Deine Listen sind synchron';

  @override
  String get syncLanAddDevice => 'Gerät hinzufügen';

  @override
  String get syncLanReady => 'Bereit zum Synchronisieren';

  @override
  String syncLanWaitingForMac(String device) {
    return 'Warten auf „$device“';
  }

  @override
  String syncLanSyncedWith(String device) {
    return 'Listen synchronisiert mit „$device“';
  }

  @override
  String get syncLanWaitingHelp =>
      'Lass deinen Mac wach und Trayzero geöffnet. Verbinde dich mit demselben WLAN oder bring beide Geräte mit eingeschaltetem Bluetooth näher zusammen.';

  @override
  String syncLanAccessTitle(String device) {
    return 'Zugriff erlauben, um mit „$device“ zu synchronisieren';
  }

  @override
  String get syncLanAccessTitleAny => 'Zugriff erlauben, um zu synchronisieren';

  @override
  String syncLanAccessHelp(String device) {
    return 'Android braucht deine Zustimmung, damit Trayzero „$device“ über WLAN erreichen kann.';
  }

  @override
  String get syncLanAccessHostHelp =>
      'Android braucht deine Zustimmung, damit deine anderen Geräte dieses hier über WLAN erreichen können.';

  @override
  String get syncLanAccessBlockedHelp =>
      'Schalte „Geräte in der Nähe“ für Trayzero in den Einstellungen ein.';

  @override
  String get syncLanAllowAccess => 'Zugriff erlauben';

  @override
  String get syncLanAccessHintMac =>
      'Android fragt gleich nach Geräten in der Nähe. Trayzero erreicht darüber deinen Mac im WLAN.';

  @override
  String get syncLanAccessHintDevice =>
      'Android fragt gleich nach Geräten in der Nähe. Trayzero erreicht darüber das andere Gerät im WLAN.';

  @override
  String get syncLanNeedsAccess => 'Zugriff nötig';

  @override
  String get syncLanNoWifiTitle => 'Zum Synchronisieren mit WLAN verbinden';

  @override
  String syncLanNoWifiHelp(String device) {
    return 'Nutze dasselbe WLAN wie „$device“. Die Synchronisierung startet von selbst, sobald du verbunden bist.';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      'Verbinde dich mit einem WLAN oder schalte den Hotspot dieses Geräts ein und verbinde deine anderen Geräte damit. Die Synchronisierung startet dann von selbst.';

  @override
  String get syncLanNoWifiHostStartHelp =>
      'Verbinde dich mit einem WLAN oder schalte den Hotspot dieses Geräts ein und verbinde das andere Gerät damit.';

  @override
  String get syncLanNoWifiPairHelp =>
      'Nutze dasselbe WLAN wie das Gerät, das den Code anzeigt.';

  @override
  String get syncLanOpenWifiSettings => 'WLAN-Einstellungen öffnen';

  @override
  String syncLanNotFound(String device) {
    return '„$device“ nicht gefunden';
  }

  @override
  String get syncLanNotFoundHelp =>
      'Öffne dort Trayzero und prüfe, ob das Gerät im selben WLAN ist. Dieses Gerät sucht weiter, solange Trayzero geöffnet ist.';

  @override
  String syncLanLookingFor(String device) {
    return 'Suche nach „$device“…';
  }

  @override
  String get syncLanTryAgain => 'Erneut versuchen';

  @override
  String get syncLanBluetoothAllowHelp =>
      'Du kannst auch den Bluetooth-Zugriff erlauben, um ohne WLAN zu synchronisieren.';

  @override
  String get syncLanBluetoothOffHelp =>
      'Du kannst auch Bluetooth auf beiden Geräten einschalten, um ohne WLAN zu synchronisieren.';

  @override
  String get syncLanOpenBluetoothSettings => 'Bluetooth-Einstellungen öffnen';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Dieses Handy wurde getrennt',
      'other': 'Dieses Gerät wurde getrennt',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Deine Listen sind weiterhin auf diesem Handy.',
      'other': 'Deine Listen sind weiterhin auf diesem Gerät.',
    });
    return 'Es wurde auf „$device“ entfernt. $_temp0';
  }

  @override
  String get syncLanWrongCodeTitle =>
      'Dieser Code stammt von einem anderen Gerät';

  @override
  String syncLanWrongCodeHelp(String device) {
    return 'Scanne den Code, der auf „$device“ angezeigt wird.';
  }

  @override
  String get syncLanScanSameAgain => 'Erneut scannen';

  @override
  String get syncLanChangesSaved =>
      'Deine Änderungen sind auf diesem Gerät gespeichert.';

  @override
  String get syncLanDisconnected => 'Verbindung zum Mac getrennt';

  @override
  String get syncLanPairAgain => 'Erneut koppeln';

  @override
  String get syncLanPairAgainHelp =>
      'Deine Listen bleiben auf diesem Gerät. Öffne die Einrichtung, um einen neuen Code von deinem Mac zu scannen.';

  @override
  String get syncLanReturnToSetup => 'Einrichtung öffnen';

  @override
  String syncLanManagePeer(String device) {
    return '„$device“ verwalten';
  }

  @override
  String get syncLanNoPeerReport => 'Noch keine Synchronisierungsbestätigung';

  @override
  String get syncSetUp => 'Einrichten';

  @override
  String get assistantsTitle => 'KI-Assistenten';

  @override
  String get assistantsRowOn => 'An';

  @override
  String get assistantsIntro =>
      'Lass Claude Code, Codex, Claude Desktop und andere KI-Apps auf diesem Computer deine Listen lesen, in deinen Eingang erfassen und, wenn du es erlaubst, Einträge ändern.';

  @override
  String get assistantsSwitch => 'KI-Assistenten verwenden';

  @override
  String get assistantsCardLocalTitle => 'Läuft auf diesem Computer';

  @override
  String get assistantsCardLocalBody =>
      'Assistenten verbinden sich hier mit Trayzero, nicht mit einem Server. Kein Trayzero-Konto, nichts wird an Trayzero gesendet.';

  @override
  String get assistantsCardProviderTitle =>
      'Der Anbieter deines Assistenten sieht, was er liest';

  @override
  String get assistantsCardProviderBody =>
      'Aufgaben, die ein Assistent liest, gehen an seinen KI-Dienst, etwa Anthropic oder OpenAI.';

  @override
  String get assistantsCardApproveTitle => 'Du gibst jede App frei';

  @override
  String get assistantsCardApproveBody =>
      'Jede App fragt einmal und bekommt ihre eigene Zugriffsstufe. Du kannst sie jederzeit trennen.';

  @override
  String get assistantsCanDoHeading => 'Was ein Assistent tun kann';

  @override
  String get assistantsCanRead => 'Lesen';

  @override
  String get assistantsCanReadBody =>
      'Eingang, nächste Schritte, Heute, Projekte, Warten auf, Irgendwann, Suche und eine Rückblick-Übersicht.';

  @override
  String get assistantsCanCapture => 'Erfassen';

  @override
  String get assistantsCanCaptureBody =>
      'Einträge in deinen Eingang legen, nirgendwo sonst hin. Klären tust du sie weiterhin selbst.';

  @override
  String get assistantsNever =>
      'Assistenten löschen nie etwas und sehen nie deine Sicherungen oder deinen Sync-Schlüssel.';

  @override
  String get assistantsUnavailable =>
      'KI-Assistenten lassen sich in diesem Build von Trayzero nicht einschalten.';

  @override
  String get assistantsReasonNotOfficial =>
      'Diese Kopie von Trayzero ist kein offizieller Build. Installiere den offiziellen, um KI-Assistenten zu verwenden.';

  @override
  String get assistantsReasonIncomplete =>
      'Ein Teil von Trayzero fehlt. Installiere Trayzero neu, um KI-Assistenten zu verwenden.';

  @override
  String get assistantsReasonMoveApp =>
      'Bewege Trayzero in den Ordner Programme und öffne es erneut, um KI-Assistenten zu verwenden.';

  @override
  String get assistantsReasonPathTooLong =>
      'Der Pfad zu deinem Benutzerordner ist zu lang für die lokale Verbindung, die KI-Assistenten nutzen.';

  @override
  String get assistantsReasonPackage =>
      'Andere Apps erreichen Trayzero nicht, wenn es als Flatpak, Snap oder AppImage installiert ist. Installiere das .deb-Paket, um KI-Assistenten zu verwenden.';

  @override
  String get assistantsNotOnThisDesktop =>
      'KI-Assistenten gibt es auf diesem Computer noch nicht.';

  @override
  String get assistantsStartFailed =>
      'Trayzero konnte nicht auf Assistenten warten. Schalte KI-Assistenten aus und wieder ein.';

  @override
  String get assistantsConnectHeading => 'Eine App verbinden';

  @override
  String get assistantsConnectIntro =>
      'Wähle die App, die du nutzt. Sie fragt Trayzero beim ersten Verbinden um Zugriff.';

  @override
  String get assistantsOtherApp => 'Andere App';

  @override
  String get assistantsStepRunInTerminal => 'Führe das im Terminal aus';

  @override
  String get assistantsStepAddConfig =>
      'Füge das zu den MCP-Einstellungen der App hinzu';

  @override
  String get assistantsHintClaudeCode =>
      '--scope user macht Trayzero in jedem Projekt verfügbar.';

  @override
  String get assistantsHintCodex =>
      'Funktioniert in der Codex CLI, der Codex-IDE-Erweiterung und der ChatGPT-Desktop-App, die diese Einstellungen gemeinsam nutzen.';

  @override
  String get assistantsHintClaudeDesktop =>
      'Öffne in Claude Desktop Einstellungen, Entwickler, Konfiguration bearbeiten. Füge das zu claude_desktop_config.json hinzu und starte Claude Desktop neu.';

  @override
  String get assistantsHintCursor => 'Füge das zu ~/.cursor/mcp.json hinzu.';

  @override
  String get assistantsHintOther =>
      'Jede App, die lokale MCP-Server ausführt. ChatGPT und Claude im Web und auf dem Handy können das nicht.';

  @override
  String get assistantsCopy => 'Kopieren';

  @override
  String get assistantsCopied => 'Kopiert';

  @override
  String get assistantsStepAsk => 'Frag ihn etwas';

  @override
  String get assistantsStepAskBody =>
      'Zum Beispiel: \"Was ist in meinem Trayzero-Eingang?\" oder \"Leg \'Reisepass verlängern\' in meinen Eingang.\"';

  @override
  String get assistantsStepApprove => 'Hier freigeben';

  @override
  String get assistantsStepApproveBody =>
      'Trayzero zeigt, welche App fragt, und lässt dich ihren Zugriff wählen.';

  @override
  String get assistantsNoHelper =>
      'Der Helfer trayzero-mcp fehlt in diesem Build, daher gibt es noch nichts zu kopieren.';

  @override
  String assistantsSetupAdd(String app) {
    return 'Trayzero zu $app hinzufügen';
  }

  @override
  String get assistantsInstallClaudeDesktop => 'In Claude Desktop installieren';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      'Wähle, wo die Einrichtungsdatei gespeichert wird. Claude Desktop öffnet sie dann und fragt, ob du sie installieren möchtest.';

  @override
  String get assistantsAddToCursor => 'Zu Cursor hinzufügen';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor öffnet sich und bittet dich um Bestätigung. Neuere Versionen von Cursor heißen Grok Build.';

  @override
  String assistantsSetupFinish(String app) {
    return '$app wird geöffnet. Bestätige dort, um abzuschließen.';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return '$app wurde auf diesem Computer nicht gefunden. Installiere die App und versuche es erneut oder richte sie von Hand ein.';
  }

  @override
  String get assistantsSetupNotSaved =>
      'Die Einrichtungsdatei konnte nicht gespeichert werden. Versuche einen anderen Ordner oder richte die App von Hand ein.';

  @override
  String get assistantsSetupNotOpened =>
      'Die Einrichtungsdatei ist gespeichert, aber Claude Desktop konnte sie nicht öffnen. Ziehe sie in den Einstellungen von Claude Desktop auf die Seite „Erweiterungen“ oder richte die App von Hand ein.';

  @override
  String get assistantsSetupByHand => 'Von Hand einrichten';

  @override
  String get assistantsSetupMoved =>
      'Wenn du Trayzero in einen anderen Ordner bewegst, richte deine Apps neu ein.';

  @override
  String get assistantsSetupHelp => 'Hilfe zur Einrichtung und Fehlerbehebung';

  @override
  String get assistantsConnectedHeading => 'Verbundene Apps';

  @override
  String get assistantsNoApps =>
      'Noch keine Apps. Jede App erscheint hier, sobald du sie erlaubst.';

  @override
  String get assistantsAccessRead => 'Nur lesen';

  @override
  String get assistantsAccessReadBody => 'Deine Listen sehen und durchsuchen.';

  @override
  String get assistantsAccessCapture => 'Lesen und erfassen';

  @override
  String get assistantsAccessCaptureBody =>
      'Außerdem Einträge in deinen Eingang legen. Empfohlen.';

  @override
  String get assistantsConnectedNow => 'Jetzt verbunden';

  @override
  String assistantsLastUsed(String when) {
    return 'Zuletzt genutzt: $when';
  }

  @override
  String get assistantsNeverUsed => 'Noch nicht genutzt';

  @override
  String get assistantsDisconnect => 'Trennen';

  @override
  String assistantsDisconnected(String app) {
    return '$app ist getrennt. Beim nächsten Verbinden fragt sie erneut.';
  }

  @override
  String assistantsAccessFor(String app) {
    return 'Zugriff für $app';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app möchte Trayzero nutzen';
  }

  @override
  String assistantsApproveFrom(String path) {
    return 'Gestartet von $path';
  }

  @override
  String get assistantsApproveQuestion => 'Was darf sie tun?';

  @override
  String get assistantsApproveWarning =>
      'Erlaube nur Apps, die du gerade eingerichtet hast. Eine unerwartete Anfrage kann von einem anderen Programm auf diesem Computer kommen.';

  @override
  String get assistantsAllow => 'Erlauben';

  @override
  String get assistantsDontAllow => 'Nicht erlauben';

  @override
  String get assistantsPhoneHeadline =>
      'Sprich mit Claude oder Codex über deine Listen';

  @override
  String get assistantsPhoneLead =>
      'Frag, was ansteht, oder erfasse Aufgaben aus einem Chat. KI-Apps verbinden sich auf deinem Computer mit Trayzero, und was sie hinzufügen, wird mit diesem Telefon synchronisiert.';

  @override
  String get assistantsPhoneStepsHeading => 'In drei Schritten eingerichtet';

  @override
  String get assistantsPhoneStepInstall =>
      'Installiere Trayzero auf deinem Computer';

  @override
  String get assistantsPhoneStepInstallBody =>
      'Mac oder Linux, als kostenlose Vorschau.';

  @override
  String get assistantsPhoneStepTurnOn => 'Schalte dort KI-Assistenten ein';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      'Öffne die Einstellungen, dann KI-Assistenten. Trayzero zeigt die Schritte für deine App.';

  @override
  String get assistantsPhoneStepSync => 'Mit diesem Telefon synchronisieren';

  @override
  String get assistantsPhoneStepSyncBody =>
      'Damit hier ankommt, was ein Assistent hinzufügt.';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return 'Synchronisiert mit $device';
  }

  @override
  String get assistantsPhoneSyncOn => 'Gerätesync ist an';

  @override
  String get assistantsPhoneSetUpSync => 'Sync einrichten';

  @override
  String get assistantsPhoneSendLink =>
      'Einrichtungslink an meinen Computer senden';

  @override
  String assistantsPhoneShareText(String url) {
    return 'KI-Assistenten für Trayzero einrichten: $url';
  }

  @override
  String get assistantsPhoneShareSubject =>
      'Trayzero: KI-Assistenten einrichten';

  @override
  String get assistantsPhoneOpenGuide => 'Anleitung öffnen';

  @override
  String get assistantsPhoneShareFailed =>
      'Der Link konnte nicht geteilt werden. Öffne stattdessen die Anleitung.';

  @override
  String get assistantsPhoneLabel =>
      'Einträge, die ein Assistent hinzugefügt hat, zeigen seinen Namen, bis du sie klärst.';

  @override
  String addedByLabel(String app) {
    return 'Hinzugefügt von $app';
  }

  @override
  String get assistantsAccessChange => 'Lesen und ändern';

  @override
  String get assistantsAccessChangeBody =>
      'Außerdem Einträge ändern und Projekte anlegen. Du prüfst jede Änderung vorher.';

  @override
  String get assistantsCanChange => 'Ändern';

  @override
  String get assistantsCanChangeBody =>
      'Einträge abschließen, verschieben, datieren und bearbeiten sowie Projekte anlegen, wenn du es erlaubst. Du prüfst jede Änderung vorher, solange du das nicht ausschaltest.';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app möchte $count Änderungen vornehmen',
      one: '$app möchte $count Änderung vornehmen',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app sagt';
  }

  @override
  String get assistantsReviewHint =>
      'Nichts ändert sich, bis du es anwendest. Ohne Antwort werden die Änderungen nach 2 Minuten abgelehnt.';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen anwenden',
      one: '$count Änderung anwenden',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => 'Alle ablehnen';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field: von $from zu $to';
  }

  @override
  String get assistantsReviewShowAll => 'Alles anzeigen';

  @override
  String get assistantsReviewShowLess => 'Weniger anzeigen';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen angewendet.',
      one: '$count Änderung angewendet.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen konnten nicht angewendet werden.',
      one: '$count Änderung konnte nicht angewendet werden.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Änderungen blieben bestehen: Du hast sie inzwischen bearbeitet.',
      one: '$count Änderung blieb bestehen: Du hast sie inzwischen bearbeitet.',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · genutzt von $apps';
  }

  @override
  String get assistantsMenuOpen => 'Trayzero öffnen';

  @override
  String get assistantsMenuQuit => 'Trayzero beenden';

  @override
  String get quickCaptureSettingsGroup => 'Von überall sammeln';

  @override
  String get showInMenuBar => 'In der Menüleiste anzeigen';

  @override
  String get showInMenuBarDescription =>
      'Über das Symbol in der Menüleiste sammeln. Nach dem Schließen des Fensters läuft Trayzero dort weiter.';

  @override
  String get captureShortcut => 'Kurzbefehl zum Sammeln';

  @override
  String captureShortcutDescription(String shortcut) {
    return '$shortcut öffnet das Sammelfeld in jeder App';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut wird von einer anderen App verwendet. Wähle einen anderen Kurzbefehl.';
  }

  @override
  String get changeCaptureShortcut => 'Kurzbefehl ändern …';

  @override
  String get recordShortcutTitle => 'Neuer Kurzbefehl zum Sammeln';

  @override
  String get recordShortcutBody =>
      'Drücke den neuen Kurzbefehl mit ⌘, ⌥ oder ⌃. Esc bricht ab.';

  @override
  String get useDefaultShortcut => 'Standard verwenden';

  @override
  String get quickCaptureAdded => 'Zum Posteingang hinzugefügt';

  @override
  String get openTrayzero => 'Trayzero öffnen';

  @override
  String get quitTrayzero => 'Trayzero beenden';

  @override
  String get batchSetContext => 'Kontext festlegen …';

  @override
  String get batchMoveToSomeday => 'Nach „Irgendwann / Vielleicht“ verschieben';

  @override
  String get batchMoveToNextActions => 'Zu „Nächste Schritte“ verschieben';

  @override
  String get batchClearSelection => 'Auswahl aufheben';

  @override
  String get batchDeleteConfirmBody =>
      'Sie kommen in den Papierkorb. Direkt danach kannst du das rückgängig machen.';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge aus ihren Projekten genommen.',
      one: '$count Eintrag aus dem Projekt genommen.',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kontext für $count Einträge festgelegt.',
      one: 'Kontext für $count Eintrag festgelegt.',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge aufgeschoben.',
      one: '$count Eintrag aufgeschoben.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge auf $date verschoben.',
      one: '$count Eintrag auf $date verschoben.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge auf $date verschoben. Uhrzeiten beibehalten.',
      one: '$count Eintrag auf $date verschoben. Uhrzeit beibehalten.',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aktionen für $count ausgewählte Einträge',
      one: 'Aktionen für $count ausgewählten Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => 'Nach Updates suchen …';

  @override
  String get menuFile => 'Ablage';

  @override
  String get menuEdit => 'Bearbeiten';

  @override
  String get menuView => 'Darstellung';

  @override
  String get menuGo => 'Gehe zu';

  @override
  String get menuWindow => 'Fenster';

  @override
  String get menuHelp => 'Hilfe';

  @override
  String get menuSpeech => 'Sprachausgabe';

  @override
  String get menuCloseWindow => 'Fenster schließen';

  @override
  String get menuRedo => 'Wiederholen';

  @override
  String get menuCut => 'Ausschneiden';

  @override
  String get menuCopy => 'Kopieren';

  @override
  String get menuPaste => 'Einsetzen';

  @override
  String get menuSelectAll => 'Alles auswählen';

  @override
  String get syncLanNearby => 'In der Nähe synchronisieren';

  @override
  String get syncLanNearbyHelp =>
      'Verbinde deine Handys oder einen Mac im selben WLAN. Lass Trayzero auf beiden Geräten geöffnet, während sie synchronisieren.';

  @override
  String get syncLanShowQr => 'QR-Code anzeigen';

  @override
  String get syncLanShowQrHelp =>
      'Beginne auf dem Handy, das du für die Synchronisierung geöffnet lässt.';

  @override
  String get syncLanScanQr => 'QR-Code scannen';

  @override
  String get syncLanUseSharedFolder => 'Geteilten Ordner verwenden';

  @override
  String get syncLanNearbyScanHint =>
      'Richte deine Kamera auf den Kopplungscode, den Trayzero auf dem anderen Gerät anzeigt.';

  @override
  String get syncLanNearbyConnecting => 'Verbinde mit dem anderen Gerät …';

  @override
  String get syncLanSavingBackup => 'Sicherung wird zuerst gespeichert …';

  @override
  String get syncLanNearbyConnectHelp =>
      'Lass Trayzero auf dem Gerät mit dem Code geöffnet.';

  @override
  String get syncLanNearbyFirstSyncHelp =>
      'Lass Trayzero auf beiden Geräten geöffnet, während sie ihre Listen austauschen.';

  @override
  String get syncLanNearbyExpiredHelp =>
      'Erneuere den Code auf dem Gerät, das ihn anzeigt, und scanne dann den neuen Code.';

  @override
  String get syncLanNearbyJoinFailed =>
      'Lass Trayzero auf dem Gerät mit dem Code geöffnet und prüfe, ob beide Geräte im selben WLAN sind. Erlaube bei Nachfrage den Zugriff auf das lokale Netzwerk und versuche es dann mit einem neuen Code.';

  @override
  String get syncLanNearbyPairIssue =>
      'Keine Verbindung zum anderen Gerät möglich';

  @override
  String get syncLanPhoneQrHint =>
      'Öffne auf dem anderen Handy Trayzero → Geräte synchronisieren und tippe auf „QR-Code scannen“. Lass Trayzero hier geöffnet, wann immer deine Geräte synchronisieren sollen.';

  @override
  String get syncLanMacQrHint =>
      'Öffne auf dem anderen Gerät Trayzero → Geräte synchronisieren und tippe dann auf „QR-Code scannen“ oder „Mit einem Mac verbinden“. Unter Android kannst du auch mit der Kamera scannen.';

  @override
  String get syncLanPhoneHostUnavailable =>
      'WLAN-Synchronisierung konnte auf diesem Handy nicht starten. Verbinde dich mit einem WLAN und erlaube Trayzero in den App-Einstellungen den Zugriff auf das lokale Netzwerk.';

  @override
  String get syncLanPhoneHostStatus =>
      'Lass Trayzero auf diesem Handy geöffnet, wann immer deine Geräte synchronisieren sollen.';

  @override
  String get syncLanOtherPhone => 'Handy mit dem Kopplungscode';

  @override
  String get syncLanPhoneRemoveHelp =>
      'Dieses Gerät synchronisiert nicht mehr über dieses Handy. Es behält die Listen, die es schon hat.';

  @override
  String get syncLanNearbyPairAgainHelp =>
      'Deine Listen bleiben auf diesem Gerät. Öffne die Einrichtung, um einen neuen Code von dem Gerät zu scannen, mit dem du synchronisieren willst.';

  @override
  String get syncLanNearbyStopHostingHelp =>
      'Andere Geräte synchronisieren nicht mehr über dieses Gerät. Jedes Gerät behält seine Listen.';

  @override
  String get syncLanNearbyReconnectFailed =>
      'Nutze einen neuen Kopplungscode von dem Gerät, mit dem du ursprünglich gekoppelt hast, und prüfe, ob beide Geräte im selben WLAN sind.';

  @override
  String get assistantsLimitsHeading => 'Grenzen für alle Apps';

  @override
  String get assistantsHiddenAreas => 'Verborgene Bereiche';

  @override
  String get assistantsHiddenAreasNone => 'Keine. KI-Apps sehen alle Bereiche.';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return 'Für KI-Apps verborgen: $areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => 'Du hast noch keine Bereiche.';

  @override
  String get assistantsHiddenAreasBody =>
      'In einem Bereich, den du hier ankreuzt, sehen KI-Apps nichts: keine Einträge, Projekte, Notizen oder Referenzen. Einträge und Projekte ohne Bereich bleiben sichtbar.';

  @override
  String assistantsHiddenAreaLost(String area) {
    return 'Der verborgene Bereich „$area“ wurde gelöscht oder ersetzt, daher hat sein Inhalt jetzt womöglich keinen Bereich. Damit er privat bleibt, sehen KI-Apps nichts, was keinen eigenen Bereich hat.';
  }

  @override
  String get assistantsHiddenAreaLostShow => 'Zeigen, was keinen Bereich hat';

  @override
  String get assistantsHiddenAreaDelete =>
      'Dieser Bereich ist für KI-Apps verborgen. Nach dem Löschen sehen sie nichts ohne eigenen Bereich, bis du das unter KI-Assistenten änderst.';

  @override
  String get assistantsAskFirst => 'Vor Änderungen fragen';

  @override
  String get assistantsAskFirstOn =>
      'Du prüfst Änderungen, bevor sie vorgenommen werden.';

  @override
  String assistantsAskFirstSome(String apps) {
    return 'Du prüfst Änderungen, bevor sie vorgenommen werden, außer die von $apps.';
  }

  @override
  String get assistantsAskFirstOff =>
      'Änderungen werden sofort vorgenommen. Unter „Letzte Aktivität“ kannst du sie rückgängig machen.';

  @override
  String get assistantsAskFirstNoApps =>
      'Du prüfst Änderungen, bevor sie vorgenommen werden. Zurzeit darf keine verbundene App Einträge ändern.';

  @override
  String assistantsAskFirstApp(String app) {
    return 'Vor Änderungen von $app fragen';
  }

  @override
  String get assistantsAskOffTitle => 'Änderungen ohne Nachfrage vornehmen?';

  @override
  String assistantsAskOffTitleApp(String app) {
    return '$app Änderungen ohne Nachfrage erlauben?';
  }

  @override
  String get assistantsAskOffBody =>
      'Einträge werden sofort geändert und Projekte sofort angelegt, ohne dass du es vorher siehst. Wenn der Assistent etwas falsch macht oder Anweisungen folgt, die in gelesenem Text versteckt sind, merkst du es erst danach. Alles steht unter „Letzte Aktivität“, wo du es 30 Tage lang rückgängig machen kannst. Löschen können KI-Apps weiterhin nichts, und eine App, die du später verbindest, fragt zuerst.';

  @override
  String get assistantsAskOffConfirm => 'Nicht fragen';

  @override
  String assistantsDontAskAgain(String app) {
    return 'Bei $app nicht mehr fragen';
  }

  @override
  String get assistantsDontAskAgainBody =>
      'Ab jetzt werden ihre Änderungen sofort vorgenommen, ohne dass du sie vorher siehst. Du kannst sie unter „Letzte Aktivität“ rückgängig machen und das Fragen unter KI-Assistenten wieder einschalten.';

  @override
  String get assistantsIncludeNotes => 'Notizen einbeziehen';

  @override
  String get assistantsIncludeNotesOn =>
      'KI-Apps können Notizen, Projektergebnisse und Namen von Anhängen lesen und durchsuchen.';

  @override
  String get assistantsIncludeNotesOff =>
      'KI-Apps bekommen Titel, Daten, Kontexte und Projekte, aber keine Notizen, Projektergebnisse oder Namen von Anhängen.';

  @override
  String assistantsApproveHidden(String areas) {
    return 'Diese verborgenen Bereiche sieht sie nicht: $areas.';
  }

  @override
  String get assistantsApproveNoneHidden =>
      'Es sind keine Bereiche verborgen. In den Einstellungen unter KI-Assistenten kannst du welche verbergen.';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app hat $count Änderungen vorgenommen.',
      one: '$app hat $count Änderung vorgenommen.',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => 'Letzte Aktivität';

  @override
  String get assistantsActivityBody =>
      'Was KI-Apps gelesen und geändert haben. Wird 30 Tage aufbewahrt, nur auf diesem Computer.';

  @override
  String get assistantsActivityEmpty => 'Noch nichts.';

  @override
  String get assistantsActivityAll => 'Gesamte Aktivität anzeigen';

  @override
  String get assistantsActivityClear => 'Aktivität löschen';

  @override
  String get assistantsActivityClearTitle => 'Aktivität löschen?';

  @override
  String get assistantsActivityClearBody =>
      'Damit wird die Liste geleert. Deine Einträge bleiben, wie sie sind, und Änderungen von KI-Apps lassen sich hier nicht mehr rückgängig machen.';

  @override
  String assistantsActivityRead(String list) {
    return 'Gelesen: $list';
  }

  @override
  String get assistantsActivityReviewSummary => 'Rückblick-Übersicht';

  @override
  String assistantsActivitySearch(String query) {
    return 'Gesucht nach „$query“';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Suchen',
      one: '$count Suche',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Projekte',
      one: '$count Projekt',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return '„$title“ erfasst';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge erfasst',
      one: '$count Eintrag erfasst',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return '„$title“ geändert';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen vorgenommen',
      one: '$count Änderung vorgenommen',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return 'Projekt „$title“ angelegt';
  }

  @override
  String assistantsActivityWanted(String title) {
    return 'Wollte „$title“ ändern';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wollte $count Änderungen vornehmen',
      one: 'Wollte $count Änderung vornehmen',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return 'Wollte das Projekt „$title“ anlegen';
  }

  @override
  String get assistantsActivityDeclined => 'Von dir abgelehnt';

  @override
  String get assistantsActivityTimedOut =>
      'Keine Antwort in der Zeit, nichts geändert';

  @override
  String get assistantsActivityWithdrawn =>
      'Vor deiner Antwort zurückgezogen, nichts geändert';

  @override
  String get assistantsActivityNotApplied => 'Konnte nicht angewendet werden';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return '$applied von $total angewendet';
  }

  @override
  String get assistantsActivityUndone => 'Rückgängig gemacht';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Teilweise rückgängig: $count blieben, inzwischen bearbeitet',
      one: 'Teilweise rückgängig: $count blieb, inzwischen bearbeitet',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal',
      one: '$count-mal',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return 'Rückgängig: $what';
  }

  @override
  String get assistantsActivityCantUndo =>
      'Das lässt sich nicht mehr rückgängig machen.';

  @override
  String get projectsFindHint => 'Projekt finden';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte',
      one: '$count Schritt',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => 'Zuletzt verwendet';

  @override
  String projectPickerCreateNamed(String name) {
    return 'Projekt „$name“ erstellen';
  }

  @override
  String get projectPickerNotActive => 'Nicht aktiv';

  @override
  String get projectPickerNotActiveHint =>
      'Aktiviere ein Projekt, um Einträge dorthin zu verschieben.';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Einträge, $start bis $end',
      one: '$count weiterer Eintrag, $start bis $end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge · $start–$end',
      one: '$count Eintrag · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => 'Im Kalender öffnen';

  @override
  String dayLineNotDone(String time) {
    return '$time · nicht erledigt';
  }

  @override
  String get doDueGroupTitle => 'Fällig';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count überfällig',
      one: '$count überfällig',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage überfällig',
      one: '$count Tag überfällig',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return 'Verpasst seit $date';
  }

  @override
  String get dueSinceYesterday => 'seit gestern';

  @override
  String dueSinceTime(String time) {
    return 'seit $time';
  }

  @override
  String get doPinnedNow => 'Jetzt';

  @override
  String doPinnedNowUntil(String time) {
    return 'Jetzt, bis $time';
  }

  @override
  String doPinnedNextIn(String duration) {
    return 'in $duration';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte',
      one: '$count Schritt',
      zero: 'Keine Schritte',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fällig',
      one: '$count fällig',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => 'Automatisch nach Updates suchen';

  @override
  String get updatesAutomaticSubtitle =>
      'Einmal am Tag fragt Trayzero bei trayzero.app nach der neuesten Version. Dabei wird nichts über dich oder deine Listen gesendet.';

  @override
  String get updatesCheckNow => 'Nach Updates suchen';

  @override
  String get updatesChecking => 'Wird geprüft …';

  @override
  String get updatesUpToDate => 'Trayzero ist auf dem neuesten Stand';

  @override
  String get updatesCheckFailed =>
      'Updates konnten nicht geprüft werden. Versuche es später erneut.';

  @override
  String updateAvailableTitle(String version) {
    return 'Trayzero $version ist verfügbar';
  }

  @override
  String get updateAvailableBody =>
      'Lade die neue Version herunter und öffne sie zum Installieren.';

  @override
  String get updateCriticalBody =>
      'Dieses Update behebt ein wichtiges Problem. Bitte installiere es bald.';

  @override
  String get updateDownload => 'Herunterladen';

  @override
  String get updateSkipVersion => 'Diese Version überspringen';

  @override
  String get updateLater => 'Später';

  @override
  String get updateReleaseNotes => 'Versionshinweise';

  @override
  String get filterContextAll => 'Alle';

  @override
  String get filterClearContext => 'Kontextfilter entfernen';

  @override
  String get filterArea => 'Bereich';

  @override
  String get filterAreaAll => 'Alle';

  @override
  String filterShownOfTotal(int shown, int total) {
    return '$shown von $total angezeigt';
  }

  @override
  String get filterAddedBy => 'Hinzugefügt von';

  @override
  String filterAddedByValue(String who) {
    return 'Hinzugefügt von: $who';
  }

  @override
  String get filterAddedByAnyone => 'Allen';

  @override
  String get filterAddedByMe => 'Mir';

  @override
  String get filterAddedByAssistants => 'Assistenten';

  @override
  String get filterShowAll => 'Alle anzeigen';

  @override
  String get filterNothingAddedByYou => 'Hier hast du nichts hinzugefügt';

  @override
  String get inboxSelectThese => 'Diese auswählen';

  @override
  String engageUpcomingStarts(String date) {
    return 'ab $date';
  }

  @override
  String get itemRowNoEstimate => 'Keine Zeitschätzung';

  @override
  String get projectsSortTooltip => 'Projekte sortieren';

  @override
  String projectsSortButton(String order) {
    return 'Sortieren: $order';
  }

  @override
  String get projectsSortName => 'Name';

  @override
  String get projectsSortRecent => 'Zuletzt geändert';

  @override
  String get checklistTitle => 'Checkliste';

  @override
  String checklistProgress(int done, int total) {
    return '$done von $total';
  }

  @override
  String get checklistAdd => 'Checkliste hinzufügen';

  @override
  String get checklistAddItem => 'Punkt hinzufügen';

  @override
  String get checklistNewItem => 'Neuer Punkt';

  @override
  String get checklistRemoveItem => 'Punkt entfernen';

  @override
  String get checklistItemRemoved => 'Punkt entfernt.';

  @override
  String get checklistUntickAll => 'Alle Häkchen entfernen';

  @override
  String get checklistDelete => 'Checkliste löschen';

  @override
  String get checklistDeleted => 'Checkliste gelöscht.';

  @override
  String get checklistTurnIntoProject => 'In Projekt umwandeln';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In ein Projekt mit $count Aktionen umgewandelt.',
      one: 'In ein Projekt mit $count Aktion umgewandelt.',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen in eine Checkliste umwandeln',
      one: '$count Zeile in eine Checkliste umwandeln',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone =>
      'Aus den Notizen in die Checkliste verschoben.';

  @override
  String get checklistAllTicked => 'Alles abgehakt.';

  @override
  String get checklistShow => 'Checkliste anzeigen';

  @override
  String get checklistHide => 'Checkliste ausblenden';
}
