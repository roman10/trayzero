// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get assistantsPlanPhase => 'Active phase';

  @override
  String get assistantsPlanLeaving => 'Leaving Next actions';

  @override
  String get assistantsPlanEntering => 'Joining Next actions';

  @override
  String get assistantsPlanEnd => 'end';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => 'Anuluj';

  @override
  String get save => 'Zapisz';

  @override
  String get delete => 'Usuń';

  @override
  String get add => 'Dodaj';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Dalej';

  @override
  String get back => 'Wróć';

  @override
  String get skip => 'Pomiń';

  @override
  String get done => 'Gotowe';

  @override
  String get undo => 'Cofnij';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get settings => 'Ustawienia';

  @override
  String get enable => 'Włącz';

  @override
  String get none => 'Żadne';

  @override
  String get notSet => 'Nie ustawiono';

  @override
  String get search => 'Szukaj';

  @override
  String get select => 'Wybierz';

  @override
  String get selectItemsHint => 'Tap the items to change';

  @override
  String get selectAll => 'Zaznacz wszystko';

  @override
  String get selectNone => 'Odznacz wszystko';

  @override
  String get inbox => 'Skrzynka';

  @override
  String get projects => 'Projekty';

  @override
  String get review => 'Przegląd';

  @override
  String get more => 'Więcej';

  @override
  String get navInbox => 'Skrzynka';

  @override
  String get navDo => 'Zrób';

  @override
  String get navProjects => 'Projekty';

  @override
  String get navReview => 'Przegląd';

  @override
  String get navMore => 'Więcej';

  @override
  String get capture => 'Przechwyć';

  @override
  String get clarify => 'Porządkuj';

  @override
  String get organize => 'Organizuj';

  @override
  String get reflect => 'Przeglądaj';

  @override
  String get engage => 'Działaj';

  @override
  String get nextAction => 'Do zrobienia';

  @override
  String get waitingFor => 'Oczekujące';

  @override
  String get someday => 'Kiedyś';

  @override
  String get somedayMaybe => 'Kiedyś / Może';

  @override
  String get reference => 'Materiały';

  @override
  String get calendar => 'Kalendarz';

  @override
  String get project => 'Projekt';

  @override
  String get completed => 'Ukończone';

  @override
  String get scheduled => 'Zaplanowane';

  @override
  String get needsClarifying => 'Do doprecyzowania';

  @override
  String get howGtdWorks => 'Jak działa GTD';

  @override
  String get whatIsGtd => 'Czym jest GTD?';

  @override
  String get onboardingPage1Title => 'Wyrzuć to z głowy';

  @override
  String get onboardingPage1Body =>
      'Wszystko, co zaprząta ci głowę - zadania, pomysły, zmartwienia - trafiają do Skrzynki. Celem jest oczyścić umysł, na planowanie przyjdzie czas.';

  @override
  String get onboardingPage2Title => 'Porządkuj, jedna rzecz na raz';

  @override
  String get onboardingPage2Body =>
      'Proces przetwarzania przeprowadza każdy wpis przez drzewo decyzyjne GTD: czy jest tu coś do zrobienia? Czy zajmuje mniej niż 2 minuty? Oddelegować? Projekt? Pojedyńcze zadanie?';

  @override
  String get onboardingPage3Title => 'Zrób, kiedy masz czas';

  @override
  String get onboardingPage3Body =>
      'Na karcie Działaj możesz filtrować zadania według kontekstu, energii i dostępnego czasu, żeby zawsze wiedzieć, co możesz teraz zrobić.';

  @override
  String get onboardingPage4Title => 'Przeglądaj żeby ufać systemowi';

  @override
  String get onboardingPage4Body =>
      'Tygodniowe Przeglądy utrzymują system aktualnym. Raz w tygodniu, przejdź przez wszystkie listy, opróżnij skrzynkę i sprawdź nadchodzące zadania.';

  @override
  String get onboardingSeedTitle => 'Wszystko gotowe';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return 'Dodaliśmy domyślne konteksty (@telefon, @komputer, @sprawunki, @dom, @biuro, @wszędzie, @oczekiwanie). Możesz je dodawać i edytować w $more → $contexts.';
  }

  @override
  String get onboardingSeedSampleLabel => 'Stwórz przykładowy projekt';

  @override
  String get onboardingSeedSampleSubtitle =>
      'Dodaje projekt oraz parę rzeczy na start , żeby aplikacja nie była pusta.';

  @override
  String get projectSectionActive => 'Aktywny';

  @override
  String get projectSectionUnfiled => 'Nie przypisano';

  @override
  String get projectSectionOnHold => 'Wstrzymany';

  @override
  String get projectSectionDropped => 'Porzucony';

  @override
  String get sampleProjectTitle => 'Wyciągnij jak najwięcej z GTD';

  @override
  String get sampleProjectOutcome =>
      'Codziennie opróżniaj skrzynkę i rób Tygodniowy Przegląd co Piątek.';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return 'Przeczytaj “$guide” w $more';
  }

  @override
  String get sampleItemEmptyEmail => 'Przenieś swoją skrzynkę mailową tutaj';

  @override
  String get sampleItemScheduleReview =>
      'Zaplanuj cotygodniowy Przegląd w Piątki';

  @override
  String get seedContextPhone => '@telefon';

  @override
  String get seedContextComputer => '@komputer';

  @override
  String get seedContextErrands => '@sprawunki';

  @override
  String get seedContextHome => '@dom';

  @override
  String get seedContextOffice => '@biuro';

  @override
  String get seedContextAnywhere => '@gdziekolwiek';

  @override
  String get seedContextWaiting => '@oczekujący';

  @override
  String get onboardingFinish => 'Zaczynamy';

  @override
  String get inboxEmptyTitle => 'Skrzynka jest pusta';

  @override
  String get inboxEmptyMessage =>
      'Nie ma nic do porządkowania. Użyj przycisku \"Przechwyć\" żeby zanotować cokolwiek, co zajmuje twoją uwagę - doprecyzujesz to później.';

  @override
  String get inboxEmptyMessageDesktop =>
      'Nie ma nic do precyzowania. Użyj przycisku \"Przechwyć\" żeby zanotować cokolwiek, co zajmuje twoją uwagę - ustawisz to później.';

  @override
  String get inboxEmptyAction => 'Przechwyć cokolwiek';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisów do doprecyzowania',
      many: '$count wpisów do doprecyzowania',
      few: '$count wpisy do doprecyzowania',
      one: '$count wpis do doprecyzowania',
      zero: 'Brak wpisów do precyzowania',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => 'Edytuj szczegóły';

  @override
  String get processInbox => 'Przejdź przez skrzynkę';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć $count wpisów?',
      many: 'Usunąć $count wpisów?',
      few: 'Usunąć $count wpisy?',
      one: 'Usunąć $count wpis?',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody =>
      'Ta akcja nieodwracalnie usunie wpisy oraz ich załączniki. Nie można tego cofnąć.';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count wpisów.',
      many: 'Usunięto $count wpisów.',
      few: 'Usunięto $count wpisy.',
      one: 'Usunięto $count wpis.',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ukończono $count zadań.',
      many: 'Ukończono $count zadań.',
      few: 'Ukończono $count zadania.',
      one: 'Ukończono $count zadanie.',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przypisano $count wpisów do projektu.',
      few: 'Przypisano $count wpisy do projektu.',
      one: 'Przypisano $count wpis do projektu.',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Przyporządkowano do projektu $count wpisów. Zostaną w skrzynce do doprecyzowania.',
      few:
          'Przyporządkowano do projektu $count wpisy. Zostaną w skrzynce do doprecyzowania.',
      one:
          'Przyporządkowano do projektu $count wpis. Zostaje w skrzynce do doprecyzowania.',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przeniesiono $count do $destination.',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return 'Wybrano $count';
  }

  @override
  String captureShowProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pokaż wszystkie $count projektów',
      many: 'Pokaż wszystkie $count projektów',
      few: 'Pokaż wszystkie $count projekty',
      one: 'Pokaż projekt',
    );
    return '$_temp0';
  }

  @override
  String get captureTitle => 'Wyrzuć z głowy';

  @override
  String get captureHint => 'Co zajmuje twoją uwagę?';

  @override
  String get captureToInbox => 'Złap myśl';

  @override
  String get captureNotesHint => 'Notatki (opcjonalne)';

  @override
  String get captureEmptyError => 'Napisz coś do przechwycenia';

  @override
  String get captureSubmit => 'Dodaj do skrzynki';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodaj $count wpisów do skrzynki',
      many: 'Dodaj $count wpisów do skrzynki',
      few: 'Dodaj $count wpisy do skrzynki',
      one: 'Dodaj wpis do skrzynki',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisów, jeden na każdą linijkę',
      many: '$count wpisów, jeden na każdą linijkę',
      few: '$count wpisy, jeden na każdą linijkę',
      one: '$count wpis',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => 'Połącz w jedno';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Podzielić według przecinków na $count części?',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => 'Podziel';

  @override
  String get captureNotesEachItem => 'Notatka zostanie dodana do każdego wpisu';

  @override
  String get dictate => 'Dyktuj';

  @override
  String get stopDictation => 'Przestań dyktować';

  @override
  String get dictationUnavailable =>
      'Dyktowanie jest niedostępne. Wciąż możesz napisać swój wpis';

  @override
  String get processTitle => 'Przejdź przez skrzynkę';

  @override
  String get processCompleteTitle => 'Skrzynka pusta!';

  @override
  String get processCompleteNoItems => 'Nie ma nic do precyzowania.';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return 'Zapisano $filed, wykonano $doneNow w mniej niż 2 minuty, i usunięto $trashed. Dobra robota.';
  }

  @override
  String processStepCounter(int step, int total) {
    return 'Krok $step. z $total';
  }

  @override
  String processItemsRemaining(int count) {
    return 'Pozostało: $count';
  }

  @override
  String get previousStepTooltip => 'Poprzedni krok';

  @override
  String get skipItemTooltip => 'Pomiń';

  @override
  String get actionableQuestion => 'Czy to jest wykonalne?';

  @override
  String get actionableYes => 'Tak - jest coś do zrobienia';

  @override
  String get thirdTab => 'Trzecia zakładka';

  @override
  String get referenceInReview => 'Materiały są dostępne w zakładce Przegląd.';

  @override
  String get projectsInMore => 'Projekty są dostępne w zakładce Więcej.';

  @override
  String get referenceRename => 'Zmień nazwę sekcji';

  @override
  String get referenceRemove => 'Usuń sekcję';

  @override
  String referenceRemoveTitle(String name) {
    return 'Usunąć \"$name\"?';
  }

  @override
  String referenceRemoveBody(int count) {
    return 'Odnośniki, które wrócą do Nieprzypisanych: $count.';
  }

  @override
  String get referenceNameTaken => 'Sekcja o tej nazwie już istnieje.';

  @override
  String get referenceFindSection => 'Znajdź sekcję';

  @override
  String get referenceSearchHint => 'Przeszukaj sekcje, wpisy, notatki';

  @override
  String referenceCreateNamed(String name) {
    return 'Utwórz \"$name\"';
  }

  @override
  String get referenceNewSectionAction => 'Nowa sekcja…';

  @override
  String get actionableReference => 'Nie - zapisz jako odnośnik';

  @override
  String get actionableSomeday => 'Nie - kiedyś / może';

  @override
  String get actionableTrash => 'Usuń';

  @override
  String get twoMinQuestion => 'Czy to zajmie mniej niż 2 minuty?';

  @override
  String get twoMinYes => 'Tak - zrobię to teraz';

  @override
  String get delegateQuestion => 'Czy ktoś inny może to zrobić?';

  @override
  String get waitingOnPromptTitle => 'Na kogo czekasz?';

  @override
  String get waitingOnPromptHint => 'Imię lub nazwa';

  @override
  String get recurrencePrompt => 'Powtarza się?';

  @override
  String get recurrenceOff => 'Nie powtarza się';

  @override
  String get capturedLabel => 'ZE SKRZYNKI';

  @override
  String get processEditCaptured => 'Edytuj tytuł oraz notatki';

  @override
  String get clarifyNotActionable => 'Niewykonalne';

  @override
  String get clarifyActionableLadder =>
      'Wykonalne: pierwsze pytanie, na które odpowiadasz: tak';

  @override
  String get clarifyMultiStepQuestion =>
      'Czy to wymaga więcej niż jednego kroku?';

  @override
  String get clarifyDayQuestion => 'Czy to jest związane z konkretnym dniem?';

  @override
  String get clarifyDoItNow => 'Zrób to teraz';

  @override
  String get clarifyKeepAsReference => 'Zapisz jako odnośnik';

  @override
  String get clarifyFileWaiting => 'Przenieś do sekcji: Oczekujące';

  @override
  String clarifyCapturedOn(String date) {
    return 'Przechwycono $date';
  }

  @override
  String get clarifyMoveHint => 'Pomiń do następnego wpisu';

  @override
  String get listKeysMoveHint => 'Move';

  @override
  String get showKeyHints => 'Show key hints';

  @override
  String get hideKeyHints => 'Hide key hints';

  @override
  String get keySpace => 'Space';

  @override
  String get engageTitle => 'Do zrobienia';

  @override
  String engageUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nadchodzącego działania',
      many: '$count nadchodzących działań',
      few: '$count nadchodzące działania',
      one: '$count nadchodzące działanie',
    );
    return '$_temp0';
  }

  @override
  String engageNextAvailable(String date) {
    return 'Dostępne od $date.';
  }

  @override
  String get engageViewUpcoming => 'Zobacz nadchodzące działania';

  @override
  String get engageUpcomingTitle => 'Nadchodzące działania';

  @override
  String get engageEmptyTitle => 'Brak następnych działań';

  @override
  String get engageEmptyMessage =>
      'Zapisz coś lub przetwórz Skrzynkę, aby uzupełnić listę następnych działań.';

  @override
  String get engageInlineEmpty =>
      'Brak następnych działań. Zapisz coś lub przetwórz Skrzynkę.';

  @override
  String get engageOpenInbox => 'Otwórz Skrzynkę';

  @override
  String get engageNoMatchTitle => 'Brak wyników';

  @override
  String get hardLandscape => 'Kalendarz';

  @override
  String get hardLandscapeSubtitle => 'na dziś i zaległe';

  @override
  String get filterAllContexts => 'Wszystkie konteksty';

  @override
  String get filterNoContext => 'Bez kontekstu';

  @override
  String get filterAnyTime => 'Dowolny czas';

  @override
  String get filterUnder5m => '< 5 min';

  @override
  String get filterUnder15m => '< 15 min';

  @override
  String get filterUnder30m => '< 30 min';

  @override
  String get filterUnder1h => '< 1 godz.';

  @override
  String get filterAnyEnergy => 'Dowolny poziom energii';

  @override
  String get filterTime => 'Time';

  @override
  String get filterTimeAny => 'Any';

  @override
  String get filterEnergyAny => 'Any';

  @override
  String get dayLineLabel => 'Today\'s calendar';

  @override
  String dayLineFitButton(String duration, String title) {
    return '$duration until $title. Show what fits';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '$duration until $title';
  }

  @override
  String dayLineFitActive(String duration) {
    return 'Showing what fits in $duration';
  }

  @override
  String dayLineNow(String time) {
    return 'Now, $time';
  }

  @override
  String get energyLow => 'Niska';

  @override
  String get energyMedium => 'Średnia';

  @override
  String get energyHigh => 'Wysoka';

  @override
  String get projectsTitle => 'Projekty';

  @override
  String get newProject => 'Nowy projekt';

  @override
  String get organizeLooseActionsTooltip =>
      'Uporządkuj nieprzypisane działania';

  @override
  String get projectsEmptyTitle => 'Brak projektów';

  @override
  String get projectsEmptyMessage =>
      'Projekt to rezultat wymagający więcej niż jednego działania. Utwórz projekt, aby zebrać powiązane działania i śledzić postęp w drodze do celu.';

  @override
  String get projectMissingNextAction => 'Brak następnego działania';

  @override
  String get organizeActionsTitle => 'Uporządkuj działania';

  @override
  String get organizeEmptyTitle => 'Brak nieprzypisanych działań';

  @override
  String get organizeEmptyMessage =>
      'Wszystkie następne działania należą już do projektów. Nowe działania bez projektu pojawią się tutaj.';

  @override
  String assignToProject(int count) {
    return 'Przypisz do projektu ($count)';
  }

  @override
  String get addNextActionTitle => 'Dodaj następne działanie';

  @override
  String get addNextActionHint => 'np. Wysłać Sarze harmonogram';

  @override
  String projectActionAdded(String title) {
    return 'Added: $title';
  }

  @override
  String get addExistingActions => 'Dodaj istniejące działania';

  @override
  String get noUnassignedActionsMessage =>
      'Brak nieprzypisanych następnych działań.';

  @override
  String addCount(int count) {
    return 'Dodaj ($count)';
  }

  @override
  String get editProject => 'Edytuj projekt';

  @override
  String get projectName => 'Nazwa projektu';

  @override
  String get projectNameHint => 'np. Uruchomić nową witrynę';

  @override
  String get projectNameRequired => 'Wpisz nazwę projektu';

  @override
  String get areaOfFocusOptional => 'Obszar skupienia (opcjonalne)';

  @override
  String get projectDefaultContext => 'Default context for new actions';

  @override
  String get unfiledOption => '— Bez przypisania —';

  @override
  String get dueDate => 'Termin';

  @override
  String get deleteProjectConfirmTitle => 'Usunąć projekt?';

  @override
  String get deleteProjectWarning =>
      'Wpisy zostaną zachowane bez przypisania do projektu.';

  @override
  String get addActionFab => 'Dodaj działanie';

  @override
  String get projectOutcomeHint => 'Po czym poznasz, że projekt jest gotowy?';

  @override
  String get outcomeSection => 'Rezultat';

  @override
  String get nextActionsSection => 'Następne działania';

  @override
  String get noNextActionsMessage => 'Brak następnych działań.';

  @override
  String get statusTooltip => 'Status';

  @override
  String get reviewTitle => 'Przegląd';

  @override
  String get weeklyReviewCardTitle => 'Przegląd tygodniowy';

  @override
  String get weeklyReviewCardSubtitle =>
      'Przejrzyj Skrzynkę, listy i projekty, aby mieć pewność, że wszystko jest aktualne.';

  @override
  String get calendarEmpty => 'Nic nie jest przypisane do konkretnego dnia.';

  @override
  String get waitingForEmpty => 'Brak zleconych spraw.';

  @override
  String get somedayEmpty => 'Brak spraw odłożonych na później.';

  @override
  String get referenceEmpty => 'Brak materiałów';

  @override
  String get referenceEmptyMessage =>
      'Podczas przetwarzania Skrzynki wybierz „Materiały”, aby zachować wpis tutaj. Możesz też przypisać go do sekcji.';

  @override
  String get completedThisWeek => 'Ukończone w tym tygodniu';

  @override
  String get completedThisWeekEmpty =>
      'W tym tygodniu nic jeszcze nie ukończono.';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '$count wpis',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => 'Do ponownego rozpatrzenia';

  @override
  String get calendarTodayAndUpcoming => 'Today and upcoming';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu po terminie',
      many: '$count wpisów po terminie',
      few: '$count wpisy po terminie',
      one: '$count wpis po terminie',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => 'Opróżnij głowę';

  @override
  String get reviewStep1Body =>
      'Zapisz w Skrzynce wszystko, co zaprząta Ci głowę, aby nic Ci nie umknęło.';

  @override
  String get reviewStep2Title => 'Opróżnij Skrzynkę';

  @override
  String get reviewStep2Body =>
      'Doprecyzuj każdy wpis za pomocą drzewa decyzji, aż Skrzynka będzie pusta.';

  @override
  String get reviewStep3Title => 'Przejrzyj następne działania';

  @override
  String get reviewStep3Body =>
      'Przejrzyj każde działanie. Wykonane oznacz jako ukończone, nieaktualne zmień lub usuń, a aktualne zostaw na liście.';

  @override
  String get reviewStep4Title => 'Przejrzyj listę „Oczekujące”';

  @override
  String get reviewStep4Body =>
      'Czy ktoś już odpowiedział? Czy warto się przypomnieć? Zaktualizuj lub usuń wpisy.';

  @override
  String get reviewStep5Title => 'Przejrzyj wszystkie projekty';

  @override
  String get reviewStep5Body =>
      'Sprawdź rezultat każdego projektu. Jeśli projekt utknął, dodaj następne działanie, wstrzymaj go lub oznacz jako ukończony. Sprawy oczekujące i zaplanowane też prowadzą projekt do celu.';

  @override
  String get reviewStep6Title => 'Spójrz wstecz i naprzód';

  @override
  String get reviewStep6Body =>
      'Czy z Kalendarza z ostatniego tygodnia coś wymaga dalszych kroków? Czy możesz się już przygotować do czegoś w najbliższych dwóch tygodniach?';

  @override
  String get reviewStep7Title => 'Przejrzyj listę „Kiedyś / Może”';

  @override
  String get reviewStep7Body =>
      'Czy chcesz się już czymś zająć? Zmień wybrane wpisy w projekty lub następne działania.';

  @override
  String reviewStepCounter(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String reviewNextStep(String step) {
    return 'Next: $step';
  }

  @override
  String get finishReview => 'Zakończ przegląd';

  @override
  String get reviewCompleteSnackbar => 'Przegląd tygodniowy ukończony';

  @override
  String get searchHint => 'Szukaj we wpisach i notatkach';

  @override
  String get commandPaletteTitle => 'Search and commands';

  @override
  String get commandPaletteHint => 'Search items, or type a command';

  @override
  String get commandPaletteGoTo => 'Go to';

  @override
  String get commandPaletteActions => 'Actions';

  @override
  String get commandPaletteItems => 'Items';

  @override
  String get commandPaletteShowAllInSearch => 'Show all in Search';

  @override
  String get commandPaletteStartReview => 'Start weekly review';

  @override
  String get commandPaletteSelectedItem => 'Selected item';

  @override
  String get commandPaletteSetDueDate => 'Set due date';

  @override
  String get searchMinChars => 'Wpisz co najmniej dwa znaki';

  @override
  String get clearFilters => 'Wyczyść filtry';

  @override
  String get clearSearch => 'Wyczyść wyszukiwanie';

  @override
  String searchNoResults(String query) {
    return 'Brak wyników dla „$query”';
  }

  @override
  String get searchNoMatchTitle => 'Brak wyników';

  @override
  String get searchNoMatchMessage =>
      'Żaden wynik nie pasuje do bieżących filtrów. Zmień lub wyczyść filtry.';

  @override
  String get filterAllProjects => 'Wszystkie projekty';

  @override
  String get filterCompleted => 'Ukończone';

  @override
  String get statusInbox => 'Skrzynka';

  @override
  String get statusNext => 'Następne';

  @override
  String get statusWaiting => 'Oczekujące';

  @override
  String get statusSomeday => 'Kiedyś';

  @override
  String get statusReference => 'Materiały';

  @override
  String get appearanceSection => 'Wygląd';

  @override
  String get themeLabel => 'Motyw';

  @override
  String get themeFollowSystem => 'Zgodnie z ustawieniami systemu';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get hapticFeedback => 'Wibracje przy dotyku';

  @override
  String get homeScreenWidgetsSection => 'Widżety na ekranie początkowym';

  @override
  String get widgetAuto => 'Auto';

  @override
  String get widgetBackground => 'Background';

  @override
  String get widgetOpacity => 'Background opacity';

  @override
  String get widgetForeground => 'Text and icons';

  @override
  String get widgetTransparent => 'Transparent';

  @override
  String get widgetSolid => 'Solid';

  @override
  String get widgetResetColors => 'Reset colors';

  @override
  String get widgetContrastOverride =>
      'At 75% opacity or higher, text and icons automatically contrast with the background.';

  @override
  String get widgetContrastHint =>
      'Choose light or dark text to contrast with your wallpaper.';

  @override
  String get widgetClockLabel => 'Show time and date';

  @override
  String get widgetTextLabel => 'Tekst widżetów';

  @override
  String get widgetTextStandard => 'Standardowy';

  @override
  String get widgetTextCompact => 'Kompaktowy';

  @override
  String get widgetTextDescription =>
      'Tryb kompaktowy mieści więcej zadań. Widżety nadal korzystają z rozmiaru tekstu ustawionego w telefonie.';

  @override
  String get languageLabel => 'Język';

  @override
  String get languageFollowSystem => 'Domyślny język systemu';

  @override
  String get firstWeekdayLabel => 'First day of the week';

  @override
  String get firstWeekdaySystem => 'Automatic';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day, from your device’s region';
  }

  @override
  String get contextsLabel => 'Konteksty';

  @override
  String get areasOfFocusLabel => 'Obszary odpowiedzialności';

  @override
  String get sidebarActiveProjects => 'Active projects';

  @override
  String get widenSidebar => 'Widen sidebar';

  @override
  String get narrowSidebar => 'Narrow sidebar';

  @override
  String get sidebarWidth => 'Sidebar width';

  @override
  String get calendarSyncLabel => 'Synchronizacja kalendarza';

  @override
  String get remindersSection => 'Przypomnienia';

  @override
  String get weeklyReviewNudge => 'Przypomnienie o przeglądzie tygodniowym';

  @override
  String get weeklyReviewNudgeDescription =>
      'Przypomnienie w każdy piątek o 16:00.';

  @override
  String get remindBeforeDue => 'Przypomnij przed terminem';

  @override
  String get remindBeforeDueOff =>
      'Wył. · powiadomienie tylko w chwili upływu terminu';

  @override
  String get deferSurfaceLabel => 'Godzina przypomnienia o odroczonych wpisach';

  @override
  String get deferSurfaceDescription =>
      'Odroczone wpisy bez podanej godziny są dostępne przez cały dzień. Powiadomienie przyjdzie o wybranej godzinie.';

  @override
  String get checkingNotificationStatus => 'Sprawdzanie stanu powiadomień…';

  @override
  String exportBackupError(String error) {
    return 'Nie udało się wyeksportować: $error';
  }

  @override
  String get weeklyBackupReminder =>
      'Cotygodniowe przypomnienie o kopii zapasowej';

  @override
  String get weeklyBackupReminderDescription =>
      'Przypomnij w każdą niedzielę rano o zapisaniu kopii.';

  @override
  String notificationDueTitle(String title) {
    return 'Upływa termin: $title';
  }

  @override
  String notificationSoonTitle(String title) {
    return 'Zbliża się termin: $title';
  }

  @override
  String notificationReadyTitle(String title) {
    return 'Już dostępne: $title';
  }

  @override
  String get notificationReadyBody => 'Odroczony wpis jest już dostępny.';

  @override
  String get notificationWeeklyReviewTitle => 'Czas na przegląd tygodniowy';

  @override
  String get notificationWeeklyReviewBody =>
      'Przejrzyj Skrzynkę, listy i projekty, aby wszystko było aktualne.';

  @override
  String get notificationBackupTitle => 'Utwórz kopię zapasową danych Trayzero';

  @override
  String notificationBackupBody(String more, String backup) {
    return 'Otwórz $more → $backup, aby zapisać kopię poza tym urządzeniem.';
  }

  @override
  String get notificationActionSnooze => 'Odłóż o 1 dzień';

  @override
  String get notificationActionSnooze10Minutes => 'Snooze 10 minutes';

  @override
  String get notificationActionSnooze1Hour => 'Snooze 1 hour';

  @override
  String get notificationActionSnoozeTomorrow => 'Snooze until tomorrow';

  @override
  String get notificationActionDoneShort => 'Done';

  @override
  String get notificationActionSnooze1HourShort => 'In 1 hour';

  @override
  String get notificationActionSnoozeTomorrowShort => 'Tomorrow';

  @override
  String get snoozeRemindsAgain => 'Reminds again';

  @override
  String get snoozeCancel => 'Cancel snooze';

  @override
  String get notificationActionDone => 'Oznacz jako ukończone';

  @override
  String get notificationActionMoveToNextActions =>
      'Przenieś do następnych działań';

  @override
  String get notificationActionStartReview => 'Rozpocznij przegląd';

  @override
  String get notificationActionBackUpNow => 'Utwórz kopię teraz';

  @override
  String get notificationChannelName => 'Przypomnienia';

  @override
  String get notificationChannelDescription =>
      'Przypomnienia Trayzero o zadaniach i przeglądach';

  @override
  String get importConfirmTitle => 'Zaimportować tę kopię zapasową?';

  @override
  String importConfirmBody(String sections) {
    return 'Zostaną dodane lub zaktualizowane: $sections.\n\nIstniejące wpisy o tym samym identyfikatorze zostaną zastąpione wersjami z kopii. Tej czynności nie można cofnąć.';
  }

  @override
  String get importButton => 'Importuj';

  @override
  String get importFromPasteTitle => 'Wklej kopię zapasową w formacie JSON';

  @override
  String get importFromPasteDescription =>
      'Możesz też wkleić zawartość kopii zapasowej.';

  @override
  String get pasteBackupHint => 'Wklej kopię zapasową w formacie JSON…';

  @override
  String get crashReports => 'Wysyłaj raporty o awariach';

  @override
  String get crashReportsDescription =>
      'Anonimowe raporty o awariach i błędach wysyła Sentry. Nie zbieramy danych osobowych. Domyślnie wyłączone.';

  @override
  String get crashReportsEnabled =>
      'Raporty o awariach będą wysyłane od następnego uruchomienia';

  @override
  String get crashReportsDisabled => 'Raportowanie awarii wyłączone';

  @override
  String get showOnboardingAgain => 'Pokaż wprowadzenie ponownie';

  @override
  String get versionLabel => 'Wersja';

  @override
  String get settingsFooter =>
      'Twoje dane są przechowywane lokalnie na tym urządzeniu. Inspiracją jest metoda Getting Things Done Davida Allena.';

  @override
  String get editTitle => 'Edytuj';

  @override
  String get saveError => 'Nie udało się zapisać zmian. Spróbuj ponownie.';

  @override
  String get itemDeletedWhileEditing =>
      'This item was deleted, so your latest changes weren\'t saved.';

  @override
  String get savedIndicator => 'Zapisano';

  @override
  String get inspectorSaving => 'Saving…';

  @override
  String get inspectorNotSaved => 'Not saved';

  @override
  String get titleLabel => 'Tytuł';

  @override
  String get titleRequired => 'Wpisz tytuł';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return 'Tytuł jest wymagany. Jeśli wyjdziesz, pozostanie „$title”.';
  }

  @override
  String get notesLabel => 'Notatki';

  @override
  String get statusSection => 'Status';

  @override
  String get contextSection => 'Kontekst';

  @override
  String get energySection => 'Energia';

  @override
  String get timeEstimateSection => 'Szacowany czas';

  @override
  String get waitingOnSection => 'Oczekiwanie na';

  @override
  String get waitingOnHint => 'Na kogo lub na co czekasz?';

  @override
  String get projectSection => 'Projekt';

  @override
  String get datesSection => 'Daty';

  @override
  String get dueLabel => 'Termin';

  @override
  String get dueByLabel => 'Termin do';

  @override
  String dueByDate(String date) {
    return 'Termin do $date';
  }

  @override
  String get deadlineBeforeStart =>
      'Termin nie może wypadać przed datą rozpoczęcia.';

  @override
  String get deferUntilLabel => 'Odłóż do';

  @override
  String get repeatSection => 'Powtarzanie';

  @override
  String get recurrenceNeedsDeferHint =>
      'Aby włączyć powtarzanie, dodaj datę odroczenia powyżej. Będzie przesuwana przy każdym powtórzeniu.';

  @override
  String get recurrenceNeedsDueDateHint =>
      'Aby włączyć powtarzanie, dodaj termin lub datę odroczenia powyżej. Data będzie przesuwana przy każdym powtórzeniu.';

  @override
  String get recurrenceExplanation =>
      'Po ukończeniu tego wpisu pojawi się kolejny z przesuniętymi datami.';

  @override
  String get recurrenceNoDateNextActionError =>
      'Ten wpis jest cykliczny. Bez daty odroczenia ukończenie go nie utworzy kolejnego wystąpienia. Dodaj datę odroczenia powyżej lub wyłącz powtarzanie.';

  @override
  String get recurrenceNoDateError =>
      'Ten wpis jest cykliczny. Bez terminu lub daty odroczenia ukończenie go nie utworzy kolejnego wystąpienia. Dodaj datę powyżej lub wyłącz powtarzanie.';

  @override
  String get attachmentsSection => 'Załączniki';

  @override
  String get markComplete => 'Oznacz jako ukończone';

  @override
  String get inspectorMove => 'Move…';

  @override
  String get moreDetails => 'Więcej szczegółów';

  @override
  String get reopen => 'Otwórz ponownie';

  @override
  String get deleteItemConfirmTitle => 'Usunąć wpis?';

  @override
  String get deleteItemConfirmBody => 'Tej czynności nie można cofnąć.';

  @override
  String get completeError => 'Nie udało się ukończyć wpisu.';

  @override
  String get reopenError => 'Nie udało się ponownie otworzyć wpisu.';

  @override
  String get remindersBlockedWarning =>
      'Przypomnienia są zablokowane w ustawieniach systemu, więc nie otrzymasz powiadomienia.';

  @override
  String get remindersOffWarning =>
      'Przypomnienia są wyłączone, więc nie otrzymasz powiadomienia.';

  @override
  String get preciseReminderOffWarning =>
      'Dokładne przypomnienia są wyłączone. Przypomnienia na najbliższy czas mogą się opóźnić.';

  @override
  String get allowExactAlarms => 'Zezwól na dokładne alarmy';

  @override
  String get noContextsAvailable =>
      'Nie ma jeszcze kontekstów. Dodaj je w Ustawieniach.';

  @override
  String get noActiveProjects => 'Brak aktywnych projektów.';

  @override
  String get attachmentPhoto => 'Zdjęcie';

  @override
  String get attachmentCamera => 'Aparat';

  @override
  String get attachmentVoiceMemo => 'Notatka głosowa';

  @override
  String get attachmentStop => 'Zatrzymaj';

  @override
  String get remove => 'Usuń';

  @override
  String get imageViewerClose => 'Zamknij';

  @override
  String imageViewerCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String attachmentPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdjęcia',
      many: '$count zdjęć',
      few: '$count zdjęcia',
      one: '$count zdjęcie',
    );
    return '$_temp0';
  }

  @override
  String attachmentAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki głosowej',
      many: '$count notatek głosowych',
      few: '$count notatki głosowe',
      one: '$count notatka głosowa',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pliku',
      many: '$count plików',
      few: '$count pliki',
      one: '$count plik',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => 'Obszar odpowiedzialności';

  @override
  String get useProjectArea => 'Użyj obszaru projektu';

  @override
  String projectAreaName(String name) {
    return '$name (z projektu)';
  }

  @override
  String get filterNoArea => 'Bez obszaru';

  @override
  String get filterAllAreas => 'Wszystkie obszary';

  @override
  String get areasUsage =>
      'Przypisuj obszary w szczegółach zadań i projektów. Użyj filtra obszarów na liście następnych działań, aby się między nimi przełączać.';

  @override
  String get areasTitle => 'Obszary odpowiedzialności';

  @override
  String get newArea => 'Nowy obszar';

  @override
  String get renameArea => 'Zmień nazwę obszaru';

  @override
  String get areasEmptyMessage =>
      'Utwórz obszar, taki jak Dom, Szkoła lub Osobiste, aby pogrupować zadania i projekty.';

  @override
  String get areaNameHint => 'np. Zdrowie, Praca, Rodzina';

  @override
  String deleteAreaConfirmTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String get deleteAreaWarning =>
      'Zadania i projekty zostaną zachowane. Ich przypisanie do obszaru zostanie usunięte.';

  @override
  String get contextsTitle => 'Konteksty';

  @override
  String get newContext => 'Nowy kontekst';

  @override
  String get editContext => 'Edytuj kontekst';

  @override
  String get contextsEmptyMessage =>
      'Nie ma jeszcze kontekstów. Konteksty określają, gdzie lub za pomocą czego można wykonać działanie (@telefon, @dom, @sprawunki).';

  @override
  String get nameLabel => 'Nazwa';

  @override
  String get iconLabel => 'Ikona';

  @override
  String get colorLabel => 'Kolor';

  @override
  String deleteContextConfirmTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String get deleteContextWarning =>
      'Kontekst zostanie usunięty z przypisanych do niego wpisów.';

  @override
  String get contextNameTaken => 'Istnieje już kontekst o tej nazwie.';

  @override
  String get calendarSyncTitle => 'Synchronizacja kalendarza';

  @override
  String get calendarSyncIntro =>
      'Kopiuj wpisy z terminem do kalendarza systemowego i pobieraj wydarzenia oznaczone „#gtd” do Skrzynki Trayzero.';

  @override
  String get enableCalendarSync => 'Włącz synchronizację kalendarza';

  @override
  String get targetCalendar => 'Kalendarz docelowy';

  @override
  String get calendarAccessDenied =>
      'Brak dostępu do kalendarza. Zezwól na dostęp, aby wybrać kalendarz docelowy.';

  @override
  String get grantCalendarAccess => 'Zezwól na dostęp do kalendarza';

  @override
  String get noCalendarsAvailable =>
      'Nie ma dostępnych kalendarzy. Jeśli dostęp został przyznany przed chwilą, odczekaj i spróbuj ponownie. Sprawdź również w ustawieniach systemu, czy synchronizacja kalendarza jest włączona dla Twojego konta.';

  @override
  String get mirrorOutAction => 'Kopiuj wpisy → kalendarz';

  @override
  String get importInAction => 'Importuj wydarzenia #gtd → Skrzynka';

  @override
  String mirrorOutSuccess(int written) {
    return 'Skopiowano wpisy: $written';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return 'Skopiowano wpisy: $written. Usunięto nieaktualne: $removed.';
  }

  @override
  String importInSuccess(int count) {
    return 'Zaimportowano wydarzenia z kalendarza: $count';
  }

  @override
  String get mirroringProgress => 'Kopiowanie wpisów…';

  @override
  String get importingProgress => 'Importowanie…';

  @override
  String get calendarSyncTip =>
      'Wpisz „#gtd” w dowolnym miejscu tytułu wydarzenia, a przy następnej synchronizacji pojawi się ono w Skrzynce Trayzero.';

  @override
  String get gtdDiagramTitle => 'Jak działa GTD';

  @override
  String get gtdDiagramSubtitle =>
      'Pięć kroków, które pomogą Ci przenieść wszystkie otwarte sprawy z głowy do systemu, któremu ufasz. Stuknij wyróżnioną listę, aby ją otworzyć.';

  @override
  String get gtdDiagramSubtitleDesktop =>
      'Pięć kroków, które pomogą Ci przenieść wszystkie otwarte sprawy z głowy do systemu, któremu ufasz. Kliknij wyróżnioną listę, aby ją otworzyć.';

  @override
  String get gtdAttribution => 'Metoda Davida Allena · gettingthingsdone.com';

  @override
  String get youAreHere => 'Tu jesteś';

  @override
  String get gtdStage1Body =>
      'Wrzuć do Skrzynki wszystko, co zaprząta Ci głowę: zadania, pomysły i zmartwienia. Filtrowanie i porządkowanie zostaw na później.';

  @override
  String get captureHomeScreenTitle => 'Zapisywanie z ekranu początkowego';

  @override
  String get captureAndroidWidgetHelp =>
      'Dodaj widżet Skrzynki, aby szybko zapisać myśl i wrócić do ekranu początkowego. Aby widzieć tytuły wpisów, wybierz „Lista wpisów w Skrzynce” w galerii widżetów.';

  @override
  String get captureWidgetManual =>
      'Przytrzymaj ekran początkowy i wybierz Widżety → Trayzero → Skrzynka Trayzero.';

  @override
  String get captureAddWidget => 'Dodaj widżet Skrzynki';

  @override
  String get captureIosWidgetHelp =>
      'Przytrzymaj ekran początkowy, stuknij Edytuj → Dodaj widżet, wyszukaj Trayzero i wybierz „Skrzynka Trayzero”. Aby widzieć tytuły wpisów, wybierz „Lista wpisów w Skrzynce” w galerii widżetów.';

  @override
  String get capturePinShortcutHelp =>
      'Aby zapisywać jednym stuknięciem, utwórz skrót z czynnością Trayzero „Dodaj do Skrzynki”. Dla pola Tekst ustaw „Pytaj za każdym razem”, a następnie wybierz w menu skrótu „Dodaj do ekranu początkowego”.';

  @override
  String get captureShortcutsHelp =>
      'W aplikacji Skróty znajdź Trayzero i uruchom „Dodaj do Skrzynki”, aby zapisać tekst bez otwierania Trayzero.';

  @override
  String get captureOpenShortcuts => 'Otwórz Skróty';

  @override
  String get gtdStage2Body =>
      'Weź jeden wpis i zdecyduj, co oznacza. Podczas przetwarzania wpisów pomoże Ci to drzewo decyzji:';

  @override
  String get gtdStage3Body =>
      'Każda sprawa trafia na odpowiednią listę i nie musisz o niej pamiętać.';

  @override
  String get gtdStage3Footnote =>
      'Oczekujące, Kalendarz, Kiedyś i Materiały znajdziesz w zakładce Przegląd.';

  @override
  String get gtdStage4Body =>
      'Przeglądaj listy regularnie, zwłaszcza podczas przeglądu tygodniowego, aby wszystko było aktualne.';

  @override
  String get gtdStage5Body =>
      'Wybieraj działania według kontekstu, czasu, energii i priorytetu. Możesz się teraz skupić na pracy.';

  @override
  String get decisionNotActionableQ => 'Nie wymaga działania?';

  @override
  String get decisionNotActionableA => 'Kosz, Kiedyś / Może lub Materiały';

  @override
  String get decisionTwoMinQ => 'Zajmie mniej niż 2 minuty?';

  @override
  String get decisionTwoMinA => 'Zrób to od razu';

  @override
  String get decisionDelegateQ => 'Czy ktoś inny powinien to zrobić?';

  @override
  String get decisionDelegateA => 'Zleć → Oczekujące';

  @override
  String get decisionMultiStepQ => 'Wymaga więcej niż jednego kroku?';

  @override
  String get decisionMultiStepA => 'Utwórz projekt';

  @override
  String get decisionOtherwiseQ => 'W pozostałych przypadkach';

  @override
  String get decisionOtherwiseA => 'Ustal najbliższe działanie';

  @override
  String get supportTitle => 'Wesprzyj Trayzero';

  @override
  String get supportIntro =>
      'Trayzero jest bezpłatne, a wszystkie funkcje są dostępne od razu. Jeśli Ci pomaga, możesz wesprzeć rozwój, aby aplikacja pozostała niezależna i bez reklam.';

  @override
  String get supportUnavailable => 'Opcje wsparcia są teraz niedostępne.';

  @override
  String get supportTipHeader => 'Zostaw napiwek';

  @override
  String get supportTipSmall => 'Mały napiwek';

  @override
  String get supportTipLarge => 'Duży napiwek';

  @override
  String get supportSupporterYearly => 'Wsparcie roczne';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / rok · najkorzystniejsza opcja · wspiera rozwój';
  }

  @override
  String get supportSupporterMonthly => 'Wsparcie miesięczne';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / mies. · anuluj w dowolnym momencie';
  }

  @override
  String supportOpeningStore(String store) {
    return 'Otwieranie sklepu $store…';
  }

  @override
  String get supportRestoring => 'Przywracanie zakupów…';

  @override
  String get supportRestore => 'Przywróć zakupy';

  @override
  String get supportRestoreSubtitle =>
      'Już nas wspierasz? Przywróć zakup na tym urządzeniu.';

  @override
  String get supportAutoRenewNote =>
      'Subskrypcje odnawiają się automatycznie do chwili anulowania w Ustawieniach.';

  @override
  String get legalPrivacyPolicy => 'Polityka prywatności';

  @override
  String get legalTermsOfUse => 'Warunki korzystania';

  @override
  String get supportThanksTip => 'Wielkie dzięki! 💙';

  @override
  String get supportThanksSupporter => 'Dziękujemy za wsparcie! 💙';

  @override
  String get supportRestored => 'Przywrócono zakupy. Miło Cię znów widzieć! 💙';

  @override
  String get supportRestoreNone => 'Nie znaleziono wcześniejszych zakupów.';

  @override
  String get supportBadgeYearly => 'Wsparcie · roczne';

  @override
  String get supportBadgeMonthly => 'Wsparcie · miesięczne';

  @override
  String get supportBadgeGeneric => 'Wspierasz';

  @override
  String get supportBadgeSubtitle =>
      'Dziękujemy za wsparcie niezależności Trayzero.';

  @override
  String get calendarLookupFailed =>
      'Nie udało się wczytać kalendarzy urządzenia. Otwórz systemową aplikację Kalendarz i sprawdź synchronizację konta. Wróć tutaj i spróbuj ponownie.';

  @override
  String get calendarPermissionHelp =>
      'Jeśli prośba o uprawnienia się nie pojawi, otwórz ustawienia aplikacji, zezwól na dostęp do Kalendarza i wróć tutaj.';

  @override
  String get calendarOpenSettings => 'Otwórz ustawienia aplikacji';

  @override
  String get calendarSettingsFailed =>
      'Nie udało się otworzyć ustawień aplikacji. Otwórz ustawienia urządzenia, znajdź Trayzero i zezwól na dostęp do Kalendarza.';

  @override
  String get calendarSelectionUnavailable =>
      'Wybrany wcześniej kalendarz nie jest już dostępny. Wybierz kalendarz, aby kontynuować.';

  @override
  String get dockIconAmber => 'Amber';

  @override
  String get dockIconSystem => 'System';

  @override
  String get dockIcon => 'Dock icon';

  @override
  String get dockIconDescription =>
      'Choose how Trayzero looks in the Dock while open. Your choice stays on this Mac through updates.';

  @override
  String get finderIcon => 'Use this icon in Finder and search';

  @override
  String get finderIconInstructions =>
      'Copy the icon and open Finder. With Trayzero selected, press ⌘I, click the small icon at the top left, then press ⌘V. You may need to repeat this after an update.';

  @override
  String get finderIconCopyFailed => 'Could not copy the icon. Try again.';

  @override
  String get copyIconAndOpenFinder => 'Copy icon and open Finder';

  @override
  String get appIcon => 'Ikona aplikacji';

  @override
  String get appIconAndroidDescription =>
      'Wybierz ikonę na ekranie głównym niezależnie od koloru aplikacji. Program uruchamiający może zaktualizować ikonę z opóźnieniem lub nadać jej własny odcień.';

  @override
  String get appIconDescription =>
      'Wybierz ikonę niezależnie od koloru aplikacji. Urządzenie może nadać jej własny odcień. iOS wyświetli potwierdzenie po zmianie ikony.';

  @override
  String get appIconChangeFailed =>
      'Nie udało się zmienić ikony aplikacji. Spróbuj ponownie przy otwartym Trayzero.';

  @override
  String get textSizeLabel => 'Text size';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return 'Makes text and icons bigger or smaller on this computer. You can also press $bigger and $smaller.';
  }

  @override
  String get textSizeBigger => 'Bigger text';

  @override
  String get textSizeSmaller => 'Smaller text';

  @override
  String get textSizeDefault => 'Default text size';

  @override
  String get textSizeReset => 'Reset';

  @override
  String get textSizeSearchTerms => 'zoom in, zoom out, enlarge, font size';

  @override
  String get appColor => 'Kolor aplikacji';

  @override
  String get appColorDescription =>
      'Działa w trybie jasnym i ciemnym. Kolory list GTD zachowują swoje znaczenie.';

  @override
  String get paletteAmber => 'Bursztynowy Trayzero · domyślny';

  @override
  String get paletteBlue => 'Niebieski';

  @override
  String get paletteCyan => 'Błękitny';

  @override
  String get paletteTeal => 'Turkusowy';

  @override
  String get paletteGreen => 'Zielony';

  @override
  String get paletteViolet => 'Fioletowy';

  @override
  String get paletteRose => 'Różowy';

  @override
  String get appIconNotificationNote =>
      'Powiadomienia Androida otrzymują kolor wybranej ikony podczas planowania przypomnień. Istniejące przypomnienia zmienią kolor po ponownym zaplanowaniu. Niektóre urządzenia mogą wyświetlać oryginalną ikonę.';

  @override
  String get appearanceSaveFailed =>
      'Nie udało się zapisać wyglądu. Przywrócono poprzednie ustawienie.';

  @override
  String mirrorOutPendingCleanup(int count) {
    return 'Wydarzenia pozostałe do usunięcia: $count. Zsynchronizuj ponownie, aby spróbować jeszcze raz.';
  }

  @override
  String get weeklyReviewResume => 'Wznów przegląd tygodniowy';

  @override
  String get weeklyReviewStartOver => 'Zacznij od nowa';

  @override
  String get weeklyReviewStartOverTitle =>
      'Rozpocząć przegląd tygodniowy od nowa?';

  @override
  String get weeklyReviewStartOverBody =>
      'Przegląd rozpocznie się od pierwszego kroku. Zmiany wprowadzone już we wpisach i projektach zostaną zachowane.';

  @override
  String get weeklyReviewProgressSaved => 'Postęp jest zapisywany po wyjściu.';

  @override
  String get weeklyReviewSaveError =>
      'Nie udało się zapisać postępu. Spróbuj ponownie.';

  @override
  String get weeklyReviewActionError =>
      'Nie udało się zapisać zmiany. Spróbuj ponownie.';

  @override
  String get weeklyReviewListEmpty => 'Nie ma tu nic do przejrzenia.';

  @override
  String get weeklyReviewProjectAwaiting =>
      'Projekt postępuje dzięki sprawom oczekującym lub zaplanowanym.';

  @override
  String get weeklyReviewProjectMoving => 'Określono następne działanie';

  @override
  String get weeklyReviewOpenProject => 'Otwórz projekt';

  @override
  String get processTwoMinNo => 'Nie, doprecyzuj dalej';

  @override
  String get twoMinRule =>
      'Reguła dwóch minut: jeśli zrobienie czegoś zajmie mniej czasu niż śledzenie zadania, zrób to od razu.';

  @override
  String get delegateYes => 'Tak, zlecę i poczekam';

  @override
  String get delegateNo => 'Nie, zrobię to samodzielnie';

  @override
  String get singleStepQuestion => 'Czy to jedno konkretne działanie?';

  @override
  String get singleStepYes => 'Tak, jedno następne działanie';

  @override
  String get singleStepProject => 'Nie, to projekt';

  @override
  String get processCreateAndSetUpProject => 'Utwórz i skonfiguruj projekt';

  @override
  String get processCreateProjectAndContinue => 'Utwórz i kontynuuj';

  @override
  String get processBackToInbox => 'Wróć do przetwarzania skrzynki';

  @override
  String get projectOriginalCapture => 'Oryginalny wpis';

  @override
  String get projectRule =>
      'Projekt to rezultat, który wymaga więcej niż jednego działania i który można osiągnąć w ciągu roku.';

  @override
  String get deferQuestion => 'Kiedy możesz to zrobić?';

  @override
  String get deferAsap => 'Dostępne teraz';

  @override
  String get deferCalendar => 'Zaplanuj w kalendarzu';

  @override
  String get deferChooseDate => 'Odłóż do wybranej daty';

  @override
  String get processDetailsTitle => 'Dodaj szczegóły';

  @override
  String get processFileNextAction => 'Zapisz jako następne działanie';

  @override
  String get processFileCalendar => 'Zapisz w kalendarzu';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String minutesCompact(int minutes) {
    return '${minutes}m';
  }

  @override
  String deferredUntilSummary(String date) {
    return 'Odłożone do $date';
  }

  @override
  String get recurrenceDaily => 'Codziennie';

  @override
  String get recurrenceWeekly => 'Co tydzień';

  @override
  String get recurrenceMonthly => 'Co miesiąc';

  @override
  String get recurrenceYearly => 'Co rok';

  @override
  String get createProject => 'Utwórz';

  @override
  String get projectPickerTitle => 'Przenieś do projektu';

  @override
  String get projectMoved => 'Przeniesiono do projektu.';

  @override
  String get projectDetached => 'Usunięto z projektu.';

  @override
  String get noProject => 'Bez projektu';

  @override
  String repeatNumberRangeError(int minimum) {
    return 'Wpisz liczbę od $minimum do 999.';
  }

  @override
  String get decreaseRepeatInterval => 'Zmniejsz odstęp między powtórzeniami';

  @override
  String get increaseRepeatInterval => 'Zwiększ odstęp między powtórzeniami';

  @override
  String get decreaseRepeatCount => 'Zmniejsz liczbę powtórzeń';

  @override
  String get increaseRepeatCount => 'Zwiększ liczbę powtórzeń';

  @override
  String get repeatOn => 'Powtarzaj w dni';

  @override
  String get repeatMonthlyOn => 'Według';

  @override
  String get repeatDayOfMonth => 'Dzień miesiąca';

  @override
  String repeatOnDayNumber(int day) {
    return 'On day $day';
  }

  @override
  String get repeatLastDay => 'Last day';

  @override
  String repeatDatesPreview(String dates) {
    return 'Dates: $dates';
  }

  @override
  String get repeatDayOfWeek => 'Dzień tygodnia';

  @override
  String get repeatFirst => 'Pierwszy';

  @override
  String get repeatSecond => 'Drugi';

  @override
  String get repeatThird => 'Trzeci';

  @override
  String get repeatFourth => 'Czwarty';

  @override
  String get repeatFifth => 'Piąty';

  @override
  String get repeatLast => 'Ostatni';

  @override
  String get repeatEnds => 'Zakończenie';

  @override
  String get repeatNever => 'Nigdy';

  @override
  String get repeatOnDate => 'W wybranym dniu';

  @override
  String get repeatAfterCount => 'Po N razach';

  @override
  String get weekdayListSeparator => ', ';

  @override
  String get dueToday => 'Termin dziś';

  @override
  String get reschedule => 'Zmień termin';

  @override
  String get complete => 'Ukończ';

  @override
  String get drop => 'Porzuć';

  @override
  String get trash => 'Do kosza';

  @override
  String itemEnergyLabel(String energy) {
    return 'Energia: $energy';
  }

  @override
  String waitingOnPerson(String person) {
    return 'Oczekiwanie na: $person';
  }

  @override
  String dueOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Po terminie · $days dni',
      one: 'Po terminie · $days dzień',
    );
    return '$_temp0';
  }

  @override
  String dueTodayAt(String time) {
    return 'Termin dziś o $time';
  }

  @override
  String get itemRowToday => 'Today';

  @override
  String get itemRowTomorrow => 'Tomorrow';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day, all day';
  }

  @override
  String get itemRowOpenProject => 'Open project';

  @override
  String selectItem(String title) {
    return 'Zaznacz „$title”';
  }

  @override
  String markItemDone(String title) {
    return 'Oznacz „$title” jako ukończone';
  }

  @override
  String repeatLastOnDate(String date) {
    return 'Ostatnie wystąpienie: $date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Po $count wystąpienia',
      many: 'Po $count wystąpieniach',
      few: 'Po $count wystąpieniach',
      one: 'Po $count wystąpieniu',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · do $date';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$pattern · $count wystąpienia',
      many: '$pattern · $count wystąpień',
      few: '$pattern · $count wystąpienia',
      one: '$pattern · $count wystąpienie',
    );
    return '$_temp0';
  }

  @override
  String recurrenceOnWeekdays(String cadence, String weekdays) {
    return '$cadence · dni: $weekdays';
  }

  @override
  String recurrenceOnNthWeekday(
    String cadence,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'first': '1.',
      'second': '2.',
      'third': '3.',
      'fourth': '4.',
      'fifth': '5.',
      'other': 'ostatnie wystąpienie',
    });
    return '$cadence · $weekday ($_temp0)';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadence on the last day';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Co $count dnia',
      many: 'Co $count dni',
      few: 'Co $count dni',
      one: 'Codziennie',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Co $count tygodnia',
      many: 'Co $count tygodni',
      few: 'Co $count tygodnie',
      one: 'Co tydzień',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Co $count miesiąca',
      many: 'Co $count miesięcy',
      few: 'Co $count miesiące',
      one: 'Co miesiąc',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Co $count roku',
      many: 'Co $count lat',
      few: 'Co $count lata',
      one: 'Co rok',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => 'Dodaj i kontynuuj';

  @override
  String captureAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano wpisy do Skrzynki ($count)',
      many: 'Dodano $count wpisów do Skrzynki',
      few: 'Dodano $count wpisy do Skrzynki',
      one: 'Dodano $count wpis do Skrzynki',
    );
    return '$_temp0';
  }

  @override
  String get folderBackupChoose => 'Wybierz folder kopii zapasowych';

  @override
  String get folderBackupSaving => 'Tworzenie kopii zapasowej…';

  @override
  String get folderBackupOff => 'Automatyczne kopie zapasowe są wyłączone.';

  @override
  String get folderBackupNever =>
      'Nie udało się jeszcze utworzyć kopii zapasowej.';

  @override
  String folderBackupLastSuccess(String date) {
    return 'Ostatnia kopia zapasowa: $date';
  }

  @override
  String get folderBackupFailed =>
      'Nie udało się utworzyć kopii zapasowej. Sprawdź dostęp do folderu i wolne miejsce, a następnie spróbuj ponownie.';

  @override
  String get folderBackupHistoryWarning =>
      'Zapisano kopię zapasową, ale nie udało się usunąć starszych kopii.';

  @override
  String get folderBackupNow => 'Utwórz kopię teraz';

  @override
  String get doViewToday => 'Dzisiaj';

  @override
  String get doViewNextActions => 'Następne działania';

  @override
  String get todayPlanCardTitle => 'Zaplanuj dzień';

  @override
  String get todayPlanCardBody =>
      'Wybierz, na czym się dziś skupisz. Zajmie to około dwóch minut.';

  @override
  String get todayPlanAction => 'Zaplanuj dziś';

  @override
  String todayCarryOverLine(int count) {
    return 'Do rozpatrzenia z poprzednich dni: $count';
  }

  @override
  String get todayFocusHeader => 'Do zrobienia dziś';

  @override
  String todayDoneCount(int count) {
    return 'Ukończono dziś: $count';
  }

  @override
  String todayEstimateTotal(String duration) {
    return 'Szacunkowo: $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    return 'Bez oszacowania: $count';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours godz.';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours godz. $minutes min';
  }

  @override
  String durationHoursCompact(int hours) {
    return '${hours}h';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String durationHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours godziny',
      many: '$hours godzin',
      few: '$hours godziny',
      one: '$hours godzina',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuty',
      many: '$minutes minut',
      few: '$minutes minuty',
      one: '$minutes minuta',
    );
    return '$_temp0';
  }

  @override
  String get todayEmptyTitle => 'Brak zadań na dziś';

  @override
  String get todayEmptyMessage =>
      'Oznacz gwiazdką następne działania, które chcesz dziś wykonać, lub zaplanuj dzień.';

  @override
  String get focusAddTooltip => 'Dodaj do „Dzisiaj”';

  @override
  String get focusRemoveTooltip => 'Usuń z „Dzisiaj”';

  @override
  String focusAddItem(String title) {
    return 'Dodaj „$title” do „Dzisiaj”';
  }

  @override
  String focusRemoveItem(String title) {
    return 'Usuń „$title” z „Dzisiaj”';
  }

  @override
  String get focusError =>
      'Nie udało się zaktualizować widoku „Dzisiaj”. Spróbuj ponownie.';

  @override
  String get planTodayIntro =>
      'Oznacz gwiazdką to, co chcesz dziś wykonać. Wybierz kilka spraw, a reszta zostanie na swoich listach.';

  @override
  String get planSectionCarryOver => 'Z poprzednich dni';

  @override
  String get planCarryOverHint =>
      'Wpisy, których nie zachowasz na dziś, wrócą na swoje listy, gdy rozpoczniesz dzień.';

  @override
  String get planKeepAll => 'Zachowaj wszystkie';

  @override
  String get planSectionCalendar => 'Kalendarz';

  @override
  String get planOnToday => 'Na liście „Dzisiaj”';

  @override
  String get planSectionWaiting => 'Sprawy do przypomnienia';

  @override
  String get planSectionAvailable => 'Dostępne od dziś';

  @override
  String get planEmpty =>
      'Nie ma jeszcze czego planować. Przetwórz Skrzynkę, aby uzupełnić następne działania.';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wybrano na dziś: $count',
      zero: 'Brak zadań na dziś',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => 'Rozpocznij dzień';

  @override
  String get planDoneSnackbar => 'Dzień zaplanowany';

  @override
  String planClearedSnackbar(int count) {
    return 'Dzień zaplanowany · Przywrócono na listy: $count';
  }

  @override
  String get planSaveError => 'Nie udało się zapisać planu. Spróbuj ponownie.';

  @override
  String get captureTipDates =>
      'Dodaj @kontekst, #projekt, +tag lub datę, np. „tomorrow” albo „due fri”.';

  @override
  String get captureTipSigils => 'Dodaj @kontekst, #projekt lub +tag.';

  @override
  String startsOnDate(String date) {
    return 'Od $date';
  }

  @override
  String dueOnDate(String date) {
    return 'Termin: $date';
  }

  @override
  String captureChipProject(String name) {
    return 'Projekt: $name';
  }

  @override
  String get captureKeepAsText => 'Zachowaj jako tekst';

  @override
  String get captureRecognized => 'Rozpoznane szczegóły';

  @override
  String deferUseStartDate(String date) {
    return 'Rozpocznij $date';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Brak aktywności przez co najmniej $days dni',
      one: 'Brak aktywności przez co najmniej $days dzień',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReviewMarkReviewed => 'Oznacz jako przejrzane';

  @override
  String get weeklyReviewReviewed => 'Przejrzane';

  @override
  String weeklyReviewLastReviewed(String date) {
    return 'Ostatni przegląd: $date';
  }

  @override
  String get weeklyReviewNeverReviewed => 'Jeszcze nie przejrzano';

  @override
  String get weeklyReviewLastFinishedToday => 'Last finished today';

  @override
  String get weeklyReviewLastFinishedYesterday => 'Last finished yesterday';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'Last finished $_temp0 ago';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return 'Przejrzano $done z $total';
  }

  @override
  String get importFromApp => 'Importuj z innej aplikacji';

  @override
  String get importSourcePlainText => 'Zwykły tekst / TaskPaper';

  @override
  String get importHintTodoist =>
      'Menu projektu › Export as a template › CSV lub kopia ZIP z Settings › Backups.';

  @override
  String get importHintTickTick =>
      'W witrynie TickTick: Settings › Account › Backup & Import › Generate Backup (CSV).';

  @override
  String get importHintNirvana =>
      'W aplikacji internetowej Nirvana wyeksportuj dane jako CSV lub JSON.';

  @override
  String get importHintOmniFocus =>
      'Wybierz projekty, a następnie Edit › Copy as TaskPaper. Wklej tutaj lub zapisz jako plik.';

  @override
  String get importHintPlainText =>
      'Things: skopiuj zadania i wklej je tutaj, po jednym w wierszu. Ten sposób obsługuje tylko zwykły tekst. Plik bazy danych wymaga osobnego importu.';

  @override
  String get importChooseFile => 'Wybierz plik';

  @override
  String get importPasteText => 'Wklej tekst';

  @override
  String get importPasteTitle => 'Wklej zadania';

  @override
  String get importPasteHint =>
      'Jedno zadanie w wierszu. Aby utworzyć projekt, wstaw zadania pod wierszem zakończonym dwukropkiem i dodaj im wcięcie.';

  @override
  String get importPasteContinue => 'Podgląd';

  @override
  String get importPreviewNothingYet => 'Nic jeszcze nie dodano.';

  @override
  String get importPreviewProjects => 'Projekty';

  @override
  String get importProjectNew => 'Nowy';

  @override
  String get importProjectExisting => 'Dodaje do istniejącego';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count działania',
      many: '$count działań',
      few: '$count działania',
      one: '$count działanie',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return 'Nowe: $names';
  }

  @override
  String importContextsExisting(String names) {
    return 'Już istnieją: $names';
  }

  @override
  String get importGoodToKnow => 'Warto wiedzieć';

  @override
  String importWarnCompleted(int count) {
    return 'Pominięte zadania ukończone lub porzucone: $count';
  }

  @override
  String importWarnCalendar(int count) {
    return 'Działania z terminem przenoszone do Kalendarza: $count';
  }

  @override
  String importWarnDates(int count) {
    return 'Daty zachowane w notatkach z powodu błędu odczytu: $count';
  }

  @override
  String importWarnRepeats(int count) {
    return 'Reguły powtarzania zachowane w notatkach: $count';
  }

  @override
  String importWarnSubtasks(int count) {
    return 'Podzadania przekształcane w osobne działania: $count';
  }

  @override
  String importWarnSections(int count) {
    return 'Zadania z sekcją lub nagłówkiem zapisanymi w notatkach: $count';
  }

  @override
  String importWarnNotImported(int count) {
    return 'Zadania z pominiętym priorytetem, flagą lub przypisaną osobą: $count';
  }

  @override
  String importWarnUnreadable(int count) {
    return 'Pominięte wiersze bez tytułu: $count';
  }

  @override
  String importWarnSectionFlow(int count) {
    return 'Projekty, w których wszystkie sekcje będą wykonywane po kolei zamiast w trybie mieszanym: $count';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano zadania ($count)',
      many: 'Dodano $count zadań',
      few: 'Dodano $count zadania',
      one: 'Dodano $count zadanie',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => 'Ostatni import';

  @override
  String get importUndoConfirmTitle => 'Cofnąć ten import?';

  @override
  String get importUndoHint =>
      'Cofnięcie usunie zaimportowane zadania, których nie zmieniono. Zmienione zadania zostaną zachowane.';

  @override
  String importUndoKept(int count) {
    return 'Zachowano zmienione zadania: $count.';
  }

  @override
  String get importDoneBody =>
      'Zmiana decyzji? Cofnij import, aby usunąć wyłącznie wpisy dodane w jego ramach.';

  @override
  String get importPrioritiesTurnedOn =>
      'Włączono priorytety działań, aby pokazać zaimportowane wartości. Możesz je wyłączyć w Więcej › Sposób pracy.';

  @override
  String get importUndo => 'Cofnij import';

  @override
  String get importFinish => 'Gotowe';

  @override
  String get importUndoneTitle => 'Cofnięto import';

  @override
  String get importUndoneBody =>
      'Usunięto wszystko, co dodano w ramach tego importu.';

  @override
  String get importRemindersBlockedBody =>
      'Włącz powiadomienia, aby otrzymywać przypomnienia o zaimportowanych zadaniach.';

  @override
  String get importRemindersFailed =>
      'Nie udało się zaplanować niektórych przypomnień. Zostaną zaplanowane przy następnym uruchomieniu aplikacji.';

  @override
  String importErrorUnrecognized(String source) {
    return 'Plik nie wygląda na eksport z „$source”. Sprawdź instrukcje i spróbuj ponownie.';
  }

  @override
  String get importErrorNoTasks => 'Brak otwartych zadań do zaimportowania.';

  @override
  String get importErrorUnreadable =>
      'Nie można odczytać tego pliku. Wybierz eksport tekstowy, CSV lub ZIP.';

  @override
  String get importErrorInvalidJson =>
      'Ten plik Mindwtr jest uszkodzony lub niepełny. Wyeksportuj kopię ponownie i spróbuj jeszcze raz.';

  @override
  String get importErrorEncrypted =>
      'Plik Mindwtr jest zaszyfrowany, więc Trayzero nie może go odczytać. Zamiast pliku synchronizacji użyj opcji Settings → Data → Export Backup (JSON) w Mindwtr.';

  @override
  String get importErrorWrite => 'Import się nie powiódł. Nic nie dodano.';

  @override
  String get importErrorUndo =>
      'Nie udało się cofnąć importu. Spróbuj ponownie.';

  @override
  String get tagsAndPeopleLabel => 'Tagi i osoby';

  @override
  String get tagsEmptyMessage =>
      'Tagami możesz oznaczać wpisy na różnych listach. Oznacz tag jako osobę, aby prowadzić listę tematów do omówienia. Podczas zapisywania myśli użyj +tag.';

  @override
  String get newTag => 'Nowy tag';

  @override
  String get editTag => 'Edytuj tag';

  @override
  String get tagPersonSwitch => 'Osoba';

  @override
  String get tagPersonSwitchHint => 'Prowadzi listę tematów do omówienia';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count otwartego wpisu',
      many: '$count otwartych wpisów',
      few: '$count otwarte wpisy',
      one: '$count otwarty wpis',
      zero: 'Brak otwartych wpisów',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tag jest przypisany do otwartych wpisów ($count). Usunięty zostanie tylko tag.',
      one:
          'Tag jest przypisany do $count otwartego wpisu. Usunięty zostanie tylko tag.',
      zero: 'Żaden otwarty wpis nie ma tego tagu.',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => 'Scalić tagi?';

  @override
  String tagMergeBody(String source, String target) {
    return 'Tag „$target” już istnieje. Scalić z nim „$source”?';
  }

  @override
  String get tagMergeAction => 'Scal';

  @override
  String get addTag => 'Dodaj tag';

  @override
  String get tagPickerHint => 'Wyszukaj lub utwórz tag';

  @override
  String tagCreate(String name) {
    return 'Utwórz „$name”';
  }

  @override
  String tagCreatePerson(String name) {
    return 'Dodaj osobę „$name”';
  }

  @override
  String get tagsSection => 'Tagi';

  @override
  String tagChipSemantics(String name) {
    return 'Tag: $name';
  }

  @override
  String personChipSemantics(String name) {
    return 'Osoba: $name';
  }

  @override
  String removeTagTooltip(String name) {
    return 'Usuń „$name”';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pozostałe tagi ($count)',
      many: 'Jeszcze $count tagów',
      few: 'Jeszcze $count tagi',
      one: 'Jeszcze $count tag',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => 'Tag';

  @override
  String get filterAnyTag => 'Dowolny tag';

  @override
  String get agendasTitle => 'Tematy do omówienia';

  @override
  String agendasPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count osoby',
      many: '$count osób',
      few: '$count osoby',
      one: '$count osoba',
    );
    return '$_temp0';
  }

  @override
  String agendaAddHint(String name) {
    return 'Dodaj temat dla osoby „$name”';
  }

  @override
  String get agendaAddTooltip => 'Dodaj temat do omówienia';

  @override
  String agendaEmpty(String name) {
    return 'Brak tematów do omówienia z osobą „$name”.';
  }

  @override
  String get agendaNotFound => 'Ta osoba już nie istnieje.';

  @override
  String captureChipNewTag(String name) {
    return 'Nowy tag: $name';
  }

  @override
  String get importHintGoogleTasks =>
      'W Google Takeout wybierz Zadania i wyeksportuj je jako JSON. Rozpakuj pobrany plik i wybierz Tasks.json. Listy zostaną w notatkach, a ukończone zadania trafią do listy „Ukończone”.';

  @override
  String get importDuplicateWarning =>
      'Te same dane były już importowane na tym urządzeniu. Ponowny import utworzy duplikaty zadań. Anuluj, jeśli nie chcesz kolejnej kopii.';

  @override
  String get importHintThings =>
      'Wybierz main.sqlite lub plik ZIP z folderem bazy danych Things 3. Na iPhonie lub iPadzie wybierz Settings › General › Diagnostics › Enter Code › 491348 › Send Things Database. Zapisz w Plikach, rozpakuj .aar i skompresuj folder bazy danych do ZIP. Na Macu zamknij Things przed skopiowaniem bazy. Po imporcie ustaw ponownie powtarzanie i przypomnienia.';

  @override
  String importWarnDetailsInNotes(int count) {
    return 'Zadania z dodatkowymi szczegółami w notatkach: $count';
  }

  @override
  String get importWarnThingsRecurrence =>
      'Reguły powtarzania z Things nie są importowane. Szablony cykliczne są pomijane. Po zaimportowaniu zadań ustaw powtarzanie ponownie.';

  @override
  String importWarnSourceReminders(int count) {
    return 'Pominięte ustawienia przypomnień ze źródła: $count';
  }

  @override
  String get importAppleHint =>
      'Wybierz listy przypomnień z tego urządzenia. Import obejmuje tylko otwarte przypomnienia.';

  @override
  String get importAppleChooseLists => 'Wybierz listy';

  @override
  String get importAppleReloadLists => 'Wczytaj listy ponownie';

  @override
  String get importAppleNoLists =>
      'Na tym urządzeniu nie ma dostępnych list przypomnień.';

  @override
  String get importAppleDenied =>
      'Dostęp do Przypomnień jest wyłączony. Zezwól Trayzero na dostęp w ustawieniach iOS i spróbuj ponownie.';

  @override
  String get importAppleUnavailable =>
      'Nie udało się odczytać danych z Przypomnień Apple. Spróbuj ponownie.';

  @override
  String get importAppleListsChanged =>
      'Wybrana lista nie jest już dostępna. Wczytaj listy ponownie i dokonaj wyboru.';

  @override
  String get importAppleLimits =>
      'Przypomnienia Apple pozostaną bez zmian. Tagi, flagi, załączniki, struktura podzadań, priorytety i oryginalne alerty nie są kopiowane. Ponowny import może utworzyć duplikaty.';

  @override
  String get importHintMicrosoftTodo =>
      'Zaloguj się, aby skopiować listy i otwarte zadania. Sprawdź podgląd przed importem. Ponowny import może utworzyć duplikaty.';

  @override
  String get importMicrosoftUnavailable =>
      'Import z Microsoft To Do jest niedostępny w tej wersji.';

  @override
  String get importMicrosoftSignInError =>
      'Logowanie do Microsoft nie powiodło się lub sesja wygasła. Zaloguj się ponownie.';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft nie zezwolił na dostęp do zadań. Sprawdź uprawnienia konta lub skontaktuj się ze swoją organizacją.';

  @override
  String get importMicrosoftNetworkError =>
      'Nie udało się odczytać wszystkich zadań Microsoft. Nic nie zaimportowano. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String importWarnSourceDetails(int count) {
    return 'Zadania z pominiętymi załącznikami, ustawieniami przypomnień lub statusami: $count';
  }

  @override
  String get moreGroupOrganize => 'Porządkowanie';

  @override
  String get moreGroupPreferences => 'Preferencje';

  @override
  String get skipDelegationTitle => 'Pomijaj pytanie o delegowanie';

  @override
  String get skipDelegationDescription =>
      'Po pytaniu o dwie minuty od razu przejdź do pytania o pojedyncze działanie.';

  @override
  String get todaySettingTitle => 'Dzisiaj i planowanie dnia';

  @override
  String get todaySettingDescription =>
      'Dodaje widok „Dzisiaj” do zakładki Działaj. Codziennie rano możesz zaplanować dzień i oznaczyć gwiazdką najważniejsze sprawy. Funkcja jest opcjonalna.';

  @override
  String get moreGroupData => 'Dane';

  @override
  String get moreGroupWorkflow => 'Sposób pracy';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Włączone przypomnienia: $count',
      many: '$count włączonych przypomnień',
      few: '$count włączone przypomnienia',
      one: '$count włączone przypomnienie',
      zero: 'Wszystkie wyłączone',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => 'Wł.';

  @override
  String get moreOff => 'Wył.';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => 'Przypomnienia są zablokowane';

  @override
  String get moreRemindersBlockedBody =>
      'Powiadomienia są wyłączone, więc przypomnienia się nie pojawią.';

  @override
  String get moreBackupFailedTitle => 'Nie udało się utworzyć kopii zapasowej';

  @override
  String get moreBackupFailedBody =>
      'Nie udało się zapisać automatycznej kopii. Sprawdź folder i wolne miejsce.';

  @override
  String get moreFix => 'Napraw';

  @override
  String get moreBackupRestore => 'Kopie zapasowe';

  @override
  String get moreBackupSubtitleOff => 'Automatyczne kopie są wyłączone';

  @override
  String get moreBackupSubtitleFailed => 'Błąd kopii zapasowej';

  @override
  String get moreImportSources => 'Todoist, TickTick, OmniFocus i inne';

  @override
  String get moreSupportTrailing => 'Opcjonalne';

  @override
  String get moreSupportTrailingSupporter => 'Wspierasz';

  @override
  String get moreAboutPrivacy => 'O aplikacji i prywatność';

  @override
  String get moreHowGtdWorks => 'Jak działa GTD';

  @override
  String get moreNudgesGroup => 'Powiadomienia cykliczne';

  @override
  String get moreTimingGroup => 'Godziny przypomnień';

  @override
  String get moreLeadOff => 'Wył.';

  @override
  String get moreLead10 => '10 minut wcześniej';

  @override
  String get moreLead30 => '30 minut wcześniej';

  @override
  String get moreLead60 => '1 godzinę wcześniej';

  @override
  String get moreLead1440 => '1 dzień wcześniej';

  @override
  String moreLeadOther(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuty wcześniej',
      many: '$minutes minut wcześniej',
      few: '$minutes minuty wcześniej',
      one: '$minutes minutę wcześniej',
    );
    return '$_temp0';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przywrócono wpisy ($count).',
      many: 'Przywrócono $count wpisów.',
      few: 'Przywrócono $count wpisy.',
      one: 'Przywrócono $count wpis.',
    );
    return '$_temp0';
  }

  @override
  String get moreBackupEmpty =>
      'Ta kopia zapasowa nie zawiera wpisów do przywrócenia.';

  @override
  String get moreCouldntOpenLink => 'Nie udało się otworzyć linku';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version (kompilacja $build)';
  }

  @override
  String get supportBestValue => 'Najkorzystniejsza opcja';

  @override
  String get importListIntro =>
      'Wybierz, gdzie są teraz Twoje zadania. Przed dodaniem zobaczysz podgląd.';

  @override
  String get importGroupDirect => 'Połącz bezpośrednio';

  @override
  String get importGroupFile => 'Z pliku eksportu';

  @override
  String get importGroupOther => 'Inne źródła';

  @override
  String get importSubGoogleTasks => 'Takeout · Tasks.json';

  @override
  String get importSubTodoist => 'Szablon CSV lub kopia ZIP';

  @override
  String get importSubThings => 'Baza danych ZIP lub main.sqlite';

  @override
  String get importSubTickTick => 'Kopia zapasowa CSV';

  @override
  String importMindwtrRepeatedRows(int count) {
    return 'Pominięte powtarzające się wiersze w pliku: $count.';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return 'Zadania już zaimportowane zostaną pominięte: $count.';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    return 'Zadania do zaimportowania: $imported z $total';
  }

  @override
  String importArchivedTask(String title) {
    return 'Wpis „$title” jest zarchiwizowany i zostanie pominięty.';
  }

  @override
  String importArchivedTasks(int count) {
    return 'Zarchiwizowane zadania do pominięcia: $count';
  }

  @override
  String importCancelledTask(String title) {
    return 'Wpis „$title” jest anulowany i zostanie pominięty.';
  }

  @override
  String importCancelledTasks(int count) {
    return 'Anulowane zadania do pominięcia: $count';
  }

  @override
  String importOneTimeTask(String title) {
    return 'Wpis „$title” zostanie zaimportowany jako zadanie jednorazowe.';
  }

  @override
  String importOneTimeTasks(int count) {
    return 'Zadania do zaimportowania bez powtarzania: $count';
  }

  @override
  String get importStepMindwtr =>
      'W Mindwtr otwórz Settings → Data → Export Backup (JSON). Możesz też użyć eksportu CSV.';

  @override
  String get importNoteMindwtr =>
      'Pierwszy kontekst zostanie kontekstem zadania. Pozostałe konteksty staną się tagami.';

  @override
  String get importSubNirvana => 'Eksport CSV lub JSON';

  @override
  String get importSubOmniFocus => 'Plik lub tekst TaskPaper';

  @override
  String get importSubPlainText => 'Wklej listę, po jednym zadaniu w wierszu';

  @override
  String get importSubApple => 'Wybierz listy na tym urządzeniu';

  @override
  String get importSubMicrosoft => 'Listy i otwarte zadania';

  @override
  String get importChipOnDevice => 'Na urządzeniu';

  @override
  String get importChipSignIn => 'Zaloguj się';

  @override
  String get importBackupFooter => 'Chcesz przywrócić kopię zapasową Trayzero?';

  @override
  String get importBackupFooterLink => 'Kopie zapasowe';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => 'Skopiuj kod';

  @override
  String get importCodeCopied => 'Skopiowano kod';

  @override
  String get importConnect => 'Połącz';

  @override
  String get importStepGoogleTasks1 =>
      'Otwórz Google Takeout i wybierz tylko Zadania.';

  @override
  String get importStepGoogleTasks2 =>
      'Wyeksportuj je jako JSON i rozpakuj pobrany plik.';

  @override
  String get importStepGoogleTasks3 => 'Wybierz poniżej plik Tasks.json.';

  @override
  String get importOpenTakeout => 'Open Google Takeout';

  @override
  String importOpenLinkFailed(String host) {
    return 'Couldn’t open the page. Go to $host in your browser.';
  }

  @override
  String get importSubSplendo => 'Through Google Tasks';

  @override
  String get importStepSplendo1 =>
      'In SplenDO, turn on syncing with Google Tasks and let it finish.';

  @override
  String get importNoteSplendo =>
      'Times and repeats may not come across. Check those tasks after importing. Lists stay in notes; completed tasks go to Done.';

  @override
  String get importNoteGoogleTasks =>
      'Listy zostaną w notatkach, a ukończone zadania trafią do listy „Ukończone”.';

  @override
  String get importStepTodoist1 =>
      'Otwórz menu projektu i wybierz Export as a template (CSV).';

  @override
  String get importStepTodoist2 =>
      'Możesz też zapisać kopię ZIP z Settings › Backups.';

  @override
  String get importStepTodoist3 => 'Wybierz poniżej plik.';

  @override
  String get importStepTickTick1 =>
      'W witrynie TickTick otwórz Settings › Account.';

  @override
  String get importStepTickTick2 =>
      'Otwórz Backup & Import i wybierz Generate Backup (CSV).';

  @override
  String get importStepTickTick3 => 'Wybierz poniżej plik CSV.';

  @override
  String get importStepNirvana1 =>
      'W aplikacji internetowej Nirvana wyeksportuj dane jako CSV lub JSON.';

  @override
  String get importStepNirvana2 => 'Wybierz poniżej plik.';

  @override
  String get importStepOmniFocus1 => 'W OmniFocus zaznacz wybrane projekty.';

  @override
  String get importStepOmniFocus2 => 'Wybierz Edit › Copy as TaskPaper.';

  @override
  String get importStepOmniFocus3 =>
      'Wklej poniżej tekst lub zapisz go do pliku i wybierz plik.';

  @override
  String get importStepPlainText1 =>
      'Skopiuj zadania z dowolnej aplikacji, po jednym zadaniu w wierszu.';

  @override
  String get importStepPlainText2 =>
      'Stuknij „Wklej tekst” poniżej i wklej zadania.';

  @override
  String get importStepPlainText2Desktop =>
      'Kliknij „Wklej tekst” poniżej i wklej zadania.';

  @override
  String get importNotePlainText =>
      'Dostępny jest tylko import zwykłego tekstu. Eksporty baz danych innych aplikacji nie są obsługiwane w tym trybie.';

  @override
  String get importStepApple1 => 'Stuknij „Wybierz listy” poniżej.';

  @override
  String get importStepApple2 =>
      'Gdy pojawi się pytanie, zezwól na dostęp do Przypomnień.';

  @override
  String get importStepApple3 => 'Zaznacz listy do zaimportowania.';

  @override
  String get importNoteApple =>
      'Zaimportowane zostaną tylko otwarte przypomnienia. Dane w Przypomnieniach Apple pozostaną bez zmian.';

  @override
  String get importStepMicrosoft1 =>
      'Stuknij „Połącz” i zaloguj się do Microsoft.';

  @override
  String get importStepMicrosoft2 =>
      'Trayzero skopiuje listy i otwarte zadania.';

  @override
  String get importStepMicrosoft3 => 'Sprawdź podgląd przed importem.';

  @override
  String get importNoteMicrosoft => 'Ponowny import może utworzyć duplikaty.';

  @override
  String get importStepThingsIos1 =>
      'W Things otwórz Settings › General › Diagnostics › Enter Code i wpisz:';

  @override
  String get importStepThingsIos2 =>
      'Stuknij Send Things Database i zapisz bazę w Plikach.';

  @override
  String get importStepThingsIos3 =>
      'W Plikach rozpakuj .aar, a następnie skompresuj folder bazy danych do ZIP.';

  @override
  String get importStepThingsIos4 => 'Wybierz poniżej ten plik ZIP.';

  @override
  String get importStepThingsMac1 => 'Zamknij Things na Macu.';

  @override
  String get importStepThingsMac2 =>
      'Skopiuj plik Things Database.thingsdatabase z folderu Things, a następnie skompresuj kopię do ZIP.';

  @override
  String get importStepThingsMac3 =>
      'Przenieś plik ZIP lub main.sqlite na to urządzenie i wybierz go poniżej.';

  @override
  String get importNoteThings =>
      'Po imporcie ustaw ponownie powtarzanie i przypomnienia.';

  @override
  String get importReviewTitle => 'Podgląd importu';

  @override
  String importFromSource(String source) {
    return 'Źródło: $source';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zadania',
      many: '$count zadań',
      few: '$count zadania',
      one: '$count zadanie',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importuj zadania ($count)',
      many: 'Importuj $count zadań',
      few: 'Importuj $count zadania',
      one: 'Importuj $count zadanie',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return 'Nowe: $newCount · Istniejące: $existingCount';
  }

  @override
  String importShowAll(int count) {
    return 'Pokaż wszystkie ($count)';
  }

  @override
  String get importChooseTitle => 'Choose what to import';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count tasks ticked',
      one: '$count task ticked',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks left out',
      one: '$count task left out',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => 'Select all';

  @override
  String get importClearAll => 'Clear all';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen of $total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Import $count of $total tasks',
      one: 'Import $count of $total task',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => 'Nothing selected';

  @override
  String get importContextsAndTags => 'Konteksty i tagi';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki',
      many: '$count notatek',
      few: '$count notatki',
      one: '$count notatka',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => 'Przypomnienia włączone';

  @override
  String get notificationStatusOnBody =>
      'Przypomnienia pojawią się na tym urządzeniu.';

  @override
  String get notificationStatusOffTitle => 'Przypomnienia wyłączone';

  @override
  String get notificationStatusOffBody =>
      'Przypomnienia są zaplanowane. Pojawią się, gdy zezwolisz na powiadomienia.';

  @override
  String get notificationStatusBlockedTitle => 'Przypomnienia zablokowane';

  @override
  String get notificationStatusBlockedBody =>
      'Powiadomienia Trayzero są wyłączone w ustawieniach systemu. Włącz je tam, aby otrzymywać przypomnienia.';

  @override
  String get notificationActionEnable => 'Włącz powiadomienia';

  @override
  String get notificationActionTurnOn => 'Włącz';

  @override
  String get notificationActionOpenSettings => 'Otwórz Ustawienia';

  @override
  String get notificationPrimerTitle => 'Włączyć przypomnienia?';

  @override
  String get notificationPrimerBody =>
      'Trayzero przypomina o terminach i przeglądzie tygodniowym za pomocą powiadomień na tym urządzeniu. Przypomnienia są planowane lokalnie i nic nie trafia na serwer.\n\nUrządzenie poprosi teraz o zgodę na wyświetlanie powiadomień.';

  @override
  String get notificationPrimerNotNow => 'Nie teraz';

  @override
  String get notificationPrimerContinue => 'Kontynuuj';

  @override
  String get notificationPromptFailed =>
      'Nie udało się wyświetlić prośby o zgodę na powiadomienia.';

  @override
  String get notificationAlreadyOn => 'Przypomnienia są już włączone.';

  @override
  String get notificationOpenedSettings =>
      'Otwarto ustawienia systemu. Włącz powiadomienia dla Trayzero.';

  @override
  String get notificationStayOff =>
      'Przypomnienia pozostają wyłączone. Możesz je włączyć w dowolnym momencie w Więcej → Przypomnienia.';

  @override
  String get notificationNowOn => 'Przypomnienia są włączone.';

  @override
  String get notificationBlocked => 'Powiadomienia Trayzero są zablokowane.';

  @override
  String get exactAlarmSettingsFailed =>
      'Nie udało się otworzyć ustawień dokładnych alarmów.';

  @override
  String get exactAlarmAlreadyOn => 'Dokładne przypomnienia są już włączone.';

  @override
  String get exactAlarmNowOn => 'Dokładne przypomnienia są włączone.';

  @override
  String get exactAlarmStaysOff =>
      'Dokładne przypomnienia pozostają wyłączone. Przypomnienia na najbliższy czas mogą się opóźnić.';

  @override
  String get attachmentRemoved => 'Usunięto załącznik.';

  @override
  String get discardCaptureTitle => 'Odrzucić ten wpis?';

  @override
  String get discardCaptureBody => 'Wpisana treść zostanie utracona.';

  @override
  String get keepEditing => 'Edytuj dalej';

  @override
  String get discard => 'Odrzuć';

  @override
  String get processFiledSnackbar => 'Przypisano.';

  @override
  String get errorLoadTitle => 'Nie udało się wczytać danych';

  @override
  String get errorLoadBody => 'Twoje dane są bezpieczne. Spróbuj ponownie.';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano wpisy do Skrzynki ($count)',
      many: 'Dodano $count wpisów do Skrzynki',
      few: 'Dodano $count wpisy do Skrzynki',
      one: 'Dodano $count wpis do Skrzynki',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => 'Filtruj według projektu';

  @override
  String get projectStatusActive => 'Aktywny';

  @override
  String get projectStatusOnHold => 'Wstrzymany';

  @override
  String get projectStatusSomeday => 'Kiedyś';

  @override
  String get projectStatusDone => 'Ukończony';

  @override
  String get projectStatusDropped => 'Porzucony';

  @override
  String get projectChangeStatus => 'Zmień status';

  @override
  String get projectShare => 'Udostępnij kopię…';

  @override
  String get projectShareTitle => 'Udostępnij kopię';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count otwartego działania',
      many: '$count otwartych działań',
      few: '$count otwarte działania',
      one: '$count otwarte działanie',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sekcji',
      many: '$count sekcji',
      few: '$count sekcje',
      one: '$count sekcja',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => 'Dołącz notatki';

  @override
  String get projectShareIncludeCompleted => 'Dołącz ukończone';

  @override
  String get projectShareCopyNote =>
      'Wysyła kopię. Późniejsze zmiany nie będą synchronizowane.';

  @override
  String get projectShareAction => 'Udostępnij';

  @override
  String get projectShareCopy => 'Kopiuj tekst';

  @override
  String projectShareOpenLink(String link) {
    return 'Otwórz w Trayzero: $link';
  }

  @override
  String get projectShareCopied => 'Skopiowano. Wklej do dowolnej wiadomości.';

  @override
  String get projectShareFailed =>
      'Nie udało się otworzyć udostępniania. Użyj opcji Kopiuj tekst.';

  @override
  String get importSharedProjectNotice =>
      'Ten udostępniony tekst to projekt Trayzero. Zaimportuj go jako kopię albo zachowaj tekst jako jeden wpis w Skrzynce.';

  @override
  String get importSharedAddToInbox => 'Dodaj jako 1 wpis do Skrzynki';

  @override
  String get projectInactiveBanner =>
      'Działania projektu będą ukryte w zakładce Działaj do czasu jego wznowienia.';

  @override
  String get projectMakeActive => 'Wznów projekt';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': 'Projekt jest znów aktywny',
      'onHold': 'Projekt wstrzymany',
      'someday': 'Projekt przeniesiono do listy „Kiedyś”',
      'done': 'Projekt ukończony',
      'dropped': 'Projekt porzucony',
      'other': 'Zmieniono status projektu',
    });
    return '$_temp0';
  }

  @override
  String get projectModePhases => 'Phases';

  @override
  String projectPhaseProgress(int number, int total) {
    return 'Phase $number of $total';
  }

  @override
  String get projectPhasesHint =>
      'Finish each section before the next starts. Unsectioned actions stay independent.';

  @override
  String get projectAllAtOnce => 'All at once';

  @override
  String get projectOneAtATime => 'One at a time';

  @override
  String get projectModeParallel => 'Równoległy';

  @override
  String get projectModeSequential => 'Sekwencyjny';

  @override
  String get projectSequentialHint =>
      'W zakładce Działaj widać tylko pierwszy otwarty krok. Przeciągnij, aby zmienić kolejność.';

  @override
  String get projectStepNext => 'Następny';

  @override
  String get projectStepQueued => 'W kolejce';

  @override
  String get projectStepsSection => 'Kroki';

  @override
  String projectProgressDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String projectDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get projectStepWaiting => 'Waiting';

  @override
  String get projectNextActionPrompt => 'What is the very next physical step?';

  @override
  String get projectReferenceNote => 'Note';

  @override
  String get projectAddSection => 'Dodaj sekcję';

  @override
  String get projectSectionNewTitle => 'Nowa sekcja';

  @override
  String get projectSectionRename => 'Zmień nazwę';

  @override
  String get projectSectionRenameTitle => 'Zmień nazwę sekcji';

  @override
  String get projectSectionNameHint => 'Nazwa sekcji';

  @override
  String get projectSectionMoveUp => 'Przenieś w górę';

  @override
  String get projectSectionMoveDown => 'Przenieś w dół';

  @override
  String get projectSectionDelete => 'Usuń sekcję';

  @override
  String projectSectionDeleted(String name) {
    return 'Usunięto sekcję „$name”';
  }

  @override
  String projectSectionAddAction(String name) {
    return 'Dodaj działanie do „$name”';
  }

  @override
  String get projectSectionOptions => 'Opcje sekcji';

  @override
  String get projectSequentialSectionsHint =>
      'W zakładce Działaj widać pierwszy otwarty krok każdej sekcji. Przeciągnij, aby zmienić kolejność lub sekcję.';

  @override
  String get itemProjectSection => 'Sekcja';

  @override
  String get itemProjectSectionNone => 'Bez sekcji';

  @override
  String get projectAwaitingTooltip =>
      'Projekt postępuje dzięki sprawom oczekującym lub zaplanowanym';

  @override
  String get projectStalledTooltip =>
      'Projekt utknął. Brak następnych działań oraz spraw oczekujących lub zaplanowanych.';

  @override
  String get projectStalledBanner =>
      'Projekt utknął. Nie ma następnych działań ani spraw oczekujących lub zaplanowanych. Dodaj następne działanie, aby go ruszyć.';

  @override
  String get projectAwaitingBanner =>
      'Projekt postępuje tylko dzięki sprawom oczekującym lub zaplanowanym. Możesz dodać następne działanie, aby zapobiec przestojowi po ich zamknięciu.';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count następnego działania',
      many: '$count następnych działań',
      few: '$count następne działania',
      one: '$count następne działanie',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    return 'Oczekujące: $count';
  }

  @override
  String projectsActiveCount(int count) {
    return '$count active';
  }

  @override
  String get projectsFilterLabel => 'Filter projects';

  @override
  String get projectsFilterAll => 'All';

  @override
  String get projectsFilterNoNextAction => 'No next action';

  @override
  String get projectsAllMovingTitle => 'Every active project is moving';

  @override
  String get projectsAllMovingMessage =>
      'Each one has a next action or something it is waiting for.';

  @override
  String get projectsShowAll => 'Show all projects';

  @override
  String get projectRowNextActionHint => 'What\'s the next action?';

  @override
  String projectAddNextActionFor(String project) {
    return 'Add next action to $project';
  }

  @override
  String get projectEditorOr => 'Or';

  @override
  String get projectPutOnHold => 'Put on hold';

  @override
  String get projectMarkDone => 'Mark done';

  @override
  String get projectNextActionSaveHint =>
      'Save, then go to the next project without one';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waiting on $count items',
      one: 'Waiting on $count item',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => 'A step is scheduled on the calendar';

  @override
  String projectMoreSteps(int count) {
    return '$count more';
  }

  @override
  String get projectNextActionLater => 'Next action starts later';

  @override
  String engageHiddenByFilters(int count) {
    return 'Filtry ukrywają następne działania ($count)';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    return '$count hidden by filters';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    return 'Ukryte kroki projektów w kolejce: $count';
  }

  @override
  String completedNextUp(String title) {
    return 'Ukończono. Następnie: $title';
  }

  @override
  String get filterReset => 'Resetuj';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Masz już projekty ($count).',
      many: 'Masz już $count projektów.',
      few: 'Masz już $count projekty.',
      one: 'Masz już $count projekt.',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable => 'Zakupy są teraz niedostępne.';

  @override
  String get purchaseErrProducts =>
      'Nie udało się wczytać produktów. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get purchaseErrOption => 'Ta opcja jest teraz niedostępna.';

  @override
  String get purchaseErrNetwork =>
      'Błąd sieci. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get purchaseErrNotAllowed =>
      'Zakupy są niedozwolone na tym urządzeniu.';

  @override
  String get purchaseErrPending => 'Twój zakup czeka na zatwierdzenie.';

  @override
  String get purchaseErrAlreadyOwned =>
      'Masz już ten produkt. Spróbuj użyć opcji „Przywróć zakupy”.';

  @override
  String get purchaseErrStore =>
      'Wystąpił problem ze sklepem. Spróbuj ponownie później.';

  @override
  String get purchaseErrUnknown =>
      'Wystąpił błąd podczas zakupu. Spróbuj ponownie.';

  @override
  String get backupErrEmpty =>
      'Kopia zapasowa jest pusta. Nie ma danych do zaimportowania.';

  @override
  String get backupErrInvalidJson =>
      'Nieprawidłowy format JSON. Sprawdź, czy wybrano kompletny, niezmieniony plik kopii zapasowej Trayzero.';

  @override
  String get backupErrNotBackup => 'Ten plik nie jest kopią zapasową Trayzero.';

  @override
  String get backupErrNewerVersion =>
      'Kopia zapasowa została utworzona w nowszej wersji aplikacji. Zaktualizuj Trayzero i ponów import.';

  @override
  String get backupErrUnrecognized =>
      'Nie rozpoznano pliku jako kopii zapasowej Trayzero.';

  @override
  String get backupErrInvalidData =>
      'Ta kopia zawiera nieprawidłowe dane i nie można jej zaimportować.';

  @override
  String get backupErrReminders =>
      'Dane zostały przywrócone, ale nie udało się odświeżyć niektórych przypomnień. Ponów import, aby je odświeżyć.';

  @override
  String get backupErrRestoreFailed =>
      'Wystąpił błąd podczas przywracania. Dane na urządzeniu pozostały bez zmian.';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '$count wpis',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projektu',
      many: '$count projektów',
      few: '$count projekty',
      one: '$count projekt',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kontekstu',
      many: '$count kontekstów',
      few: '$count konteksty',
      one: '$count kontekst',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obszaru',
      many: '$count obszarów',
      few: '$count obszary',
      one: '$count obszar',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count załącznika',
      many: '$count załączników',
      few: '$count załączniki',
      one: '$count załącznik',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przeglądu',
      many: '$count przeglądów',
      few: '$count przeglądy',
      one: '$count przegląd',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => 'Przywróć z folderu kopii zapasowych';

  @override
  String get restoreFolderIntro =>
      'Wybierz folder, w którym Trayzero zapisuje kopie, np. folder iCloud Drive, Google Drive lub Syncthing. Przywracanie scali kopię z danymi na urządzeniu bez usuwania wpisów obecnych tylko tutaj.';

  @override
  String get restoreFolderChoose => 'Wybierz folder kopii zapasowych';

  @override
  String get restoreFolderChange => 'Wybierz inny folder';

  @override
  String restoreFolderFrom(String name) {
    return 'Folder: $name';
  }

  @override
  String get restoreFolderEmpty =>
      'W tym folderze nie znaleziono kopii zapasowych Trayzero.';

  @override
  String get restoreFolderFailed =>
      'Nie udało się otworzyć folderu. Sprawdź, czy jest nadal dostępny, lub wybierz go ponownie.';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '$count wpis',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => 'Nie można odczytać pliku';

  @override
  String get restoreFolderReading => 'Odczytywanie…';

  @override
  String get onboardingRestoreAction => 'Przywróć kopię zapasową Trayzero';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Od $days dni nie utworzono kopii zapasowej.',
      one: 'Od $days dnia nie utworzono kopii zapasowej.',
    );
    return '$_temp0';
  }

  @override
  String get folderBackupRepairHint =>
      'Jeśli kopie przestały się tworzyć, wybierz folder ponownie.';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Brak nowej kopii od $days dni',
      one: 'Brak nowej kopii od $days dnia',
    );
    return '$_temp0 · stuknij, aby naprawić';
  }

  @override
  String get backupPromptTitle => 'Twórz automatyczne kopie zapasowe zadań';

  @override
  String get backupPromptBody =>
      'Masz już dużo wpisów. Wybierz folder w chmurze lub aplikacji do synchronizacji, a Trayzero zachowa tam 10 najnowszych kopii. Funkcja służy do tworzenia kopii zapasowych bez synchronizowania wpisów.';

  @override
  String get backupPromptAction => 'Wybierz folder';

  @override
  String get backupPromptDismiss => 'Nie, dziękuję';

  @override
  String backupCardHealthy(String date) {
    return 'Zapisano kopię: $date';
  }

  @override
  String get backupCardOffBody =>
      'Włącz, aby zapisywać kopię w folderze po każdej zmianie.';

  @override
  String get backupCardTurnOn => 'Włącz';

  @override
  String get backupCardChooseAgain => 'Wybierz folder ponownie';

  @override
  String get backupCardTryAgain => 'Spróbuj ponownie';

  @override
  String get backupGroupBackUp => 'Tworzenie kopii';

  @override
  String get backupGroupRestore => 'Przywracanie';

  @override
  String get backupAutoTitle => 'Automatyczne kopie zapasowe';

  @override
  String get backupAutoSubtitle => 'Po każdej zmianie';

  @override
  String get backupFolderTitle => 'Folder kopii zapasowych';

  @override
  String get backupDesktopSave => 'Zapisz kopię zapasową…';

  @override
  String get backupDesktopSaveSubtitle =>
      'Przenieś dane za pomocą pliku kopii zapasowej';

  @override
  String get backupDesktopOpen => 'Otwórz kopię zapasową…';

  @override
  String get backupDesktopFootnote =>
      'Aby przenieść dane, zapisz kopię zapasową na jednym urządzeniu i otwórz ją na drugim.';

  @override
  String get backupDesktopReading => 'Otwieranie kopii zapasowej…';

  @override
  String get backupDesktopSaving => 'Zapisywanie kopii zapasowej…';

  @override
  String get backupDesktopSaved => 'Zapisano kopię zapasową.';

  @override
  String get backupDesktopOpenError =>
      'Nie udało się odczytać pliku kopii. Sprawdź, czy jest dostępny, i spróbuj ponownie.';

  @override
  String get backupDesktopSaveError =>
      'Nie udało się zapisać kopii. Spróbuj ponownie lub wybierz inne miejsce.';

  @override
  String get backupDesktopNeverSaved => 'Jeszcze nie zapisano';

  @override
  String get backupDesktopLastSavedToday => 'Ostatnio zapisano dzisiaj';

  @override
  String get backupDesktopLastSavedYesterday => 'Ostatnio zapisano wczoraj';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ostatnio zapisano $days dnia temu',
      many: 'Ostatnio zapisano $days dni temu',
      few: 'Ostatnio zapisano $days dni temu',
      one: 'Ostatnio zapisano $days dzień temu',
    );
    return '$_temp0';
  }

  @override
  String get backupDesktopPromptTitle => 'Zapisz kopię zapasową zadań';

  @override
  String get backupDesktopPromptBody =>
      'Twoje zadania są przechowywane tylko na tym komputerze. Zapisz plik kopii zapasowej w bezpiecznym miejscu, na przykład w folderze w chmurze lub na dysku zewnętrznym.';

  @override
  String get backupDesktopPromptDismiss => 'Nie teraz';

  @override
  String get backupExportTitle => 'Eksportuj kopię';

  @override
  String get backupExportSubtitle =>
      'Udostępnij jednorazowo plik kopii zapasowej';

  @override
  String get backupRestoreTitle => 'Przywróć kopię zapasową';

  @override
  String get backupRestoreRowSubtitle => 'Z folderu lub pliku';

  @override
  String get backupRestoreSheetBody =>
      'Wybierz miejsce, w którym jest kopia. Zobaczysz jej zawartość przed wprowadzeniem zmian.';

  @override
  String get backupRestoreFromFolder => 'Z folderu kopii zapasowych';

  @override
  String get backupRestoreFromFolderHint => 'Zalecane · wybierz zapisaną kopię';

  @override
  String get backupRestoreFromFile => 'Z pliku';

  @override
  String get backupRestoreFromFileHint => 'Kopia zapasowa Trayzero (.json)';

  @override
  String get backupRestorePaste => 'Wklej zawartość kopii';

  @override
  String get backupFootnote =>
      'Trayzero zapisuje kopie zapasowe. Folder między urządzeniami przenosi Twoja chmura lub aplikacja do synchronizacji.';

  @override
  String get backupCardJustNow => 'Kopię zapisano przed chwilą';

  @override
  String backupCardMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Kopię zapisano $minutes minuty temu',
      many: 'Kopię zapisano $minutes minut temu',
      few: 'Kopię zapisano $minutes minuty temu',
      one: 'Kopię zapisano $minutes minutę temu',
    );
    return '$_temp0';
  }

  @override
  String backupCardHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Kopię zapisano $hours godziny temu',
      many: 'Kopię zapisano $hours godzin temu',
      few: 'Kopię zapisano $hours godziny temu',
      one: 'Kopię zapisano $hours godzinę temu',
    );
    return '$_temp0';
  }

  @override
  String get backupCardYesterday => 'Kopię zapisano wczoraj';

  @override
  String get backupHowItWorks => 'Jak to działa';

  @override
  String get backupHowTitle => 'Jak działają kopie zapasowe';

  @override
  String get backupHowSaves =>
      'Po każdej zmianie Trayzero zapisuje w wybranym folderze kopię danych w formacie JSON i zachowuje 10 najnowszych kopii.';

  @override
  String get backupHowSync =>
      'Twój dostawca chmury lub aplikacja do synchronizacji, np. iCloud Drive, Google Drive lub Syncthing, przenosi folder na pozostałe urządzenia. Trayzero samodzielnie nie przesyła ani nie synchronizuje danych.';

  @override
  String get backupHowMove =>
      'Aby przenieść dane na inne urządzenie, wybierz „Przywróć kopię zapasową”, a następnie „Z folderu kopii zapasowych”.';

  @override
  String get microphoneAccessDenied =>
      'Dostęp do mikrofonu jest wyłączony. Zezwól na niego w Ustawieniach, aby nagrywać notatki głosowe.';

  @override
  String get filterTimeEnergy => 'Czas i energia';

  @override
  String get clearDate => 'Wyczyść datę';

  @override
  String get reorderHandle => 'Przeciągnij, aby zmienić kolejność';

  @override
  String get todayReorderPriorityOff =>
      'Highest priority first is off, so your order is kept.';

  @override
  String get calendarConnectionTitle => 'Połączenie z kalendarzem';

  @override
  String get calendarTogether => 'Wszystkie plany w jednym miejscu';

  @override
  String get calendarConnectionIntro =>
      'Zobacz zaplanowane sprawy z Trayzero obok pozostałych wydarzeń dnia.';

  @override
  String get calendarConnect => 'Połącz kalendarz';

  @override
  String get calendarScope =>
      'Publikowane są tylko wpisy zaplanowane w Kalendarzu Trayzero. Zwykłe terminy zadań pozostają w Trayzero.';

  @override
  String get calendarAutomatic => 'Automatyczne aktualizacje';

  @override
  String get calendarAutomaticHelp =>
      'Aktualizuje kalendarz podczas korzystania z Trayzero i po ponownym otwarciu aplikacji.';

  @override
  String get calendarPaused => 'Wstrzymano';

  @override
  String get calendarConnected => 'Połączono';

  @override
  String get calendarNeedsAttention => 'Wymaga sprawdzenia';

  @override
  String get calendarPauseHelp =>
      'Istniejące wydarzenia pozostaną w kalendarzu. Zmiany zaczekają do wznowienia aktualizacji lub użycia opcji „Aktualizuj teraz”.';

  @override
  String calendarLinkedCount(int count) {
    return 'Powiązane wydarzenia: $count';
  }

  @override
  String calendarLastUpdated(String when) {
    return 'Ostatnia aktualizacja: $when';
  }

  @override
  String get calendarChangesWaiting => 'Zmiany oczekują na aktualizację';

  @override
  String get calendarUpdateNow => 'Aktualizuj teraz';

  @override
  String get calendarManage => 'Zarządzaj połączeniem';

  @override
  String get calendarWorking => 'Aktualizowanie połączenia z kalendarzem…';

  @override
  String get calendarRestoreAccess => 'Przywróć dostęp';

  @override
  String get calendarUpdateFailed =>
      'Nie udało się zastosować niektórych zmian. Powyżej widnieje ostatnia udana aktualizacja. Spróbuj ponownie, aby dokończyć aktualizację.';

  @override
  String get calendarRemovalPending => 'Oczekiwanie na usunięcie';

  @override
  String calendarRemoveFailed(int count) {
    return 'Nie udało się usunąć wydarzeń ($count). Automatyczne aktualizacje zostały wstrzymane. Ponów usuwanie lub rozłącz kalendarz i zachowaj pozostałe wydarzenia.';
  }

  @override
  String get calendarSaveFailed =>
      'Nie udało się zapisać zmiany. Sprawdź ustawienia połączenia i spróbuj ponownie.';

  @override
  String get calendarNoWritable =>
      'Brak kalendarzy z uprawnieniami do zapisu. Dodaj kalendarz w ustawieniach kalendarza urządzenia i spróbuj ponownie.';

  @override
  String get calendarChangeDestination => 'Zmień kalendarz docelowy';

  @override
  String get calendarChooseDestination => 'Wybierz kalendarz';

  @override
  String get calendarMoveHelp =>
      'Powiązane wydarzenia zostaną przeniesione do nowego kalendarza. Pozostałe wydarzenia zostaną na swoim miejscu. Ustawienie automatycznych aktualizacji się nie zmieni.';

  @override
  String calendarSetupCount(int count) {
    return 'Zaplanowane wpisy do opublikowania: $count. Istniejące powiązane wydarzenia zostaną wykorzystane ponownie, jeśli są dostępne.';
  }

  @override
  String get calendarMoveEvents => 'Przenieś powiązane wydarzenia';

  @override
  String get calendarConnectAndAdd => 'Połącz i dodaj wydarzenia';

  @override
  String get calendarDisconnect => 'Rozłącz kalendarz';

  @override
  String get calendarDisconnectQuestion => 'Rozłączyć kalendarz?';

  @override
  String get calendarDisconnectHelp =>
      'Zdecyduj, co zrobić z powiązanymi wydarzeniami. Wpisy Trayzero i wydarzenia spoza połączenia pozostaną bez zmian.';

  @override
  String get calendarKeepEvents => 'Zachowaj wydarzenia w kalendarzu';

  @override
  String get calendarKeepHelp =>
      'Zatrzymaj aktualizacje i pozostaw wydarzenia na miejscu. Ponowne połączenie może wykorzystać istniejące powiązania.';

  @override
  String calendarRemoveEvents(int count) {
    return 'Usuń powiązane wydarzenia ($count)';
  }

  @override
  String get calendarRemoveHelp =>
      'Usuń tylko wydarzenia powiązane z tym połączeniem. Jeśli nie uda się ich usunąć, możesz ponowić próbę.';

  @override
  String get calendarHowItWorks => 'Jak działają powiązane wydarzenia';

  @override
  String get calendarRules =>
      'Trayzero publikuje zaplanowane wpisy z Kalendarza w wybranym kalendarzu urządzenia. Zwykłe terminy zadań są pomijane.\n\nEdytuj tytuły, notatki, godziny i powtarzanie powiązanych wydarzeń w Trayzero. Aktualizacja może nadpisać zmiany wprowadzone w aplikacji kalendarza. Wydarzenia trwają obecnie godzinę.\n\nUkończenie wpisu, wyrzucenie go do kosza lub przeniesienie poza Kalendarz usuwa powiązane wydarzenie przy następnej aktualizacji. Seria cykliczna przechodzi do kolejnego wystąpienia.\n\nWstrzymanie zachowuje wydarzenia i ich powiązania. Przy rozłączaniu możesz zachować lub usunąć powiązane wydarzenia. Rozłączenie nie usuwa wpisów Trayzero.\n\nElementy oznaczone jako „Tylko obecność” zachowują swoje wydarzenie po jego zakończeniu.';

  @override
  String get calendarBringEvents => 'Importuj wydarzenia do Trayzero';

  @override
  String get calendarImportCopies =>
      'Wybierz wydarzenia do skopiowania do Skrzynki lub Kalendarza. Późniejsze zmiany oryginalnych wydarzeń nie zaktualizują kopii. Oryginały pozostaną bez zmian.';

  @override
  String get calendarChooseEvents => 'Wybierz wydarzenia';

  @override
  String get calendarImportSource => 'Wybierz kalendarz źródłowy';

  @override
  String get calendarImportDestination => 'Dodaj wybrane wydarzenia do';

  @override
  String calendarAddSelected(int count) {
    return 'Dodaj wydarzenia ($count)';
  }

  @override
  String get calendarNoImportEvents =>
      'Brak nowych wydarzeń do importu. Pomijamy wydarzenia już dodane lub powiązane z Trayzero. Sprawdzamy ostatnie 7 dni i najbliższy rok.';

  @override
  String get calendarImportFailed =>
      'Nie udało się zaimportować wydarzeń. Sprawdź dostęp do kalendarza i spróbuj ponownie.';

  @override
  String get calendarDeviceHelp =>
      'Trayzero używa kalendarza urządzenia. Konto Trayzero nie jest potrzebne. Jeśli kalendarz jest udostępniony, mogą go widzieć inne osoby z dostępem.';

  @override
  String planFollowUpOnDate(String date) {
    return 'Przypomnij się: $date';
  }

  @override
  String planScheduledOnDate(String date) {
    return 'Zaplanowano: $date';
  }

  @override
  String get rateTrayzero => 'Oceń Trayzero';

  @override
  String get sendFeedback => 'Prześlij opinię';

  @override
  String get feedbackEmailSubject => 'Trayzero feedback';

  @override
  String get referenceBrowse => 'Przeglądaj wszystkie';

  @override
  String referenceBrowseCount(int count) {
    return 'Przeglądaj wszystkie materiały ($count)';
  }

  @override
  String get referenceNewSection => 'Nowa sekcja';

  @override
  String get referenceFile => 'Wybierz sekcję';

  @override
  String get referenceSectionLabel => 'Sekcja';

  @override
  String get referenceAll => 'Wszystkie materiały';

  @override
  String get referenceUnfiled => 'Bez przypisania';

  @override
  String get referenceLoadError => 'Nie udało się wczytać materiałów.';

  @override
  String backupReferenceSections(int count) {
    return 'Sekcje materiałów ($count)';
  }

  @override
  String get somedayNoSection => 'No section';

  @override
  String get somedayMoveToSection => 'Move to section';

  @override
  String get somedayMoveToSectionAction => 'Move to section…';

  @override
  String get somedayOpenList => 'Open Someday / Maybe';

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
    return 'Items that will move to No section: $count.';
  }

  @override
  String get somedaySectionLabel => 'Someday section';

  @override
  String backupSomedaySections(int count) {
    return 'Someday sections ($count)';
  }

  @override
  String get prioritySection => 'Priorytet';

  @override
  String get actionPriorities => 'Używaj priorytetów działań';

  @override
  String get actionPrioritiesDescription =>
      'Ustawiaj priorytety podczas doprecyzowania i sortuj następne działania według ważności.';

  @override
  String get highestPriorityFirst => 'Najwyższy priorytet na początku';

  @override
  String get usualOrder => 'Zwykła kolejność';

  @override
  String get priorityLow => 'Niski';

  @override
  String get priorityMedium => 'Średni';

  @override
  String get priorityHigh => 'Wysoki';

  @override
  String priorityLabel(String level) {
    return 'Priorytet: $level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return 'Co dalej w projekcie „$project”?';
  }

  @override
  String get nextStepPromptMessage =>
      'To był ostatni otwarty krok tego projektu. Dodaj następne działanie, aby kontynuować.';

  @override
  String get nextStepPromptCompleteProject => 'Oznacz projekt jako ukończony';

  @override
  String get nextStepPromptNotNow => 'Nie teraz';

  @override
  String get projectAddReference => 'Dodaj materiał referencyjny';

  @override
  String projectReferenceCount(int count) {
    return 'Materiały referencyjne ($count)';
  }

  @override
  String projectShowAllReferences(int count) {
    return 'Pokaż wszystkie materiały ($count)';
  }

  @override
  String get projectShowFewerReferences => 'Pokaż mniej materiałów';

  @override
  String get projectRemoveReference => 'Usuń z projektu';

  @override
  String get projectReferenceRemoved =>
      'Usunięto z projektu. Materiał pozostaje w materiałach referencyjnych.';

  @override
  String get projectDeleteReference => 'Usuń materiał referencyjny';

  @override
  String get projectDeleteReferenceTitle => 'Usunąć materiał referencyjny?';

  @override
  String get projectDeleteReferenceBody =>
      'Materiał referencyjny i wszystkie jego załączniki zostaną trwale usunięte.';

  @override
  String get trayzeroHelp => 'Pomoc Trayzero';

  @override
  String get appointmentSwitch => 'Tylko obecność';

  @override
  String get appointmentSwitchHelp => 'Zamyka się samo po zakończeniu';

  @override
  String get clarifyAppointmentDoor => 'Appointment or event to attend';

  @override
  String get clarifyAppointmentQuestion =>
      'Is it an appointment or event to attend?';

  @override
  String get clarifyAppointment => 'Appointment';

  @override
  String get calendarLengthOther => 'Other';

  @override
  String get calendarLengthOtherTitle => 'Length in minutes';

  @override
  String calendarLengthOtherError(int max) {
    return 'Enter 1 to $max minutes';
  }

  @override
  String get allDaySwitch => 'Cały dzień';

  @override
  String get allDaySwitchHelp => 'Na dzień, nie na godzinę';

  @override
  String get unscheduleTooltip => 'Unschedule';

  @override
  String get unscheduledSnackbar => 'Unscheduled. Moved to Next actions.';

  @override
  String get calendarLengthHint =>
      'Ustala też czas trwania. Bez wartości: 1 godzina.';

  @override
  String get reviewCalendarLookBack =>
      'Ostatnie 7 dni: coś wymaga dalszych kroków?';

  @override
  String get reviewCalendarAhead => 'Otwarte i nadchodzące';

  @override
  String get shareLinkBroken =>
      'Ten link do udostępnionej listy jest niekompletny lub wymaga nowszej wersji Trayzero.';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things scheduled or due',
      one: '$count thing scheduled or due',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count more',
      one: 'Show $count more',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => 'Show less';

  @override
  String get datePickerAddTime => 'Add a time';

  @override
  String datePickerNoTimeHelp(String time) {
    return 'Without one, you\'re reminded at $time';
  }

  @override
  String get datePickerRemoveTime => 'Remove time';

  @override
  String get projectSetupFirstActionHint =>
      'Add the first next action. Each step can have its own Due by date.';

  @override
  String get syncTitle => 'Sync devices';

  @override
  String get syncRowOn => 'On';

  @override
  String get syncNeedsAttention => 'Needs attention';

  @override
  String get syncIntro =>
      'Keep Trayzero the same on your phone, tablet and computer. Changes travel through a folder you choose, such as one Syncthing keeps in step, encrypted so only your devices can read them. Nothing goes through Trayzero\'s servers.';

  @override
  String get syncDeviceNameLabel => 'This device\'s name';

  @override
  String get syncChooseFolder => 'Choose sync folder';

  @override
  String get syncChooseFolderHelp =>
      'Pick an empty folder to start, or the folder your other devices already sync to.';

  @override
  String get syncCreateTitle => 'Start syncing here?';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzero will set up “$folder” for syncing and add this device\'s lists to it. Add your other devices by choosing the same folder on them.';
  }

  @override
  String get syncCreateAction => 'Start syncing';

  @override
  String get syncKeySavePrompt =>
      'Sync is on. Save your sync key somewhere safe: it lets a device join when no other is at hand.';

  @override
  String get syncJoinTitle => 'Join your devices';

  @override
  String get syncJoinWaiting =>
      'Open Trayzero on one of your other devices and go to More → Sync devices. It will ask whether to let this device in.';

  @override
  String get syncJoinCompareCode =>
      'Check that your other device shows this same code, then approve there.';

  @override
  String get syncJoinDeclined =>
      'Your other device declined. You can try again.';

  @override
  String get syncJoined => 'This device now syncs with your others.';

  @override
  String get syncJoinWithKey => 'Use a sync key instead';

  @override
  String get syncKeyFieldLabel => 'Sync key';

  @override
  String get syncKeyInvalid =>
      'That isn\'t a Trayzero sync key. Check for a typo.';

  @override
  String get syncKeyWrong => 'That key doesn\'t open the sync in this folder.';

  @override
  String get syncJoinAction => 'Join';

  @override
  String get syncNewerFormat =>
      'Another device uses a newer Trayzero. Update Trayzero on this device first.';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String syncLastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get syncNotYet => 'Not synced yet';

  @override
  String get syncSyncedJustNow => 'Synced just now';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return 'Synced $minutes min ago';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '$hours hour',
    );
    return 'Synced $_temp0 ago';
  }

  @override
  String get syncSidebarNeedsAttention => 'Sync needs attention';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '$device last synced $date';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices haven\'t synced lately',
      one: '$count device hasn\'t synced lately',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return 'Changes from $device since $date may be missing.';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recent changes from $count devices may be missing.',
      one: 'Recent changes from $count device may be missing.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncFolderLabel => 'Folder';

  @override
  String get syncChooseFolderAgain => 'Choose folder again';

  @override
  String get syncDevices => 'Devices';

  @override
  String get syncThisDevice => 'This device';

  @override
  String syncLastSeen(String time) {
    return 'Last seen $time';
  }

  @override
  String syncRequestTitle(String name) {
    return '“$name” wants to join';
  }

  @override
  String get syncRequestReview => 'Review';

  @override
  String syncApproveTitle(String name) {
    return 'Let “$name” in?';
  }

  @override
  String syncApproveWaiting(String name) {
    return 'Waiting for “$name” to show its code…';
  }

  @override
  String syncApproveCompare(String name) {
    return 'Approve only if “$name” shows this same code.';
  }

  @override
  String get syncApprove => 'Approve';

  @override
  String get syncDecline => 'Decline';

  @override
  String get syncApproveElsewhere =>
      'Another of your devices already answered.';

  @override
  String syncApproveWithdrawn(String name) {
    return '“$name” stopped asking.';
  }

  @override
  String syncApproved(String name) {
    return '“$name” can now sync.';
  }

  @override
  String get syncShowKey => 'Show sync key';

  @override
  String get syncKeyExplain =>
      'With this key, a device can join even when no other device is at hand. Keep it private: anyone with it and the folder can read your lists.';

  @override
  String get syncCopyKey => 'Copy key';

  @override
  String get syncKeyCopied => 'Sync key copied';

  @override
  String get syncLeave => 'Stop syncing on this device';

  @override
  String get syncLeaveBody =>
      'Your lists stay on this device, and your other devices keep syncing without it. To sync again, join again.';

  @override
  String get syncLeaveAction => 'Stop syncing';

  @override
  String get syncReidentified =>
      'This device was restored from a copy, so it now syncs as a new device.';

  @override
  String get syncIssueLocation =>
      'Trayzero can\'t reach the sync folder. It may have moved, or access was removed.';

  @override
  String get syncIssueMissingKey =>
      'This device no longer has the sync key, for example after a restore. Stop syncing here, then join again.';

  @override
  String get syncIssueDifferentSpace =>
      'The folder now holds a different sync. Choose your sync folder again.';

  @override
  String get syncIssueDamaged =>
      'A file in the sync folder can\'t be read yet. If your folder is still copying, this clears on its own.';

  @override
  String get syncIssueFailed =>
      'The last sync didn\'t finish. Trayzero will try again.';

  @override
  String get syncActionFailed => 'That didn\'t work. Try again.';

  @override
  String get syncWrongFolder => 'That folder holds a different sync.';

  @override
  String get syncDeviceNameAndroid => 'Android phone';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'Windows PC';

  @override
  String get syncDeviceNameLinux => 'Linux computer';

  @override
  String get syncRenameTitle => 'Rename this device';

  @override
  String get syncKeyQrHint =>
      'A device that is joining can scan this code instead of typing the key.';

  @override
  String get syncKeyQrLabel => 'QR code of your sync key';

  @override
  String get syncScanKey => 'Scan QR code';

  @override
  String get syncScanTitle => 'Scan your sync key';

  @override
  String get syncScanHint =>
      'Point the camera at the QR code that “Show sync key” displays on a device that already syncs.';

  @override
  String get syncScanNotKey => 'That QR code isn\'t a Trayzero sync key.';

  @override
  String get syncScanDenied =>
      'Trayzero needs camera access to scan the code. Allow it in your device\'s settings, or type the key instead.';

  @override
  String get syncScanUnavailable =>
      'The camera isn\'t available. Type the key instead.';

  @override
  String get syncScanType => 'Type the key instead';

  @override
  String get syncJoinHasData =>
      'This device already has lists of its own. What should happen to them when it joins your other devices?';

  @override
  String get syncJoinMerge => 'Merge';

  @override
  String get syncJoinMergeHelp =>
      'Add what\'s here to your other devices\' lists. Where they already have the same item, their copy is kept. Items you made separately on each device stay separate. A backup is saved first.';

  @override
  String get syncJoinReplace => 'Replace this device\'s data';

  @override
  String get syncJoinReplaceHelp =>
      'Delete what is on this device and use your other devices\' lists instead. A backup is saved first.';

  @override
  String get syncReplaceTitle => 'Replace this device\'s data?';

  @override
  String get syncReplaceBody =>
      'Everything in Trayzero on this device (items, projects, contexts, tags and attachments) will be deleted and replaced with the lists from your other devices. Settings, reminder preferences and calendar choices on this device stay.';

  @override
  String syncReplaceBackupFolder(String folder) {
    return 'Before anything is deleted, Trayzero saves a backup of this device to your backup folder “$folder”.';
  }

  @override
  String get syncReplaceBackupShare =>
      'Before anything is deleted, Trayzero opens the share sheet so you can save a backup of this device somewhere safe. If you close it without saving, nothing is changed.';

  @override
  String get syncReplaceBackupFile =>
      'Before anything is deleted, Trayzero asks where to save a backup of this device. If you cancel, nothing is changed.';

  @override
  String get syncReplaceAction => 'Back up and replace';

  @override
  String syncReplacedInFolder(String folder) {
    return 'This device now has your other devices\' lists. Its earlier data is backed up in your backup folder “$folder”. More → Backup & restore can bring it back.';
  }

  @override
  String get syncReplacedSaved =>
      'This device now has your other devices\' lists. Keep the backup you just saved: More → Backup & restore can bring the earlier data back.';

  @override
  String get syncReplaceNothing =>
      'Your other devices haven\'t synced any lists yet, so there is nothing to replace this device\'s data with. Let one of them sync first, or choose Merge.';

  @override
  String get syncReplaceNotReady =>
      'Your other devices are still preparing their data. Nothing was changed. Try again in a few minutes.';

  @override
  String get syncReplaceNoBackup =>
      'The backup wasn\'t saved, so nothing was changed.';

  @override
  String get syncReplaceSavedTitle => 'Is the backup saved?';

  @override
  String get syncReplaceSavedBody =>
      'The share sheet cannot tell whether the file was kept. Replacing removes this device\'s data, so only continue if you saved the backup and can open it again.';

  @override
  String get syncReplaceSavedNo => 'Not saved';

  @override
  String get syncReplaceSavedYes => 'Yes, it\'s saved';

  @override
  String get syncReplaceChanged =>
      'Something on this device was edited after the backup was made, so nothing was changed. Try again to make a new backup.';

  @override
  String syncSafetyBackupFolder(String folder) {
    return 'The backup goes to your backup folder “$folder”.';
  }

  @override
  String get syncSafetyBackupShare =>
      'Trayzero opens the share sheet so you can save the backup somewhere safe. If you close it without saving, nothing is changed.';

  @override
  String get syncSafetyBackupStillGood =>
      'The backup you just saved is still up to date, so you don\'t need another.';

  @override
  String get syncSafetyBackupFile =>
      'Trayzero asks where to save the backup. If you cancel, nothing is changed.';

  @override
  String get syncSafetyBackupSavedBody =>
      'The share sheet cannot tell whether the file was kept. Only continue if you saved the backup and can open it again.';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items from this device were added to your other devices\' lists.',
      one:
          '$count item from this device was added to your other devices\' lists.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items here were different on your other devices, so they now have their copy.',
      one:
          '$count item here was different on your other devices, so it now has their copy.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return 'A backup from before joining is in your backup folder “$folder”. More → Backup & restore can bring it back.';
  }

  @override
  String get syncMergeBackupSaved =>
      'Keep the backup you saved before joining: More → Backup & restore can bring it back.';

  @override
  String get syncRestoreAllDevices =>
      'Sync is on, so this restore reaches all your synced devices: the backup\'s version of each item replaces theirs. A backup of this device is saved first.';

  @override
  String get syncSetupIntro =>
      'Keep your Trayzero lists in sync across devices. Choose how your devices will connect.';

  @override
  String get syncSharedFolder => 'Shared folder';

  @override
  String get syncLanTitle => 'Local device sync';

  @override
  String get syncBluetoothFallback => 'Bluetooth fallback';

  @override
  String get syncBluetoothHostHelp =>
      'Use Bluetooth when nearby devices can’t reach this Mac over Wi-Fi.';

  @override
  String get syncBluetoothHostFailed =>
      'Turn on Bluetooth and allow Trayzero in Mac System Settings, then try again.';

  @override
  String get syncBluetoothPermissionHelp =>
      'Allow Bluetooth access for Trayzero to sync with your Mac, or connect both devices to the same Wi-Fi.';

  @override
  String get syncBluetoothOffHelp =>
      'Turn on Bluetooth on both devices or reconnect them to the same Wi-Fi.';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero couldn’t verify this Mac’s identity. Check that you’re connecting to the Mac you paired.';

  @override
  String get syncBluetoothQrHelp =>
      'Wi-Fi is unavailable. Keep the mobile device near this Mac with Bluetooth on.';

  @override
  String get syncBluetoothRunning => 'Syncing over Bluetooth';

  @override
  String get syncBluetoothSynced => 'Synced over Bluetooth';

  @override
  String get syncLanHost => 'Host sync on this Mac';

  @override
  String get syncLanHostHelp => 'Pair a mobile device on the same Wi-Fi.';

  @override
  String get syncLanScan => 'Scan pairing QR code';

  @override
  String get syncLanScanHint =>
      'Point your camera at the code shown by Trayzero on your Mac.';

  @override
  String get syncLanScanInvalid =>
      'That QR code isn’t a Trayzero Wi-Fi pairing code.';

  @override
  String get syncLanCameraDenied =>
      'Allow camera access for Trayzero in system settings to scan the pairing code.';

  @override
  String get syncLanCameraUnavailable =>
      'Trayzero couldn’t open your camera. Close other apps using it and try again.';

  @override
  String get syncLanPairDevice => 'Pair a mobile device';

  @override
  String get syncLanQrHint =>
      'On iPhone or Android, open Sync devices in Trayzero and tap Connect to a Mac. On Android, you can also scan with your camera or WeChat.';

  @override
  String get syncLanQrLegacy => 'Show code for older Trayzero versions';

  @override
  String get syncLanQrLegacyHint =>
      'Open Sync devices in Trayzero and tap Connect to a Mac to scan this code.';

  @override
  String get syncLanQrLabel => 'Trayzero device pairing QR code';

  @override
  String get syncLanNewCode => 'Refresh code';

  @override
  String get syncLanJoinTitle => 'Sync your lists together?';

  @override
  String get syncLanJoinFailed =>
      'Check that your Mac is awake with Trayzero open and both devices are on the same Wi-Fi, then scan a fresh code.';

  @override
  String get syncLanHostStatus =>
      'Keep this Mac awake and Trayzero open when your devices sync.';

  @override
  String get syncLanHostUnavailable =>
      'Couldn’t start Wi-Fi sync on this Mac. Check its network connection and allow local network access for Trayzero in System Settings.';

  @override
  String get syncLanAccessRevoked =>
      'This device no longer has access to the Mac. Pair it again to resume syncing.';

  @override
  String get syncLanRetryWifi => 'Retry Wi-Fi';

  @override
  String get syncLanReconnect => 'Reconnect with a QR code';

  @override
  String get syncLanReconnectFailed =>
      'Couldn’t reconnect. Use a fresh pairing code from the Mac you originally paired and check that both devices are on the same Wi-Fi.';

  @override
  String get syncLanNoPeers => 'No mobile devices paired yet';

  @override
  String syncLanRemove(String device) {
    return 'Remove “$device”';
  }

  @override
  String get syncLanRemoveHelp =>
      'This device will lose access to this Mac’s Wi-Fi sync. It keeps the lists it already has.';

  @override
  String get syncLanStopHostingHelp =>
      'mobile devices will stop syncing with this Mac. Each device keeps the lists it already has.';

  @override
  String get syncLanDevicesHeading => 'Sync with your mobile devices';

  @override
  String get syncLanMacHeading => 'Sync with your Mac';

  @override
  String get syncLanConnectMac => 'Connect to a Mac';

  @override
  String get syncLanRequirements =>
      'Keep your Mac awake and Trayzero open. Use the same Wi-Fi, or stay nearby with Bluetooth enabled.';

  @override
  String get syncLanLinuxRequirements =>
      'Keep this computer awake and Trayzero open. Use the same Wi-Fi or local network. If a firewall is on, allow TCP port 43871.';

  @override
  String get syncLanLinuxHostStatus =>
      'Keep this computer awake and Trayzero open when your devices sync.';

  @override
  String get syncLanLinuxHostUnavailable =>
      'Couldn’t start Wi-Fi sync on this computer. Check its network connection, then try again.';

  @override
  String get syncLanLinuxRemoveHelp =>
      'This device will lose access to this computer’s Wi-Fi sync. It keeps the lists it already has.';

  @override
  String get syncLanPhoneSetupHint =>
      'On your Mac, open Trayzero → Settings → Data → Sync devices, then choose Pair a mobile device or Add device.';

  @override
  String get syncLanScanMac => 'Scan the code on your Mac';

  @override
  String get syncLanScanWithDevice => 'Scan with your mobile device';

  @override
  String get syncLanConnecting => 'Connecting to your Mac…';

  @override
  String get syncLanFirstSync => 'Syncing for the first time';

  @override
  String get syncLanFirstSyncHelp =>
      'Keep Trayzero open while your mobile device and Mac exchange their lists.';

  @override
  String get syncLanMergeHelp =>
      'Keep the lists on both devices and sync them together. Where both have the same item, the other device\'s copy is kept. Items you created separately stay separate. A backup of this device is saved first.';

  @override
  String get syncMergeKeepsAwayChanges =>
      'Changes made here since this device stopped syncing are kept where they\'re newer.';

  @override
  String get syncLanPairAndSync => 'Pair and sync';

  @override
  String get syncLanPairIssue => 'Could not connect to the Mac';

  @override
  String get syncLanScanAgain => 'Scan a new code';

  @override
  String get syncLanOpenSettings => 'Open settings';

  @override
  String get syncLanCodeExpired => 'Pairing code expired';

  @override
  String get syncLanCodeExpiredHelp =>
      'On the Mac, refresh the pairing code, then scan the new one here.';

  @override
  String get syncLanHostExpiredHelp =>
      'Refresh the code to give your mobile device a new invitation.';

  @override
  String syncLanCodeCountdown(String time) {
    return 'Code expires in $time';
  }

  @override
  String syncLanPeerPaired(String device) {
    return '$device paired';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '$device finished its first sync';
  }

  @override
  String get syncLanPairMoreHelp =>
      'You can close this window or add another device.';

  @override
  String get syncProgressConnected => 'Connected';

  @override
  String get syncProgressSending => 'Sending your lists';

  @override
  String get syncProgressReceiving => 'Receiving changes';

  @override
  String get syncProgressFiles => 'Attachments';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates',
      one: '$count update',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      'Nothing heard from the other device for a while. Check that Trayzero is still open on it and its screen is on.';

  @override
  String syncProgressTook(String duration) {
    return 'Took $duration';
  }

  @override
  String get syncProgressDoneTitle => 'Your lists are in sync';

  @override
  String get syncLanAddDevice => 'Add device';

  @override
  String get syncLanReady => 'Ready to sync';

  @override
  String syncLanWaitingForMac(String device) {
    return 'Waiting for $device';
  }

  @override
  String syncLanSyncedWith(String device) {
    return 'Lists synced with $device';
  }

  @override
  String get syncLanWaitingHelp =>
      'Keep your Mac awake with Trayzero open. Connect to the same Wi-Fi or move both devices closer with Bluetooth on.';

  @override
  String syncLanAccessTitle(String device) {
    return 'Allow access to sync with $device';
  }

  @override
  String get syncLanAccessTitleAny => 'Allow access to sync';

  @override
  String syncLanAccessHelp(String device) {
    return 'Android needs your OK before Trayzero can reach $device over Wi-Fi.';
  }

  @override
  String get syncLanAccessHostHelp =>
      'Android needs your OK before your other devices can reach this one over Wi-Fi.';

  @override
  String get syncLanAccessBlockedHelp =>
      'Turn on Nearby devices for Trayzero in Settings.';

  @override
  String get syncLanAllowAccess => 'Allow access';

  @override
  String get syncLanAccessHintMac =>
      'Android will ask about nearby devices. Trayzero uses this to reach your Mac over Wi-Fi.';

  @override
  String get syncLanAccessHintDevice =>
      'Android will ask about nearby devices. Trayzero uses this to reach the other device over Wi-Fi.';

  @override
  String get syncLanNeedsAccess => 'Needs access';

  @override
  String get syncLanNoWifiTitle => 'Connect to Wi-Fi to sync';

  @override
  String syncLanNoWifiHelp(String device) {
    return 'Use the same Wi-Fi as $device. Sync starts by itself once you’re connected.';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      'Connect to Wi-Fi, or turn on this device’s hotspot and join it from your other devices. Sync starts by itself after that.';

  @override
  String get syncLanNoWifiHostStartHelp =>
      'Connect to Wi-Fi, or turn on this device’s hotspot and join it from the other device.';

  @override
  String get syncLanNoWifiPairHelp =>
      'Use the same Wi-Fi as the device showing the code.';

  @override
  String get syncLanOpenWifiSettings => 'Open Wi-Fi settings';

  @override
  String syncLanNotFound(String device) {
    return 'Can’t find $device';
  }

  @override
  String get syncLanNotFoundHelp =>
      'Open Trayzero on it and check that it’s on the same Wi-Fi. This device keeps looking while Trayzero is open.';

  @override
  String syncLanLookingFor(String device) {
    return 'Looking for $device…';
  }

  @override
  String get syncLanTryAgain => 'Try again';

  @override
  String get syncLanBluetoothAllowHelp =>
      'You can also allow Bluetooth access to sync without Wi-Fi.';

  @override
  String get syncLanBluetoothOffHelp =>
      'You can also turn on Bluetooth on both devices to sync without Wi-Fi.';

  @override
  String get syncLanOpenBluetoothSettings => 'Open Bluetooth settings';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'This phone was disconnected',
      'other': 'This device was disconnected',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Your lists are still on this phone.',
      'other': 'Your lists are still on this device.',
    });
    return 'It was removed on $device. $_temp0';
  }

  @override
  String get syncLanWrongCodeTitle => 'That code is from another device';

  @override
  String syncLanWrongCodeHelp(String device) {
    return 'Scan the code shown on $device.';
  }

  @override
  String get syncLanScanSameAgain => 'Scan again';

  @override
  String get syncLanChangesSaved => 'Your changes are saved on this device.';

  @override
  String get syncLanDisconnected => 'Disconnected from the Mac';

  @override
  String get syncLanPairAgain => 'Pair again';

  @override
  String get syncLanPairAgainHelp =>
      'Your lists stay on this device. Open the setup screen to scan a new code from your Mac.';

  @override
  String get syncLanReturnToSetup => 'Open setup';

  @override
  String syncLanManagePeer(String device) {
    return 'Manage $device';
  }

  @override
  String get syncLanNoPeerReport => 'No sync confirmation yet';

  @override
  String get syncSetUp => 'Set up';

  @override
  String get assistantsTitle => 'AI assistants';

  @override
  String get assistantsRowOn => 'On';

  @override
  String get assistantsIntro =>
      'Let Claude Code, Codex, Claude Desktop and other AI apps on this computer read your lists, capture to your Inbox and, if you allow it, change items.';

  @override
  String get assistantsSwitch => 'Use AI assistants';

  @override
  String get assistantsCardLocalTitle => 'Runs on this computer';

  @override
  String get assistantsCardLocalBody =>
      'Assistants connect to Trayzero here, not to a server. No Trayzero account, nothing sent to Trayzero.';

  @override
  String get assistantsCardProviderTitle =>
      'Your assistant\'s provider sees what it reads';

  @override
  String get assistantsCardProviderBody =>
      'Tasks an assistant reads go to its AI service, such as Anthropic or OpenAI.';

  @override
  String get assistantsCardApproveTitle => 'You approve each app';

  @override
  String get assistantsCardApproveBody =>
      'Each app asks once and gets its own access level. Disconnect it any time.';

  @override
  String get assistantsCanDoHeading => 'What an assistant can do';

  @override
  String get assistantsCanRead => 'Read';

  @override
  String get assistantsCanReadBody =>
      'Inbox, next actions, Today, projects, Waiting for, Someday, search and a review summary.';

  @override
  String get assistantsCanCapture => 'Capture';

  @override
  String get assistantsCanCaptureBody =>
      'Add items to your Inbox, never anywhere else. You still clarify them yourself.';

  @override
  String get assistantsNever =>
      'Assistants never delete anything, and never see your backups or sync key.';

  @override
  String get assistantsUnavailable =>
      'AI assistants can\'t be turned on in this build of Trayzero.';

  @override
  String get assistantsReasonNotOfficial =>
      'This copy of Trayzero isn\'t an official build. Install the official one to use AI assistants.';

  @override
  String get assistantsReasonIncomplete =>
      'Part of Trayzero is missing. Reinstall Trayzero to use AI assistants.';

  @override
  String get assistantsReasonMoveApp =>
      'Move Trayzero to your Applications folder and open it again to use AI assistants.';

  @override
  String get assistantsReasonPathTooLong =>
      'The path to your home folder is too long for the local connection AI assistants use.';

  @override
  String get assistantsReasonPackage =>
      'Other apps can\'t reach Trayzero when it is installed as a Flatpak, Snap or AppImage. Install the .deb package to use AI assistants.';

  @override
  String get assistantsNotOnThisDesktop =>
      'AI assistants aren\'t available on this computer yet.';

  @override
  String get assistantsStartFailed =>
      'Trayzero couldn\'t start listening for assistants. Turn AI assistants off and on again.';

  @override
  String get assistantsConnectHeading => 'Connect an app';

  @override
  String get assistantsConnectIntro =>
      'Pick the app you use. It asks Trayzero for access the first time it connects.';

  @override
  String get assistantsOtherApp => 'Other app';

  @override
  String get assistantsStepRunInTerminal => 'Run this in your terminal';

  @override
  String get assistantsStepAddConfig => 'Add this to the app\'s MCP settings';

  @override
  String get assistantsHintClaudeCode =>
      '--scope user makes Trayzero available in every project.';

  @override
  String get assistantsHintCodex =>
      'Works in the Codex CLI, the Codex IDE extension and the ChatGPT desktop app, which share these settings.';

  @override
  String get assistantsHintClaudeDesktop =>
      'In Claude Desktop, open Settings, Developer, Edit Config. Add this to claude_desktop_config.json and restart Claude Desktop.';

  @override
  String get assistantsHintCursor => 'Add this to ~/.cursor/mcp.json.';

  @override
  String get assistantsHintOther =>
      'Any app that runs local MCP servers. ChatGPT and Claude on the web and on phones can\'t.';

  @override
  String get assistantsCopy => 'Copy';

  @override
  String get assistantsCopied => 'Copied';

  @override
  String get assistantsStepAsk => 'Ask it something';

  @override
  String get assistantsStepAskBody =>
      'For example: \"What\'s in my Trayzero Inbox?\" or \"Add \'renew passport\' to my Inbox.\"';

  @override
  String get assistantsStepApprove => 'Approve it here';

  @override
  String get assistantsStepApproveBody =>
      'Trayzero shows which app is asking and lets you choose its access.';

  @override
  String get assistantsNoHelper =>
      'The trayzero-mcp helper wasn\'t found in this build, so there\'s nothing to copy yet.';

  @override
  String assistantsSetupAdd(String app) {
    return 'Add Trayzero to $app';
  }

  @override
  String get assistantsInstallClaudeDesktop => 'Install in Claude Desktop';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      'Choose where to save the setup file. Claude Desktop then opens it and asks you to install.';

  @override
  String get assistantsAddToCursor => 'Add to Cursor';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor opens and asks you to confirm. Newer versions of Cursor are called Grok Build.';

  @override
  String assistantsSetupFinish(String app) {
    return '$app is opening. Confirm there to finish.';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return '$app wasn\'t found on this computer. Install it and try again, or set it up by hand.';
  }

  @override
  String get assistantsSetupNotSaved =>
      'The setup file couldn\'t be saved. Try another folder, or set it up by hand.';

  @override
  String get assistantsSetupNotOpened =>
      'The setup file is saved, but Claude Desktop couldn\'t open it. Drag it onto the Extensions page in Claude Desktop\'s settings, or set it up by hand.';

  @override
  String get assistantsSetupByHand => 'Set up by hand';

  @override
  String get assistantsSetupMoved =>
      'If you move Trayzero to another folder, set up your apps again.';

  @override
  String get assistantsSetupHelp => 'Setup help and troubleshooting';

  @override
  String get assistantsConnectedHeading => 'Connected apps';

  @override
  String get assistantsNoApps =>
      'No apps yet. Each app shows here after you allow it.';

  @override
  String get assistantsAccessRead => 'Read only';

  @override
  String get assistantsAccessReadBody => 'See your lists and search them.';

  @override
  String get assistantsAccessCapture => 'Read and capture';

  @override
  String get assistantsAccessCaptureBody =>
      'Also add items to your Inbox. Recommended.';

  @override
  String get assistantsConnectedNow => 'Connected now';

  @override
  String assistantsLastUsed(String when) {
    return 'Last used: $when';
  }

  @override
  String get assistantsNeverUsed => 'Not used yet';

  @override
  String get assistantsDisconnect => 'Disconnect';

  @override
  String assistantsDisconnected(String app) {
    return '$app is disconnected. It asks again the next time it connects.';
  }

  @override
  String assistantsAccessFor(String app) {
    return 'Access for $app';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app wants to use Trayzero';
  }

  @override
  String assistantsApproveFrom(String path) {
    return 'Started by $path';
  }

  @override
  String get assistantsApproveQuestion => 'What can it do?';

  @override
  String get assistantsApproveWarning =>
      'Allow only apps you just set up. A request you don\'t expect may come from another program on this computer.';

  @override
  String get assistantsAllow => 'Allow';

  @override
  String get assistantsDontAllow => 'Don\'t allow';

  @override
  String get assistantsPhoneHeadline =>
      'Talk to your lists from Claude or Codex';

  @override
  String get assistantsPhoneLead =>
      'Ask what\'s on your plate or capture tasks from a chat. AI apps connect to Trayzero on your computer, and what they add syncs to this phone.';

  @override
  String get assistantsPhoneStepsHeading => 'Set it up in three steps';

  @override
  String get assistantsPhoneStepInstall => 'Install Trayzero on your computer';

  @override
  String get assistantsPhoneStepInstallBody =>
      'Mac or Linux, as a free preview.';

  @override
  String get assistantsPhoneStepTurnOn => 'Turn on AI assistants there';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      'Open Settings, then AI assistants. Trayzero shows the steps for the app you use.';

  @override
  String get assistantsPhoneStepSync => 'Sync with this phone';

  @override
  String get assistantsPhoneStepSyncBody =>
      'So what an assistant adds reaches you here.';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return 'Syncing with $device';
  }

  @override
  String get assistantsPhoneSyncOn => 'Device sync is on';

  @override
  String get assistantsPhoneSetUpSync => 'Set up sync';

  @override
  String get assistantsPhoneSendLink => 'Send setup link to my computer';

  @override
  String assistantsPhoneShareText(String url) {
    return 'Set up AI assistants for Trayzero: $url';
  }

  @override
  String get assistantsPhoneShareSubject => 'Trayzero AI assistant setup';

  @override
  String get assistantsPhoneOpenGuide => 'Open setup guide';

  @override
  String get assistantsPhoneShareFailed =>
      'Couldn\'t share the link. Open the guide instead.';

  @override
  String get assistantsPhoneLabel =>
      'Items an assistant added show its name until you clarify them.';

  @override
  String addedByLabel(String app) {
    return 'Added by $app';
  }

  @override
  String get assistantsAccessChange => 'Read and change';

  @override
  String get assistantsAccessChangeBody =>
      'Also change items and add projects. You review every change first.';

  @override
  String get assistantsCanChange => 'Change';

  @override
  String get assistantsCanChangeBody =>
      'Complete, move, date and edit items, and add projects, if you allow it. You review every change first, unless you turn that off.';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app wants to make $count changes',
      one: '$app wants to make $count change',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app says';
  }

  @override
  String get assistantsReviewHint =>
      'Nothing changes until you apply it. With no answer for 2 minutes, the changes are declined.';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply $count changes',
      one: 'Apply $count change',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => 'Decline all';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field: from $from to $to';
  }

  @override
  String get assistantsReviewShowAll => 'Show all';

  @override
  String get assistantsReviewShowLess => 'Show less';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Applied $count changes.',
      one: 'Applied $count change.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes couldn\'t be applied.',
      one: '$count change couldn\'t be applied.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes stayed: you\'ve edited them since.',
      one: '$count change stayed: you\'ve edited it since.',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · in use by $apps';
  }

  @override
  String get assistantsMenuOpen => 'Open Trayzero';

  @override
  String get assistantsMenuQuit => 'Quit Trayzero';

  @override
  String get quickCaptureSettingsGroup => 'Capture from anywhere';

  @override
  String get showInMenuBar => 'Show in menu bar';

  @override
  String get showInMenuBarDescription =>
      'Capture from the menu bar icon. Closing the window keeps Trayzero running there.';

  @override
  String get captureShortcut => 'Capture shortcut';

  @override
  String captureShortcutDescription(String shortcut) {
    return '$shortcut opens the capture box from any app';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut is in use by another app. Choose another shortcut.';
  }

  @override
  String get changeCaptureShortcut => 'Change shortcut…';

  @override
  String get recordShortcutTitle => 'New capture shortcut';

  @override
  String get recordShortcutBody =>
      'Press the new shortcut, including ⌘, ⌥ or ⌃. Esc cancels.';

  @override
  String get useDefaultShortcut => 'Use default';

  @override
  String get quickCaptureAdded => 'Added to Inbox';

  @override
  String get openTrayzero => 'Open Trayzero';

  @override
  String get quitTrayzero => 'Quit Trayzero';

  @override
  String get batchSetContext => 'Set context…';

  @override
  String get batchMoveToSomeday => 'Move to Someday';

  @override
  String get batchMoveToNextActions => 'Move to Next actions';

  @override
  String get batchClearSelection => 'Clear selection';

  @override
  String get batchDeleteConfirmBody =>
      'They move to the trash. You can undo right after.';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Took $count items out of their projects.',
      one: 'Took $count item out of its project.',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Set the context of $count items.',
      one: 'Set the context of $count item.',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deferred $count items.',
      one: 'Deferred $count item.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count items to $date.',
      one: 'Moved $count item to $date.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count items to $date. Times kept.',
      one: 'Moved $count item to $date. Time kept.',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Actions for $count selected items',
      one: 'Actions for $count selected item',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => 'Check for Updates…';

  @override
  String get menuFile => 'File';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuView => 'View';

  @override
  String get menuGo => 'Go';

  @override
  String get menuWindow => 'Window';

  @override
  String get menuHelp => 'Help';

  @override
  String get menuSpeech => 'Speech';

  @override
  String get menuCloseWindow => 'Close Window';

  @override
  String get menuRedo => 'Redo';

  @override
  String get menuCut => 'Cut';

  @override
  String get menuCopy => 'Copy';

  @override
  String get menuPaste => 'Paste';

  @override
  String get menuSelectAll => 'Select All';

  @override
  String get syncLanNearby => 'Sync nearby';

  @override
  String get syncLanNearbyHelp =>
      'Connect your phones or a Mac on the same Wi-Fi. Keep Trayzero open on both devices while they sync.';

  @override
  String get syncLanShowQr => 'Show a QR code';

  @override
  String get syncLanShowQrHelp =>
      'Start on the phone you’ll keep open for sync.';

  @override
  String get syncLanScanQr => 'Scan a QR code';

  @override
  String get syncLanUseSharedFolder => 'Use a shared folder';

  @override
  String get syncLanNearbyScanHint =>
      'Point your camera at the pairing code shown in Trayzero on the other device.';

  @override
  String get syncLanNearbyConnecting => 'Connecting to the other device…';

  @override
  String get syncLanSavingBackup => 'Saving a backup first…';

  @override
  String get syncLanNearbyConnectHelp =>
      'Keep Trayzero open on the device showing the code.';

  @override
  String get syncLanNearbyFirstSyncHelp =>
      'Keep Trayzero open on both devices while they exchange their lists.';

  @override
  String get syncLanNearbyExpiredHelp =>
      'Refresh the code on the device showing it, then scan the new code.';

  @override
  String get syncLanNearbyJoinFailed =>
      'Keep Trayzero open on the device showing the code and check that both devices are on the same Wi-Fi. Allow local network access if prompted, then try a fresh code.';

  @override
  String get syncLanNearbyPairIssue => 'Couldn’t connect to the other device';

  @override
  String get syncLanPhoneQrHint =>
      'On the other phone, open Trayzero → Sync devices and tap Scan a QR code. Keep Trayzero open here whenever your devices need to sync.';

  @override
  String get syncLanMacQrHint =>
      'On the other device, open Trayzero → Sync devices, then tap Scan a QR code or Connect to a Mac. On Android, you can also scan with your camera.';

  @override
  String get syncLanPhoneHostUnavailable =>
      'Couldn’t start Wi-Fi sync on this phone. Connect to Wi-Fi and allow Trayzero to use the local network in app settings.';

  @override
  String get syncLanPhoneHostStatus =>
      'Keep Trayzero open on this phone whenever your devices need to sync.';

  @override
  String get syncLanOtherPhone => 'the phone showing the pairing code';

  @override
  String get syncLanPhoneRemoveHelp =>
      'This device will stop syncing through this phone. It keeps the lists it already has.';

  @override
  String get syncLanNearbyPairAgainHelp =>
      'Your lists stay on this device. Open setup to scan a fresh code from the device you want to sync with.';

  @override
  String get syncLanNearbyStopHostingHelp =>
      'Other devices will stop syncing through this device. Each device keeps its lists.';

  @override
  String get syncLanNearbyReconnectFailed =>
      'Use a fresh pairing code from the device you originally paired and check that both devices are on the same Wi-Fi.';

  @override
  String get assistantsLimitsHeading => 'Limits for every app';

  @override
  String get assistantsHiddenAreas => 'Hidden Areas';

  @override
  String get assistantsHiddenAreasNone => 'None. AI apps can see every Area.';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return 'Hidden from AI apps: $areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => 'You have no Areas yet.';

  @override
  String get assistantsHiddenAreasBody =>
      'AI apps see nothing in an Area you check here: no items, projects, notes or Reference. Items and projects without an Area stay visible.';

  @override
  String assistantsHiddenAreaLost(String area) {
    return 'The hidden Area “$area” was deleted or replaced, so what was in it may have no Area now. To keep that private, AI apps see nothing that has no Area of its own.';
  }

  @override
  String get assistantsHiddenAreaLostShow => 'Show what has no Area';

  @override
  String get assistantsHiddenAreaDelete =>
      'This Area is hidden from AI apps. Once it is deleted, they see nothing without an Area of its own until you change that under AI assistants.';

  @override
  String get assistantsAskFirst => 'Ask before changes';

  @override
  String get assistantsAskFirstOn => 'You review changes before they are made.';

  @override
  String assistantsAskFirstSome(String apps) {
    return 'You review changes before they are made, except from $apps.';
  }

  @override
  String get assistantsAskFirstOff =>
      'Changes are made at once. You can undo them under Recent activity.';

  @override
  String get assistantsAskFirstNoApps =>
      'You review changes before they are made. No connected app can change items now.';

  @override
  String assistantsAskFirstApp(String app) {
    return 'Ask before changes by $app';
  }

  @override
  String get assistantsAskOffTitle => 'Make changes without asking?';

  @override
  String assistantsAskOffTitleApp(String app) {
    return 'Let $app make changes without asking?';
  }

  @override
  String get assistantsAskOffBody =>
      'Items are changed and projects added at once, without you seeing it first. If the assistant gets something wrong, or follows instructions hidden in text it read, you find out afterwards. Everything is listed under Recent activity, where you can undo it for 30 days. AI apps still can’t delete anything, and an app you connect later asks first.';

  @override
  String get assistantsAskOffConfirm => 'Don’t ask';

  @override
  String assistantsDontAskAgain(String app) {
    return 'Don’t ask again for $app';
  }

  @override
  String get assistantsDontAskAgainBody =>
      'From now on its changes are made at once, without you seeing them first. You can undo them under Recent activity, and turn asking back on in AI assistants.';

  @override
  String get assistantsIncludeNotes => 'Include notes';

  @override
  String get assistantsIncludeNotesOn =>
      'AI apps can read and search notes, project outcomes and attachment names.';

  @override
  String get assistantsIncludeNotesOff =>
      'AI apps get titles, dates, contexts and projects, but no notes, project outcomes or attachment names.';

  @override
  String assistantsApproveHidden(String areas) {
    return 'It won’t see these hidden Areas: $areas.';
  }

  @override
  String get assistantsApproveNoneHidden =>
      'No Areas are hidden. You can hide some in Settings, under AI assistants.';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app made $count changes.',
      one: '$app made $count change.',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => 'Recent activity';

  @override
  String get assistantsActivityBody =>
      'What AI apps read and changed. Kept for 30 days, on this computer only.';

  @override
  String get assistantsActivityEmpty => 'Nothing yet.';

  @override
  String get assistantsActivityAll => 'Show all activity';

  @override
  String get assistantsActivityClear => 'Clear activity';

  @override
  String get assistantsActivityClearTitle => 'Clear activity?';

  @override
  String get assistantsActivityClearBody =>
      'This empties the list. Your items stay as they are, and changes AI apps made can no longer be undone from here.';

  @override
  String assistantsActivityRead(String list) {
    return 'Read: $list';
  }

  @override
  String get assistantsActivityReviewSummary => 'Review summary';

  @override
  String assistantsActivitySearch(String query) {
    return 'Searched for “$query”';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count searches',
      one: '$count search',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '$count project',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return 'Captured “$title”';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Captured $count items',
      one: 'Captured $count item',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return 'Changed “$title”';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Made $count changes',
      one: 'Made $count change',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return 'Added the project “$title”';
  }

  @override
  String assistantsActivityWanted(String title) {
    return 'Wanted to change “$title”';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wanted to make $count changes',
      one: 'Wanted to make $count change',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return 'Wanted to add the project “$title”';
  }

  @override
  String get assistantsActivityDeclined => 'You declined';

  @override
  String get assistantsActivityTimedOut => 'No answer in time, nothing changed';

  @override
  String get assistantsActivityWithdrawn =>
      'Withdrawn before you answered, nothing changed';

  @override
  String get assistantsActivityNotApplied => 'Couldn’t be applied';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return '$applied of $total applied';
  }

  @override
  String get assistantsActivityUndone => 'Undone';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Partly undone: $count stayed, edited since',
      one: 'Partly undone: $count stayed, edited since',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '$count time',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return 'Undo: $what';
  }

  @override
  String get assistantsActivityCantUndo => 'This can’t be undone any more.';

  @override
  String get projectsFindHint => 'Find a project';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count next',
      one: '$count next',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => 'Recent';

  @override
  String projectPickerCreateNamed(String name) {
    return 'Create project \"$name\"';
  }

  @override
  String get projectPickerNotActive => 'Not active';

  @override
  String get projectPickerNotActiveHint =>
      'Make a project active to move items into it.';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more items, $start to $end',
      one: '$count more item, $start to $end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items · $start–$end',
      one: '$count item · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => 'Open in Calendar';

  @override
  String dayLineNotDone(String time) {
    return '$time · not done';
  }

  @override
  String get doDueGroupTitle => 'Due';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late',
      one: '$count late',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days late',
      one: '$count day late',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return 'Missed since $date';
  }

  @override
  String get dueSinceYesterday => 'since yesterday';

  @override
  String dueSinceTime(String time) {
    return 'since $time';
  }

  @override
  String get doPinnedNow => 'Now';

  @override
  String doPinnedNowUntil(String time) {
    return 'Now, until $time';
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
      other: '$count actions',
      one: '$count action',
      zero: 'No actions',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due',
      one: '$count due',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => 'Check for updates automatically';

  @override
  String get updatesAutomaticSubtitle =>
      'Once a day, Trayzero asks trayzero.app for the latest version. Nothing about you or your lists is sent.';

  @override
  String get updatesCheckNow => 'Check for updates';

  @override
  String get updatesChecking => 'Checking…';

  @override
  String get updatesUpToDate => 'You’re up to date';

  @override
  String get updatesCheckFailed =>
      'Couldn’t check for updates. Try again later.';

  @override
  String updateAvailableTitle(String version) {
    return 'Trayzero $version is available';
  }

  @override
  String get updateAvailableBody =>
      'Download the new version, then open it to install.';

  @override
  String get updateCriticalBody =>
      'This update fixes an important problem. Please install it soon.';

  @override
  String get updateDownload => 'Download';

  @override
  String get updateSkipVersion => 'Skip this version';

  @override
  String get updateLater => 'Later';

  @override
  String get updateReleaseNotes => 'Release notes';

  @override
  String get filterContextAll => 'All';

  @override
  String get filterClearContext => 'Clear context filter';

  @override
  String get filterArea => 'Area';

  @override
  String get filterAreaAll => 'All';

  @override
  String filterShownOfTotal(int shown, int total) {
    return '$shown of $total shown';
  }

  @override
  String get filterAddedBy => 'Dodane przez';

  @override
  String filterAddedByValue(String who) {
    return 'Dodane przez: $who';
  }

  @override
  String get filterAddedByAnyone => 'Wszystkich';

  @override
  String get filterAddedByMe => 'Mnie';

  @override
  String get filterAddedByAssistants => 'Asystentów';

  @override
  String get filterShowAll => 'Pokaż wszystko';

  @override
  String get filterNothingAddedByYou =>
      'Nic tu nie zostało dodane przez Ciebie';

  @override
  String get inboxSelectThese => 'Zaznacz te';

  @override
  String engageUpcomingStarts(String date) {
    return 'starts $date';
  }

  @override
  String get itemRowNoEstimate => 'No time estimate';

  @override
  String get projectsSortTooltip => 'Sort projects';

  @override
  String projectsSortButton(String order) {
    return 'Sort: $order';
  }

  @override
  String get projectsSortName => 'Name';

  @override
  String get projectsSortRecent => 'Recently changed';

  @override
  String get checklistTitle => 'Checklist';

  @override
  String checklistProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get checklistAdd => 'Add checklist';

  @override
  String get checklistAddItem => 'Add item';

  @override
  String get checklistNewItem => 'New item';

  @override
  String get checklistRemoveItem => 'Remove item';

  @override
  String get checklistItemRemoved => 'Item removed.';

  @override
  String get checklistUntickAll => 'Untick all';

  @override
  String get checklistDelete => 'Delete checklist';

  @override
  String get checklistDeleted => 'Checklist deleted.';

  @override
  String get checklistTurnIntoProject => 'Turn into project';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Turned into a project with $count actions.',
      one: 'Turned into a project with $count action.',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Turn $count lines into a checklist',
      one: 'Turn $count line into a checklist',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone => 'Moved from notes to the checklist.';

  @override
  String get checklistAllTicked => 'All ticked.';

  @override
  String get checklistShow => 'Show checklist';

  @override
  String get checklistHide => 'Hide checklist';
}
