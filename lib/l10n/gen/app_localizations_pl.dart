// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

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
  String get selectAll => 'Zaznacz wszystko';

  @override
  String get selectNone => 'Nic';

  @override
  String get inbox => 'Skrzynka odbiorcza';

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
  String get engage => 'Rób';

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
  String get whatIsGtd => 'Co to jest GTD?';

  @override
  String get onboardingPage1Title => 'Wyrzuć to z głowy';

  @override
  String get onboardingPage1Body =>
      'Zapisz w Skrzynce wszystko, co zaprząta Ci głowę: zadania, pomysły i zmartwienia. Na porządkowanie przyjdzie czas.';

  @override
  String get onboardingPage2Title => 'Doprecyzuj po kolei';

  @override
  String get onboardingPage2Body =>
      'Podczas przetwarzania Skrzynki drzewo decyzji GTD prowadzi Cię przez każdy wpis. Czy wymaga działania? Zajmie mniej niż dwie minuty? Zlecisz je komuś, utworzysz projekt czy wybierzesz następne działanie?';

  @override
  String get onboardingPage3Title => 'Działaj, gdy masz czas';

  @override
  String get onboardingPage3Body =>
      'Na karcie Działaj możesz filtrować następne działania według kontekstu, energii i dostępnego czasu, aby wybrać to, co możesz zrobić teraz.';

  @override
  String get onboardingPage4Title => 'Przeglądaj, by ufać systemowi';

  @override
  String get onboardingPage4Body =>
      'Raz w tygodniu przejrzyj wszystkie listy, opróżnij Skrzynkę i spójrz na nadchodzące sprawy. Dzięki temu system pozostaje aktualny.';

  @override
  String get onboardingSeedTitle => 'Wszystko gotowe';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return 'Dodaliśmy domyślne konteksty (@telefon, @komputer, @sprawunki, @dom, @biuro, @wszędzie, @oczekiwanie). Możesz dodawać i edytować konteksty w $more → $contexts.';
  }

  @override
  String get onboardingSeedSampleLabel => 'Dodaj przykładowy projekt';

  @override
  String get onboardingSeedSampleSubtitle =>
      'Na początek otrzymasz projekt i kilka przykładowych wpisów.';

  @override
  String get projectSectionActive => 'Aktywne';

  @override
  String get projectSectionUnfiled => 'Bez przypisania';

  @override
  String get projectSectionOnHold => 'Wstrzymane';

  @override
  String get projectSectionDropped => 'Porzucone';

  @override
  String get sampleProjectTitle => 'Wykorzystać możliwości GTD';

  @override
  String get sampleProjectOutcome =>
      'Codziennie opróżniać Skrzynkę i robić cotygodniowy przegląd w piątek.';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return 'Przeczytać „$guide” w zakładce $more';
  }

  @override
  String get sampleItemEmptyEmail =>
      'Przenieść tu sprawy ze skrzynki pocztowej';

  @override
  String get sampleItemScheduleReview =>
      'Zaplanować cotygodniowy przegląd w piątek';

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
  String get seedContextAnywhere => '@wszędzie';

  @override
  String get seedContextWaiting => '@oczekiwanie';

  @override
  String get onboardingFinish => 'Zaczynamy';

  @override
  String get inboxEmptyTitle => 'Pusta Skrzynka';

  @override
  String get inboxEmptyMessage =>
      'Brak wpisów do doprecyzowania. Użyj przycisku „Zapisz myśl”, aby zanotować to, co masz w głowie. Zajmiesz się tym później.';

  @override
  String get inboxEmptyMessageDesktop =>
      'Brak wpisów do doprecyzowania. Kliknij przycisk „Zapisz myśl”, aby zanotować to, co masz w głowie. Zajmiesz się tym później.';

  @override
  String get inboxEmptyAction => 'Zapisz coś';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu do doprecyzowania',
      many: '$count wpisów do doprecyzowania',
      few: '$count wpisy do doprecyzowania',
      one: '$count wpis do doprecyzowania',
      zero: 'Brak wpisów do doprecyzowania',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => 'Edytuj wszystkie szczegóły';

  @override
  String get processInbox => 'Przetwórz Skrzynkę';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć wpisy ($count)?',
      one: 'Usunąć $count wpis?',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody =>
      'Wpisy i ich załączniki zostaną trwale usunięte. Tej czynności nie można cofnąć.';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto wpisy ($count).',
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
      other: 'Ukończono wpisy ($count).',
      many: 'Ukończono $count wpisów.',
      few: 'Ukończono $count wpisy.',
      one: 'Ukończono $count wpis.',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    return 'Przypisano do projektu: $count.';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Powiązano wpisy z projektem ($count). Wpisy pozostają w Skrzynce do doprecyzowania.',
      one:
          'Powiązano $count wpis z projektem. Wpis pozostaje w Skrzynce do doprecyzowania.',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    return 'Przeniesiono wpisy ($count) do „$destination”.';
  }

  @override
  String selectionCountTitle(int count) {
    return 'Zaznaczono: $count';
  }

  @override
  String captureShowProjects(int count) {
    return 'Pokaż wszystkie projekty ($count)';
  }

  @override
  String get captureTitle => 'Zapisz myśl';

  @override
  String get captureHint => 'Co masz na myśli?';

  @override
  String get captureToInbox => 'Przechwyć do Skrzynki odbiorczej';

  @override
  String get captureNotesHint => 'Notatki (opcjonalnie)';

  @override
  String get captureEmptyError => 'Wpisz treść';

  @override
  String get captureSubmit => 'Dodaj do Skrzynki';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodaj $count wpisu do Skrzynki',
      many: 'Dodaj $count wpisów do Skrzynki',
      few: 'Dodaj $count wpisy do Skrzynki',
      one: 'Dodaj $count wpis do Skrzynki',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu, jeden na wiersz',
      many: '$count wpisów, jeden na wiersz',
      few: '$count wpisy, jeden na wiersz',
      one: '$count wpis, jeden na wiersz',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => 'Zachowaj jako jeden';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Podzielić po przecinkach na $count wpisu?',
      many: 'Podzielić po przecinkach na $count wpisów?',
      few: 'Podzielić po przecinkach na $count wpisy?',
      one: 'Podzielić po przecinkach na $count wpis?',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => 'Podziel';

  @override
  String get captureNotesEachItem => 'Notatki zostaną dodane do każdego wpisu';

  @override
  String get dictate => 'Dyktuj';

  @override
  String get stopDictation => 'Zakończ dyktowanie';

  @override
  String get dictationUnavailable =>
      'Dyktowanie jest niedostępne. Możesz wpisać treść ręcznie.';

  @override
  String get processTitle => 'Przetwórz Skrzynkę';

  @override
  String get processCompleteTitle => 'Skrzynka opróżniona!';

  @override
  String get processCompleteNoItems => 'Nie ma wpisów do doprecyzowania.';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return 'Przypisano: $filed. Zrobiono w mniej niż 2 minuty: $doneNow. Wyrzucono: $trashed. Dobra robota!';
  }

  @override
  String processStepCounter(int step, int total) {
    return 'Krok $step z $total';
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
  String get actionableQuestion => 'Czy to wymaga działania?';

  @override
  String get actionableYes => 'Tak, jest coś do zrobienia';

  @override
  String get thirdTab => 'Trzecia karta';

  @override
  String get referenceInReview => 'Materiały znajdziesz w zakładce Przegląd.';

  @override
  String get projectsInMore => 'Projekty znajdziesz w zakładce Więcej.';

  @override
  String get referenceRename => 'Zmień nazwę sekcji';

  @override
  String get referenceRemove => 'Usuń sekcję';

  @override
  String referenceRemoveTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String referenceRemoveBody(int count) {
    return 'Liczba materiałów, które wrócą do sekcji „Bez przypisania”: $count.';
  }

  @override
  String get referenceNameTaken => 'Istnieje już sekcja o tej nazwie.';

  @override
  String get referenceFindSection => 'Znajdź sekcję';

  @override
  String get referenceSearchHint => 'Szukaj w sekcjach, wpisach i notatkach';

  @override
  String referenceCreateNamed(String name) {
    return 'Utwórz „$name”';
  }

  @override
  String get referenceNewSectionAction => 'Nowa sekcja…';

  @override
  String get actionableReference => 'Nie, zachowaj jako materiał';

  @override
  String get actionableSomeday => 'Nie, odłóż do „Kiedyś / Może”';

  @override
  String get actionableTrash => 'Do kosza';

  @override
  String get twoMinQuestion => 'Czy zajmie to mniej niż 2 minuty?';

  @override
  String get twoMinYes => 'Tak, zrobię to teraz';

  @override
  String get delegateQuestion => 'Czy ktoś inny może to zrobić?';

  @override
  String get waitingOnPromptTitle => 'Na kogo lub na co czekasz?';

  @override
  String get waitingOnPromptHint => 'Osoba lub system';

  @override
  String get recurrencePrompt => 'Powtarzać?';

  @override
  String get recurrenceOff => 'Bez powtarzania';

  @override
  String get capturedLabel => 'ZE SKRZYNKI';

  @override
  String get processEditCaptured => 'Edytuj tytuł i notatki';

  @override
  String get clarifyNotActionable => 'Nie wymaga działania';

  @override
  String get clarifyActionableLadder =>
      'Wymaga działania: pierwsze pytanie, na które odpowiesz „tak”';

  @override
  String get clarifyMultiStepQuestion => 'Czy wymaga więcej niż jednego kroku?';

  @override
  String get clarifyDayQuestion => 'Czy dotyczy konkretnego dnia?';

  @override
  String get clarifyDoItNow => 'Zrób to teraz';

  @override
  String get clarifyKeepAsReference => 'Zachowaj jako materiał';

  @override
  String get clarifyFileWaiting => 'Przenieś do Oczekujących';

  @override
  String clarifyCapturedOn(String date) {
    return 'Dodano: $date';
  }

  @override
  String get clarifyMoveHint => 'Przejdź do innego wpisu';

  @override
  String get listKeysMoveHint => 'Nawiguj';

  @override
  String get keySpace => 'Spacja';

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
  String get filterTime => 'Czas';

  @override
  String get filterTimeAny => 'Dowolny';

  @override
  String get filterEnergyAny => 'Dowolna';

  @override
  String get dayLineLabel => 'Dzisiejszy kalendarz';

  @override
  String dayLineFitButton(String duration, String title) {
    return '$duration do $title. Pokaż, co się zmieści';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '$duration do $title';
  }

  @override
  String dayLineFitActive(String duration) {
    return 'Pokazano, co się mieści: $duration';
  }

  @override
  String dayLineNow(String time) {
    return 'Teraz, $time';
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
  String get areaOfFocusOptional => 'Obszar odpowiedzialności (opcjonalnie)';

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
  String get calendarTodayAndUpcoming => 'Dzisiaj i nadchodzące';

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
    return 'Dalej: $step';
  }

  @override
  String get finishReview => 'Zakończ przegląd';

  @override
  String get reviewCompleteSnackbar => 'Przegląd tygodniowy ukończony';

  @override
  String get searchHint => 'Szukaj we wpisach i notatkach';

  @override
  String get commandPaletteTitle => 'Wyszukiwanie i polecenia';

  @override
  String get commandPaletteHint => 'Szukaj wpisów lub wpisz polecenie';

  @override
  String get commandPaletteGoTo => 'Przejdź do';

  @override
  String get commandPaletteActions => 'Akcje';

  @override
  String get commandPaletteItems => 'Wpisy';

  @override
  String get commandPaletteShowAllInSearch => 'Pokaż wszystkie w wyszukiwarce';

  @override
  String get commandPaletteStartReview => 'Rozpocznij przegląd tygodniowy';

  @override
  String get commandPaletteSelectedItem => 'Wybrany wpis';

  @override
  String get commandPaletteSetDueDate => 'Ustaw termin';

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
  String get widgetBackground => 'Tło';

  @override
  String get widgetOpacity => 'Krycie tła';

  @override
  String get widgetForeground => 'Tekst i ikony';

  @override
  String get widgetTransparent => 'Przezroczyste';

  @override
  String get widgetSolid => 'Nieprzezroczyste';

  @override
  String get widgetResetColors => 'Resetuj kolory';

  @override
  String get widgetContrastOverride =>
      'Przy kryciu co najmniej 75% tekst i ikony automatycznie kontrastują z tłem.';

  @override
  String get widgetContrastHint =>
      'Wybierz jasny lub ciemny tekst kontrastujący z tapetą.';

  @override
  String get widgetClockLabel => 'Pokaż godzinę i datę';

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
  String get contextsLabel => 'Konteksty';

  @override
  String get areasOfFocusLabel => 'Obszary odpowiedzialności';

  @override
  String get sidebarActiveProjects => 'Aktywne projekty';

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
  String get remindBeforeDueSuffix => 'dotyczy wpisów zapisanych od teraz';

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
  String get savedIndicator => 'Zapisano';

  @override
  String get inspectorSaving => 'Zapisywanie…';

  @override
  String get inspectorNotSaved => 'Nie zapisano';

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
  String get inspectorMove => 'Przenieś…';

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
    return '$minutes min';
  }

  @override
  String deferredUntilSummary(String date) {
    return 'Odłożone do $date';
  }

  @override
  String deferredRepeatingSummary(String date, String recurrence) {
    return 'Odłożone do $date · Powtarzanie: $recurrence';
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
  String get itemRowToday => 'Dzisiaj';

  @override
  String get itemRowTomorrow => 'Jutro';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day, cały dzień';
  }

  @override
  String get itemRowOpenProject => 'Otwórz projekt';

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
    return '$hours godz.';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '$hours godz. $minutes min';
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
  String get weeklyReviewLastFinishedToday => 'Ostatnio ukończono dzisiaj';

  @override
  String get weeklyReviewLastFinishedYesterday => 'Ostatnio ukończono wczoraj';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ostatnio ukończono $days dnia temu',
      many: 'Ostatnio ukończono $days dni temu',
      few: 'Ostatnio ukończono $days dni temu',
      one: 'Ostatnio ukończono $days dzień temu',
    );
    return '$_temp0';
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
  String get importChooseTitle => 'Wybierz, co zaimportować';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaznaczono zadania ($count)',
      many: 'Zaznaczono wszystkie $count zadań',
      few: 'Zaznaczono wszystkie $count zadania',
      one: 'Zaznaczono $count zadanie',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pominięto zadania ($count)',
      many: 'Pominięto $count zadań',
      few: 'Pominięto $count zadania',
      one: 'Pominięto $count zadanie',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => 'Zaznacz wszystko';

  @override
  String get importClearAll => 'Odznacz wszystko';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen z $total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Importuj $count z $total',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => 'Nic nie zaznaczono';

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
    return '$done z $total ukończonych';
  }

  @override
  String projectDueOn(String date) {
    return 'Termin $date';
  }

  @override
  String get projectStepWaiting => 'Oczekuje';

  @override
  String get projectNextActionPrompt => 'Jaki jest najbliższy konkretny krok?';

  @override
  String get projectReferenceNote => 'Notatka';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktywnego',
      many: '$count aktywnych',
      few: '$count aktywne',
      one: '$count aktywny',
    );
    return '$_temp0';
  }

  @override
  String get projectsFilterLabel => 'Filtruj projekty';

  @override
  String get projectsFilterAll => 'Wszystkie';

  @override
  String get projectsFilterNoNextAction => 'Bez następnego działania';

  @override
  String get projectsAllMovingTitle =>
      'Każdy aktywny projekt posuwa się naprzód';

  @override
  String get projectsAllMovingMessage =>
      'Każdy ma następne działanie albo na coś czeka.';

  @override
  String get projectsShowAll => 'Pokaż wszystkie projekty';

  @override
  String get projectRowNextActionHint => 'Jakie jest następne działanie?';

  @override
  String projectAddNextActionFor(String project) {
    return 'Dodaj następne działanie do projektu „$project”';
  }

  @override
  String get projectEditorOr => 'Albo';

  @override
  String get projectPutOnHold => 'Wstrzymaj';

  @override
  String get projectMarkDone => 'Oznacz jako ukończony';

  @override
  String get projectNextActionSaveHint =>
      'Zapisz i przejdź do następnego projektu bez działania';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Czeka na $count pozycji',
      many: 'Czeka na $count pozycji',
      few: 'Czeka na $count pozycje',
      one: 'Czeka na $count pozycję',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep =>
      'Jedno działanie jest zaplanowane w kalendarzu';

  @override
  String projectMoreSteps(int count) {
    return 'jeszcze $count';
  }

  @override
  String get projectNextActionLater => 'Następne działanie zacznie się później';

  @override
  String engageHiddenByFilters(int count) {
    return 'Filtry ukrywają następne działania ($count)';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    return 'Ukryte przez filtry: $count';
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
      'Wyłączono „Najwyższy priorytet na początku”, aby zachować Twoją kolejność.';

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
  String get somedayNoSection => 'Bez sekcji';

  @override
  String get somedayMoveToSection => 'Przenieś do sekcji';

  @override
  String get somedayMoveToSectionAction => 'Przenieś do sekcji…';

  @override
  String get somedayOpenList => 'Otwórz „Kiedyś / Może”';

  @override
  String somedaySectionCount(int count) {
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
  String somedayRemoveSectionBody(int count) {
    return 'Liczba wpisów, które zostaną bez sekcji: $count.';
  }

  @override
  String get somedaySectionLabel => 'Sekcja „Kiedyś”';

  @override
  String backupSomedaySections(int count) {
    return 'Sekcje „Kiedyś / Może” ($count)';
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
  String get allDaySwitch => 'Cały dzień';

  @override
  String get allDaySwitchHelp => 'Na dzień, nie na godzinę';

  @override
  String get unscheduleTooltip => 'Usuń z kalendarza';

  @override
  String get unscheduledSnackbar =>
      'Usunięto z kalendarza. Przeniesiono do Następnych działań.';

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
      other: '$count pozycji zaplanowanych lub z terminem',
      many: '$count pozycji zaplanowanych lub z terminem',
      few: '$count pozycje zaplanowane lub z terminem',
      one: '$count pozycja zaplanowana lub z terminem',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pokaż jeszcze $count',
      many: 'Pokaż jeszcze $count',
      few: 'Pokaż jeszcze $count',
      one: 'Pokaż jeszcze $count',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => 'Pokaż mniej';

  @override
  String get projectSetupFirstActionHint =>
      'Dodaj pierwsze następne działanie. Każdy krok może mieć własny termin.';

  @override
  String get syncTitle => 'Synchronizacja urządzeń';

  @override
  String get syncRowOn => 'Włączona';

  @override
  String get syncNeedsAttention => 'Wymaga uwagi';

  @override
  String get syncIntro =>
      'Miej Trayzero w takim samym stanie na telefonie, tablecie i komputerze. Zmiany przechodzą przez wybrany przez Ciebie folder, na przykład taki, który synchronizuje Syncthing, i są szyfrowane, więc odczytają je tylko Twoje urządzenia. Nic nie przechodzi przez serwery Trayzero.';

  @override
  String get syncDeviceNameLabel => 'Nazwa tego urządzenia';

  @override
  String get syncChooseFolder => 'Wybierz folder synchronizacji';

  @override
  String get syncChooseFolderHelp =>
      'Na początek wybierz pusty folder albo folder, z którym synchronizują się już Twoje inne urządzenia.';

  @override
  String get syncCreateTitle => 'Zacząć synchronizację tutaj?';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzero przygotuje folder „$folder” do synchronizacji i doda do niego listy z tego urządzenia. Pozostałe urządzenia dodasz, wybierając na nich ten sam folder.';
  }

  @override
  String get syncCreateAction => 'Zacznij synchronizację';

  @override
  String get syncKeySavePrompt =>
      'Synchronizacja jest włączona. Zachowaj klucz synchronizacji w bezpiecznym miejscu: pozwala dołączyć urządzenie, gdy nie masz pod ręką innego.';

  @override
  String get syncJoinTitle => 'Dołącz swoje urządzenia';

  @override
  String get syncJoinWaiting =>
      'Otwórz Trayzero na jednym z pozostałych urządzeń i przejdź do Więcej → Synchronizacja urządzeń. Zapyta, czy wpuścić to urządzenie.';

  @override
  String get syncJoinCompareCode =>
      'Sprawdź, czy drugie urządzenie pokazuje ten sam kod, i zatwierdź na nim.';

  @override
  String get syncJoinDeclined =>
      'Drugie urządzenie odrzuciło prośbę. Możesz spróbować ponownie.';

  @override
  String get syncJoined =>
      'To urządzenie synchronizuje się teraz z pozostałymi.';

  @override
  String get syncJoinWithKey => 'Użyj zamiast tego klucza synchronizacji';

  @override
  String get syncKeyFieldLabel => 'Klucz synchronizacji';

  @override
  String get syncKeyInvalid =>
      'To nie jest klucz synchronizacji Trayzero. Sprawdź, czy nie ma literówki.';

  @override
  String get syncKeyWrong =>
      'Ten klucz nie otwiera synchronizacji w tym folderze.';

  @override
  String get syncJoinAction => 'Dołącz';

  @override
  String get syncNewerFormat =>
      'Inne urządzenie używa nowszej wersji Trayzero. Najpierw zaktualizuj Trayzero na tym urządzeniu.';

  @override
  String get syncSyncing => 'Synchronizowanie…';

  @override
  String syncLastSynced(String time) {
    return 'Ostatnia synchronizacja: $time';
  }

  @override
  String get syncNotYet => 'Jeszcze nie zsynchronizowano';

  @override
  String get syncSyncedJustNow => 'Zsynchronizowano przed chwilą';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return 'Zsynchronizowano $minutes min temu';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Zsynchronizowano $hours godziny temu',
      many: 'Zsynchronizowano $hours godzin temu',
      few: 'Zsynchronizowano $hours godziny temu',
      one: 'Zsynchronizowano $hours godzinę temu',
    );
    return '$_temp0';
  }

  @override
  String get syncSidebarNeedsAttention => 'Synchronizacja wymaga uwagi';

  @override
  String get syncNow => 'Synchronizuj teraz';

  @override
  String get syncFolderLabel => 'Folder';

  @override
  String get syncChooseFolderAgain => 'Wybierz folder ponownie';

  @override
  String get syncDevices => 'Urządzenia';

  @override
  String get syncThisDevice => 'To urządzenie';

  @override
  String syncLastSeen(String time) {
    return 'Ostatnio widziane: $time';
  }

  @override
  String syncRequestTitle(String name) {
    return '„$name” chce dołączyć';
  }

  @override
  String get syncRequestReview => 'Sprawdź';

  @override
  String syncApproveTitle(String name) {
    return 'Wpuścić „$name”?';
  }

  @override
  String syncApproveWaiting(String name) {
    return 'Czekam, aż „$name” pokaże swój kod…';
  }

  @override
  String syncApproveCompare(String name) {
    return 'Zatwierdź tylko wtedy, gdy „$name” pokazuje ten sam kod.';
  }

  @override
  String get syncApprove => 'Zatwierdź';

  @override
  String get syncDecline => 'Odrzuć';

  @override
  String get syncApproveElsewhere => 'Inne Twoje urządzenie już odpowiedziało.';

  @override
  String syncApproveWithdrawn(String name) {
    return '„$name” przestało prosić o dołączenie.';
  }

  @override
  String syncApproved(String name) {
    return '„$name” może się teraz synchronizować.';
  }

  @override
  String get syncShowKey => 'Pokaż klucz synchronizacji';

  @override
  String get syncKeyExplain =>
      'Dzięki temu kluczowi urządzenie może dołączyć, nawet gdy nie masz pod ręką innego. Zachowaj go w tajemnicy: każdy, kto ma klucz i folder, może odczytać Twoje listy.';

  @override
  String get syncCopyKey => 'Kopiuj klucz';

  @override
  String get syncKeyCopied => 'Skopiowano klucz synchronizacji';

  @override
  String get syncLeave => 'Zakończ synchronizację na tym urządzeniu';

  @override
  String get syncLeaveBody =>
      'Twoje listy zostają na tym urządzeniu, a pozostałe urządzenia synchronizują się dalej bez niego. Aby znów się synchronizować, dołącz ponownie.';

  @override
  String get syncLeaveAction => 'Zakończ synchronizację';

  @override
  String get syncReidentified =>
      'To urządzenie zostało przywrócone z kopii, więc synchronizuje się teraz jako nowe urządzenie.';

  @override
  String get syncIssueLocation =>
      'Trayzero nie ma dostępu do folderu synchronizacji. Mógł zostać przeniesiony albo dostęp został cofnięty.';

  @override
  String get syncIssueMissingKey =>
      'To urządzenie nie ma już klucza synchronizacji, na przykład po przywróceniu. Zakończ tu synchronizację, a potem dołącz ponownie.';

  @override
  String get syncIssueDifferentSpace =>
      'W folderze jest teraz inna synchronizacja. Wybierz folder synchronizacji ponownie.';

  @override
  String get syncIssueDamaged =>
      'Pliku w folderze synchronizacji nie można jeszcze odczytać. Jeśli folder wciąż się kopiuje, problem sam zniknie.';

  @override
  String get syncIssueFailed =>
      'Ostatnia synchronizacja nie została ukończona. Trayzero spróbuje ponownie.';

  @override
  String get syncActionFailed => 'Nie udało się. Spróbuj ponownie.';

  @override
  String get syncWrongFolder => 'Ten folder zawiera inną synchronizację.';

  @override
  String get syncDeviceNameAndroid => 'Telefon z Androidem';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'Komputer z Windows';

  @override
  String get syncDeviceNameLinux => 'Komputer z Linuksem';

  @override
  String get syncRenameTitle => 'Zmień nazwę tego urządzenia';

  @override
  String get syncKeyQrHint =>
      'Urządzenie, które dołącza, może zeskanować ten kod zamiast wpisywać klucz.';

  @override
  String get syncKeyQrLabel => 'Kod QR klucza synchronizacji';

  @override
  String get syncScanKey => 'Skanuj kod QR';

  @override
  String get syncScanTitle => 'Zeskanuj klucz synchronizacji';

  @override
  String get syncScanHint =>
      'Skieruj aparat na kod QR, który „Pokaż klucz synchronizacji” wyświetla na urządzeniu już synchronizującym.';

  @override
  String get syncScanNotKey =>
      'Ten kod QR nie jest kluczem synchronizacji Trayzero.';

  @override
  String get syncScanDenied =>
      'Trayzero potrzebuje dostępu do aparatu, aby zeskanować kod. Zezwól na to w ustawieniach urządzenia albo wpisz klucz.';

  @override
  String get syncScanUnavailable => 'Aparat jest niedostępny. Wpisz klucz.';

  @override
  String get syncScanType => 'Wpisz klucz';

  @override
  String get syncJoinHasData =>
      'To urządzenie ma już własne listy. Co z nimi zrobić, gdy dołączy do Twoich pozostałych urządzeń?';

  @override
  String get syncJoinMerge => 'Połącz';

  @override
  String get syncJoinMergeHelp =>
      'Zachowaj wszystko tutaj i połącz z listami z pozostałych urządzeń. Elementy utworzone osobno na każdym urządzeniu pozostają osobne.';

  @override
  String get syncJoinReplace => 'Zastąp dane na tym urządzeniu';

  @override
  String get syncJoinReplaceHelp =>
      'Usuwa to, co jest na tym urządzeniu, i używa zamiast tego list z pozostałych urządzeń. Najpierw zapisywana jest kopia zapasowa.';

  @override
  String get syncReplaceTitle => 'Zastąpić dane na tym urządzeniu?';

  @override
  String get syncReplaceBody =>
      'Wszystko, co Trayzero zawiera na tym urządzeniu (elementy, projekty, konteksty, tagi i załączniki), zostanie usunięte i zastąpione listami z pozostałych urządzeń. Ustawienia, preferencje przypomnień i wybory kalendarza na tym urządzeniu pozostają.';

  @override
  String syncReplaceBackupFolder(String folder) {
    return 'Zanim cokolwiek zostanie usunięte, Trayzero zapisze kopię zapasową tego urządzenia w folderze kopii „$folder”.';
  }

  @override
  String get syncReplaceBackupShare =>
      'Zanim cokolwiek zostanie usunięte, Trayzero otworzy okno udostępniania, abyś zapisał(a) kopię zapasową tego urządzenia w bezpiecznym miejscu. Jeśli zamkniesz je bez zapisania, nic się nie zmieni.';

  @override
  String get syncReplaceBackupFile =>
      'Zanim cokolwiek zostanie usunięte, Trayzero zapyta, gdzie zapisać kopię zapasową tego urządzenia. Jeśli anulujesz, nic się nie zmieni.';

  @override
  String get syncReplaceAction => 'Zrób kopię i zastąp';

  @override
  String syncReplacedInFolder(String folder) {
    return 'To urządzenie ma teraz listy z Twoich pozostałych urządzeń. Jego wcześniejsze dane są zapisane w folderze kopii „$folder”. Więcej → Kopie zapasowe może je przywrócić.';
  }

  @override
  String get syncReplacedSaved =>
      'To urządzenie ma teraz listy z Twoich pozostałych urządzeń. Zachowaj kopię, którą właśnie zapisano: Więcej → Kopie zapasowe może przywrócić wcześniejsze dane.';

  @override
  String get syncReplaceNothing =>
      'Twoje pozostałe urządzenia nie zsynchronizowały jeszcze żadnych list, więc nie ma czym zastąpić danych na tym urządzeniu. Poczekaj, aż jedno z nich się zsynchronizuje, albo wybierz Połącz.';

  @override
  String get syncReplaceNotReady =>
      'Twoje pozostałe urządzenia jeszcze przygotowują dane. Nic się nie zmieniło. Spróbuj ponownie za kilka minut.';

  @override
  String get syncReplaceNoBackup =>
      'Kopia zapasowa nie została zapisana, więc nic się nie zmieniło.';

  @override
  String get syncReplaceSavedTitle => 'Czy kopia jest zapisana?';

  @override
  String get syncReplaceSavedBody =>
      'Menu udostępniania nie potrafi stwierdzić, czy plik został zachowany. Zastąpienie usuwa dane z tego urządzenia, więc kontynuuj tylko wtedy, gdy zapisano kopię i można ją ponownie otworzyć.';

  @override
  String get syncReplaceSavedNo => 'Nie zapisano';

  @override
  String get syncReplaceSavedYes => 'Tak, zapisana';

  @override
  String get syncReplaceChanged =>
      'Po utworzeniu kopii coś się zmieniło na tym urządzeniu, więc nic nie zostało zastąpione. Spróbuj ponownie, aby utworzyć nową kopię.';

  @override
  String get syncSetupIntro =>
      'Synchronizuj listy Trayzero na swoich urządzeniach. Wybierz sposób połączenia urządzeń.';

  @override
  String get syncSharedFolder => 'Folder udostępniony';

  @override
  String get syncLanTitle => 'Lokalna sieć Wi-Fi';

  @override
  String get syncBluetoothFallback => 'Bluetooth jako rezerwa';

  @override
  String get syncBluetoothHostHelp =>
      'Używaj Bluetooth, gdy urządzenia w pobliżu nie mogą połączyć się z tym Makiem przez Wi-Fi.';

  @override
  String get syncBluetoothHostFailed =>
      'Włącz Bluetooth i zezwól Trayzero w Ustawieniach systemowych Maca, a potem spróbuj ponownie.';

  @override
  String get syncBluetoothPermissionHelp =>
      'Zezwól Trayzero na dostęp do Bluetooth, aby synchronizować z Makiem, albo połącz oba urządzenia z tą samą siecią Wi-Fi.';

  @override
  String get syncBluetoothAllow => 'Zezwól na Urządzenia w pobliżu';

  @override
  String get syncBluetoothOffHelp =>
      'Włącz Bluetooth na obu urządzeniach albo połącz je ponownie z tą samą siecią Wi-Fi.';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero nie może potwierdzić tożsamości tego Maca. Sprawdź, czy łączysz się ze sparowanym Makiem.';

  @override
  String get syncBluetoothQrHelp =>
      'Wi-Fi jest niedostępne. Trzymaj urządzenie mobilne blisko tego Maca z włączonym Bluetooth.';

  @override
  String get syncBluetoothRunning => 'Synchronizowanie przez Bluetooth';

  @override
  String get syncBluetoothSynced => 'Zsynchronizowano przez Bluetooth';

  @override
  String get syncLanHost => 'Uruchom synchronizację na tym Macu';

  @override
  String get syncLanHostHelp =>
      'Sparuj urządzenie mobilne w tej samej sieci Wi-Fi.';

  @override
  String get syncLanScan => 'Zeskanuj kod QR parowania';

  @override
  String get syncLanScanHint =>
      'Połącz się z tą samą siecią Wi-Fi i zeskanuj kod parowania wyświetlany w Trayzero na Macu.';

  @override
  String get syncLanScanInvalid =>
      'Ten kod QR nie jest kodem parowania Trayzero przez Wi-Fi.';

  @override
  String get syncLanCameraDenied =>
      'Zezwól aplikacji Trayzero na dostęp do aparatu w ustawieniach systemowych, aby zeskanować kod parowania.';

  @override
  String get syncLanCameraUnavailable =>
      'Trayzero nie mogło uruchomić aparatu. Zamknij inne aplikacje korzystające z aparatu i spróbuj ponownie.';

  @override
  String get syncLanPairDevice => 'Sparuj urządzenie mobilne';

  @override
  String get syncLanQrHint =>
      'Zeskanuj kod aparatem Androida lub w WeChat. Możesz też otworzyć synchronizację urządzeń w Trayzero i wybrać Połącz z Makiem.';

  @override
  String get syncLanQrLegacy => 'Pokaż kod dla starszych wersji Trayzero';

  @override
  String get syncLanQrLegacyHint =>
      'Na urządzeniu mobilnym otwórz synchronizację urządzeń w Trayzero i wybierz Połącz z Makiem, aby zeskanować ten kod.';

  @override
  String get syncLanQrLabel => 'Kod QR parowania Trayzero przez Wi-Fi';

  @override
  String get syncLanNewCode => 'Nowy kod';

  @override
  String get syncLanJoinTitle => 'Dołączyć do przestrzeni synchronizacji Maca?';

  @override
  String get syncLanJoinFailed =>
      'Nie udało się połączyć z Makiem. Zostaw Trayzero otwarte na Macu, sprawdź, czy oba urządzenia są w tej samej sieci Wi-Fi, i użyj nowego kodu.';

  @override
  String get syncLanHostStatus =>
      'Podczas synchronizacji nie usypiaj Maca i pozostaw Trayzero otwarte.';

  @override
  String get syncLanHostUnavailable =>
      'Nie udało się uruchomić synchronizacji przez Wi-Fi na tym Macu. Sprawdź połączenie i zezwól Trayzero na dostęp do sieci lokalnej w Ustawieniach systemowych.';

  @override
  String get syncLanUnavailable =>
      'Nie udało się połączyć z Makiem przez Wi-Fi. Sprawdź, czy jest wybudzony, Trayzero jest otwarte i oba urządzenia są w tej samej sieci Wi-Fi. Jeśli adres Maca się zmienił, zeskanuj nowy kod parowania.';

  @override
  String get syncLanAccessRevoked =>
      'To urządzenie z Androidem utraciło dostęp. Zatrzymaj na nim synchronizację, a następnie zeskanuj nowy kod parowania na Macu.';

  @override
  String get syncLanRetryWifi => 'Ponów przez Wi-Fi';

  @override
  String get syncLanReconnect => 'Połącz ponownie kodem QR';

  @override
  String get syncLanReconnectFailed =>
      'Nie udało się ponownie połączyć. Użyj nowego kodu z pierwotnie sparowanego Maca i sprawdź, czy oba urządzenia są w tej samej sieci Wi-Fi.';

  @override
  String get syncLanNoPeers => 'Brak sparowanych urządzeń z iOS / Androidem';

  @override
  String syncLanRemove(String device) {
    return 'Usuń „$device”';
  }

  @override
  String get syncLanRemoveHelp =>
      'To urządzenie utraci dostęp do synchronizacji przez Wi-Fi z tym Makiem. Zachowa dotychczasowe listy.';

  @override
  String get syncLanStopHostingHelp =>
      'Urządzenia z iOS / Androidem przestaną synchronizować się z tym Makiem. Każde urządzenie zachowa dotychczasowe listy.';

  @override
  String get syncLanDevicesHeading => 'Synchronizuj z urządzeniami mobilnymi';

  @override
  String get syncLanMacHeading => 'Synchronizuj z Makiem';

  @override
  String get syncLanConnectMac => 'Połącz z Makiem';

  @override
  String get syncLanRequirements =>
      'Nie usypiaj Maca i trzymaj Trayzero otwarte. Używaj tej samej sieci Wi-Fi albo bądź w pobliżu z włączonym Bluetooth.';

  @override
  String get syncLanPhoneSetupHint =>
      'Na Macu otwórz Trayzero → Ustawienia → Dane → Synchronizacja urządzeń, a potem wybierz „Sparuj urządzenie mobilne” lub „Dodaj urządzenie”.';

  @override
  String get syncLanScanMac => 'Zeskanuj kod na Macu';

  @override
  String get syncLanScanWithDevice => 'Zeskanuj urządzeniem mobilnym';

  @override
  String get syncLanConnecting => 'Łączenie z Makiem…';

  @override
  String get syncLanFirstSync => 'Pierwsza synchronizacja';

  @override
  String get syncLanFirstSyncHelp =>
      'Trzymaj Trayzero otwarte, gdy urządzenie mobilne i Mac wymieniają listy.';

  @override
  String get syncLanMergeHelp =>
      'Zachowaj listy z obu urządzeń i synchronizuj je razem. Wpisy utworzone osobno pozostaną osobne.';

  @override
  String get syncLanPairAndSync => 'Sparuj i synchronizuj';

  @override
  String get syncLanPairIssue => 'Nie można połączyć się z Makiem';

  @override
  String get syncLanScanAgain => 'Zeskanuj nowy kod';

  @override
  String get syncLanOpenSettings => 'Otwórz ustawienia aplikacji';

  @override
  String get syncLanCodeExpired => 'Kod parowania wygasł';

  @override
  String get syncLanCodeExpiredHelp =>
      'Odśwież kod parowania na Macu i zeskanuj tutaj nowy.';

  @override
  String get syncLanHostExpiredHelp =>
      'Odśwież kod, aby wysłać urządzeniu mobilnemu nowe zaproszenie.';

  @override
  String syncLanCodeCountdown(String time) {
    return 'Kod wygaśnie za $time';
  }

  @override
  String syncLanPeerPaired(String device) {
    return 'Sparowano „$device”';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '„$device” — pierwsza synchronizacja zakończona';
  }

  @override
  String get syncLanPairMoreHelp =>
      'Możesz zamknąć to okno lub dodać kolejne urządzenie.';

  @override
  String get syncProgressConnected => 'Połączono';

  @override
  String get syncProgressSending => 'Wysyłanie Twoich list';

  @override
  String get syncProgressReceiving => 'Odbieranie zmian';

  @override
  String get syncProgressFiles => 'Załączniki';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktualizacji',
      many: '$count aktualizacji',
      few: '$count aktualizacje',
      one: '$count aktualizacja',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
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
  String get syncProgressStalled =>
      'Od dłuższej chwili nic nie przychodzi z drugiego urządzenia. Sprawdź, czy Trayzero jest tam nadal otwarte, a ekran włączony.';

  @override
  String syncProgressTook(String duration) {
    return 'Trwało $duration';
  }

  @override
  String get syncProgressDoneTitle => 'Twoje listy są zsynchronizowane';

  @override
  String get syncLanAddDevice => 'Dodaj urządzenie';

  @override
  String get syncLanReady => 'Gotowe do synchronizacji';

  @override
  String syncLanWaitingForMac(String device) {
    return 'Oczekiwanie na urządzenie „$device”';
  }

  @override
  String syncLanSyncedWith(String device) {
    return 'Listy zsynchronizowane z urządzeniem „$device”';
  }

  @override
  String get syncLanWaitingHelp =>
      'Nie usypiaj Maca i trzymaj Trayzero otwarte. Połącz się z tą samą siecią Wi-Fi albo zbliż oba urządzenia z włączonym Bluetooth.';

  @override
  String get syncLanChangesSaved =>
      'Twoje zmiany są zapisane na tym urządzeniu.';

  @override
  String get syncLanDisconnected => 'Rozłączono z Makiem';

  @override
  String get syncLanPairAgain => 'Sparuj ponownie';

  @override
  String get syncLanPairAgainHelp =>
      'Twoje listy zostają na tym urządzeniu. Otwórz konfigurację, aby zeskanować nowy kod z Maca.';

  @override
  String get syncLanReturnToSetup => 'Otwórz konfigurację';

  @override
  String syncLanManagePeer(String device) {
    return 'Zarządzaj urządzeniem „$device”';
  }

  @override
  String get syncLanNoPeerReport => 'Brak jeszcze potwierdzenia synchronizacji';

  @override
  String get syncSetUp => 'Skonfiguruj';

  @override
  String get assistantsTitle => 'Asystenci AI';

  @override
  String get assistantsRowOn => 'Wł.';

  @override
  String get assistantsIntro =>
      'Pozwól Claude Code, Codex, Claude Desktop i innym aplikacjom AI na tym komputerze czytać Twoje listy, dodawać do Skrzynki i, jeśli na to pozwolisz, zmieniać wpisy.';

  @override
  String get assistantsSwitch => 'Używaj asystentów AI';

  @override
  String get assistantsCardLocalTitle => 'Działa na tym komputerze';

  @override
  String get assistantsCardLocalBody =>
      'Asystenci łączą się z Trayzero tutaj, nie z serwerem. Bez konta Trayzero, nic nie trafia do Trayzero.';

  @override
  String get assistantsCardProviderTitle =>
      'Dostawca asystenta widzi to, co asystent czyta';

  @override
  String get assistantsCardProviderBody =>
      'Zadania odczytane przez asystenta trafiają do jego usługi AI, np. Anthropic lub OpenAI.';

  @override
  String get assistantsCardApproveTitle => 'Każdą aplikację zatwierdzasz sam';

  @override
  String get assistantsCardApproveBody =>
      'Każda aplikacja pyta raz i dostaje własny poziom dostępu. Możesz ją odłączyć w każdej chwili.';

  @override
  String get assistantsCanDoHeading => 'Co może asystent';

  @override
  String get assistantsCanRead => 'Czytanie';

  @override
  String get assistantsCanReadBody =>
      'Skrzynka, następne działania, Dziś, projekty, Oczekujące, Kiedyś, wyszukiwanie i podsumowanie przeglądu.';

  @override
  String get assistantsCanCapture => 'Zbieranie';

  @override
  String get assistantsCanCaptureBody =>
      'Dodawanie elementów do Skrzynki i nigdzie indziej. Nadal sam je doprecyzowujesz.';

  @override
  String get assistantsNever =>
      'Asystenci nigdy niczego nie usuwają i nie widzą Twoich kopii zapasowych ani klucza synchronizacji.';

  @override
  String get assistantsUnavailable =>
      'W tej wersji Trayzero nie można włączyć asystentów AI.';

  @override
  String get assistantsReasonNotOfficial =>
      'Ta kopia Trayzero nie jest oficjalną wersją. Zainstaluj oficjalną, aby używać asystentów AI.';

  @override
  String get assistantsReasonIncomplete =>
      'Brakuje części Trayzero. Zainstaluj Trayzero ponownie, aby używać asystentów AI.';

  @override
  String get assistantsReasonMoveApp =>
      'Przenieś Trayzero do folderu Aplikacje i otwórz ponownie, aby używać asystentów AI.';

  @override
  String get assistantsReasonPathTooLong =>
      'Ścieżka do Twojego folderu domowego jest za długa dla lokalnego połączenia, z którego korzystają asystenci AI.';

  @override
  String get assistantsReasonPackage =>
      'Inne aplikacje nie mogą połączyć się z Trayzero zainstalowanym jako Flatpak, Snap lub AppImage. Zainstaluj pakiet .deb, aby używać asystentów AI.';

  @override
  String get assistantsNotOnThisDesktop =>
      'Asystenci AI nie są jeszcze dostępni na tym komputerze.';

  @override
  String get assistantsStartFailed =>
      'Trayzero nie może zacząć nasłuchiwać asystentów. Wyłącz i ponownie włącz asystentów AI.';

  @override
  String get assistantsConnectHeading => 'Połącz aplikację';

  @override
  String get assistantsConnectIntro =>
      'Wybierz aplikację, której używasz. Przy pierwszym połączeniu poprosi Trayzero o dostęp.';

  @override
  String get assistantsOtherApp => 'Inna aplikacja';

  @override
  String get assistantsStepRunInTerminal => 'Uruchom to w terminalu';

  @override
  String get assistantsStepAddConfig => 'Dodaj to do ustawień MCP aplikacji';

  @override
  String get assistantsHintClaudeCode =>
      '--scope user udostępnia Trayzero w każdym projekcie.';

  @override
  String get assistantsHintCodex =>
      'Działa w Codex CLI, rozszerzeniu Codex dla IDE i aplikacji ChatGPT na komputer, które mają wspólne ustawienia.';

  @override
  String get assistantsHintClaudeDesktop =>
      'W Claude Desktop otwórz Ustawienia, Deweloper, Edytuj konfigurację. Dodaj to do claude_desktop_config.json i uruchom ponownie Claude Desktop.';

  @override
  String get assistantsHintCursor => 'Dodaj to do ~/.cursor/mcp.json.';

  @override
  String get assistantsHintOther =>
      'Każda aplikacja, która uruchamia lokalne serwery MCP. ChatGPT i Claude w przeglądarce i na telefonie tego nie potrafią.';

  @override
  String get assistantsCopy => 'Kopiuj';

  @override
  String get assistantsCopied => 'Skopiowano';

  @override
  String get assistantsStepAsk => 'Zapytaj o coś';

  @override
  String get assistantsStepAskBody =>
      'Na przykład: \"Co jest w mojej Skrzynce Trayzero?\" albo \"Dodaj \'odnowić paszport\' do mojej Skrzynki.\"';

  @override
  String get assistantsStepApprove => 'Zatwierdź tutaj';

  @override
  String get assistantsStepApproveBody =>
      'Trayzero pokazuje, która aplikacja pyta, i pozwala wybrać jej dostęp.';

  @override
  String get assistantsNoHelper =>
      'W tej wersji nie ma pomocnika trayzero-mcp, więc nie ma jeszcze czego kopiować.';

  @override
  String assistantsSetupAdd(String app) {
    return 'Dodaj Trayzero do $app';
  }

  @override
  String get assistantsInstallClaudeDesktop => 'Zainstaluj w Claude Desktop';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      'Wybierz, gdzie zapisać plik konfiguracyjny. Claude Desktop otworzy go i zapyta o instalację.';

  @override
  String get assistantsAddToCursor => 'Dodaj do Cursor';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor otworzy się i poprosi o potwierdzenie. Nowsze wersje Cursor nazywają się Grok Build.';

  @override
  String assistantsSetupFinish(String app) {
    return 'Otwieranie $app. Potwierdź tam, aby zakończyć.';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return 'Nie znaleziono $app na tym komputerze. Zainstaluj aplikację i spróbuj ponownie albo skonfiguruj ją ręcznie.';
  }

  @override
  String get assistantsSetupNotSaved =>
      'Nie udało się zapisać pliku konfiguracyjnego. Wybierz inny folder albo skonfiguruj aplikację ręcznie.';

  @override
  String get assistantsSetupNotOpened =>
      'Plik konfiguracyjny jest zapisany, ale Claude Desktop nie mógł go otworzyć. Przeciągnij go na stronę Rozszerzenia w ustawieniach Claude Desktop albo skonfiguruj aplikację ręcznie.';

  @override
  String get assistantsSetupByHand => 'Skonfiguruj ręcznie';

  @override
  String get assistantsSetupMoved =>
      'Jeśli przeniesiesz Trayzero do innego folderu, skonfiguruj aplikacje ponownie.';

  @override
  String get assistantsSetupHelp =>
      'Pomoc w konfiguracji i rozwiązywanie problemów';

  @override
  String get assistantsConnectedHeading => 'Połączone aplikacje';

  @override
  String get assistantsNoApps =>
      'Brak aplikacji. Każda pojawi się tutaj po zezwoleniu.';

  @override
  String get assistantsAccessRead => 'Tylko odczyt';

  @override
  String get assistantsAccessReadBody => 'Przeglądanie i przeszukiwanie list.';

  @override
  String get assistantsAccessCapture => 'Odczyt i zbieranie';

  @override
  String get assistantsAccessCaptureBody =>
      'Także dodawanie elementów do Skrzynki. Zalecane.';

  @override
  String get assistantsConnectedNow => 'Połączona teraz';

  @override
  String assistantsLastUsed(String when) {
    return 'Ostatnio użyta: $when';
  }

  @override
  String get assistantsNeverUsed => 'Jeszcze nieużyta';

  @override
  String get assistantsDisconnect => 'Odłącz';

  @override
  String assistantsDisconnected(String app) {
    return 'Aplikacja $app została odłączona. Zapyta ponownie przy następnym połączeniu.';
  }

  @override
  String assistantsAccessFor(String app) {
    return 'Dostęp dla $app';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app chce używać Trayzero';
  }

  @override
  String assistantsApproveFrom(String path) {
    return 'Uruchomione przez $path';
  }

  @override
  String get assistantsApproveQuestion => 'Co może robić?';

  @override
  String get assistantsApproveWarning =>
      'Zezwalaj tylko aplikacjom, które właśnie skonfigurowałeś. Nieoczekiwana prośba może pochodzić od innego programu na tym komputerze.';

  @override
  String get assistantsAllow => 'Zezwól';

  @override
  String get assistantsDontAllow => 'Nie zezwalaj';

  @override
  String get assistantsPhoneHeadline =>
      'Rozmawiaj ze swoimi listami w Claude lub Codex';

  @override
  String get assistantsPhoneLead =>
      'Zapytaj, co masz do zrobienia, albo zapisuj zadania z czatu. Aplikacje AI łączą się z Trayzero na komputerze, a to, co dodadzą, synchronizuje się z tym telefonem.';

  @override
  String get assistantsPhoneStepsHeading => 'Konfiguracja w trzech krokach';

  @override
  String get assistantsPhoneStepInstall => 'Zainstaluj Trayzero na komputerze';

  @override
  String get assistantsPhoneStepInstallBody => 'Mac, Windows lub Linux.';

  @override
  String get assistantsPhoneStepTurnOn => 'Włącz tam asystentów AI';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      'Otwórz Ustawienia, a potem Asystenci AI. Trayzero pokaże kroki dla Twojej aplikacji.';

  @override
  String get assistantsPhoneStepSync => 'Synchronizuj z tym telefonem';

  @override
  String get assistantsPhoneStepSyncBody =>
      'Żeby to, co doda asystent, trafiło tutaj.';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return 'Synchronizacja z: $device';
  }

  @override
  String get assistantsPhoneSyncOn => 'Synchronizacja urządzeń jest włączona';

  @override
  String get assistantsPhoneSetUpSync => 'Skonfiguruj synchronizację';

  @override
  String get assistantsPhoneSendLink => 'Wyślij link na mój komputer';

  @override
  String assistantsPhoneShareText(String url) {
    return 'Skonfiguruj asystentów AI dla Trayzero: $url';
  }

  @override
  String get assistantsPhoneShareSubject =>
      'Trayzero: konfiguracja asystentów AI';

  @override
  String get assistantsPhoneOpenGuide => 'Otwórz poradnik';

  @override
  String get assistantsPhoneShareFailed =>
      'Nie udało się udostępnić linku. Otwórz poradnik.';

  @override
  String get assistantsPhoneLabel =>
      'Elementy dodane przez asystenta pokazują jego nazwę, dopóki ich nie doprecyzujesz.';

  @override
  String addedByLabel(String app) {
    return 'Dodane przez $app';
  }

  @override
  String get assistantsAccessChange => 'Odczyt i zmiany';

  @override
  String get assistantsAccessChangeBody =>
      'Także zmienianie wpisów i dodawanie projektów. Każdą zmianę najpierw sprawdzasz.';

  @override
  String get assistantsCanChange => 'Zmiany';

  @override
  String get assistantsCanChangeBody =>
      'Kończenie, przenoszenie, ustalanie dat i edycja wpisów oraz dodawanie projektów, jeśli na to pozwolisz. Każdą zmianę najpierw sprawdzasz, chyba że to wyłączysz.';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app chce wprowadzić zmiany ($count)',
      many: '$app chce wprowadzić $count zmian',
      few: '$app chce wprowadzić $count zmiany',
      one: '$app chce wprowadzić $count zmianę',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app pisze';
  }

  @override
  String get assistantsReviewHint =>
      'Nic się nie zmieni, dopóki tego nie zastosujesz. Po 2 minutach bez odpowiedzi zmiany zostaną odrzucone.';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zastosuj zmiany ($count)',
      many: 'Zastosuj $count zmian',
      few: 'Zastosuj $count zmiany',
      one: 'Zastosuj $count zmianę',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => 'Odrzuć wszystkie';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field: z $from na $to';
  }

  @override
  String get assistantsReviewShowAll => 'Pokaż wszystko';

  @override
  String get assistantsReviewShowLess => 'Pokaż mniej';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zastosowano zmiany ($count).',
      many: 'Zastosowano $count zmian.',
      few: 'Zastosowano $count zmiany.',
      one: 'Zastosowano $count zmianę.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się zastosować zmian ($count).',
      many: 'Nie udało się zastosować $count zmian.',
      few: 'Nie udało się zastosować $count zmian.',
      one: 'Nie udało się zastosować $count zmiany.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pozostały zmiany ($count), bo potem je edytowano.',
      many: 'Pozostało $count zmian, bo potem je edytowano.',
      few: 'Pozostały $count zmiany, bo potem je edytowano.',
      one: 'Pozostała $count zmiana, bo potem ją edytowano.',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · używane przez $apps';
  }

  @override
  String get assistantsMenuOpen => 'Otwórz Trayzero';

  @override
  String get assistantsMenuQuit => 'Zakończ Trayzero';

  @override
  String get quickCaptureSettingsGroup => 'Przechwytuj z dowolnego miejsca';

  @override
  String get showInMenuBar => 'Pokazuj na pasku menu';

  @override
  String get showInMenuBarDescription =>
      'Przechwytuj z ikony na pasku menu. Po zamknięciu okna Trayzero dalej tam działa.';

  @override
  String get captureShortcut => 'Skrót przechwytywania';

  @override
  String captureShortcutDescription(String shortcut) {
    return '$shortcut otwiera pole przechwytywania w dowolnej aplikacji';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut jest używany przez inną aplikację. Wybierz inny skrót.';
  }

  @override
  String get changeCaptureShortcut => 'Zmień skrót…';

  @override
  String get recordShortcutTitle => 'Nowy skrót przechwytywania';

  @override
  String get recordShortcutBody =>
      'Naciśnij nowy skrót z ⌘, ⌥ lub ⌃. Esc anuluje.';

  @override
  String get useDefaultShortcut => 'Użyj domyślnego';

  @override
  String get quickCaptureAdded => 'Dodano do Skrzynki odbiorczej';

  @override
  String get openTrayzero => 'Otwórz Trayzero';

  @override
  String get quitTrayzero => 'Zakończ Trayzero';

  @override
  String get batchSetContext => 'Ustaw kontekst…';

  @override
  String get batchMoveToSomeday => 'Przenieś do „Kiedyś / Może”';

  @override
  String get batchMoveToNextActions => 'Przenieś do następnych działań';

  @override
  String get batchClearSelection => 'Wyczyść zaznaczenie';

  @override
  String get batchDeleteConfirmBody =>
      'Trafią do kosza. Zaraz potem możesz to cofnąć.';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wyjęto wpisy z projektów ($count).',
      many: 'Wyjęto $count wpisów z projektów.',
      few: 'Wyjęto $count wpisy z projektów.',
      one: 'Wyjęto $count wpis z projektu.',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ustawiono kontekst dla wpisów ($count).',
      many: 'Ustawiono kontekst dla $count wpisów.',
      few: 'Ustawiono kontekst dla $count wpisów.',
      one: 'Ustawiono kontekst dla $count wpisu.',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odłożono wpisy ($count).',
      many: 'Odłożono $count wpisów.',
      few: 'Odłożono $count wpisy.',
      one: 'Odłożono $count wpis.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przełożono wpisy ($count).',
      many: 'Przełożono $count wpisów.',
      few: 'Przełożono $count wpisy.',
      one: 'Przełożono $count wpis.',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Działania dla zaznaczonych wpisów ($count)',
      many: 'Działania dla $count zaznaczonych wpisów',
      few: 'Działania dla $count zaznaczonych wpisów',
      one: 'Działania dla $count zaznaczonego wpisu',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => 'Sprawdź dostępność uaktualnień…';

  @override
  String get menuFile => 'Plik';

  @override
  String get menuEdit => 'Edycja';

  @override
  String get menuView => 'Widok';

  @override
  String get menuGo => 'Idź';

  @override
  String get menuWindow => 'Okno';

  @override
  String get menuHelp => 'Pomoc';

  @override
  String get menuSpeech => 'Mowa';

  @override
  String get menuCloseWindow => 'Zamknij okno';

  @override
  String get menuRedo => 'Przywróć';

  @override
  String get menuCut => 'Wytnij';

  @override
  String get menuCopy => 'Kopiuj';

  @override
  String get menuPaste => 'Wklej';

  @override
  String get menuSelectAll => 'Zaznacz wszystko';

  @override
  String get syncLanNearby => 'Synchronizuj w pobliżu';

  @override
  String get syncLanNearbyHelp =>
      'Połącz telefony lub Maca w tej samej sieci Wi-Fi. Trzymaj Trayzero otwarte na obu urządzeniach podczas synchronizacji.';

  @override
  String get syncLanShowQr => 'Pokaż kod QR';

  @override
  String get syncLanShowQrHelp =>
      'Zacznij na telefonie, na którym Trayzero będzie otwarte do synchronizacji.';

  @override
  String get syncLanScanQr => 'Zeskanuj kod QR';

  @override
  String get syncLanUseSharedFolder => 'Użyj udostępnionego folderu';

  @override
  String get syncLanNearbyScanHint =>
      'Skieruj aparat na kod parowania wyświetlony w Trayzero na drugim urządzeniu.';

  @override
  String get syncLanNearbyConnecting => 'Łączenie z drugim urządzeniem…';

  @override
  String get syncLanNearbyConnectHelp =>
      'Trzymaj Trayzero otwarte na urządzeniu, które pokazuje kod.';

  @override
  String get syncLanNearbyFirstSyncHelp =>
      'Trzymaj Trayzero otwarte na obu urządzeniach, gdy wymieniają listy.';

  @override
  String get syncLanNearbyExpiredHelp =>
      'Odśwież kod na urządzeniu, które go pokazuje, i zeskanuj nowy kod.';

  @override
  String get syncLanNearbyJoinFailed =>
      'Trzymaj Trayzero otwarte na urządzeniu z kodem i sprawdź, czy oba urządzenia są w tej samej sieci Wi-Fi. Jeśli pojawi się prośba, zezwól na dostęp do sieci lokalnej, a potem spróbuj z nowym kodem.';

  @override
  String get syncLanNearbyPairIssue =>
      'Nie można połączyć się z drugim urządzeniem';

  @override
  String get syncLanPhoneQrHint =>
      'Na drugim telefonie otwórz Trayzero → Synchronizacja urządzeń i stuknij „Zeskanuj kod QR”. Trzymaj tu Trayzero otwarte, gdy urządzenia mają się synchronizować.';

  @override
  String get syncLanMacQrHint =>
      'Na drugim urządzeniu otwórz Trayzero → Synchronizacja urządzeń i stuknij „Zeskanuj kod QR” lub „Połącz z Makiem”. Na Androidzie możesz też zeskanować aparatem.';

  @override
  String get syncLanPhoneHostUnavailable =>
      'Nie można uruchomić synchronizacji przez Wi-Fi na tym telefonie. Połącz się z Wi-Fi i zezwól Trayzero na dostęp do sieci lokalnej w ustawieniach aplikacji.';

  @override
  String get syncLanPhoneHostStatus =>
      'Trzymaj Trayzero otwarte na tym telefonie, gdy urządzenia mają się synchronizować.';

  @override
  String get syncLanOtherPhone => 'telefon z kodem parowania';

  @override
  String syncLanPhoneWaitingHelp(String device) {
    return 'Otwórz Trayzero na urządzeniu „$device” i połącz oba telefony z tą samą siecią Wi-Fi, aby nadrobić zmiany.';
  }

  @override
  String get syncLanNearbyDisconnected => 'Rozłączono z drugim urządzeniem';

  @override
  String get syncLanPhoneRemoveHelp =>
      'To urządzenie przestanie synchronizować się przez ten telefon. Zachowa listy, które już ma.';

  @override
  String get syncLanNearbyAccessRevoked =>
      'To urządzenie nie ma już dostępu. Sparuj je ponownie, aby wznowić synchronizację.';

  @override
  String get syncLanNearbyPairAgainHelp =>
      'Twoje listy zostają na tym urządzeniu. Otwórz konfigurację, aby zeskanować nowy kod z urządzenia, z którym chcesz synchronizować.';

  @override
  String get syncLanNearbyStopHostingHelp =>
      'Inne urządzenia przestaną synchronizować się przez to urządzenie. Każde zachowa swoje listy.';

  @override
  String get syncLanNearbyReconnectFailed =>
      'Użyj nowego kodu parowania z urządzenia, z którym parowano pierwotnie, i sprawdź, czy oba urządzenia są w tej samej sieci Wi-Fi.';

  @override
  String get assistantsLimitsHeading => 'Ograniczenia dla wszystkich aplikacji';

  @override
  String get assistantsHiddenAreas => 'Ukryte obszary';

  @override
  String get assistantsHiddenAreasNone =>
      'Brak. Aplikacje AI widzą wszystkie obszary.';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return 'Ukryte przed aplikacjami AI: $areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => 'Nie masz jeszcze obszarów.';

  @override
  String get assistantsHiddenAreasBody =>
      'Aplikacje AI nie widzą niczego z zaznaczonych tu obszarów: elementów, projektów, notatek ani Materiałów. Elementy i projekty bez obszaru pozostają widoczne.';

  @override
  String assistantsHiddenAreaLost(String area) {
    return 'Ukryty obszar „$area” został usunięty lub zastąpiony, więc jego zawartość może teraz nie mieć obszaru. Aby pozostała prywatna, aplikacje AI nie widzą niczego, co nie ma własnego obszaru.';
  }

  @override
  String get assistantsHiddenAreaLostShow => 'Pokaż to, co nie ma obszaru';

  @override
  String get assistantsHiddenAreaDelete =>
      'Ten obszar jest ukryty przed aplikacjami AI. Po usunięciu nie zobaczą niczego bez własnego obszaru, dopóki nie zmienisz tego w Asystentach AI.';

  @override
  String get assistantsAskFirst => 'Pytaj przed zmianami';

  @override
  String get assistantsAskFirstOn =>
      'Sprawdzasz zmiany, zanim zostaną wprowadzone.';

  @override
  String assistantsAskFirstSome(String apps) {
    return 'Sprawdzasz zmiany, zanim zostaną wprowadzone, oprócz tych z: $apps.';
  }

  @override
  String get assistantsAskFirstOff =>
      'Zmiany są wprowadzane od razu. Możesz je cofnąć w Ostatniej aktywności.';

  @override
  String get assistantsAskFirstNoApps =>
      'Sprawdzasz zmiany, zanim zostaną wprowadzone. Żadna połączona aplikacja nie może teraz zmieniać elementów.';

  @override
  String assistantsAskFirstApp(String app) {
    return 'Pytaj przed zmianami: $app';
  }

  @override
  String get assistantsAskOffTitle => 'Wprowadzać zmiany bez pytania?';

  @override
  String assistantsAskOffTitleApp(String app) {
    return 'Pozwolić aplikacji $app wprowadzać zmiany bez pytania?';
  }

  @override
  String get assistantsAskOffBody =>
      'Elementy są zmieniane, a projekty dodawane od razu, zanim to zobaczysz. Jeśli asystent się pomyli albo wykona polecenia ukryte w przeczytanym tekście, dowiesz się o tym później. Wszystko jest w Ostatniej aktywności, gdzie możesz to cofnąć przez 30 dni. Aplikacje AI nadal nie mogą niczego usuwać, a aplikacja połączona później najpierw zapyta.';

  @override
  String get assistantsAskOffConfirm => 'Nie pytaj';

  @override
  String assistantsDontAskAgain(String app) {
    return 'Nie pytaj więcej o $app';
  }

  @override
  String get assistantsDontAskAgainBody =>
      'Od teraz jej zmiany są wprowadzane od razu, zanim je zobaczysz. Możesz je cofnąć w Ostatniej aktywności, a pytanie włączyć ponownie w Asystentach AI.';

  @override
  String get assistantsIncludeNotes => 'Uwzględniaj notatki';

  @override
  String get assistantsIncludeNotesOn =>
      'Aplikacje AI mogą czytać i przeszukiwać notatki, rezultaty projektów i nazwy załączników.';

  @override
  String get assistantsIncludeNotesOff =>
      'Aplikacje AI dostają tytuły, daty, konteksty i projekty, ale bez notatek, rezultatów projektów i nazw załączników.';

  @override
  String assistantsApproveHidden(String areas) {
    return 'Nie zobaczy tych ukrytych obszarów: $areas.';
  }

  @override
  String get assistantsApproveNoneHidden =>
      'Żadne obszary nie są ukryte. Możesz je ukryć w Ustawieniach, w Asystentach AI.';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app: wprowadzono zmiany ($count).',
      many: '$app: wprowadzono $count zmian.',
      few: '$app: wprowadzono $count zmiany.',
      one: '$app: wprowadzono $count zmianę.',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => 'Ostatnia aktywność';

  @override
  String get assistantsActivityBody =>
      'Co aplikacje AI przeczytały i zmieniły. Przechowywane przez 30 dni, tylko na tym komputerze.';

  @override
  String get assistantsActivityEmpty => 'Jeszcze nic.';

  @override
  String get assistantsActivityAll => 'Pokaż całą aktywność';

  @override
  String get assistantsActivityClear => 'Wyczyść aktywność';

  @override
  String get assistantsActivityClearTitle => 'Wyczyścić aktywność?';

  @override
  String get assistantsActivityClearBody =>
      'Lista zostanie opróżniona. Twoje elementy pozostaną bez zmian, a zmian aplikacji AI nie będzie już można stąd cofnąć.';

  @override
  String assistantsActivityRead(String list) {
    return 'Odczytano: $list';
  }

  @override
  String get assistantsActivityReviewSummary => 'Podsumowanie przeglądu';

  @override
  String assistantsActivitySearch(String query) {
    return 'Wyszukano „$query”';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wyszukiwania: $count',
      many: '$count wyszukiwań',
      few: '$count wyszukiwania',
      one: '$count wyszukiwanie',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'elementy ($count)',
      many: '$count elementów',
      few: '$count elementy',
      one: '$count element',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'projekty ($count)',
      many: '$count projektów',
      few: '$count projekty',
      one: '$count projekt',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return 'Dodano „$title” do Skrzynki';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano elementy do Skrzynki ($count)',
      many: 'Dodano $count elementów do Skrzynki',
      few: 'Dodano $count elementy do Skrzynki',
      one: 'Dodano $count element do Skrzynki',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return 'Zmieniono „$title”';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wprowadzono zmiany ($count)',
      many: 'Wprowadzono $count zmian',
      few: 'Wprowadzono $count zmiany',
      one: 'Wprowadzono $count zmianę',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return 'Dodano projekt „$title”';
  }

  @override
  String assistantsActivityWanted(String title) {
    return 'Prośba o zmianę „$title”';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prośba o zmiany ($count)',
      many: 'Prośba o $count zmian',
      few: 'Prośba o $count zmiany',
      one: 'Prośba o $count zmianę',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return 'Prośba o dodanie projektu „$title”';
  }

  @override
  String get assistantsActivityDeclined => 'Odrzucono';

  @override
  String get assistantsActivityTimedOut =>
      'Brak odpowiedzi na czas, nic nie zmieniono';

  @override
  String get assistantsActivityWithdrawn =>
      'Wycofano przed odpowiedzią, nic nie zmieniono';

  @override
  String get assistantsActivityNotApplied => 'Nie udało się zastosować';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return 'Zastosowano $applied z $total';
  }

  @override
  String get assistantsActivityUndone => 'Cofnięto';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Częściowo cofnięto: pozostało $count, edytowane później',
      many: 'Częściowo cofnięto: $count pozostało, edytowane później',
      few: 'Częściowo cofnięto: $count pozostały, edytowane później',
      one: 'Częściowo cofnięto: $count pozostała, edytowana później',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count razy',
      many: '$count razy',
      few: '$count razy',
      one: '$count raz',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return 'Cofnij: $what';
  }

  @override
  String get assistantsActivityCantUndo => 'Tego nie można już cofnąć.';

  @override
  String get projectsFindHint => 'Znajdź projekt';

  @override
  String projectNextShort(int count) {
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
  String get projectPickerRecent => 'Ostatnie';

  @override
  String projectPickerCreateNamed(String name) {
    return 'Utwórz projekt „$name”';
  }

  @override
  String get projectPickerNotActive => 'Nieaktywne';

  @override
  String get projectPickerNotActiveHint =>
      'Wznów projekt, aby przenieść do niego elementy.';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jeszcze $count wpisu, $start–$end',
      many: 'Jeszcze $count wpisów, $start–$end',
      few: 'Jeszcze $count wpisy, $start–$end',
      one: 'Jeszcze $count wpis, $start–$end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu · $start–$end',
      many: '$count wpisów · $start–$end',
      few: '$count wpisy · $start–$end',
      one: '$count wpis · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => 'Otwórz w Kalendarzu';

  @override
  String dayLineNotDone(String time) {
    return '$time · niezrobione';
  }

  @override
  String get doDueGroupTitle => 'Terminy';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count po terminie',
      many: '$count po terminie',
      few: '$count po terminie',
      one: '$count po terminie',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia po terminie',
      many: '$count dni po terminie',
      few: '$count dni po terminie',
      one: '$count dzień po terminie',
    );
    return '$_temp0';
  }

  @override
  String get dueSinceYesterday => 'od wczoraj';

  @override
  String dueSinceTime(String time) {
    return 'od $time';
  }

  @override
  String get doPinnedNow => 'Teraz';

  @override
  String doPinnedNowUntil(String time) {
    return 'Teraz, do $time';
  }

  @override
  String doPinnedNextIn(String duration) {
    return 'za $duration';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count działania',
      many: '$count działań',
      few: '$count działania',
      one: '$count działanie',
      zero: 'Brak działań',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count z terminem',
      many: '$count z terminem',
      few: '$count z terminem',
      one: '$count z terminem',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => 'Automatycznie sprawdzaj aktualizacje';

  @override
  String get updatesAutomaticSubtitle =>
      'Raz dziennie Trayzero pyta trayzero.app o najnowszą wersję. Nie są wysyłane żadne informacje o Tobie ani Twoich listach.';

  @override
  String get updatesCheckNow => 'Sprawdź aktualizacje';

  @override
  String get updatesChecking => 'Sprawdzanie…';

  @override
  String get updatesUpToDate => 'Masz najnowszą wersję';

  @override
  String get updatesCheckFailed =>
      'Nie udało się sprawdzić aktualizacji. Spróbuj ponownie później.';

  @override
  String updateAvailableTitle(String version) {
    return 'Dostępny jest Trayzero $version';
  }

  @override
  String get updateAvailableBody =>
      'Pobierz nową wersję i otwórz ją, aby zainstalować.';

  @override
  String get updateCriticalBody =>
      'Ta aktualizacja naprawia ważny problem. Zainstaluj ją wkrótce.';

  @override
  String get updateDownload => 'Pobierz';

  @override
  String get updateSkipVersion => 'Pomiń tę wersję';

  @override
  String get updateLater => 'Później';

  @override
  String get updateReleaseNotes => 'Informacje o wersji';

  @override
  String get filterContextAll => 'Wszystkie';

  @override
  String get filterClearContext => 'Wyczyść filtr kontekstu';

  @override
  String get filterArea => 'Obszar';

  @override
  String get filterAreaAll => 'Wszystkie';

  @override
  String filterShownOfTotal(int shown, int total) {
    return 'Widoczne: $shown z $total';
  }

  @override
  String engageUpcomingStarts(String date) {
    return 'od $date';
  }

  @override
  String get itemRowNoEstimate => 'Brak szacowanego czasu';

  @override
  String get projectsSortTooltip => 'Sortuj projekty';

  @override
  String projectsSortButton(String order) {
    return 'Sortuj: $order';
  }

  @override
  String get projectsSortName => 'Nazwa';

  @override
  String get projectsSortRecent => 'Ostatnio zmienione';
}
