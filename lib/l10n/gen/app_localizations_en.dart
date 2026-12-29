// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get skip => 'Skip';

  @override
  String get done => 'Done';

  @override
  String get undo => 'Undo';

  @override
  String get retry => 'Retry';

  @override
  String get settings => 'Settings';

  @override
  String get enable => 'Enable';

  @override
  String get none => 'None';

  @override
  String get notSet => 'Not set';

  @override
  String get search => 'Search';

  @override
  String get select => 'Select';

  @override
  String get selectItemsHint => 'Tap the items to change';

  @override
  String get selectAll => 'All';

  @override
  String get selectNone => 'None';

  @override
  String get inbox => 'Inbox';

  @override
  String get projects => 'Projects';

  @override
  String get review => 'Review';

  @override
  String get more => 'More';

  @override
  String get navInbox => 'Inbox';

  @override
  String get navDo => 'Do';

  @override
  String get navProjects => 'Projects';

  @override
  String get navReview => 'Review';

  @override
  String get navMore => 'More';

  @override
  String get capture => 'Capture';

  @override
  String get clarify => 'Clarify';

  @override
  String get organize => 'Organize';

  @override
  String get reflect => 'Reflect';

  @override
  String get engage => 'Engage';

  @override
  String get nextAction => 'Next action';

  @override
  String get waitingFor => 'Waiting for';

  @override
  String get someday => 'Someday';

  @override
  String get somedayMaybe => 'Someday / Maybe';

  @override
  String get reference => 'Reference';

  @override
  String get calendar => 'Calendar';

  @override
  String get project => 'Project';

  @override
  String get completed => 'Completed';

  @override
  String get scheduled => 'Scheduled';

  @override
  String get needsClarifying => 'Needs clarifying';

  @override
  String get howGtdWorks => 'How GTD works';

  @override
  String get whatIsGtd => 'What is GTD?';

  @override
  String get onboardingPage1Title => 'Get it out of your head';

  @override
  String get onboardingPage1Body =>
      'Anything that has your attention — a task, an idea, a worry — goes into the Inbox. The point is to free your mind, not to organize yet.';

  @override
  String get onboardingPage2Title => 'Clarify, one item at a time';

  @override
  String get onboardingPage2Body =>
      'The Process flow walks each captured item through the GTD decision tree: is it actionable? Less than two minutes? Delegate? A project? A next action?';

  @override
  String get onboardingPage3Title => 'Engage when you have time';

  @override
  String get onboardingPage3Body =>
      'The Do tab filters next actions by context, energy and time available, so you always know what you could be doing right now.';

  @override
  String get onboardingPage4Title => 'Review to stay trustworthy';

  @override
  String get onboardingPage4Body =>
      'Weekly Reviews keep the system honest. Once a week, run through every list, empty your inbox, and look ahead.';

  @override
  String get onboardingSeedTitle => 'You\'re ready';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return 'Default contexts (@phone, @computer, @errands, @home, @office, @anywhere, @waiting) are seeded for you. You can add or edit them in $more → $contexts.';
  }

  @override
  String get onboardingSeedSampleLabel => 'Seed a sample project';

  @override
  String get onboardingSeedSampleSubtitle =>
      'Adds a starter project plus a few items so the app isn\'t empty.';

  @override
  String get projectSectionActive => 'Active';

  @override
  String get projectSectionUnfiled => 'Unfiled';

  @override
  String get projectSectionOnHold => 'On hold';

  @override
  String get projectSectionDropped => 'Dropped';

  @override
  String get sampleProjectTitle => 'Get the most out of GTD';

  @override
  String get sampleProjectOutcome =>
      'Capture inbox to zero daily and run a Weekly Review every Friday.';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return 'Read “$guide” in $more';
  }

  @override
  String get sampleItemEmptyEmail => 'Empty my email inbox into here';

  @override
  String get sampleItemScheduleReview =>
      'Schedule a recurring Friday Weekly Review';

  @override
  String get seedContextPhone => '@phone';

  @override
  String get seedContextComputer => '@computer';

  @override
  String get seedContextErrands => '@errands';

  @override
  String get seedContextHome => '@home';

  @override
  String get seedContextOffice => '@office';

  @override
  String get seedContextAnywhere => '@anywhere';

  @override
  String get seedContextWaiting => '@waiting';

  @override
  String get onboardingFinish => 'Let\'s go';

  @override
  String get inboxEmptyTitle => 'Inbox zero';

  @override
  String get inboxEmptyMessage =>
      'Nothing to clarify. Tap Capture to brain-dump anything that has your attention — you\'ll process it later.';

  @override
  String get inboxEmptyMessageDesktop =>
      'Nothing to clarify. Click Capture to brain-dump anything that has your attention — you\'ll process it later.';

  @override
  String get inboxEmptyAction => 'Capture something';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items to clarify',
      one: '$count item to clarify',
      zero: 'No items to clarify',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => 'Edit all details';

  @override
  String get processInbox => 'Process inbox';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count items?',
      one: 'Delete $count item?',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody =>
      'This permanently removes them and their attachments. This can\'t be undone.';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count items.',
      one: 'Deleted $count item.',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Completed $count items.',
      one: 'Completed $count item.',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filed $count into the project.',
      one: 'Filed $count into the project.',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Linked $count to the project. They stay in Inbox to clarify.',
      one: 'Linked $count to the project. It stays in Inbox to clarify.',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count to $destination.',
      one: 'Moved $count to $destination.',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return '$count selected';
  }

  @override
  String captureShowProjects(int count) {
    return 'Show all $count projects';
  }

  @override
  String get captureTitle => 'Brain dump';

  @override
  String get captureHint => 'What\'s on your mind?';

  @override
  String get captureToInbox => 'Capture to Inbox';

  @override
  String get captureNotesHint => 'Notes (optional)';

  @override
  String get captureEmptyError => 'Enter something to capture';

  @override
  String get captureSubmit => 'Add to inbox';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count to inbox',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items, one per line',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => 'Keep as one';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Split at commas into $count?',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => 'Split';

  @override
  String get captureNotesEachItem => 'Notes are added to each item';

  @override
  String get dictate => 'Dictate';

  @override
  String get stopDictation => 'Stop dictation';

  @override
  String get dictationUnavailable =>
      'Dictation is unavailable. You can still type your capture.';

  @override
  String get processTitle => 'Process inbox';

  @override
  String get processCompleteTitle => 'Inbox zero!';

  @override
  String get processCompleteNoItems => 'There is nothing to clarify.';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return 'You filed $filed, knocked out $doneNow in under 2 minutes, and trashed $trashed. Nicely done.';
  }

  @override
  String processStepCounter(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String processItemsRemaining(int count) {
    return '$count left';
  }

  @override
  String get previousStepTooltip => 'Previous step';

  @override
  String get skipItemTooltip => 'Skip';

  @override
  String get actionableQuestion => 'Is this actionable?';

  @override
  String get actionableYes => 'Yes — there is something to do';

  @override
  String get thirdTab => 'Third tab';

  @override
  String get referenceInReview => 'Reference is available in Review.';

  @override
  String get projectsInMore => 'Projects is available in More.';

  @override
  String get referenceRename => 'Rename section';

  @override
  String get referenceRemove => 'Remove section';

  @override
  String referenceRemoveTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String referenceRemoveBody(int count) {
    return 'References that will return to Unfiled: $count.';
  }

  @override
  String get referenceNameTaken => 'A section with this name already exists.';

  @override
  String get referenceFindSection => 'Find section';

  @override
  String get referenceSearchHint => 'Search sections, items, notes';

  @override
  String referenceCreateNamed(String name) {
    return 'Create “$name”';
  }

  @override
  String get referenceNewSectionAction => 'New section…';

  @override
  String get actionableReference => 'No — keep as reference';

  @override
  String get actionableSomeday => 'No — someday / maybe';

  @override
  String get actionableTrash => 'Trash';

  @override
  String get twoMinQuestion => 'Will it take less than 2 minutes?';

  @override
  String get twoMinYes => 'Yes — I\'ll do it now';

  @override
  String get delegateQuestion => 'Can someone else do it?';

  @override
  String get waitingOnPromptTitle => 'Who are you waiting on?';

  @override
  String get waitingOnPromptHint => 'Name or system';

  @override
  String get recurrencePrompt => 'Repeat?';

  @override
  String get recurrenceOff => 'Doesn\'t repeat';

  @override
  String get capturedLabel => 'CAPTURED';

  @override
  String get processEditCaptured => 'Edit title and notes';

  @override
  String get clarifyNotActionable => 'Not actionable';

  @override
  String get clarifyActionableLadder =>
      'Actionable: the first question you answer yes to';

  @override
  String get clarifyMultiStepQuestion => 'Does it need more than one step?';

  @override
  String get clarifyDayQuestion => 'Does it belong to a specific day?';

  @override
  String get clarifyDoItNow => 'Do it now';

  @override
  String get clarifyKeepAsReference => 'Keep as reference';

  @override
  String get clarifyFileWaiting => 'Move to Waiting for';

  @override
  String clarifyCapturedOn(String date) {
    return 'Captured $date';
  }

  @override
  String get clarifyMoveHint => 'Skip to another item';

  @override
  String get listKeysMoveHint => 'Move';

  @override
  String get showKeyHints => 'Show key hints';

  @override
  String get hideKeyHints => 'Hide key hints';

  @override
  String get keySpace => 'Space';

  @override
  String get engageTitle => 'Do now';

  @override
  String engageUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming actions',
      one: '$count upcoming action',
    );
    return '$_temp0';
  }

  @override
  String engageNextAvailable(String date) {
    return 'Next available $date.';
  }

  @override
  String get engageViewUpcoming => 'View upcoming actions';

  @override
  String get engageUpcomingTitle => 'Upcoming actions';

  @override
  String get engageEmptyTitle => 'No next actions yet';

  @override
  String get engageEmptyMessage =>
      'Capture something or process your inbox to build your next actions list.';

  @override
  String get engageInlineEmpty =>
      'No next actions yet — capture or process your inbox.';

  @override
  String get engageOpenInbox => 'Open inbox';

  @override
  String get engageNoMatchTitle => 'Nothing matches';

  @override
  String get hardLandscape => 'Calendar';

  @override
  String get hardLandscapeSubtitle => 'due today & overdue';

  @override
  String get filterAllContexts => 'All contexts';

  @override
  String get filterNoContext => 'No context';

  @override
  String get filterAnyTime => 'Any time';

  @override
  String get filterUnder5m => '< 5m';

  @override
  String get filterUnder15m => '< 15m';

  @override
  String get filterUnder30m => '< 30m';

  @override
  String get filterUnder1h => '< 1h';

  @override
  String get filterAnyEnergy => 'Any energy';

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
  String get energyLow => 'Low';

  @override
  String get energyMedium => 'Medium';

  @override
  String get energyHigh => 'High';

  @override
  String get projectsTitle => 'Projects';

  @override
  String get newProject => 'New project';

  @override
  String get organizeLooseActionsTooltip => 'Organize loose actions';

  @override
  String get projectsEmptyTitle => 'No projects yet';

  @override
  String get projectsEmptyMessage =>
      'A project is any outcome that needs more than one action. Create one to organize related next actions and stay on track to a defined result.';

  @override
  String get projectMissingNextAction => 'No next action defined';

  @override
  String get organizeActionsTitle => 'Organize actions';

  @override
  String get organizeEmptyTitle => 'Nothing loose';

  @override
  String get organizeEmptyMessage =>
      'Every next action already belongs to a project. New unassigned actions will show up here to be organized.';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Assign $count to project',
      one: 'Assign $count to project',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => 'Add next action';

  @override
  String get addNextActionHint => 'e.g. Email Sara the timeline';

  @override
  String projectActionAdded(String title) {
    return 'Added: $title';
  }

  @override
  String get addExistingActions => 'Add existing actions';

  @override
  String get noUnassignedActionsMessage =>
      'No unassigned next actions to pull in.';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count',
      one: 'Add $count',
    );
    return '$_temp0';
  }

  @override
  String get editProject => 'Edit project';

  @override
  String get projectName => 'Project name';

  @override
  String get projectNameHint => 'e.g. Launch the new website';

  @override
  String get projectNameRequired => 'Enter a project name';

  @override
  String get areaOfFocusOptional => 'Area of focus (optional)';

  @override
  String get projectDefaultContext => 'Default context for new actions';

  @override
  String get unfiledOption => '— Unfiled —';

  @override
  String get dueDate => 'Due date';

  @override
  String get deleteProjectConfirmTitle => 'Delete project?';

  @override
  String get deleteProjectWarning =>
      'Items assigned to it become orphaned but are not deleted.';

  @override
  String get addActionFab => 'Add action';

  @override
  String get projectOutcomeHint => 'What does \"done\" look like?';

  @override
  String get outcomeSection => 'Outcome';

  @override
  String get nextActionsSection => 'Next actions';

  @override
  String get noNextActionsMessage => 'No next actions yet.';

  @override
  String get statusTooltip => 'Status';

  @override
  String get reviewTitle => 'Review';

  @override
  String get weeklyReviewCardTitle => 'Weekly review';

  @override
  String get weeklyReviewCardSubtitle =>
      'Run through your inbox, lists, and projects. The ritual that keeps the system trustworthy.';

  @override
  String get calendarEmpty => 'Nothing tied to a specific day.';

  @override
  String get waitingForEmpty => 'Nothing delegated.';

  @override
  String get somedayEmpty => 'No future-maybe items.';

  @override
  String get referenceEmpty => 'No reference items yet';

  @override
  String get referenceEmptyMessage =>
      'Clarify an Inbox item as Reference to keep it here, optionally in a section.';

  @override
  String get completedThisWeek => 'Completed this week';

  @override
  String get completedThisWeekEmpty => 'Nothing completed yet this week.';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => 'Needs re-decision';

  @override
  String get calendarTodayAndUpcoming => 'Today and upcoming';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items past due',
      one: '$count item past due',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => 'Empty your head';

  @override
  String get reviewStep1Body =>
      'Capture anything that has your attention into the inbox so the system can be trusted.';

  @override
  String get reviewStep2Title => 'Process inbox to zero';

  @override
  String get reviewStep2Body =>
      'Clarify every captured item using the decision tree until your inbox is empty.';

  @override
  String get reviewStep3Title => 'Review your next actions';

  @override
  String get reviewStep3Body =>
      'Skim every action. Done? Mark it done. Stale? Edit or delete. Still next? Leave it.';

  @override
  String get reviewStep4Title => 'Review your waiting-for list';

  @override
  String get reviewStep4Body =>
      'Has anyone come back to you? Should you follow up? Update or remove.';

  @override
  String get reviewStep5Title => 'Review every project';

  @override
  String get reviewStep5Body =>
      'Review each outcome. Give stalled projects a next action, put them on hold, or mark them done. Waiting and scheduled work count as movement.';

  @override
  String get reviewStep6Title => 'Look back and ahead';

  @override
  String get reviewStep6Body =>
      'Anything from last week’s calendar to follow up? Anything in the next two weeks you can prepare for now?';

  @override
  String get reviewStep7Title => 'Review someday / maybe';

  @override
  String get reviewStep7Body =>
      'Any of these worth committing to now? Promote them to projects or next actions.';

  @override
  String reviewStepCounter(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String reviewNextStep(String step) {
    return 'Next: $step';
  }

  @override
  String get finishReview => 'Finish review';

  @override
  String get reviewCompleteSnackbar => 'Weekly review complete';

  @override
  String get searchHint => 'Search items, notes';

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
  String get searchMinChars => 'Type at least two characters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get clearSearch => 'Clear search';

  @override
  String searchNoResults(String query) {
    return 'No matches for \"$query\"';
  }

  @override
  String get searchNoMatchTitle => 'Nothing matches';

  @override
  String get searchNoMatchMessage =>
      'No results match the current filters. Try widening them or clear the filter.';

  @override
  String get filterAllProjects => 'All projects';

  @override
  String get filterCompleted => 'Completed';

  @override
  String get statusInbox => 'Inbox';

  @override
  String get statusNext => 'Next';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get statusSomeday => 'Someday';

  @override
  String get statusReference => 'Reference';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeFollowSystem => 'Follow system';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get hapticFeedback => 'Haptic feedback';

  @override
  String get homeScreenWidgetsSection => 'Home screen widgets';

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
  String get widgetTextLabel => 'Widget text';

  @override
  String get widgetTextStandard => 'Standard';

  @override
  String get widgetTextCompact => 'Compact';

  @override
  String get widgetTextDescription =>
      'Compact fits more tasks. Widgets still follow your phone\'s text size.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageFollowSystem => 'System default';

  @override
  String get firstWeekdayLabel => 'First day of the week';

  @override
  String get firstWeekdaySystem => 'Automatic';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day, from your device’s region';
  }

  @override
  String get contextsLabel => 'Contexts';

  @override
  String get areasOfFocusLabel => 'Areas of focus';

  @override
  String get sidebarActiveProjects => 'Active projects';

  @override
  String get widenSidebar => 'Widen sidebar';

  @override
  String get narrowSidebar => 'Narrow sidebar';

  @override
  String get sidebarWidth => 'Sidebar width';

  @override
  String get calendarSyncLabel => 'Calendar sync';

  @override
  String get remindersSection => 'Reminders';

  @override
  String get weeklyReviewNudge => 'Weekly review nudge';

  @override
  String get weeklyReviewNudgeDescription =>
      'A gentle reminder every Friday at 4 PM.';

  @override
  String get remindBeforeDue => 'Remind me before due time';

  @override
  String get remindBeforeDueOff => 'Off · only an alert at the due time';

  @override
  String get deferSurfaceLabel => 'Items without a time remind me at';

  @override
  String get deferSurfaceDescription =>
      'for start dates, due dates and all-day items';

  @override
  String get checkingNotificationStatus => 'Checking notification status…';

  @override
  String exportBackupError(String error) {
    return 'Could not export: $error';
  }

  @override
  String get weeklyBackupReminder => 'Weekly backup reminder';

  @override
  String get weeklyBackupReminderDescription =>
      'Nudge me every Sunday morning to export and save.';

  @override
  String notificationDueTitle(String title) {
    return 'Due: $title';
  }

  @override
  String notificationSoonTitle(String title) {
    return 'Soon: $title';
  }

  @override
  String notificationReadyTitle(String title) {
    return 'Ready: $title';
  }

  @override
  String get notificationReadyBody => 'Your deferred item is now available.';

  @override
  String get notificationWeeklyReviewTitle => 'Weekly review time';

  @override
  String get notificationWeeklyReviewBody =>
      'Run through your inbox, lists and projects to keep your system trustworthy.';

  @override
  String get notificationBackupTitle => 'Back up your Trayzero data';

  @override
  String notificationBackupBody(String more, String backup) {
    return 'Open $more → $backup to save a copy off this device.';
  }

  @override
  String get notificationActionSnooze => 'Snooze 1 day';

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
  String get notificationActionDone => 'Mark done';

  @override
  String get notificationActionMoveToNextActions => 'Move to Next Actions';

  @override
  String get notificationActionStartReview => 'Start review';

  @override
  String get notificationActionBackUpNow => 'Back up now';

  @override
  String get notificationChannelName => 'Reminders';

  @override
  String get notificationChannelDescription =>
      'Trayzero reminders for tasks and reviews';

  @override
  String get importConfirmTitle => 'Import this backup?';

  @override
  String importConfirmBody(String sections) {
    return 'This will add or update $sections.\n\nExisting entries with the same id will be overwritten with the backup version. This cannot be undone.';
  }

  @override
  String get importButton => 'Import';

  @override
  String get importFromPasteTitle => 'Paste backup JSON';

  @override
  String get importFromPasteDescription => 'Paste the backup text instead.';

  @override
  String get pasteBackupHint => 'Paste backup JSON…';

  @override
  String get crashReports => 'Send crash reports';

  @override
  String get crashReportsDescription =>
      'Anonymous crash + error reports via Sentry. No personal data is collected. Off by default.';

  @override
  String get crashReportsEnabled => 'Crash reports will be sent on next launch';

  @override
  String get crashReportsDisabled => 'Crash reporting disabled';

  @override
  String get showOnboardingAgain => 'Show onboarding again';

  @override
  String get versionLabel => 'Version';

  @override
  String get settingsFooter =>
      'Local-first. Your data is stored on this device. Inspired by David Allen\'s Getting Things Done methodology.';

  @override
  String get editTitle => 'Edit';

  @override
  String get saveError => 'Couldn\'t save your changes. Please try again.';

  @override
  String get itemDeletedWhileEditing =>
      'This item was deleted, so your latest changes weren\'t saved.';

  @override
  String get savedIndicator => 'Saved';

  @override
  String get inspectorSaving => 'Saving…';

  @override
  String get inspectorNotSaved => 'Not saved';

  @override
  String get titleLabel => 'Title';

  @override
  String get titleRequired => 'Enter a title';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return 'A title is required. Leaving keeps “$title”.';
  }

  @override
  String get notesLabel => 'Notes';

  @override
  String get statusSection => 'Status';

  @override
  String get contextSection => 'Context';

  @override
  String get energySection => 'Energy';

  @override
  String get timeEstimateSection => 'Time estimate';

  @override
  String get waitingOnSection => 'Waiting on';

  @override
  String get waitingOnHint => 'Who or what are you waiting for?';

  @override
  String get projectSection => 'Project';

  @override
  String get datesSection => 'Dates';

  @override
  String get dueLabel => 'Due';

  @override
  String get dueByLabel => 'Due by';

  @override
  String dueByDate(String date) {
    return 'Due by $date';
  }

  @override
  String get deadlineBeforeStart =>
      'The deadline must be on or after the start date.';

  @override
  String get deferUntilLabel => 'Defer until';

  @override
  String get repeatSection => 'Repeat';

  @override
  String get recurrenceNeedsDeferHint =>
      'Add a Defer date above to enable repeating — recurrence works by shifting that date forward.';

  @override
  String get recurrenceNeedsDueDateHint =>
      'Add a Due or Defer date above to enable repeating — recurrence works by shifting that date forward.';

  @override
  String get recurrenceExplanation =>
      'When you complete this item, the next instance will appear with shifted dates.';

  @override
  String get recurrenceNoDateNextActionError =>
      'This repeats but has no Defer date, so completing it won\'t create a next occurrence. Add a Defer date above, or turn repeat Off.';

  @override
  String get recurrenceNoDateError =>
      'This repeats but has no Due or Defer date, so completing it won\'t create a next occurrence. Add a date above, or turn repeat Off.';

  @override
  String get attachmentsSection => 'Attachments';

  @override
  String get markComplete => 'Mark complete';

  @override
  String get inspectorMove => 'Move…';

  @override
  String get moreDetails => 'More details';

  @override
  String get reopen => 'Reopen';

  @override
  String get deleteItemConfirmTitle => 'Delete item?';

  @override
  String get deleteItemConfirmBody => 'This cannot be undone.';

  @override
  String get completeError => 'Could not complete this item.';

  @override
  String get reopenError => 'Could not reopen this item.';

  @override
  String get remindersBlockedWarning =>
      'Reminders are blocked in system settings — this won\'t alert you.';

  @override
  String get remindersOffWarning =>
      'Reminders are off — this won\'t alert you.';

  @override
  String get preciseReminderOffWarning =>
      'Precise reminder timing is off — short reminders may be delayed.';

  @override
  String get allowExactAlarms => 'Allow exact alarms';

  @override
  String get noContextsAvailable => 'No contexts yet — add some in Settings.';

  @override
  String get noActiveProjects => 'No active projects yet.';

  @override
  String get attachmentPhoto => 'Photo';

  @override
  String get attachmentCamera => 'Camera';

  @override
  String get attachmentVoiceMemo => 'Voice memo';

  @override
  String get attachmentStop => 'Stop';

  @override
  String get remove => 'Remove';

  @override
  String get imageViewerClose => 'Close';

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
      other: '$count voice memos',
      one: '$count voice memo',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => 'Area of focus';

  @override
  String get useProjectArea => 'Use project area';

  @override
  String projectAreaName(String name) {
    return '$name (from project)';
  }

  @override
  String get filterNoArea => 'No area';

  @override
  String get filterAllAreas => 'All areas';

  @override
  String get areasUsage =>
      'Assign areas in task and project details. Use the area filter in Next actions to switch between them.';

  @override
  String get areasTitle => 'Areas of focus';

  @override
  String get newArea => 'New area';

  @override
  String get renameArea => 'Rename area';

  @override
  String get areasEmptyMessage =>
      'Create an area such as Home, School, or Personal to group tasks and projects.';

  @override
  String get areaNameHint => 'e.g. Health, Career, Family';

  @override
  String deleteAreaConfirmTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteAreaWarning =>
      'Tasks and projects will be kept. Assignments to this area will be cleared.';

  @override
  String get contextsTitle => 'Contexts';

  @override
  String get newContext => 'New context';

  @override
  String get editContext => 'Edit context';

  @override
  String get contextsEmptyMessage =>
      'No contexts yet. Contexts tag actions with where or with what they can be done (@phone, @home, @errands).';

  @override
  String get nameLabel => 'Name';

  @override
  String get iconLabel => 'Icon';

  @override
  String get colorLabel => 'Color';

  @override
  String deleteContextConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteContextWarning => 'Items using this context will lose it.';

  @override
  String get contextNameTaken => 'A context with this name already exists.';

  @override
  String get calendarSyncTitle => 'Calendar sync';

  @override
  String get calendarSyncIntro =>
      'Mirror items with due dates to your system calendar, and pull events tagged \"#gtd\" back into your Trayzero inbox.';

  @override
  String get enableCalendarSync => 'Enable calendar sync';

  @override
  String get targetCalendar => 'Target calendar';

  @override
  String get calendarAccessDenied =>
      'Calendar access is denied. Grant it to choose a target calendar.';

  @override
  String get grantCalendarAccess => 'Grant calendar access';

  @override
  String get noCalendarsAvailable =>
      'No calendars available yet. If you just granted access, give it a moment and retry. Also check that calendar sync is on for your account in the system Calendar/Accounts settings.';

  @override
  String get mirrorOutAction => 'Mirror items → calendar';

  @override
  String get importInAction => 'Import #gtd events → inbox';

  @override
  String mirrorOutSuccess(int written) {
    return 'Mirrored $written items out';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return 'Mirrored $written items out, removed $removed stale';
  }

  @override
  String importInSuccess(int count) {
    return 'Imported $count calendar events';
  }

  @override
  String get mirroringProgress => 'Mirroring out…';

  @override
  String get importingProgress => 'Importing…';

  @override
  String get calendarSyncTip =>
      'Tip: type \"#gtd\" anywhere in a calendar event title and it will appear in your Trayzero inbox the next time you sync.';

  @override
  String get gtdDiagramTitle => 'How GTD works';

  @override
  String get gtdDiagramSubtitle =>
      'Five steps to get every open loop out of your head and into a system you trust. Tap a highlighted list to jump there.';

  @override
  String get gtdDiagramSubtitleDesktop =>
      'Five steps to get every open loop out of your head and into a system you trust. Click a highlighted list to jump there.';

  @override
  String get gtdAttribution => 'Method by David Allen · gettingthingsdone.com';

  @override
  String get youAreHere => 'You\'re here';

  @override
  String get gtdStage1Body =>
      'Throw anything that has your attention into the Inbox — tasks, ideas, worries. No filtering, no organizing yet.';

  @override
  String get captureHomeScreenTitle => 'Home Screen capture';

  @override
  String get captureAndroidWidgetHelp =>
      'Add the Inbox widget to capture a thought and return to your Home Screen. To see item titles, choose Inbox list in the widget gallery.';

  @override
  String get captureWidgetManual =>
      'Touch and hold your Home Screen, then choose Widgets → Trayzero → Trayzero Inbox.';

  @override
  String get captureAddWidget => 'Add Inbox Widget';

  @override
  String get captureIosWidgetHelp =>
      'Touch and hold your Home Screen, tap Edit → Add Widget, search for Trayzero, then choose Trayzero Inbox. To see item titles, choose Inbox list in the widget gallery.';

  @override
  String get capturePinShortcutHelp =>
      'For one-tap access, create a shortcut with Trayzero’s Add to Inbox action. Set Text to Ask Each Time, then choose Add to Home Screen from the shortcut’s menu.';

  @override
  String get captureShortcutsHelp =>
      'In Shortcuts, find Trayzero and run “Add to Inbox” to capture text without opening Trayzero.';

  @override
  String get captureOpenShortcuts => 'Open Shortcuts';

  @override
  String get gtdStage2Body =>
      'Take one item at a time and decide what it is. The Process flow walks each item through this decision tree:';

  @override
  String get gtdStage3Body =>
      'The outcome lands on the right list, so nothing lives in your head anymore.';

  @override
  String get gtdStage3Footnote =>
      'Waiting / Calendar / Someday / Reference live under Review.';

  @override
  String get gtdStage4Body =>
      'Review your lists regularly — especially the Weekly Review — so the system stays trustworthy.';

  @override
  String get gtdStage5Body =>
      'Just do the work — pick actions by context, time, energy and priority, with a clear mind.';

  @override
  String get decisionNotActionableQ => 'Not actionable?';

  @override
  String get decisionNotActionableA => 'Trash, Someday/Maybe, or Reference';

  @override
  String get decisionTwoMinQ => 'Takes under 2 minutes?';

  @override
  String get decisionTwoMinA => 'Do it right now';

  @override
  String get decisionDelegateQ => 'Someone else should do it?';

  @override
  String get decisionDelegateA => 'Delegate → Waiting for';

  @override
  String get decisionMultiStepQ => 'Needs more than one step?';

  @override
  String get decisionMultiStepA => 'Make it a Project';

  @override
  String get decisionOtherwiseQ => 'Otherwise';

  @override
  String get decisionOtherwiseA => 'Define the very next action';

  @override
  String get supportTitle => 'Support Trayzero';

  @override
  String get supportIntro =>
      'Trayzero is free, with every feature unlocked. If it helps you, you can chip in — it keeps the app independent and ad-free.';

  @override
  String get supportUnavailable => 'Support options are unavailable right now.';

  @override
  String get supportTipHeader => 'Leave a tip';

  @override
  String get supportTipSmall => 'Small tip';

  @override
  String get supportTipLarge => 'Large tip';

  @override
  String get supportSupporterYearly => 'Supporter — yearly';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / year · best value · supports development';
  }

  @override
  String get supportSupporterMonthly => 'Supporter — monthly';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / month · cancel anytime';
  }

  @override
  String supportOpeningStore(String store) {
    return 'Opening $store…';
  }

  @override
  String get supportRestoring => 'Restoring purchases…';

  @override
  String get supportRestore => 'Restore purchases';

  @override
  String get supportRestoreSubtitle =>
      'Already a supporter? Restore on this device.';

  @override
  String get supportAutoRenewNote =>
      'Subscriptions auto-renew until cancelled in Settings.';

  @override
  String get legalPrivacyPolicy => 'Privacy Policy';

  @override
  String get legalTermsOfUse => 'Terms of Use';

  @override
  String get supportThanksTip => 'Thank you so much! 💙';

  @override
  String get supportThanksSupporter =>
      'You\'re a supporter now — thank you! 💙';

  @override
  String get supportRestored => 'Purchases restored. Welcome back! 💙';

  @override
  String get supportRestoreNone => 'No previous purchases found.';

  @override
  String get supportBadgeYearly => 'Supporter · yearly';

  @override
  String get supportBadgeMonthly => 'Supporter · monthly';

  @override
  String get supportBadgeGeneric => 'Supporter';

  @override
  String get supportBadgeSubtitle =>
      'Thank you for keeping Trayzero independent.';

  @override
  String get calendarLookupFailed =>
      'Could not load your device calendars. Open your system Calendar app and check that your account is syncing, then return here and retry.';

  @override
  String get calendarPermissionHelp =>
      'If the permission prompt does not appear, open app settings and allow Calendar access, then return here.';

  @override
  String get calendarOpenSettings => 'Open app settings';

  @override
  String get calendarSettingsFailed =>
      'Could not open app settings. Open your device Settings, find Trayzero, and allow Calendar access.';

  @override
  String get calendarSelectionUnavailable =>
      'Your previously selected calendar is no longer available. Choose a calendar to continue.';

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
  String get appIcon => 'App icon';

  @override
  String get appIconAndroidDescription =>
      'Choose a Home screen icon independently of App color. Your launcher may take a moment to update or apply its own tint.';

  @override
  String get appIconDescription =>
      'Choose an icon independently of App color. Your device may apply its own tint. iOS shows a confirmation alert when the icon changes.';

  @override
  String get appIconChangeFailed =>
      'Could not change the app icon. Try again while Trayzero is open.';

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
  String get appColor => 'App color';

  @override
  String get appColorDescription =>
      'Works in light and dark mode. GTD list colors keep their meaning.';

  @override
  String get paletteAmber => 'Trayzero amber — Default';

  @override
  String get paletteBlue => 'Blue';

  @override
  String get paletteCyan => 'Cyan';

  @override
  String get paletteTeal => 'Teal';

  @override
  String get paletteGreen => 'Green';

  @override
  String get paletteViolet => 'Violet';

  @override
  String get paletteRose => 'Rose';

  @override
  String get appIconNotificationNote =>
      'Android notification accents use your selected app icon color when reminders are scheduled. Existing notifications update when rescheduled. Some devices may display the original app icon.';

  @override
  String get appearanceSaveFailed =>
      'Could not save your appearance. Your previous setting has been restored.';

  @override
  String mirrorOutPendingCleanup(int count) {
    return '$count calendar events still need cleanup. Sync again to retry.';
  }

  @override
  String get weeklyReviewResume => 'Resume weekly review';

  @override
  String get weeklyReviewStartOver => 'Start over';

  @override
  String get weeklyReviewStartOverTitle => 'Start the weekly review over?';

  @override
  String get weeklyReviewStartOverBody =>
      'Your place in this review will be cleared and you’ll begin again from the first step. Changes you’ve already made to items and projects are kept.';

  @override
  String get weeklyReviewProgressSaved => 'Your place is saved when you leave.';

  @override
  String get weeklyReviewSaveError =>
      'Could not save your progress. Please try again.';

  @override
  String get weeklyReviewActionError =>
      'Could not save this change. Please try again.';

  @override
  String get weeklyReviewListEmpty => 'Nothing to review here.';

  @override
  String get weeklyReviewProjectAwaiting =>
      'Waiting or scheduled work is moving this project forward.';

  @override
  String get weeklyReviewProjectMoving => 'Next action defined';

  @override
  String get weeklyReviewOpenProject => 'Open project';

  @override
  String get processTwoMinNo => 'No — keep clarifying';

  @override
  String get twoMinRule =>
      'The Two-Minute Rule: if it takes less time to do than to track, just do it.';

  @override
  String get delegateYes => 'Yes — delegate & wait for them';

  @override
  String get delegateNo => 'No — it\'s on me';

  @override
  String get singleStepQuestion => 'Is this a single physical action?';

  @override
  String get singleStepYes => 'Yes — single next action';

  @override
  String get singleStepProject => 'No — this is a project';

  @override
  String get processCreateAndSetUpProject => 'Create and set up project';

  @override
  String get processCreateProjectAndContinue => 'Create and continue';

  @override
  String get processBackToInbox => 'Back to inbox processing';

  @override
  String get projectOriginalCapture => 'Original capture';

  @override
  String get projectRule =>
      'A project is any outcome that needs more than one action step and can finish within a year.';

  @override
  String get deferQuestion => 'When can you do this?';

  @override
  String get deferAsap => 'Available now';

  @override
  String get deferCalendar => 'On a specific day or time';

  @override
  String get deferChooseDate => 'Defer until a date';

  @override
  String get processDetailsTitle => 'Add details';

  @override
  String get processFileNextAction => 'File as next action';

  @override
  String get processFileCalendar => 'File to calendar';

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
    return 'Deferred until $date';
  }

  @override
  String get recurrenceDaily => 'Daily';

  @override
  String get recurrenceWeekly => 'Weekly';

  @override
  String get recurrenceMonthly => 'Monthly';

  @override
  String get recurrenceYearly => 'Yearly';

  @override
  String get createProject => 'Create';

  @override
  String get projectPickerTitle => 'Move to project';

  @override
  String get projectMoved => 'Moved to project.';

  @override
  String get projectDetached => 'Removed from project.';

  @override
  String get noProject => 'No project';

  @override
  String repeatNumberRangeError(int minimum) {
    return 'Enter a number from $minimum to 999.';
  }

  @override
  String get decreaseRepeatInterval => 'Decrease repeat interval';

  @override
  String get increaseRepeatInterval => 'Increase repeat interval';

  @override
  String get decreaseRepeatCount => 'Decrease repeat count';

  @override
  String get increaseRepeatCount => 'Increase repeat count';

  @override
  String get repeatOn => 'Repeat on';

  @override
  String get repeatMonthlyOn => 'On';

  @override
  String get repeatDayOfMonth => 'Day of month';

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
  String get repeatDayOfWeek => 'Day of week';

  @override
  String get repeatFirst => 'First';

  @override
  String get repeatSecond => 'Second';

  @override
  String get repeatThird => 'Third';

  @override
  String get repeatFourth => 'Fourth';

  @override
  String get repeatFifth => 'Fifth';

  @override
  String get repeatLast => 'Last';

  @override
  String get repeatEnds => 'Ends';

  @override
  String get repeatNever => 'Never';

  @override
  String get repeatOnDate => 'On date';

  @override
  String get repeatAfterCount => 'After N times';

  @override
  String get weekdayListSeparator => ', ';

  @override
  String get dueToday => 'Due today';

  @override
  String get reschedule => 'Reschedule';

  @override
  String get complete => 'Complete';

  @override
  String get drop => 'Drop';

  @override
  String get trash => 'Trash';

  @override
  String itemEnergyLabel(String energy) {
    return '$energy energy';
  }

  @override
  String waitingOnPerson(String person) {
    return 'Waiting on $person';
  }

  @override
  String dueOverdueDays(int days) {
    return 'Overdue · ${days}d';
  }

  @override
  String dueTodayAt(String time) {
    return 'Due today, $time';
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
    return 'Select $title';
  }

  @override
  String markItemDone(String title) {
    return 'Mark $title done';
  }

  @override
  String repeatLastOnDate(String date) {
    return 'Last on $date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count occurrences',
      one: 'After $count occurrence',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · until $date';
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
    return '$cadence on $weekdays';
  }

  @override
  String recurrenceOnNthWeekday(
    String cadence,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'first': 'first',
      'second': 'second',
      'third': 'third',
      'fourth': 'fourth',
      'fifth': 'fifth',
      'other': 'last',
    });
    return '$cadence on the $_temp0 $weekday';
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
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count years',
      one: 'Every year',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => 'Add & continue';

  @override
  String captureAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items added to inbox',
      one: '$count item added to inbox',
    );
    return '$_temp0';
  }

  @override
  String get folderBackupChoose => 'Choose backup folder';

  @override
  String get folderBackupSaving => 'Backing up…';

  @override
  String get folderBackupOff => 'Automatic backups are off.';

  @override
  String get folderBackupNever => 'No successful backup yet.';

  @override
  String folderBackupLastSuccess(String date) {
    return 'Last backup: $date';
  }

  @override
  String get folderBackupFailed =>
      'Backup failed. Check folder access and free space, then try again.';

  @override
  String get folderBackupHistoryWarning =>
      'Backup saved, but older backups could not be removed.';

  @override
  String get folderBackupNow => 'Back up now';

  @override
  String get doViewToday => 'Today';

  @override
  String get doViewNextActions => 'Next actions';

  @override
  String get todayPlanCardTitle => 'Plan your day';

  @override
  String get todayPlanCardBody =>
      'Pick what you’ll focus on today. It takes about two minutes.';

  @override
  String get todayPlanAction => 'Plan today';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count from earlier need a decision',
      one: '$count from earlier needs a decision',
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
      other: '$count done today',
      one: '$count done today',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return 'Estimated: about $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count without estimate',
      one: '$count without estimate',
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
      other: '$hours hours',
      one: '$hours hour',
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
  String get todayEmptyTitle => 'Nothing focused yet';

  @override
  String get todayEmptyMessage =>
      'Star next actions to commit to them today, or plan your day.';

  @override
  String get focusAddTooltip => 'Add to Today';

  @override
  String get focusRemoveTooltip => 'Remove from Today';

  @override
  String focusAddItem(String title) {
    return 'Add $title to Today';
  }

  @override
  String focusRemoveItem(String title) {
    return 'Remove $title from Today';
  }

  @override
  String get focusError => 'Couldn’t update Today. Try again.';

  @override
  String get planTodayIntro =>
      'Star what you’ll commit to today. Keep it short — everything else stays on your lists.';

  @override
  String get planSectionCarryOver => 'From earlier';

  @override
  String get planCarryOverHint =>
      'Items you don’t keep go back to their lists when you start your day.';

  @override
  String get planKeepAll => 'Keep all';

  @override
  String get planSectionCalendar => 'Calendar';

  @override
  String get planOnToday => 'On Today';

  @override
  String get planSectionWaiting => 'Waiting follow-ups';

  @override
  String get planSectionAvailable => 'Available from today';

  @override
  String get planEmpty =>
      'Nothing to plan yet. Process your inbox to build your next actions.';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count focused for today',
      one: '$count focused for today',
      zero: 'Nothing focused yet',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => 'Start my day';

  @override
  String get planDoneSnackbar => 'Today is planned';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Day planned · $count items back on their lists',
      one: 'Day planned · $count item back on its list',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError => 'Couldn’t save your plan. Try again.';

  @override
  String get captureTipDates =>
      'Tip: add @context, #project, +tag, or a date like “tomorrow” or “due fri”.';

  @override
  String get captureTipSigils => 'Tip: add @context, #project, or +tag.';

  @override
  String startsOnDate(String date) {
    return 'Starts $date';
  }

  @override
  String dueOnDate(String date) {
    return 'Due $date';
  }

  @override
  String captureChipProject(String name) {
    return 'Project: $name';
  }

  @override
  String get captureKeepAsText => 'Keep as text';

  @override
  String get captureRecognized => 'Recognized details';

  @override
  String deferUseStartDate(String date) {
    return 'Start on $date';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return 'No activity in $days+ days';
  }

  @override
  String get weeklyReviewMarkReviewed => 'Mark reviewed';

  @override
  String get weeklyReviewReviewed => 'Reviewed';

  @override
  String weeklyReviewLastReviewed(String date) {
    return 'Last reviewed $date';
  }

  @override
  String get weeklyReviewNeverReviewed => 'Not reviewed yet';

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
    return 'Reviewed $done of $total';
  }

  @override
  String get importFromApp => 'Import from another app';

  @override
  String get importSourcePlainText => 'Plain text / TaskPaper';

  @override
  String get importHintTodoist =>
      'Project menu › Export as a template › CSV, or a backup ZIP from Settings › Backups.';

  @override
  String get importHintTickTick =>
      'On the TickTick website: Settings › Account › Backup & Import › Generate Backup (CSV).';

  @override
  String get importHintNirvana =>
      'In the Nirvana web app, export your data as CSV or JSON.';

  @override
  String get importHintOmniFocus =>
      'Select projects, then Edit › Copy as TaskPaper. Paste here or save as a file.';

  @override
  String get importHintPlainText =>
      'Things: copy to-dos and paste here, one task per line. Basic text import only; Things database exports are not supported.';

  @override
  String get importChooseFile => 'Choose file';

  @override
  String get importPasteText => 'Paste text';

  @override
  String get importPasteTitle => 'Paste tasks';

  @override
  String get importPasteHint =>
      'One task per line. Indent tasks under a line ending in “:” to make a project.';

  @override
  String get importPasteContinue => 'Preview';

  @override
  String get importPreviewNothingYet => 'Nothing has been added yet.';

  @override
  String get importPreviewProjects => 'Projects';

  @override
  String get importProjectNew => 'New';

  @override
  String get importProjectExisting => 'Adds to existing';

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
    return 'New: $names';
  }

  @override
  String importContextsExisting(String names) {
    return 'Already yours: $names';
  }

  @override
  String get importGoodToKnow => 'Good to know';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed or dropped tasks skipped',
      one: '$count completed or dropped task skipped',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions with a due date go to Calendar',
      one: '$count action with a due date goes to Calendar',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dates could not be read and are kept in notes',
      one: '$count date could not be read and is kept in notes',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeat rules are kept in notes',
      one: '$count repeat rule is kept in notes',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subtasks become separate actions',
      one: '$count subtask becomes a separate action',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks note their section or heading',
      one: '$count task notes its section or heading',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tasks had a priority, flag or assignee that is not imported',
      one: '$count task had a priority, flag or assignee that is not imported',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows without a title skipped',
      one: '$count row without a title skipped',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'In $count projects that mixed sequential and parallel sections, every section now runs in order',
      one:
          'In $count project that mixed sequential and parallel sections, every section now runs in order',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks added',
      one: '$count task added',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => 'Last import';

  @override
  String get importUndoConfirmTitle => 'Undo this import?';

  @override
  String get importUndoHint =>
      'Undo removes tasks that are still as imported. Tasks you’ve changed are kept.';

  @override
  String importUndoKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kept $count tasks you changed.',
      one: 'Kept $count task you changed.',
    );
    return '$_temp0';
  }

  @override
  String get importDoneBody =>
      'Changed your mind? Undo removes exactly what this import added, and nothing else.';

  @override
  String get importPrioritiesTurnedOn =>
      'Action priorities are now on so the imported priorities show. Turn them off in More › Workflow.';

  @override
  String get importUndo => 'Undo import';

  @override
  String get importFinish => 'Done';

  @override
  String get importUndoneTitle => 'Import undone';

  @override
  String get importUndoneBody =>
      'Everything this import added has been removed.';

  @override
  String get importRemindersBlockedBody =>
      'Turn on notifications to get reminders for your imported tasks.';

  @override
  String get importRemindersFailed =>
      'Some reminders could not be scheduled yet. They will be set the next time the app opens.';

  @override
  String importErrorUnrecognized(String source) {
    return 'This does not look like a $source export. Check the steps and try again.';
  }

  @override
  String get importErrorNoTasks => 'No open tasks found to import.';

  @override
  String get importErrorUnreadable =>
      'This file cannot be read. Choose a text, CSV or ZIP export.';

  @override
  String get importErrorInvalidJson =>
      'This Mindwtr file is damaged or incomplete. Export the backup again and try again.';

  @override
  String get importErrorEncrypted =>
      'This Mindwtr file is encrypted, so Trayzero cannot read it. In Mindwtr, choose Settings → Data → Export Backup (JSON) instead of using the sync file.';

  @override
  String get importErrorWrite => 'The import failed. Nothing was added.';

  @override
  String get importErrorUndo => 'Could not undo the import. Try again.';

  @override
  String get tagsAndPeopleLabel => 'Tags & people';

  @override
  String get tagsEmptyMessage =>
      'Tags label items across lists. Mark a tag as a person to keep an agenda of things to discuss with them. Tip: type +tag when capturing.';

  @override
  String get newTag => 'New tag';

  @override
  String get editTag => 'Edit tag';

  @override
  String get tagPersonSwitch => 'Person';

  @override
  String get tagPersonSwitchHint => 'Keeps an agenda of things to discuss';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open items',
      one: '$count open item',
      zero: 'No open items',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open items use it. They stay; only the tag is removed.',
      one: '$count open item uses it. It stays; only the tag is removed.',
      zero: 'No open item uses it.',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => 'Merge tags?';

  @override
  String tagMergeBody(String source, String target) {
    return '“$target” already exists. Merge “$source” into it?';
  }

  @override
  String get tagMergeAction => 'Merge';

  @override
  String get addTag => 'Add tag';

  @override
  String get tagPickerHint => 'Search or create a tag';

  @override
  String tagCreate(String name) {
    return 'Create “$name”';
  }

  @override
  String tagCreatePerson(String name) {
    return 'Create person “$name”';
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
    return 'Remove $name';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more tags',
      one: '$count more tag',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => 'Tag';

  @override
  String get filterAnyTag => 'Any tag';

  @override
  String get agendasTitle => 'Agendas';

  @override
  String agendasPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '$count person',
    );
    return '$_temp0';
  }

  @override
  String agendaAddHint(String name) {
    return 'Add something to discuss with $name';
  }

  @override
  String get agendaAddTooltip => 'Add to agenda';

  @override
  String agendaEmpty(String name) {
    return 'Nothing to discuss with $name yet.';
  }

  @override
  String get agendaNotFound => 'This person no longer exists.';

  @override
  String captureChipNewTag(String name) {
    return 'New tag: $name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › select Tasks › export JSON. Unzip the download and choose Tasks.json. Lists stay in notes; completed tasks go to Done.';

  @override
  String get importDuplicateWarning =>
      'This exact input was imported before on this device. Importing again will add duplicate tasks. Cancel unless you want another copy.';

  @override
  String get importHintThings =>
      'Choose main.sqlite or a ZIP of an exported Things 3 database folder. iPhone/iPad: Settings › General › Diagnostics › Enter Code › 491348 › Send Things Database. Save to Files, unpack .aar, then compress the database folder to ZIP. On Mac, quit Things before copying its database. Recreate repeats and reminders after importing.';

  @override
  String importWarnDetailsInNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks keep additional details in notes',
      one: '$count task keeps additional details in notes',
    );
    return '$_temp0';
  }

  @override
  String get importWarnThingsRecurrence =>
      'Things repeat schedules are not imported. Recurring templates are skipped; recreate repeats for imported tasks.';

  @override
  String importWarnSourceReminders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count source reminder settings are not imported',
      one: '$count source reminder setting is not imported',
    );
    return '$_temp0';
  }

  @override
  String get importAppleHint =>
      'Choose reminder lists on this device. Only open reminders are imported.';

  @override
  String get importAppleChooseLists => 'Choose lists';

  @override
  String get importAppleReloadLists => 'Reload lists';

  @override
  String get importAppleNoLists =>
      'No reminder lists are available on this device.';

  @override
  String get importAppleDenied =>
      'Reminders access is off. Allow Trayzero to access Reminders in iOS Settings, then try again.';

  @override
  String get importAppleUnavailable =>
      'Could not read Apple Reminders. Try again.';

  @override
  String get importAppleListsChanged =>
      'A selected list is no longer available. Reload lists and select again.';

  @override
  String get importAppleLimits =>
      'Your Apple reminders stay unchanged. Apple tags, flags, attachments and subtask structure are not copied. Priorities and original alerts are not copied. Importing again can add duplicate tasks.';

  @override
  String get importHintMicrosoftTodo =>
      'Sign in to copy your lists and open tasks. Review before importing; importing again can create duplicates.';

  @override
  String get importMicrosoftUnavailable =>
      'Microsoft To Do import is unavailable in this build.';

  @override
  String get importMicrosoftSignInError =>
      'Microsoft sign-in failed or expired. Please sign in again.';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft did not allow access to your tasks. Check account permissions or contact your organization.';

  @override
  String get importMicrosoftNetworkError =>
      'Could not read all Microsoft tasks. Nothing was imported. Check your connection and try again.';

  @override
  String importWarnSourceDetails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tasks have attachments, reminder settings or statuses that are not imported',
      one:
          '$count task has attachments, reminder settings or a status that are not imported',
    );
    return '$_temp0';
  }

  @override
  String get moreGroupOrganize => 'Organize';

  @override
  String get moreGroupPreferences => 'Preferences';

  @override
  String get skipDelegationTitle => 'Skip delegation in Clarify';

  @override
  String get skipDelegationDescription =>
      'Go straight to the single-action question after the two-minute step.';

  @override
  String get todaySettingTitle => 'Today and daily planning';

  @override
  String get todaySettingDescription =>
      'Adds a Today view to Do: star what you’ll focus on and plan each morning. Optional — GTD works without it.';

  @override
  String get moreGroupData => 'Data';

  @override
  String get moreGroupWorkflow => 'Workflow';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders on',
      one: '$count reminder on',
      zero: 'All off',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => 'On';

  @override
  String get moreOff => 'Off';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => 'Reminders are blocked';

  @override
  String get moreRemindersBlockedBody =>
      'Notifications are off, so reminders can\'t alert you.';

  @override
  String get moreBackupFailedTitle => 'Backup failed';

  @override
  String get moreBackupFailedBody =>
      'Automatic backup couldn\'t save. Check the folder and free space.';

  @override
  String get moreFix => 'Fix';

  @override
  String get moreBackupRestore => 'Backup & restore';

  @override
  String get moreBackupSubtitleOff => 'Automatic backup is off';

  @override
  String get moreBackupSubtitleFailed => 'Backup failed';

  @override
  String get moreImportSources => 'Todoist, TickTick, OmniFocus and more';

  @override
  String get moreSupportTrailing => 'Optional';

  @override
  String get moreSupportTrailingSupporter => 'Supporter';

  @override
  String get moreAboutPrivacy => 'About & privacy';

  @override
  String get moreHowGtdWorks => 'How GTD works';

  @override
  String get moreNudgesGroup => 'Nudges';

  @override
  String get moreTimingGroup => 'Timing';

  @override
  String get moreLeadOff => 'Off';

  @override
  String get moreLead10 => '10 minutes before';

  @override
  String get moreLead30 => '30 minutes before';

  @override
  String get moreLead60 => '1 hour before';

  @override
  String get moreLead1440 => '1 day before';

  @override
  String moreLeadOther(int minutes) {
    return '$minutes minutes before';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '$count entry',
    );
    return 'Restored $_temp0.';
  }

  @override
  String get moreBackupEmpty => 'This backup has no entries to restore.';

  @override
  String get moreCouldntOpenLink => 'Couldn\'t open link';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version (build $build)';
  }

  @override
  String get supportBestValue => 'Best value';

  @override
  String get importListIntro =>
      'Pick where your tasks live now. You will see a preview before anything is added.';

  @override
  String get importGroupDirect => 'Connect directly';

  @override
  String get importGroupFile => 'From an export file';

  @override
  String get importGroupOther => 'Anything else';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'CSV template or backup ZIP';

  @override
  String get importSubThings => 'Database ZIP or main.sqlite';

  @override
  String get importSubTickTick => 'Backup CSV';

  @override
  String importMindwtrRepeatedRows(int count) {
    return 'Repeated rows skipped in this file: $count.';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return 'Already imported: $count. These tasks will be skipped.';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total tasks',
      one: '$total task',
    );
    return '$imported of $_temp0 will import';
  }

  @override
  String importArchivedTask(String title) {
    return '“$title” is archived and will be skipped.';
  }

  @override
  String importArchivedTasks(int count) {
    return '$count archived tasks will be skipped';
  }

  @override
  String importCancelledTask(String title) {
    return '“$title” is cancelled and will be skipped.';
  }

  @override
  String importCancelledTasks(int count) {
    return '$count cancelled tasks will be skipped';
  }

  @override
  String importOneTimeTask(String title) {
    return '“$title” will import as a one-time task.';
  }

  @override
  String importOneTimeTasks(int count) {
    return '$count tasks will import without repeats';
  }

  @override
  String get importStepMindwtr =>
      'In Mindwtr, open Settings → Data → Export Backup (JSON). The CSV export also works.';

  @override
  String get importNoteMindwtr =>
      'The first context becomes the task’s context. Additional contexts become tags.';

  @override
  String get importSubNirvana => 'CSV or JSON export';

  @override
  String get importSubOmniFocus => 'TaskPaper file or paste';

  @override
  String get importSubPlainText => 'Paste a list, one task per line';

  @override
  String get importSubApple => 'Pick lists on this device';

  @override
  String get importSubMicrosoft => 'Lists and open tasks';

  @override
  String get importChipOnDevice => 'On device';

  @override
  String get importChipSignIn => 'Sign in';

  @override
  String get importBackupFooter => 'Restoring a Trayzero backup?';

  @override
  String get importBackupFooterLink => 'Backup & restore';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => 'Copy code';

  @override
  String get importCodeCopied => 'Code copied';

  @override
  String get importConnect => 'Connect';

  @override
  String get importStepGoogleTasks1 =>
      'Open Google Takeout and select only Tasks.';

  @override
  String get importStepGoogleTasks2 =>
      'Export it, then download the ZIP when Google emails you.';

  @override
  String get importStepGoogleTasks3 =>
      'Choose the ZIP below. No need to unzip it.';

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
      'Lists stay in notes; completed tasks go to Done.';

  @override
  String get importStepTodoist1 =>
      'Open a project menu and choose Export as a template (CSV).';

  @override
  String get importStepTodoist2 =>
      'Or save a backup ZIP from Settings › Backups.';

  @override
  String get importStepTodoist3 => 'Choose the file below.';

  @override
  String get importStepTickTick1 =>
      'On the TickTick website, open Settings › Account.';

  @override
  String get importStepTickTick2 =>
      'Open Backup & Import and tap Generate Backup (CSV).';

  @override
  String get importStepTickTick3 => 'Choose the CSV below.';

  @override
  String get importStepNirvana1 =>
      'In the Nirvana web app, export your data as CSV or JSON.';

  @override
  String get importStepNirvana2 => 'Choose the file below.';

  @override
  String get importStepOmniFocus1 => 'In OmniFocus, select your projects.';

  @override
  String get importStepOmniFocus2 => 'Choose Edit › Copy as TaskPaper.';

  @override
  String get importStepOmniFocus3 =>
      'Paste the text below, or save it as a file and choose it.';

  @override
  String get importStepPlainText1 =>
      'Copy your tasks from any app, one task per line.';

  @override
  String get importStepPlainText2 => 'Tap Paste text below and paste them.';

  @override
  String get importStepPlainText2Desktop =>
      'Click Paste text below and paste them.';

  @override
  String get importNotePlainText =>
      'Basic text import only. Database exports from other apps are not supported.';

  @override
  String get importStepApple1 => 'Tap Choose lists below.';

  @override
  String get importStepApple2 => 'Allow access to Reminders when asked.';

  @override
  String get importStepApple3 => 'Tick the lists you want to import.';

  @override
  String get importNoteApple =>
      'Only open reminders are imported. Your Apple reminders stay unchanged.';

  @override
  String get importStepMicrosoft1 => 'Tap Connect and sign in to Microsoft.';

  @override
  String get importStepMicrosoft2 =>
      'Trayzero copies your lists and open tasks.';

  @override
  String get importStepMicrosoft3 => 'Review the preview before importing.';

  @override
  String get importNoteMicrosoft => 'Importing again can create duplicates.';

  @override
  String get importStepThingsIos1 =>
      'Open Settings › General › Diagnostics › Enter Code in Things, then enter:';

  @override
  String get importStepThingsIos2 =>
      'Tap Send Things Database and save it to Files.';

  @override
  String get importStepThingsIos3 =>
      'In Files, unpack the .aar, then compress the database folder to ZIP.';

  @override
  String get importStepThingsIos4 => 'Choose that ZIP below.';

  @override
  String get importStepThingsMac1 => 'Quit Things on your Mac.';

  @override
  String get importStepThingsMac2 =>
      'Copy Things Database.thingsdatabase from the Things folder, then compress the copy to ZIP.';

  @override
  String get importStepThingsMac3 =>
      'Move the ZIP (or its main.sqlite) to this device and choose it below.';

  @override
  String get importNoteThings =>
      'Repeats and reminders don\'t carry over. Recreate them after importing.';

  @override
  String get importReviewTitle => 'Review import';

  @override
  String importFromSource(String source) {
    return 'From $source';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '$count task',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '$count task',
    );
    return 'Import $_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return '$newCount new · $existingCount existing';
  }

  @override
  String importShowAll(int count) {
    return 'Show all $count';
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
  String get importContextsAndTags => 'Contexts & tags';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '$count note',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => 'Reminders on';

  @override
  String get notificationStatusOnBody =>
      'Reminders will alert you on this device.';

  @override
  String get notificationStatusOffTitle => 'Reminders off';

  @override
  String get notificationStatusOffBody =>
      'Reminders are scheduled but won’t alert you until you allow notifications.';

  @override
  String get notificationStatusBlockedTitle => 'Reminders blocked';

  @override
  String get notificationStatusBlockedBody =>
      'Notifications are turned off for Trayzero in system settings. Reminders won’t alert you until you turn them back on there.';

  @override
  String get notificationActionEnable => 'Enable notifications';

  @override
  String get notificationActionTurnOn => 'Turn on';

  @override
  String get notificationActionOpenSettings => 'Open Settings';

  @override
  String get notificationPrimerTitle => 'Turn on reminders?';

  @override
  String get notificationPrimerBody =>
      'Trayzero reminds you about due dates and your weekly review by posting a notification on this device. Nothing is sent to a server — reminders are scheduled locally.\n\nYour device will now ask for permission to show notifications.';

  @override
  String get notificationPrimerNotNow => 'Not now';

  @override
  String get notificationPrimerContinue => 'Continue';

  @override
  String get notificationPromptFailed =>
      'Couldn’t open the notification prompt.';

  @override
  String get notificationAlreadyOn => 'Reminders are already on.';

  @override
  String get notificationOpenedSettings =>
      'Opened system settings — turn on Notifications for Trayzero.';

  @override
  String get notificationStayOff =>
      'Reminders stay off. You can enable them anytime in More → Reminders.';

  @override
  String get notificationNowOn => 'Reminders are on.';

  @override
  String get notificationBlocked => 'Notifications are blocked for Trayzero.';

  @override
  String get exactAlarmSettingsFailed => 'Couldn’t open exact alarm settings.';

  @override
  String get exactAlarmAlreadyOn => 'Precise reminder timing is already on.';

  @override
  String get exactAlarmNowOn => 'Precise reminder timing is on.';

  @override
  String get exactAlarmStaysOff =>
      'Precise reminder timing stays off. Short reminders may be delayed.';

  @override
  String get attachmentRemoved => 'Attachment removed.';

  @override
  String get discardCaptureTitle => 'Discard this capture?';

  @override
  String get discardCaptureBody => 'What you typed will be lost.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discard => 'Discard';

  @override
  String get processFiledSnackbar => 'Filed.';

  @override
  String get errorLoadTitle => 'Couldn\'t load this';

  @override
  String get errorLoadBody => 'Your data is safe. Try again.';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count items to Inbox',
      one: 'Added $count item to Inbox',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => 'Filter by project';

  @override
  String get projectStatusActive => 'Active';

  @override
  String get projectStatusOnHold => 'On hold';

  @override
  String get projectStatusSomeday => 'Someday';

  @override
  String get projectStatusDone => 'Done';

  @override
  String get projectStatusDropped => 'Dropped';

  @override
  String get projectChangeStatus => 'Change status';

  @override
  String get projectShare => 'Share a copy…';

  @override
  String get projectShareTitle => 'Share a copy';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open actions',
      one: '$count open action',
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
  String get projectShareIncludeNotes => 'Include notes';

  @override
  String get projectShareIncludeCompleted => 'Include completed';

  @override
  String get projectShareCopyNote => 'Sends a copy. Later changes won\'t sync.';

  @override
  String get projectShareAction => 'Share';

  @override
  String get projectShareCopy => 'Copy text';

  @override
  String projectShareOpenLink(String link) {
    return 'Open in Trayzero: $link';
  }

  @override
  String get projectShareCopied => 'Copied. Paste it into any message.';

  @override
  String get projectShareFailed =>
      'Couldn\'t open sharing. Try Copy text instead.';

  @override
  String get importSharedProjectNotice =>
      'This shared text is a Trayzero project. Import it as a copy, or keep the text as one Inbox item.';

  @override
  String get importSharedAddToInbox => 'Add as 1 Inbox item';

  @override
  String get projectInactiveBanner =>
      'Its actions are hidden from Do until the project is active again.';

  @override
  String get projectMakeActive => 'Make active';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': 'Project is active again',
      'onHold': 'Project put on hold',
      'someday': 'Project moved to Someday',
      'done': 'Project marked done',
      'dropped': 'Project dropped',
      'other': 'Project status changed',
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
  String get projectModeParallel => 'Parallel';

  @override
  String get projectModeSequential => 'Sequential';

  @override
  String get projectSequentialHint =>
      'Only the first open step appears in Do. Drag to change the order.';

  @override
  String get projectStepNext => 'Next';

  @override
  String get projectStepQueued => 'Queued';

  @override
  String get projectStepsSection => 'Steps';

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
  String get projectAddSection => 'Add section';

  @override
  String get projectSectionNewTitle => 'New section';

  @override
  String get projectSectionRename => 'Rename';

  @override
  String get projectSectionRenameTitle => 'Rename section';

  @override
  String get projectSectionNameHint => 'Section name';

  @override
  String get projectSectionMoveUp => 'Move up';

  @override
  String get projectSectionMoveDown => 'Move down';

  @override
  String get projectSectionDelete => 'Delete section';

  @override
  String projectSectionDeleted(String name) {
    return 'Section “$name” deleted';
  }

  @override
  String projectSectionAddAction(String name) {
    return 'Add action to “$name”';
  }

  @override
  String get projectSectionOptions => 'Section options';

  @override
  String get projectSequentialSectionsHint =>
      'Each section shows its first open step in Do. Drag to change the order or the section.';

  @override
  String get itemProjectSection => 'Section';

  @override
  String get itemProjectSectionNone => 'No section';

  @override
  String get projectAwaitingTooltip =>
      'Awaiting — in motion via waiting or scheduled items';

  @override
  String get projectStalledTooltip =>
      'Stalled — no next action, waiting, or scheduled item';

  @override
  String get projectStalledBanner =>
      'Stalled — no next action, waiting, or scheduled item defined. Add a next action to get this moving.';

  @override
  String get projectAwaitingBanner =>
      'This project is moving through waiting or scheduled items only. Consider adding a follow-up next action so it doesn\'t stall when those clear.';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count next actions',
      one: '$count next action',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '$count waiting',
    );
    return '$_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count next actions are hidden by your filters',
      one: '$count next action is hidden by your filters',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    return '$count hidden by filters';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count queued project steps hidden',
      one: '$count queued project step hidden',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return 'Completed. Next up: $title';
  }

  @override
  String get filterReset => 'Reset';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You already have $count projects.',
      one: 'You already have $count project.',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable => 'Purchases are not available right now.';

  @override
  String get purchaseErrProducts =>
      'Could not load products. Check your connection and try again.';

  @override
  String get purchaseErrOption => 'That option is not available right now.';

  @override
  String get purchaseErrNetwork =>
      'Network error. Check your connection and try again.';

  @override
  String get purchaseErrNotAllowed =>
      'Purchases are not allowed on this device.';

  @override
  String get purchaseErrPending => 'Your purchase is pending approval.';

  @override
  String get purchaseErrAlreadyOwned =>
      'You already own this — try Restore Purchases.';

  @override
  String get purchaseErrStore =>
      'The store is having trouble. Please try again later.';

  @override
  String get purchaseErrUnknown =>
      'Something went wrong with the purchase. Please try again.';

  @override
  String get backupErrEmpty => 'The backup is empty — nothing to import.';

  @override
  String get backupErrInvalidJson =>
      'This isn\'t valid JSON. Make sure you selected a complete, unedited Trayzero backup file.';

  @override
  String get backupErrNotBackup => 'This file is not a Trayzero backup.';

  @override
  String get backupErrNewerVersion =>
      'This backup was created by a newer version of the app. Update Trayzero, then try importing again.';

  @override
  String get backupErrUnrecognized =>
      'This file doesn\'t look like a Trayzero backup.';

  @override
  String get backupErrInvalidData =>
      'This backup contains invalid data and can\'t be imported.';

  @override
  String get backupErrReminders =>
      'Your data was restored, but some reminders could not be refreshed. Retry the import to refresh them.';

  @override
  String get backupErrRestoreFailed =>
      'Something went wrong while restoring. Your existing data was not changed by this attempt.';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '$count project',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contexts',
      one: '$count context',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '$count area',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attachments',
      one: '$count attachment',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '$count review',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => 'Restore from backup folder';

  @override
  String get restoreFolderIntro =>
      'Choose the folder where Trayzero saves backups, for example one kept by iCloud Drive, Google Drive or Syncthing. Restoring merges the backup into this device; it doesn\'t delete anything already here.';

  @override
  String get restoreFolderChoose => 'Choose backup folder';

  @override
  String get restoreFolderChange => 'Choose a different folder';

  @override
  String restoreFolderFrom(String name) {
    return 'Folder: $name';
  }

  @override
  String get restoreFolderEmpty => 'No Trayzero backups found in this folder.';

  @override
  String get restoreFolderFailed =>
      'Couldn\'t open this folder. Check that it\'s still available, or choose it again.';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => 'Can\'t read this file';

  @override
  String get restoreFolderReading => 'Reading…';

  @override
  String get onboardingRestoreAction => 'Restore a Trayzero backup';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'No fresh backup for $_temp0.';
  }

  @override
  String get folderBackupRepairHint =>
      'Choose the folder again if backups have stopped working.';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'No fresh backup for $_temp0 · tap to repair';
  }

  @override
  String get backupPromptTitle => 'Back up your tasks automatically';

  @override
  String get backupPromptBody =>
      'You\'ve captured a lot. Pick a folder in your own cloud or sync app and Trayzero will keep the latest 10 backups there. It\'s backup, not sync.';

  @override
  String get backupPromptAction => 'Choose folder';

  @override
  String get backupPromptDismiss => 'No thanks';

  @override
  String backupCardHealthy(String date) {
    return 'Backed up $date';
  }

  @override
  String get backupCardOffBody =>
      'Turn on to save a copy to a folder after every change.';

  @override
  String get backupCardTurnOn => 'Turn on';

  @override
  String get backupCardChooseAgain => 'Choose folder again';

  @override
  String get backupCardTryAgain => 'Try again';

  @override
  String get backupGroupBackUp => 'Back up';

  @override
  String get backupGroupRestore => 'Restore';

  @override
  String get backupAutoTitle => 'Back up automatically';

  @override
  String get backupAutoSubtitle => 'After each change';

  @override
  String get backupFolderTitle => 'Backup folder';

  @override
  String get backupDesktopSave => 'Save backup…';

  @override
  String get backupDesktopSaveSubtitle => 'Move your data with a backup file';

  @override
  String get backupDesktopOpen => 'Open backup…';

  @override
  String get backupDesktopFootnote =>
      'To move your data, save a backup on one device and open it on the other.';

  @override
  String get backupDesktopReading => 'Opening backup…';

  @override
  String get backupDesktopSaving => 'Saving backup…';

  @override
  String get backupDesktopSaved => 'Backup saved.';

  @override
  String get backupDesktopOpenError =>
      'Couldn’t read the backup file. Check that it’s available and try again.';

  @override
  String get backupDesktopSaveError =>
      'Couldn’t save the backup file. Try again or choose another location.';

  @override
  String get backupDesktopNeverSaved => 'Never saved';

  @override
  String get backupDesktopLastSavedToday => 'Last saved today';

  @override
  String get backupDesktopLastSavedYesterday => 'Last saved yesterday';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'Last saved $_temp0 ago';
  }

  @override
  String get backupDesktopPromptTitle => 'Save a backup of your tasks';

  @override
  String get backupDesktopPromptBody =>
      'Your tasks are stored only on this computer. Save a backup file somewhere safe, such as a cloud folder or an external drive.';

  @override
  String get backupDesktopPromptDismiss => 'Not now';

  @override
  String get backupExportTitle => 'Export a copy';

  @override
  String get backupExportSubtitle => 'Share a backup file once';

  @override
  String get backupRestoreTitle => 'Restore a backup';

  @override
  String get backupRestoreRowSubtitle => 'From your folder or a file';

  @override
  String get backupRestoreSheetBody =>
      'Choose where your backup is. You\'ll see what\'s inside before anything changes.';

  @override
  String get backupRestoreFromFolder => 'From backup folder';

  @override
  String get backupRestoreFromFolderHint => 'Recommended — pick a saved backup';

  @override
  String get backupRestoreFromFile => 'From a file';

  @override
  String get backupRestoreFromFileHint => 'A Trayzero backup (.json)';

  @override
  String get backupRestorePaste => 'Paste backup text';

  @override
  String get backupFootnote =>
      'Backup, not sync — your cloud or sync app carries the folder between devices.';

  @override
  String get backupCardJustNow => 'Backed up just now';

  @override
  String backupCardMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '$minutes minute',
    );
    return 'Backed up $_temp0 ago';
  }

  @override
  String backupCardHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '$hours hour',
    );
    return 'Backed up $_temp0 ago';
  }

  @override
  String get backupCardYesterday => 'Backed up yesterday';

  @override
  String get backupHowItWorks => 'How it works';

  @override
  String get backupHowTitle => 'How backup works';

  @override
  String get backupHowSaves =>
      'After you make changes, Trayzero saves a JSON copy of your data to the folder you choose, and keeps the latest 10 copies.';

  @override
  String get backupHowSync =>
      'Your cloud or sync app (for example iCloud Drive, Google Drive or Syncthing) carries that folder to your other devices. Trayzero itself never uploads or syncs anything.';

  @override
  String get backupHowMove =>
      'To move to another device, choose Restore a backup, then From backup folder.';

  @override
  String get microphoneAccessDenied =>
      'Microphone access is off. Allow it in Settings to record a voice memo.';

  @override
  String get filterTimeEnergy => 'Time & energy';

  @override
  String get clearDate => 'Clear date';

  @override
  String get reorderHandle => 'Drag to reorder';

  @override
  String get todayReorderPriorityOff =>
      'Highest priority first is off, so your order is kept.';

  @override
  String get calendarConnectionTitle => 'Calendar connection';

  @override
  String get calendarTogether => 'Your plans, together.';

  @override
  String get calendarConnectionIntro =>
      'See your Trayzero commitments alongside the rest of your day.';

  @override
  String get calendarConnect => 'Connect calendar';

  @override
  String get calendarScope =>
      'Only scheduled items in Trayzero’s Calendar are published. Ordinary task deadlines stay in Trayzero.';

  @override
  String get calendarAutomatic => 'Automatic updates';

  @override
  String get calendarAutomaticHelp =>
      'Updates while you use Trayzero and when you reopen it.';

  @override
  String get calendarPaused => 'Paused';

  @override
  String get calendarConnected => 'Connected';

  @override
  String get calendarNeedsAttention => 'Needs attention';

  @override
  String get calendarPauseHelp =>
      'Existing calendar events stay in place. Changes will wait until you resume updates or choose Update now.';

  @override
  String calendarLinkedCount(int count) {
    return '$count linked events';
  }

  @override
  String calendarLastUpdated(String when) {
    return 'Last updated: $when';
  }

  @override
  String get calendarChangesWaiting => 'Changes waiting to update';

  @override
  String get calendarUpdateNow => 'Update now';

  @override
  String get calendarManage => 'Manage connection';

  @override
  String get calendarWorking => 'Updating calendar connection…';

  @override
  String get calendarRestoreAccess => 'Restore access';

  @override
  String get calendarUpdateFailed =>
      'Some changes could not be applied. Your last successful update is shown above. Try again to finish updating.';

  @override
  String get calendarRemovalPending => 'Removal pending';

  @override
  String calendarRemoveFailed(int count) {
    return '$count events could not be removed. Automatic updates are stopped. Retry removal, or disconnect and keep the remaining events.';
  }

  @override
  String get calendarSaveFailed =>
      'Could not save this change. Check the connection settings and try again.';

  @override
  String get calendarNoWritable =>
      'No writable calendars are available. Add a calendar in your device’s calendar settings, then try again.';

  @override
  String get calendarChangeDestination => 'Change destination';

  @override
  String get calendarChooseDestination => 'Choose your calendar';

  @override
  String get calendarMoveHelp =>
      'Linked events will move to the new calendar. Other calendar events stay where they are. Automatic updates keep your current setting.';

  @override
  String calendarSetupCount(int count) {
    return '$count scheduled items will be published. Previously linked events are reused where available.';
  }

  @override
  String get calendarMoveEvents => 'Move linked events';

  @override
  String get calendarConnectAndAdd => 'Connect and add events';

  @override
  String get calendarDisconnect => 'Disconnect calendar';

  @override
  String get calendarDisconnectQuestion => 'Disconnect calendar?';

  @override
  String get calendarDisconnectHelp =>
      'Choose what happens to linked calendar events. Your Trayzero items and unrelated calendar events will remain.';

  @override
  String get calendarKeepEvents => 'Keep events in my calendar';

  @override
  String get calendarKeepHelp =>
      'Stop updates and leave events in place. Reconnecting can reuse these links.';

  @override
  String calendarRemoveEvents(int count) {
    return 'Remove $count linked events';
  }

  @override
  String get calendarRemoveHelp =>
      'Remove only events linked to this connection. Failed removals remain available to retry.';

  @override
  String get calendarHowItWorks => 'How linked events work';

  @override
  String get calendarRules =>
      'Trayzero publishes scheduled Calendar items to your chosen device calendar. Ordinary task deadlines are excluded.\n\nEdit linked titles, notes, times and recurrence in Trayzero. Updating can overwrite edits made in your calendar app. Events currently use a one-hour duration.\n\nCompleting, trashing or moving an item off Calendar removes its linked event on the next update. A recurring series advances to the next occurrence.\n\nPausing keeps events and their links. Disconnecting lets you keep or remove linked events. Trayzero items are never deleted by disconnecting.\n\nItems marked Just show up keep their event once they have taken place.';

  @override
  String get calendarBringEvents => 'Bring events into Trayzero';

  @override
  String get calendarImportCopies =>
      'Choose events to copy into your Inbox or Calendar. Copies do not follow later changes to the original events. Originals stay unchanged.';

  @override
  String get calendarChooseEvents => 'Choose events';

  @override
  String get calendarImportSource => 'Choose a source calendar';

  @override
  String get calendarImportDestination => 'Add selected events to';

  @override
  String calendarAddSelected(int count) {
    return 'Add $count events';
  }

  @override
  String get calendarNoImportEvents =>
      'No new events to import. Events already added or linked to Trayzero are excluded. The range is the past 7 days and the next year.';

  @override
  String get calendarImportFailed =>
      'Could not import calendar events. Check calendar access and try again.';

  @override
  String get calendarDeviceHelp =>
      'Uses your device’s calendar. No Trayzero account needed. A shared calendar may be visible to other people with access to it.';

  @override
  String planFollowUpOnDate(String date) {
    return 'Follow up $date';
  }

  @override
  String planScheduledOnDate(String date) {
    return 'Scheduled $date';
  }

  @override
  String get rateTrayzero => 'Rate Trayzero';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get feedbackEmailSubject => 'Trayzero feedback';

  @override
  String get referenceBrowse => 'Browse all';

  @override
  String referenceBrowseCount(int count) {
    return 'Browse all $count references';
  }

  @override
  String get referenceNewSection => 'New section';

  @override
  String get referenceFile => 'Choose section';

  @override
  String get referenceSectionLabel => 'Section';

  @override
  String get referenceAll => 'All references';

  @override
  String get referenceUnfiled => 'Unfiled';

  @override
  String get referenceLoadError => 'Couldn’t load references.';

  @override
  String backupReferenceSections(int count) {
    return 'Reference sections ($count)';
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
  String get prioritySection => 'Priority';

  @override
  String get actionPriorities => 'Use action priorities';

  @override
  String get actionPrioritiesDescription =>
      'Set priorities during Clarify and sort Next Actions by importance.';

  @override
  String get highestPriorityFirst => 'Highest priority first';

  @override
  String get usualOrder => 'Usual order';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String priorityLabel(String level) {
    return 'Priority: $level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return 'What’s next for $project?';
  }

  @override
  String get nextStepPromptMessage =>
      'That was the last open step in this project. Add the next action to keep it moving.';

  @override
  String get nextStepPromptCompleteProject => 'Mark project complete';

  @override
  String get nextStepPromptNotNow => 'Not now';

  @override
  String get projectAddReference => 'Add reference';

  @override
  String projectReferenceCount(int count) {
    return 'Reference ($count)';
  }

  @override
  String projectShowAllReferences(int count) {
    return 'Show all $count references';
  }

  @override
  String get projectShowFewerReferences => 'Show fewer references';

  @override
  String get projectRemoveReference => 'Remove from project';

  @override
  String get projectReferenceRemoved =>
      'Removed from project. Kept in Reference.';

  @override
  String get projectDeleteReference => 'Delete reference';

  @override
  String get projectDeleteReferenceTitle => 'Delete reference?';

  @override
  String get projectDeleteReferenceBody =>
      'This permanently deletes the reference and all its attachments.';

  @override
  String get trayzeroHelp => 'Trayzero Help';

  @override
  String get appointmentSwitch => 'Just show up';

  @override
  String get appointmentSwitchHelp => 'Done when it’s over';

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
  String get allDaySwitch => 'All day';

  @override
  String get allDaySwitchHelp => 'For a day, not a time';

  @override
  String get unscheduleTooltip => 'Unschedule';

  @override
  String get unscheduledSnackbar => 'Unscheduled. Moved to Next actions.';

  @override
  String get calendarLengthHint =>
      'Also sets how long it lasts. 1 hour when not set.';

  @override
  String get reviewCalendarLookBack => 'Last 7 days: anything to follow up?';

  @override
  String get reviewCalendarAhead => 'Open and coming up';

  @override
  String get shareLinkBroken =>
      'This shared list link is incomplete or needs a newer version of Trayzero.';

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
  String get filterAddedBy => 'Added by';

  @override
  String filterAddedByValue(String who) {
    return 'Added by: $who';
  }

  @override
  String get filterAddedByAnyone => 'Anyone';

  @override
  String get filterAddedByMe => 'Me';

  @override
  String get filterAddedByAssistants => 'Assistants';

  @override
  String get filterShowAll => 'Show all';

  @override
  String get filterNothingAddedByYou => 'You added nothing here';

  @override
  String get inboxSelectThese => 'Select these';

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
