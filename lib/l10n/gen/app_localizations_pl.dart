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
      one: '1 wpis do doprecyzowania',
      zero: 'Brak wpisów do doprecyzowania',
    );
    return '$_temp0';
  }

  @override
  String get processInbox => 'Przetwórz Skrzynkę';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć wpisy ($count)?',
      one: 'Usunąć 1 wpis?',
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
      one: 'Usunięto 1 wpis.',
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
      one: 'Ukończono 1 wpis.',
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
          'Powiązano 1 wpis z projektem. Wpis pozostaje w Skrzynce do doprecyzowania.',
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
  String get engageTitle => 'Do zrobienia';

  @override
  String engageUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nadchodzącego działania',
      many: '$count nadchodzących działań',
      few: '$count nadchodzące działania',
      one: '1 nadchodzące działanie',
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
      one: '1 wpis',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => 'Do ponownego rozpatrzenia';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu po terminie',
      many: '$count wpisów po terminie',
      few: '$count wpisy po terminie',
      one: '1 wpis po terminie',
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
  String get finishReview => 'Zakończ przegląd';

  @override
  String get reviewCompleteSnackbar => 'Przegląd tygodniowy ukończony';

  @override
  String get searchHint => 'Szukaj we wpisach i notatkach';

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
      one: '1 zdjęcie',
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
      one: '1 notatka głosowa',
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
      one: '1 plik',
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
      one: 'Po terminie · 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String dueTodayAt(String time) {
    return 'Termin dziś o $time';
  }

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
      one: 'Po 1 wystąpieniu',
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
      one: '$pattern · 1 wystąpienie',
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
      one: 'Dodano 1 wpis do Skrzynki',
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
  String deferUseDueDate(String date) {
    return 'W Kalendarzu $date';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Brak aktywności przez co najmniej $days dni',
      one: 'Brak aktywności przez co najmniej 1 dzień',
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
      one: '1 działanie',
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
      one: 'Dodano 1 zadanie',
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
      one: '1 otwarty wpis',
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
          'Tag jest przypisany do 1 otwartego wpisu. Usunięty zostanie tylko tag.',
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
      one: 'Jeszcze 1 tag',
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
      one: '1 osoba',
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
      one: '1 włączone przypomnienie',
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
      one: '1 minutę wcześniej',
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
      one: 'Przywrócono 1 wpis.',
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
      one: '1 zadanie',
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
      one: 'Importuj 1 zadanie',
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
  String get importContextsAndTags => 'Konteksty i tagi';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notatki',
      many: '$count notatek',
      few: '$count notatki',
      one: '1 notatka',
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
      one: 'Dodano 1 wpis do Skrzynki',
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
      one: '1 otwarte działanie',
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
      one: '1 sekcja',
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
      one: '1 następne działanie',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    return 'Oczekujące: $count';
  }

  @override
  String engageHiddenByFilters(int count) {
    return 'Filtry ukrywają następne działania ($count)';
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
      one: 'Masz już 1 projekt.',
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
      one: '1 wpis',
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
      one: '1 projekt',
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
      one: '1 kontekst',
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
      one: '1 obszar',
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
      one: '1 załącznik',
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
      one: '1 przegląd',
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
      one: '1 wpis',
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
      one: 'Od 1 dnia nie utworzono kopii zapasowej.',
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
      one: 'Brak nowej kopii od 1 dnia',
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
      one: 'Ostatnio zapisano 1 dzień temu',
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
      one: 'Kopię zapisano 1 minutę temu',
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
      one: 'Kopię zapisano 1 godzinę temu',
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
}
