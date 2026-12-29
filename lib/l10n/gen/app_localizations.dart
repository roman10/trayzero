import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @assistantsPlanPhase.
  ///
  /// In en, this message translates to:
  /// **'Active phase'**
  String get assistantsPlanPhase;

  /// No description provided for @assistantsPlanLeaving.
  ///
  /// In en, this message translates to:
  /// **'Leaving Next actions'**
  String get assistantsPlanLeaving;

  /// No description provided for @assistantsPlanEntering.
  ///
  /// In en, this message translates to:
  /// **'Joining Next actions'**
  String get assistantsPlanEntering;

  /// No description provided for @assistantsPlanEnd.
  ///
  /// In en, this message translates to:
  /// **'end'**
  String get assistantsPlanEnd;

  /// App brand name. Do not translate.
  ///
  /// In en, this message translates to:
  /// **'Trayzero'**
  String get appName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// Phone selection bar while nothing is picked yet.
  ///
  /// In en, this message translates to:
  /// **'Tap the items to change'**
  String get selectItemsHint;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get selectAll;

  /// No description provided for @selectNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get selectNone;

  /// GTD term — the universal capture bucket.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projects;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// Bottom-nav label leading to Settings/More.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @navInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// No description provided for @navDo.
  ///
  /// In en, this message translates to:
  /// **'Do'**
  String get navDo;

  /// No description provided for @navProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get navProjects;

  /// No description provided for @navReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get navReview;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// GTD stage 1 — record anything that has your attention.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capture;

  /// GTD stage 2 — decide what each captured item is.
  ///
  /// In en, this message translates to:
  /// **'Clarify'**
  String get clarify;

  /// GTD stage 3 — file outcomes onto the right list.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get organize;

  /// GTD stage 4 — review your lists regularly.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get reflect;

  /// GTD stage 5 — actually do the work.
  ///
  /// In en, this message translates to:
  /// **'Engage'**
  String get engage;

  /// No description provided for @nextAction.
  ///
  /// In en, this message translates to:
  /// **'Next action'**
  String get nextAction;

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for'**
  String get waitingFor;

  /// No description provided for @someday.
  ///
  /// In en, this message translates to:
  /// **'Someday'**
  String get someday;

  /// No description provided for @somedayMaybe.
  ///
  /// In en, this message translates to:
  /// **'Someday / Maybe'**
  String get somedayMaybe;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @project.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduled;

  /// No description provided for @needsClarifying.
  ///
  /// In en, this message translates to:
  /// **'Needs clarifying'**
  String get needsClarifying;

  /// Tooltip / button that opens the GTD workflow diagram.
  ///
  /// In en, this message translates to:
  /// **'How GTD works'**
  String get howGtdWorks;

  /// Settings entry opening the GTD overview.
  ///
  /// In en, this message translates to:
  /// **'What is GTD?'**
  String get whatIsGtd;

  /// No description provided for @onboardingPage1Title.
  ///
  /// In en, this message translates to:
  /// **'Get it out of your head'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage1Body.
  ///
  /// In en, this message translates to:
  /// **'Anything that has your attention — a task, an idea, a worry — goes into the Inbox. The point is to free your mind, not to organize yet.'**
  String get onboardingPage1Body;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In en, this message translates to:
  /// **'Clarify, one item at a time'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage2Body.
  ///
  /// In en, this message translates to:
  /// **'The Process flow walks each captured item through the GTD decision tree: is it actionable? Less than two minutes? Delegate? A project? A next action?'**
  String get onboardingPage2Body;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In en, this message translates to:
  /// **'Engage when you have time'**
  String get onboardingPage3Title;

  /// No description provided for @onboardingPage3Body.
  ///
  /// In en, this message translates to:
  /// **'The Do tab filters next actions by context, energy and time available, so you always know what you could be doing right now.'**
  String get onboardingPage3Body;

  /// No description provided for @onboardingPage4Title.
  ///
  /// In en, this message translates to:
  /// **'Review to stay trustworthy'**
  String get onboardingPage4Title;

  /// No description provided for @onboardingPage4Body.
  ///
  /// In en, this message translates to:
  /// **'Weekly Reviews keep the system honest. Once a week, run through every list, empty your inbox, and look ahead.'**
  String get onboardingPage4Body;

  /// No description provided for @onboardingSeedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re ready'**
  String get onboardingSeedTitle;

  /// First-run note on seeded contexts. {more} is the More tab label (navMore) and {contexts} its Contexts row (contextsLabel).
  ///
  /// In en, this message translates to:
  /// **'Default contexts (@phone, @computer, @errands, @home, @office, @anywhere, @waiting) are seeded for you. You can add or edit them in {more} → {contexts}.'**
  String onboardingSeedBody(String more, String contexts);

  /// No description provided for @onboardingSeedSampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Seed a sample project'**
  String get onboardingSeedSampleLabel;

  /// No description provided for @onboardingSeedSampleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds a starter project plus a few items so the app isn\'t empty.'**
  String get onboardingSeedSampleSubtitle;

  /// Projects screen: header for the active-projects section
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get projectSectionActive;

  /// Projects screen: header for projects not filed under any area of focus
  ///
  /// In en, this message translates to:
  /// **'Unfiled'**
  String get projectSectionUnfiled;

  /// Projects screen: header for the on-hold projects section
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get projectSectionOnHold;

  /// Projects screen: header for the dropped projects section, listed last so they can be reactivated or deleted
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get projectSectionDropped;

  /// Title of the sample onboarding project
  ///
  /// In en, this message translates to:
  /// **'Get the most out of GTD'**
  String get sampleProjectTitle;

  /// Outcome statement of the sample onboarding project
  ///
  /// In en, this message translates to:
  /// **'Capture inbox to zero daily and run a Weekly Review every Friday.'**
  String get sampleProjectOutcome;

  /// Sample onboarding next action: read the GTD primer. {guide} is the More row label (moreHowGtdWorks) and {more} the More tab label (navMore).
  ///
  /// In en, this message translates to:
  /// **'Read “{guide}” in {more}'**
  String sampleItemReadPrimer(String guide, String more);

  /// Sample onboarding next action: empty the email inbox
  ///
  /// In en, this message translates to:
  /// **'Empty my email inbox into here'**
  String get sampleItemEmptyEmail;

  /// Sample onboarding next action: schedule the weekly review
  ///
  /// In en, this message translates to:
  /// **'Schedule a recurring Friday Weekly Review'**
  String get sampleItemScheduleReview;

  /// Default GTD context: phone. Keep the leading @.
  ///
  /// In en, this message translates to:
  /// **'@phone'**
  String get seedContextPhone;

  /// Default GTD context: computer. Keep the leading @.
  ///
  /// In en, this message translates to:
  /// **'@computer'**
  String get seedContextComputer;

  /// Default GTD context for tasks you can do while out and about, such as buying groceries, picking up a prescription, or dropping off a parcel. Keep the leading @.
  ///
  /// In en, this message translates to:
  /// **'@errands'**
  String get seedContextErrands;

  /// Default GTD context: home. Keep the leading @.
  ///
  /// In en, this message translates to:
  /// **'@home'**
  String get seedContextHome;

  /// Default GTD context: office. Keep the leading @.
  ///
  /// In en, this message translates to:
  /// **'@office'**
  String get seedContextOffice;

  /// Default GTD context: anywhere. Keep the leading @.
  ///
  /// In en, this message translates to:
  /// **'@anywhere'**
  String get seedContextAnywhere;

  /// Default GTD context: waiting. Keep the leading @.
  ///
  /// In en, this message translates to:
  /// **'@waiting'**
  String get seedContextWaiting;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get onboardingFinish;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox zero'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing to clarify. Tap Capture to brain-dump anything that has your attention — you\'ll process it later.'**
  String get inboxEmptyMessage;

  /// Desktop variant of inboxEmptyMessage (pointer wording).
  ///
  /// In en, this message translates to:
  /// **'Nothing to clarify. Click Capture to brain-dump anything that has your attention — you\'ll process it later.'**
  String get inboxEmptyMessageDesktop;

  /// No description provided for @inboxEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Capture something'**
  String get inboxEmptyAction;

  /// Header in the inbox list showing how many items are waiting to be clarified.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items to clarify} =1{{count} item to clarify} other{{count} items to clarify}}'**
  String inboxItemsToClarify(int count);

  /// Desktop Inbox (the Clarify workbench): menu entry on an inbox row that opens the item in the full item editor, beside the inbox, for fields Clarify does not offer (attachments, tags, repeat).
  ///
  /// In en, this message translates to:
  /// **'Edit all details'**
  String get inboxEditAllDetails;

  /// No description provided for @processInbox.
  ///
  /// In en, this message translates to:
  /// **'Process inbox'**
  String get processInbox;

  /// No description provided for @deleteItemsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete {count} item?} other{Delete {count} items?}}'**
  String deleteItemsConfirmTitle(int count);

  /// No description provided for @deleteItemsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes them and their attachments. This can\'t be undone.'**
  String get deleteItemsConfirmBody;

  /// No description provided for @deletedItemsSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted {count} item.} other{Deleted {count} items.}}'**
  String deletedItemsSnackbar(int count);

  /// No description provided for @completedItemsSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Completed {count} item.} other{Completed {count} items.}}'**
  String completedItemsSnackbar(int count);

  /// No description provided for @filedItemsSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Filed {count} into the project.} other{Filed {count} into the project.}}'**
  String filedItemsSnackbar(int count);

  /// Inbox bulk action: the selected items now belong to a project but are still inbox items awaiting clarification.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Linked {count} to the project. It stays in Inbox to clarify.} other{Linked {count} to the project. They stay in Inbox to clarify.}}'**
  String linkedInboxItemsSnackbar(int count);

  /// No description provided for @movedItemsSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved {count} to {destination}.} other{Moved {count} to {destination}.}}'**
  String movedItemsSnackbar(int count, String destination);

  /// No description provided for @selectionCountTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectionCountTitle(int count);

  /// Opens all matching Quick Capture projects.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} projects'**
  String captureShowProjects(int count);

  /// No description provided for @captureTitle.
  ///
  /// In en, this message translates to:
  /// **'Brain dump'**
  String get captureTitle;

  /// No description provided for @captureHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind?'**
  String get captureHint;

  /// Desktop toolbar: label and placeholder of the always-visible capture field. Enter adds what is typed to the Inbox.
  ///
  /// In en, this message translates to:
  /// **'Capture to Inbox'**
  String get captureToInbox;

  /// No description provided for @captureNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get captureNotesHint;

  /// No description provided for @captureEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Enter something to capture'**
  String get captureEmptyError;

  /// No description provided for @captureSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add to inbox'**
  String get captureSubmit;

  /// Add button label when a brain dump holds several lines, each saved as its own Inbox Item.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Add {count} to inbox}}'**
  String captureSubmitCount(int count);

  /// Notice in the capture sheet: the draft will be saved as this many Inbox Items, one per line.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} items, one per line}}'**
  String captureSplitNotice(int count);

  /// Action that joins the lines of a brain dump back into a single Inbox Item.
  ///
  /// In en, this message translates to:
  /// **'Keep as one'**
  String get captureKeepAsOne;

  /// Suggestion shown for a single line containing commas; the Split action puts each comma-separated part on its own line. Never automatic.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Split at commas into {count}?}}'**
  String captureCommaSuggestion(int count);

  /// Action for captureCommaSuggestion: split the line at its commas.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get captureSplitAtCommas;

  /// Helper under the notes field when a brain dump becomes several Inbox Items: the notes are saved on every one of them.
  ///
  /// In en, this message translates to:
  /// **'Notes are added to each item'**
  String get captureNotesEachItem;

  /// No description provided for @dictate.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictate;

  /// No description provided for @stopDictation.
  ///
  /// In en, this message translates to:
  /// **'Stop dictation'**
  String get stopDictation;

  /// No description provided for @dictationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Dictation is unavailable. You can still type your capture.'**
  String get dictationUnavailable;

  /// No description provided for @processTitle.
  ///
  /// In en, this message translates to:
  /// **'Process inbox'**
  String get processTitle;

  /// No description provided for @processCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox zero!'**
  String get processCompleteTitle;

  /// No description provided for @processCompleteNoItems.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to clarify.'**
  String get processCompleteNoItems;

  /// No description provided for @processCompleteStats.
  ///
  /// In en, this message translates to:
  /// **'You filed {filed}, knocked out {doneNow} in under 2 minutes, and trashed {trashed}. Nicely done.'**
  String processCompleteStats(int filed, int doneNow, int trashed);

  /// No description provided for @processStepCounter.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String processStepCounter(int step, int total);

  /// No description provided for @processItemsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String processItemsRemaining(int count);

  /// No description provided for @previousStepTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous step'**
  String get previousStepTooltip;

  /// No description provided for @skipItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipItemTooltip;

  /// No description provided for @actionableQuestion.
  ///
  /// In en, this message translates to:
  /// **'Is this actionable?'**
  String get actionableQuestion;

  /// No description provided for @actionableYes.
  ///
  /// In en, this message translates to:
  /// **'Yes — there is something to do'**
  String get actionableYes;

  /// No description provided for @thirdTab.
  ///
  /// In en, this message translates to:
  /// **'Third tab'**
  String get thirdTab;

  /// No description provided for @referenceInReview.
  ///
  /// In en, this message translates to:
  /// **'Reference is available in Review.'**
  String get referenceInReview;

  /// No description provided for @projectsInMore.
  ///
  /// In en, this message translates to:
  /// **'Projects is available in More.'**
  String get projectsInMore;

  /// No description provided for @referenceRename.
  ///
  /// In en, this message translates to:
  /// **'Rename section'**
  String get referenceRename;

  /// No description provided for @referenceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove section'**
  String get referenceRemove;

  /// No description provided for @referenceRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}”?'**
  String referenceRemoveTitle(String name);

  /// No description provided for @referenceRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'References that will return to Unfiled: {count}.'**
  String referenceRemoveBody(int count);

  /// No description provided for @referenceNameTaken.
  ///
  /// In en, this message translates to:
  /// **'A section with this name already exists.'**
  String get referenceNameTaken;

  /// No description provided for @referenceFindSection.
  ///
  /// In en, this message translates to:
  /// **'Find section'**
  String get referenceFindSection;

  /// No description provided for @referenceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search sections, items, notes'**
  String get referenceSearchHint;

  /// No description provided for @referenceCreateNamed.
  ///
  /// In en, this message translates to:
  /// **'Create “{name}”'**
  String referenceCreateNamed(String name);

  /// No description provided for @referenceNewSectionAction.
  ///
  /// In en, this message translates to:
  /// **'New section…'**
  String get referenceNewSectionAction;

  /// No description provided for @actionableReference.
  ///
  /// In en, this message translates to:
  /// **'No — keep as reference'**
  String get actionableReference;

  /// No description provided for @actionableSomeday.
  ///
  /// In en, this message translates to:
  /// **'No — someday / maybe'**
  String get actionableSomeday;

  /// No description provided for @actionableTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get actionableTrash;

  /// No description provided for @twoMinQuestion.
  ///
  /// In en, this message translates to:
  /// **'Will it take less than 2 minutes?'**
  String get twoMinQuestion;

  /// No description provided for @twoMinYes.
  ///
  /// In en, this message translates to:
  /// **'Yes — I\'ll do it now'**
  String get twoMinYes;

  /// No description provided for @delegateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Can someone else do it?'**
  String get delegateQuestion;

  /// No description provided for @waitingOnPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Who are you waiting on?'**
  String get waitingOnPromptTitle;

  /// No description provided for @waitingOnPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Name or system'**
  String get waitingOnPromptHint;

  /// No description provided for @recurrencePrompt.
  ///
  /// In en, this message translates to:
  /// **'Repeat?'**
  String get recurrencePrompt;

  /// No description provided for @recurrenceOff.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t repeat'**
  String get recurrenceOff;

  /// No description provided for @capturedLabel.
  ///
  /// In en, this message translates to:
  /// **'CAPTURED'**
  String get capturedLabel;

  /// Clarify: tooltip of the edit button on the captured card and heading of the sheet that rewords the item being clarified.
  ///
  /// In en, this message translates to:
  /// **'Edit title and notes'**
  String get processEditCaptured;

  /// Desktop one-screen Clarify: heading over the outcomes for an item that needs no action (Reference, Someday / Maybe, Trash).
  ///
  /// In en, this message translates to:
  /// **'Not actionable'**
  String get clarifyNotActionable;

  /// Desktop one-screen Clarify: heading over the GTD questions, asked in order, each shown beside the outcome a yes leads to.
  ///
  /// In en, this message translates to:
  /// **'Actionable: the first question you answer yes to'**
  String get clarifyActionableLadder;

  /// Desktop one-screen Clarify: question whose yes makes the item a Project.
  ///
  /// In en, this message translates to:
  /// **'Does it need more than one step?'**
  String get clarifyMultiStepQuestion;

  /// Desktop one-screen Clarify: question whose yes puts the item on the Calendar.
  ///
  /// In en, this message translates to:
  /// **'Does it belong to a specific day?'**
  String get clarifyDayQuestion;

  /// Desktop one-screen Clarify: outcome for an action that takes under two minutes; it completes the item.
  ///
  /// In en, this message translates to:
  /// **'Do it now'**
  String get clarifyDoItNow;

  /// Desktop one-screen Clarify: outcome and button that file the item as Reference.
  ///
  /// In en, this message translates to:
  /// **'Keep as reference'**
  String get clarifyKeepAsReference;

  /// Desktop one-screen Clarify: button that files the item as Waiting for once the person is named.
  ///
  /// In en, this message translates to:
  /// **'Move to Waiting for'**
  String get clarifyFileWaiting;

  /// Desktop one-screen Clarify: when an inbox item was captured, with a localized date and time.
  ///
  /// In en, this message translates to:
  /// **'Captured {date}'**
  String clarifyCapturedOn(String date);

  /// Desktop one-screen Clarify: label beside the J and K keys, which move to another inbox item without filing this one.
  ///
  /// In en, this message translates to:
  /// **'Skip to another item'**
  String get clarifyMoveHint;

  /// Desktop list status bar: label beside the J and K keys, which move the selection to the next or previous item and show it in the inspector.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get listKeysMoveHint;

  /// Desktop: View menu item and command palette action that brings back the hints naming the keys a list or Clarify answers to (J, K, Space…). Shown while they are hidden.
  ///
  /// In en, this message translates to:
  /// **'Show key hints'**
  String get showKeyHints;

  /// Desktop: tooltip of the ✕ that closes the key hints at the foot of a list or of Clarify; also the View menu item and command palette action while they show.
  ///
  /// In en, this message translates to:
  /// **'Hide key hints'**
  String get hideKeyHints;

  /// Name of the space bar, shown on a small key cap in the desktop list status bar (Space completes the selected item).
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get keySpace;

  /// No description provided for @engageTitle.
  ///
  /// In en, this message translates to:
  /// **'Do now'**
  String get engageTitle;

  /// Number of next actions whose start dates are in the future.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} upcoming action} other{{count} upcoming actions}}'**
  String engageUpcomingCount(int count);

  /// Earliest future start date and optional time for next actions.
  ///
  /// In en, this message translates to:
  /// **'Next available {date}.'**
  String engageNextAvailable(String date);

  /// No description provided for @engageViewUpcoming.
  ///
  /// In en, this message translates to:
  /// **'View upcoming actions'**
  String get engageViewUpcoming;

  /// No description provided for @engageUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming actions'**
  String get engageUpcomingTitle;

  /// No description provided for @engageEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No next actions yet'**
  String get engageEmptyTitle;

  /// No description provided for @engageEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Capture something or process your inbox to build your next actions list.'**
  String get engageEmptyMessage;

  /// No description provided for @engageInlineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No next actions yet — capture or process your inbox.'**
  String get engageInlineEmpty;

  /// No description provided for @engageOpenInbox.
  ///
  /// In en, this message translates to:
  /// **'Open inbox'**
  String get engageOpenInbox;

  /// No description provided for @engageNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get engageNoMatchTitle;

  /// No description provided for @hardLandscape.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get hardLandscape;

  /// No description provided for @hardLandscapeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'due today & overdue'**
  String get hardLandscapeSubtitle;

  /// No description provided for @filterAllContexts.
  ///
  /// In en, this message translates to:
  /// **'All contexts'**
  String get filterAllContexts;

  /// No description provided for @filterNoContext.
  ///
  /// In en, this message translates to:
  /// **'No context'**
  String get filterNoContext;

  /// No description provided for @filterAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get filterAnyTime;

  /// No description provided for @filterUnder5m.
  ///
  /// In en, this message translates to:
  /// **'< 5m'**
  String get filterUnder5m;

  /// No description provided for @filterUnder15m.
  ///
  /// In en, this message translates to:
  /// **'< 15m'**
  String get filterUnder15m;

  /// No description provided for @filterUnder30m.
  ///
  /// In en, this message translates to:
  /// **'< 30m'**
  String get filterUnder30m;

  /// No description provided for @filterUnder1h.
  ///
  /// In en, this message translates to:
  /// **'< 1h'**
  String get filterUnder1h;

  /// No description provided for @filterAnyEnergy.
  ///
  /// In en, this message translates to:
  /// **'Any energy'**
  String get filterAnyEnergy;

  /// Do tab, desktop: label of the inline time-available picker (Any, 5m, 15m, 30m, 1h).
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get filterTime;

  /// Do tab, desktop filter bar: the first option of the Time picker, after the 'Time' label; no time limit. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filterTimeAny;

  /// Do tab, desktop filter bar: the first option of the Energy picker, after the 'Energy' label; any energy level. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filterEnergyAny;

  /// Do tab, desktop: screen-reader label of the horizontal timeline of today's timed Calendar items.
  ///
  /// In en, this message translates to:
  /// **'Today\'s calendar'**
  String get dayLineLabel;

  /// Do tab, desktop: button under the day line. duration is a spoken length such as '45 minutes' or '1 hour 5 minutes'; title is the next timed Calendar item. Pressing it shows only next actions whose time estimate fits.
  ///
  /// In en, this message translates to:
  /// **'{duration} until {title}. Show what fits'**
  String dayLineFitButton(String duration, String title);

  /// Today page, desktop: free time shown under the day line. duration is a spoken length such as '45 minutes'; title is the next timed Calendar item.
  ///
  /// In en, this message translates to:
  /// **'{duration} until {title}'**
  String dayLineFreeUntil(String duration, String title);

  /// Do tab, desktop: the pressed state of the show-what-fits button. duration is a spoken length such as '45 minutes'.
  ///
  /// In en, this message translates to:
  /// **'Showing what fits in {duration}'**
  String dayLineFitActive(String duration);

  /// Do tab, desktop: screen-reader label of the current-time marker on the day line.
  ///
  /// In en, this message translates to:
  /// **'Now, {time}'**
  String dayLineNow(String time);

  /// No description provided for @energyLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get energyLow;

  /// No description provided for @energyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get energyMedium;

  /// No description provided for @energyHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get energyHigh;

  /// No description provided for @projectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTitle;

  /// No description provided for @newProject.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get newProject;

  /// No description provided for @organizeLooseActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Organize loose actions'**
  String get organizeLooseActionsTooltip;

  /// No description provided for @projectsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get projectsEmptyTitle;

  /// No description provided for @projectsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'A project is any outcome that needs more than one action. Create one to organize related next actions and stay on track to a defined result.'**
  String get projectsEmptyMessage;

  /// No description provided for @projectMissingNextAction.
  ///
  /// In en, this message translates to:
  /// **'No next action defined'**
  String get projectMissingNextAction;

  /// No description provided for @organizeActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Organize actions'**
  String get organizeActionsTitle;

  /// No description provided for @organizeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing loose'**
  String get organizeEmptyTitle;

  /// No description provided for @organizeEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Every next action already belongs to a project. New unassigned actions will show up here to be organized.'**
  String get organizeEmptyMessage;

  /// No description provided for @assignToProject.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Assign {count} to project} other{Assign {count} to project}}'**
  String assignToProject(int count);

  /// No description provided for @addNextActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Add next action'**
  String get addNextActionTitle;

  /// No description provided for @addNextActionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Email Sara the timeline'**
  String get addNextActionHint;

  /// Shown in the Add next action dialog after Add & continue saved an action, while the dialog stays open for another.
  ///
  /// In en, this message translates to:
  /// **'Added: {title}'**
  String projectActionAdded(String title);

  /// No description provided for @addExistingActions.
  ///
  /// In en, this message translates to:
  /// **'Add existing actions'**
  String get addExistingActions;

  /// No description provided for @noUnassignedActionsMessage.
  ///
  /// In en, this message translates to:
  /// **'No unassigned next actions to pull in.'**
  String get noUnassignedActionsMessage;

  /// No description provided for @addCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add {count}} other{Add {count}}}'**
  String addCount(int count);

  /// No description provided for @editProject.
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get editProject;

  /// No description provided for @projectName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectName;

  /// No description provided for @projectNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Launch the new website'**
  String get projectNameHint;

  /// No description provided for @projectNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a project name'**
  String get projectNameRequired;

  /// No description provided for @areaOfFocusOptional.
  ///
  /// In en, this message translates to:
  /// **'Area of focus (optional)'**
  String get areaOfFocusOptional;

  /// Optional field in Edit project: the context that next actions added to the project get unless another is chosen.
  ///
  /// In en, this message translates to:
  /// **'Default context for new actions'**
  String get projectDefaultContext;

  /// No description provided for @unfiledOption.
  ///
  /// In en, this message translates to:
  /// **'— Unfiled —'**
  String get unfiledOption;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @deleteProjectConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete project?'**
  String get deleteProjectConfirmTitle;

  /// No description provided for @deleteProjectWarning.
  ///
  /// In en, this message translates to:
  /// **'Items assigned to it become orphaned but are not deleted.'**
  String get deleteProjectWarning;

  /// No description provided for @addActionFab.
  ///
  /// In en, this message translates to:
  /// **'Add action'**
  String get addActionFab;

  /// No description provided for @projectOutcomeHint.
  ///
  /// In en, this message translates to:
  /// **'What does \"done\" look like?'**
  String get projectOutcomeHint;

  /// No description provided for @outcomeSection.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get outcomeSection;

  /// No description provided for @nextActionsSection.
  ///
  /// In en, this message translates to:
  /// **'Next actions'**
  String get nextActionsSection;

  /// No description provided for @noNextActionsMessage.
  ///
  /// In en, this message translates to:
  /// **'No next actions yet.'**
  String get noNextActionsMessage;

  /// No description provided for @statusTooltip.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusTooltip;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTitle;

  /// No description provided for @weeklyReviewCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get weeklyReviewCardTitle;

  /// No description provided for @weeklyReviewCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Run through your inbox, lists, and projects. The ritual that keeps the system trustworthy.'**
  String get weeklyReviewCardSubtitle;

  /// No description provided for @calendarEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing tied to a specific day.'**
  String get calendarEmpty;

  /// No description provided for @waitingForEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing delegated.'**
  String get waitingForEmpty;

  /// No description provided for @somedayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No future-maybe items.'**
  String get somedayEmpty;

  /// No description provided for @referenceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reference items yet'**
  String get referenceEmpty;

  /// No description provided for @referenceEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Clarify an Inbox item as Reference to keep it here, optionally in a section.'**
  String get referenceEmptyMessage;

  /// No description provided for @completedThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Completed this week'**
  String get completedThisWeek;

  /// No description provided for @completedThisWeekEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing completed yet this week.'**
  String get completedThisWeekEmpty;

  /// No description provided for @bucketCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item} other{{count} items}}'**
  String bucketCount(int count);

  /// No description provided for @needsReDecision.
  ///
  /// In en, this message translates to:
  /// **'Needs re-decision'**
  String get needsReDecision;

  /// Desktop Calendar list: heading over Calendar items due today or later, below the past-due ones that need re-deciding.
  ///
  /// In en, this message translates to:
  /// **'Today and upcoming'**
  String get calendarTodayAndUpcoming;

  /// No description provided for @pastDueCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item past due} other{{count} items past due}}'**
  String pastDueCount(int count);

  /// No description provided for @reviewStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Empty your head'**
  String get reviewStep1Title;

  /// No description provided for @reviewStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Capture anything that has your attention into the inbox so the system can be trusted.'**
  String get reviewStep1Body;

  /// No description provided for @reviewStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Process inbox to zero'**
  String get reviewStep2Title;

  /// No description provided for @reviewStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Clarify every captured item using the decision tree until your inbox is empty.'**
  String get reviewStep2Body;

  /// No description provided for @reviewStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Review your next actions'**
  String get reviewStep3Title;

  /// No description provided for @reviewStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Skim every action. Done? Mark it done. Stale? Edit or delete. Still next? Leave it.'**
  String get reviewStep3Body;

  /// No description provided for @reviewStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Review your waiting-for list'**
  String get reviewStep4Title;

  /// No description provided for @reviewStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Has anyone come back to you? Should you follow up? Update or remove.'**
  String get reviewStep4Body;

  /// No description provided for @reviewStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Review every project'**
  String get reviewStep5Title;

  /// No description provided for @reviewStep5Body.
  ///
  /// In en, this message translates to:
  /// **'Review each outcome. Give stalled projects a next action, put them on hold, or mark them done. Waiting and scheduled work count as movement.'**
  String get reviewStep5Body;

  /// No description provided for @reviewStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Look back and ahead'**
  String get reviewStep6Title;

  /// No description provided for @reviewStep6Body.
  ///
  /// In en, this message translates to:
  /// **'Anything from last week’s calendar to follow up? Anything in the next two weeks you can prepare for now?'**
  String get reviewStep6Body;

  /// No description provided for @reviewStep7Title.
  ///
  /// In en, this message translates to:
  /// **'Review someday / maybe'**
  String get reviewStep7Title;

  /// No description provided for @reviewStep7Body.
  ///
  /// In en, this message translates to:
  /// **'Any of these worth committing to now? Promote them to projects or next actions.'**
  String get reviewStep7Body;

  /// No description provided for @reviewStepCounter.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String reviewStepCounter(int step, int total);

  /// Desktop Weekly Review: the Next button names the step it goes to.
  ///
  /// In en, this message translates to:
  /// **'Next: {step}'**
  String reviewNextStep(String step);

  /// No description provided for @finishReview.
  ///
  /// In en, this message translates to:
  /// **'Finish review'**
  String get finishReview;

  /// No description provided for @reviewCompleteSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Weekly review complete'**
  String get reviewCompleteSnackbar;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search items, notes'**
  String get searchHint;

  /// No description provided for @commandPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Search and commands'**
  String get commandPaletteTitle;

  /// No description provided for @commandPaletteHint.
  ///
  /// In en, this message translates to:
  /// **'Search items, or type a command'**
  String get commandPaletteHint;

  /// No description provided for @commandPaletteGoTo.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get commandPaletteGoTo;

  /// No description provided for @commandPaletteActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get commandPaletteActions;

  /// No description provided for @commandPaletteItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get commandPaletteItems;

  /// No description provided for @commandPaletteShowAllInSearch.
  ///
  /// In en, this message translates to:
  /// **'Show all in Search'**
  String get commandPaletteShowAllInSearch;

  /// No description provided for @commandPaletteStartReview.
  ///
  /// In en, this message translates to:
  /// **'Start weekly review'**
  String get commandPaletteStartReview;

  /// Desktop command palette: heading of the group of actions on the item selected in the list.
  ///
  /// In en, this message translates to:
  /// **'Selected item'**
  String get commandPaletteSelectedItem;

  /// Desktop command palette: action that picks a new due date for the selected item. The app adds an ellipsis.
  ///
  /// In en, this message translates to:
  /// **'Set due date'**
  String get commandPaletteSetDueDate;

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least two characters'**
  String get searchMinChars;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches for \"{query}\"'**
  String searchNoResults(String query);

  /// No description provided for @searchNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get searchNoMatchTitle;

  /// No description provided for @searchNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'No results match the current filters. Try widening them or clear the filter.'**
  String get searchNoMatchMessage;

  /// No description provided for @filterAllProjects.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get filterAllProjects;

  /// No description provided for @filterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterCompleted;

  /// No description provided for @statusInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get statusInbox;

  /// No description provided for @statusNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get statusNext;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusWaiting;

  /// No description provided for @statusSomeday.
  ///
  /// In en, this message translates to:
  /// **'Someday'**
  String get statusSomeday;

  /// No description provided for @statusReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get statusReference;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeFollowSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get themeFollowSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get hapticFeedback;

  /// No description provided for @homeScreenWidgetsSection.
  ///
  /// In en, this message translates to:
  /// **'Home screen widgets'**
  String get homeScreenWidgetsSection;

  /// No description provided for @widgetAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get widgetAuto;

  /// No description provided for @widgetBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get widgetBackground;

  /// No description provided for @widgetOpacity.
  ///
  /// In en, this message translates to:
  /// **'Background opacity'**
  String get widgetOpacity;

  /// No description provided for @widgetForeground.
  ///
  /// In en, this message translates to:
  /// **'Text and icons'**
  String get widgetForeground;

  /// No description provided for @widgetTransparent.
  ///
  /// In en, this message translates to:
  /// **'Transparent'**
  String get widgetTransparent;

  /// No description provided for @widgetSolid.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get widgetSolid;

  /// No description provided for @widgetResetColors.
  ///
  /// In en, this message translates to:
  /// **'Reset colors'**
  String get widgetResetColors;

  /// No description provided for @widgetContrastOverride.
  ///
  /// In en, this message translates to:
  /// **'At 75% opacity or higher, text and icons automatically contrast with the background.'**
  String get widgetContrastOverride;

  /// No description provided for @widgetContrastHint.
  ///
  /// In en, this message translates to:
  /// **'Choose light or dark text to contrast with your wallpaper.'**
  String get widgetContrastHint;

  /// No description provided for @widgetClockLabel.
  ///
  /// In en, this message translates to:
  /// **'Show time and date'**
  String get widgetClockLabel;

  /// No description provided for @widgetTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Widget text'**
  String get widgetTextLabel;

  /// No description provided for @widgetTextStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get widgetTextStandard;

  /// No description provided for @widgetTextCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get widgetTextCompact;

  /// Under the Widget text setting in Appearance. Compact uses smaller text on all home screen widgets; the system text size still applies.
  ///
  /// In en, this message translates to:
  /// **'Compact fits more tasks. Widgets still follow your phone\'s text size.'**
  String get widgetTextDescription;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageFollowSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageFollowSystem;

  /// Settings row, under Language: which day date pickers start their weeks on.
  ///
  /// In en, this message translates to:
  /// **'First day of the week'**
  String get firstWeekdayLabel;

  /// Choice under First day of the week: let the device region decide.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get firstWeekdaySystem;

  /// Under Automatic: the day it currently means, e.g. Monday, from your device's region. The day name starts the line.
  ///
  /// In en, this message translates to:
  /// **'{day}, from your device’s region'**
  String firstWeekdaySystemDetail(String day);

  /// No description provided for @contextsLabel.
  ///
  /// In en, this message translates to:
  /// **'Contexts'**
  String get contextsLabel;

  /// No description provided for @areasOfFocusLabel.
  ///
  /// In en, this message translates to:
  /// **'Areas of focus'**
  String get areasOfFocusLabel;

  /// Desktop sidebar: heading over the active projects, grouped by area of focus.
  ///
  /// In en, this message translates to:
  /// **'Active projects'**
  String get sidebarActiveProjects;

  /// No description provided for @widenSidebar.
  ///
  /// In en, this message translates to:
  /// **'Widen sidebar'**
  String get widenSidebar;

  /// No description provided for @narrowSidebar.
  ///
  /// In en, this message translates to:
  /// **'Narrow sidebar'**
  String get narrowSidebar;

  /// Desktop sidebar: screen reader name of the divider at its edge, which makes the sidebar wider or narrower.
  ///
  /// In en, this message translates to:
  /// **'Sidebar width'**
  String get sidebarWidth;

  /// No description provided for @calendarSyncLabel.
  ///
  /// In en, this message translates to:
  /// **'Calendar sync'**
  String get calendarSyncLabel;

  /// No description provided for @remindersSection.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersSection;

  /// No description provided for @weeklyReviewNudge.
  ///
  /// In en, this message translates to:
  /// **'Weekly review nudge'**
  String get weeklyReviewNudge;

  /// No description provided for @weeklyReviewNudgeDescription.
  ///
  /// In en, this message translates to:
  /// **'A gentle reminder every Friday at 4 PM.'**
  String get weeklyReviewNudgeDescription;

  /// No description provided for @remindBeforeDue.
  ///
  /// In en, this message translates to:
  /// **'Remind me before due time'**
  String get remindBeforeDue;

  /// No description provided for @remindBeforeDueOff.
  ///
  /// In en, this message translates to:
  /// **'Off · only an alert at the due time'**
  String get remindBeforeDueOff;

  /// No description provided for @deferSurfaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Items without a time remind me at'**
  String get deferSurfaceLabel;

  /// No description provided for @deferSurfaceDescription.
  ///
  /// In en, this message translates to:
  /// **'for start dates, due dates and all-day items'**
  String get deferSurfaceDescription;

  /// No description provided for @checkingNotificationStatus.
  ///
  /// In en, this message translates to:
  /// **'Checking notification status…'**
  String get checkingNotificationStatus;

  /// No description provided for @exportBackupError.
  ///
  /// In en, this message translates to:
  /// **'Could not export: {error}'**
  String exportBackupError(String error);

  /// No description provided for @weeklyBackupReminder.
  ///
  /// In en, this message translates to:
  /// **'Weekly backup reminder'**
  String get weeklyBackupReminder;

  /// No description provided for @weeklyBackupReminderDescription.
  ///
  /// In en, this message translates to:
  /// **'Nudge me every Sunday morning to export and save.'**
  String get weeklyBackupReminderDescription;

  /// Notification title when a task is due. {title} is the task title.
  ///
  /// In en, this message translates to:
  /// **'Due: {title}'**
  String notificationDueTitle(String title);

  /// Notification title shortly before a task is due. {title} is the task title.
  ///
  /// In en, this message translates to:
  /// **'Soon: {title}'**
  String notificationSoonTitle(String title);

  /// Notification title when a deferred task becomes available. {title} is the task title.
  ///
  /// In en, this message translates to:
  /// **'Ready: {title}'**
  String notificationReadyTitle(String title);

  /// No description provided for @notificationReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Your deferred item is now available.'**
  String get notificationReadyBody;

  /// No description provided for @notificationWeeklyReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly review time'**
  String get notificationWeeklyReviewTitle;

  /// No description provided for @notificationWeeklyReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Run through your inbox, lists and projects to keep your system trustworthy.'**
  String get notificationWeeklyReviewBody;

  /// No description provided for @notificationBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your Trayzero data'**
  String get notificationBackupTitle;

  /// Weekly backup reminder body. {more} is the More tab label (navMore) and {backup} the Backup & restore row (moreBackupRestore).
  ///
  /// In en, this message translates to:
  /// **'Open {more} → {backup} to save a copy off this device.'**
  String notificationBackupBody(String more, String backup);

  /// Notification action button that re-posts the reminder one day later.
  ///
  /// In en, this message translates to:
  /// **'Snooze 1 day'**
  String get notificationActionSnooze;

  /// Notification action button (iPhone list) that re-posts the reminder in 10 minutes.
  ///
  /// In en, this message translates to:
  /// **'Snooze 10 minutes'**
  String get notificationActionSnooze10Minutes;

  /// Notification action button (iPhone list) that re-posts the reminder in 1 hour.
  ///
  /// In en, this message translates to:
  /// **'Snooze 1 hour'**
  String get notificationActionSnooze1Hour;

  /// Notification action button (iPhone list) that re-posts the reminder tomorrow at its own time.
  ///
  /// In en, this message translates to:
  /// **'Snooze until tomorrow'**
  String get notificationActionSnoozeTomorrow;

  /// Android notification button that completes the task. Three buttons share one row, so keep it very short.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get notificationActionDoneShort;

  /// Android notification button: remind again in 1 hour. Three buttons share one row, so keep it very short.
  ///
  /// In en, this message translates to:
  /// **'In 1 hour'**
  String get notificationActionSnooze1HourShort;

  /// Android notification button: remind again tomorrow. Three buttons share one row, so keep it very short.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get notificationActionSnoozeTomorrowShort;

  /// Label on a task whose reminder is snoozed; the date and time it returns is shown below it.
  ///
  /// In en, this message translates to:
  /// **'Reminds again'**
  String get snoozeRemindsAgain;

  /// Tooltip of the button that drops a snoozed reminder.
  ///
  /// In en, this message translates to:
  /// **'Cancel snooze'**
  String get snoozeCancel;

  /// Notification action button that completes the task.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get notificationActionDone;

  /// Notification action button that moves a deferred task to the Next Actions list (nextActionsSection).
  ///
  /// In en, this message translates to:
  /// **'Move to Next Actions'**
  String get notificationActionMoveToNextActions;

  /// Notification action button that opens the weekly review.
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get notificationActionStartReview;

  /// Notification action button that opens Backup & restore.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get notificationActionBackUpNow;

  /// Android notification channel name, shown in system notification settings.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notificationChannelName;

  /// Android notification channel description, shown in system notification settings.
  ///
  /// In en, this message translates to:
  /// **'Trayzero reminders for tasks and reviews'**
  String get notificationChannelDescription;

  /// No description provided for @importConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Import this backup?'**
  String get importConfirmTitle;

  /// No description provided for @importConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will add or update {sections}.\n\nExisting entries with the same id will be overwritten with the backup version. This cannot be undone.'**
  String importConfirmBody(String sections);

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importButton;

  /// No description provided for @importFromPasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste backup JSON'**
  String get importFromPasteTitle;

  /// No description provided for @importFromPasteDescription.
  ///
  /// In en, this message translates to:
  /// **'Paste the backup text instead.'**
  String get importFromPasteDescription;

  /// No description provided for @pasteBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Paste backup JSON…'**
  String get pasteBackupHint;

  /// No description provided for @crashReports.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get crashReports;

  /// No description provided for @crashReportsDescription.
  ///
  /// In en, this message translates to:
  /// **'Anonymous crash + error reports via Sentry. No personal data is collected. Off by default.'**
  String get crashReportsDescription;

  /// No description provided for @crashReportsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Crash reports will be sent on next launch'**
  String get crashReportsEnabled;

  /// No description provided for @crashReportsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Crash reporting disabled'**
  String get crashReportsDisabled;

  /// No description provided for @showOnboardingAgain.
  ///
  /// In en, this message translates to:
  /// **'Show onboarding again'**
  String get showOnboardingAgain;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @settingsFooter.
  ///
  /// In en, this message translates to:
  /// **'Local-first. Your data is stored on this device. Inspired by David Allen\'s Getting Things Done methodology.'**
  String get settingsFooter;

  /// No description provided for @editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editTitle;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your changes. Please try again.'**
  String get saveError;

  /// Snackbar as the item editor closes: the item was deleted elsewhere, usually on another device, while it was being edited here.
  ///
  /// In en, this message translates to:
  /// **'This item was deleted, so your latest changes weren\'t saved.'**
  String get itemDeletedWhileEditing;

  /// No description provided for @savedIndicator.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedIndicator;

  /// Desktop item inspector, at the end of its foot: the item has changes the editor is about to save or is saving. Replaced by savedIndicator once saved.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get inspectorSaving;

  /// Desktop item inspector, at the end of its foot: the last save failed; the editor also shows saveError with Retry.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get inspectorNotSaved;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// Inline error when a title field is submitted empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get titleRequired;

  /// Item editor: inline error while the title field is empty; leaving the field restores the previous title.
  ///
  /// In en, this message translates to:
  /// **'A title is required. Leaving keeps “{title}”.'**
  String titleRequiredKeepsPrevious(String title);

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @statusSection.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusSection;

  /// No description provided for @contextSection.
  ///
  /// In en, this message translates to:
  /// **'Context'**
  String get contextSection;

  /// No description provided for @energySection.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get energySection;

  /// No description provided for @timeEstimateSection.
  ///
  /// In en, this message translates to:
  /// **'Time estimate'**
  String get timeEstimateSection;

  /// No description provided for @waitingOnSection.
  ///
  /// In en, this message translates to:
  /// **'Waiting on'**
  String get waitingOnSection;

  /// No description provided for @waitingOnHint.
  ///
  /// In en, this message translates to:
  /// **'Who or what are you waiting for?'**
  String get waitingOnHint;

  /// No description provided for @projectSection.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get projectSection;

  /// No description provided for @datesSection.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get datesSection;

  /// No description provided for @dueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dueLabel;

  /// No description provided for @dueByLabel.
  ///
  /// In en, this message translates to:
  /// **'Due by'**
  String get dueByLabel;

  /// Next action deadline chip with a localized date.
  ///
  /// In en, this message translates to:
  /// **'Due by {date}'**
  String dueByDate(String date);

  /// No description provided for @deadlineBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The deadline must be on or after the start date.'**
  String get deadlineBeforeStart;

  /// No description provided for @deferUntilLabel.
  ///
  /// In en, this message translates to:
  /// **'Defer until'**
  String get deferUntilLabel;

  /// No description provided for @repeatSection.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatSection;

  /// No description provided for @recurrenceNeedsDeferHint.
  ///
  /// In en, this message translates to:
  /// **'Add a Defer date above to enable repeating — recurrence works by shifting that date forward.'**
  String get recurrenceNeedsDeferHint;

  /// No description provided for @recurrenceNeedsDueDateHint.
  ///
  /// In en, this message translates to:
  /// **'Add a Due or Defer date above to enable repeating — recurrence works by shifting that date forward.'**
  String get recurrenceNeedsDueDateHint;

  /// No description provided for @recurrenceExplanation.
  ///
  /// In en, this message translates to:
  /// **'When you complete this item, the next instance will appear with shifted dates.'**
  String get recurrenceExplanation;

  /// No description provided for @recurrenceNoDateNextActionError.
  ///
  /// In en, this message translates to:
  /// **'This repeats but has no Defer date, so completing it won\'t create a next occurrence. Add a Defer date above, or turn repeat Off.'**
  String get recurrenceNoDateNextActionError;

  /// No description provided for @recurrenceNoDateError.
  ///
  /// In en, this message translates to:
  /// **'This repeats but has no Due or Defer date, so completing it won\'t create a next occurrence. Add a date above, or turn repeat Off.'**
  String get recurrenceNoDateError;

  /// No description provided for @attachmentsSection.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachmentsSection;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get markComplete;

  /// Desktop item inspector foot button beside Mark complete: opens a menu that files the item on another list (Next actions, Waiting for, Someday / Maybe, Reference, Calendar, Inbox) or moves it to a project.
  ///
  /// In en, this message translates to:
  /// **'Move…'**
  String get inspectorMove;

  /// Row that folds an item's less-used fields (energy, time, area, priority, tags) out of sight; tap to show them.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get moreDetails;

  /// No description provided for @reopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopen;

  /// No description provided for @deleteItemConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete item?'**
  String get deleteItemConfirmTitle;

  /// No description provided for @deleteItemConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteItemConfirmBody;

  /// No description provided for @completeError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete this item.'**
  String get completeError;

  /// No description provided for @reopenError.
  ///
  /// In en, this message translates to:
  /// **'Could not reopen this item.'**
  String get reopenError;

  /// No description provided for @remindersBlockedWarning.
  ///
  /// In en, this message translates to:
  /// **'Reminders are blocked in system settings — this won\'t alert you.'**
  String get remindersBlockedWarning;

  /// No description provided for @remindersOffWarning.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off — this won\'t alert you.'**
  String get remindersOffWarning;

  /// No description provided for @preciseReminderOffWarning.
  ///
  /// In en, this message translates to:
  /// **'Precise reminder timing is off — short reminders may be delayed.'**
  String get preciseReminderOffWarning;

  /// No description provided for @allowExactAlarms.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get allowExactAlarms;

  /// No description provided for @noContextsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No contexts yet — add some in Settings.'**
  String get noContextsAvailable;

  /// No description provided for @noActiveProjects.
  ///
  /// In en, this message translates to:
  /// **'No active projects yet.'**
  String get noActiveProjects;

  /// No description provided for @attachmentPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get attachmentPhoto;

  /// No description provided for @attachmentCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get attachmentCamera;

  /// No description provided for @attachmentVoiceMemo.
  ///
  /// In en, this message translates to:
  /// **'Voice memo'**
  String get attachmentVoiceMemo;

  /// No description provided for @attachmentStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get attachmentStop;

  /// Tooltip on the button that removes an attachment.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Tooltip on the close button of the full-screen image viewer.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get imageViewerClose;

  /// Page position in the image viewer when an item has several photos, e.g. 2 / 3.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String imageViewerCounter(int current, int total);

  /// Accessibility label for the photo-count chip on an item card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} photo} other{{count} photos}}'**
  String attachmentPhotoCount(int count);

  /// Accessibility label for the audio-count chip on an item card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} voice memo} other{{count} voice memos}}'**
  String attachmentAudioCount(int count);

  /// Accessibility label for the file-count chip on an item card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} file} other{{count} files}}'**
  String attachmentFileCount(int count);

  /// No description provided for @areaOfFocus.
  ///
  /// In en, this message translates to:
  /// **'Area of focus'**
  String get areaOfFocus;

  /// No description provided for @useProjectArea.
  ///
  /// In en, this message translates to:
  /// **'Use project area'**
  String get useProjectArea;

  /// No description provided for @projectAreaName.
  ///
  /// In en, this message translates to:
  /// **'{name} (from project)'**
  String projectAreaName(String name);

  /// No description provided for @filterNoArea.
  ///
  /// In en, this message translates to:
  /// **'No area'**
  String get filterNoArea;

  /// No description provided for @filterAllAreas.
  ///
  /// In en, this message translates to:
  /// **'All areas'**
  String get filterAllAreas;

  /// No description provided for @areasUsage.
  ///
  /// In en, this message translates to:
  /// **'Assign areas in task and project details. Use the area filter in Next actions to switch between them.'**
  String get areasUsage;

  /// No description provided for @areasTitle.
  ///
  /// In en, this message translates to:
  /// **'Areas of focus'**
  String get areasTitle;

  /// No description provided for @newArea.
  ///
  /// In en, this message translates to:
  /// **'New area'**
  String get newArea;

  /// No description provided for @renameArea.
  ///
  /// In en, this message translates to:
  /// **'Rename area'**
  String get renameArea;

  /// No description provided for @areasEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create an area such as Home, School, or Personal to group tasks and projects.'**
  String get areasEmptyMessage;

  /// No description provided for @areaNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Health, Career, Family'**
  String get areaNameHint;

  /// No description provided for @deleteAreaConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteAreaConfirmTitle(String name);

  /// No description provided for @deleteAreaWarning.
  ///
  /// In en, this message translates to:
  /// **'Tasks and projects will be kept. Assignments to this area will be cleared.'**
  String get deleteAreaWarning;

  /// No description provided for @contextsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contexts'**
  String get contextsTitle;

  /// No description provided for @newContext.
  ///
  /// In en, this message translates to:
  /// **'New context'**
  String get newContext;

  /// No description provided for @editContext.
  ///
  /// In en, this message translates to:
  /// **'Edit context'**
  String get editContext;

  /// No description provided for @contextsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No contexts yet. Contexts tag actions with where or with what they can be done (@phone, @home, @errands).'**
  String get contextsEmptyMessage;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @iconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get iconLabel;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorLabel;

  /// No description provided for @deleteContextConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteContextConfirmTitle(String name);

  /// No description provided for @deleteContextWarning.
  ///
  /// In en, this message translates to:
  /// **'Items using this context will lose it.'**
  String get deleteContextWarning;

  /// Inline error in the context editor when the name matches another context, ignoring case, spaces and a leading @.
  ///
  /// In en, this message translates to:
  /// **'A context with this name already exists.'**
  String get contextNameTaken;

  /// No description provided for @calendarSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar sync'**
  String get calendarSyncTitle;

  /// No description provided for @calendarSyncIntro.
  ///
  /// In en, this message translates to:
  /// **'Mirror items with due dates to your system calendar, and pull events tagged \"#gtd\" back into your Trayzero inbox.'**
  String get calendarSyncIntro;

  /// No description provided for @enableCalendarSync.
  ///
  /// In en, this message translates to:
  /// **'Enable calendar sync'**
  String get enableCalendarSync;

  /// No description provided for @targetCalendar.
  ///
  /// In en, this message translates to:
  /// **'Target calendar'**
  String get targetCalendar;

  /// No description provided for @calendarAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Calendar access is denied. Grant it to choose a target calendar.'**
  String get calendarAccessDenied;

  /// No description provided for @grantCalendarAccess.
  ///
  /// In en, this message translates to:
  /// **'Grant calendar access'**
  String get grantCalendarAccess;

  /// No description provided for @noCalendarsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No calendars available yet. If you just granted access, give it a moment and retry. Also check that calendar sync is on for your account in the system Calendar/Accounts settings.'**
  String get noCalendarsAvailable;

  /// No description provided for @mirrorOutAction.
  ///
  /// In en, this message translates to:
  /// **'Mirror items → calendar'**
  String get mirrorOutAction;

  /// No description provided for @importInAction.
  ///
  /// In en, this message translates to:
  /// **'Import #gtd events → inbox'**
  String get importInAction;

  /// No description provided for @mirrorOutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Mirrored {written} items out'**
  String mirrorOutSuccess(int written);

  /// No description provided for @mirrorOutSuccessWithStale.
  ///
  /// In en, this message translates to:
  /// **'Mirrored {written} items out, removed {removed} stale'**
  String mirrorOutSuccessWithStale(int written, int removed);

  /// No description provided for @importInSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} calendar events'**
  String importInSuccess(int count);

  /// No description provided for @mirroringProgress.
  ///
  /// In en, this message translates to:
  /// **'Mirroring out…'**
  String get mirroringProgress;

  /// No description provided for @importingProgress.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get importingProgress;

  /// No description provided for @calendarSyncTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: type \"#gtd\" anywhere in a calendar event title and it will appear in your Trayzero inbox the next time you sync.'**
  String get calendarSyncTip;

  /// No description provided for @gtdDiagramTitle.
  ///
  /// In en, this message translates to:
  /// **'How GTD works'**
  String get gtdDiagramTitle;

  /// No description provided for @gtdDiagramSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Five steps to get every open loop out of your head and into a system you trust. Tap a highlighted list to jump there.'**
  String get gtdDiagramSubtitle;

  /// Desktop variant of gtdDiagramSubtitle (pointer wording).
  ///
  /// In en, this message translates to:
  /// **'Five steps to get every open loop out of your head and into a system you trust. Click a highlighted list to jump there.'**
  String get gtdDiagramSubtitleDesktop;

  /// No description provided for @gtdAttribution.
  ///
  /// In en, this message translates to:
  /// **'Method by David Allen · gettingthingsdone.com'**
  String get gtdAttribution;

  /// No description provided for @youAreHere.
  ///
  /// In en, this message translates to:
  /// **'You\'re here'**
  String get youAreHere;

  /// No description provided for @gtdStage1Body.
  ///
  /// In en, this message translates to:
  /// **'Throw anything that has your attention into the Inbox — tasks, ideas, worries. No filtering, no organizing yet.'**
  String get gtdStage1Body;

  /// No description provided for @captureHomeScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Home Screen capture'**
  String get captureHomeScreenTitle;

  /// No description provided for @captureAndroidWidgetHelp.
  ///
  /// In en, this message translates to:
  /// **'Add the Inbox widget to capture a thought and return to your Home Screen. To see item titles, choose Inbox list in the widget gallery.'**
  String get captureAndroidWidgetHelp;

  /// No description provided for @captureWidgetManual.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold your Home Screen, then choose Widgets → Trayzero → Trayzero Inbox.'**
  String get captureWidgetManual;

  /// No description provided for @captureAddWidget.
  ///
  /// In en, this message translates to:
  /// **'Add Inbox Widget'**
  String get captureAddWidget;

  /// No description provided for @captureIosWidgetHelp.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold your Home Screen, tap Edit → Add Widget, search for Trayzero, then choose Trayzero Inbox. To see item titles, choose Inbox list in the widget gallery.'**
  String get captureIosWidgetHelp;

  /// No description provided for @capturePinShortcutHelp.
  ///
  /// In en, this message translates to:
  /// **'For one-tap access, create a shortcut with Trayzero’s Add to Inbox action. Set Text to Ask Each Time, then choose Add to Home Screen from the shortcut’s menu.'**
  String get capturePinShortcutHelp;

  /// No description provided for @captureShortcutsHelp.
  ///
  /// In en, this message translates to:
  /// **'In Shortcuts, find Trayzero and run “Add to Inbox” to capture text without opening Trayzero.'**
  String get captureShortcutsHelp;

  /// No description provided for @captureOpenShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Open Shortcuts'**
  String get captureOpenShortcuts;

  /// No description provided for @gtdStage2Body.
  ///
  /// In en, this message translates to:
  /// **'Take one item at a time and decide what it is. The Process flow walks each item through this decision tree:'**
  String get gtdStage2Body;

  /// No description provided for @gtdStage3Body.
  ///
  /// In en, this message translates to:
  /// **'The outcome lands on the right list, so nothing lives in your head anymore.'**
  String get gtdStage3Body;

  /// No description provided for @gtdStage3Footnote.
  ///
  /// In en, this message translates to:
  /// **'Waiting / Calendar / Someday / Reference live under Review.'**
  String get gtdStage3Footnote;

  /// No description provided for @gtdStage4Body.
  ///
  /// In en, this message translates to:
  /// **'Review your lists regularly — especially the Weekly Review — so the system stays trustworthy.'**
  String get gtdStage4Body;

  /// No description provided for @gtdStage5Body.
  ///
  /// In en, this message translates to:
  /// **'Just do the work — pick actions by context, time, energy and priority, with a clear mind.'**
  String get gtdStage5Body;

  /// No description provided for @decisionNotActionableQ.
  ///
  /// In en, this message translates to:
  /// **'Not actionable?'**
  String get decisionNotActionableQ;

  /// No description provided for @decisionNotActionableA.
  ///
  /// In en, this message translates to:
  /// **'Trash, Someday/Maybe, or Reference'**
  String get decisionNotActionableA;

  /// No description provided for @decisionTwoMinQ.
  ///
  /// In en, this message translates to:
  /// **'Takes under 2 minutes?'**
  String get decisionTwoMinQ;

  /// No description provided for @decisionTwoMinA.
  ///
  /// In en, this message translates to:
  /// **'Do it right now'**
  String get decisionTwoMinA;

  /// No description provided for @decisionDelegateQ.
  ///
  /// In en, this message translates to:
  /// **'Someone else should do it?'**
  String get decisionDelegateQ;

  /// No description provided for @decisionDelegateA.
  ///
  /// In en, this message translates to:
  /// **'Delegate → Waiting for'**
  String get decisionDelegateA;

  /// No description provided for @decisionMultiStepQ.
  ///
  /// In en, this message translates to:
  /// **'Needs more than one step?'**
  String get decisionMultiStepQ;

  /// No description provided for @decisionMultiStepA.
  ///
  /// In en, this message translates to:
  /// **'Make it a Project'**
  String get decisionMultiStepA;

  /// No description provided for @decisionOtherwiseQ.
  ///
  /// In en, this message translates to:
  /// **'Otherwise'**
  String get decisionOtherwiseQ;

  /// No description provided for @decisionOtherwiseA.
  ///
  /// In en, this message translates to:
  /// **'Define the very next action'**
  String get decisionOtherwiseA;

  /// Settings section title for tips and supporter purchases.
  ///
  /// In en, this message translates to:
  /// **'Support Trayzero'**
  String get supportTitle;

  /// Intro paragraph in the Support section.
  ///
  /// In en, this message translates to:
  /// **'Trayzero is free, with every feature unlocked. If it helps you, you can chip in — it keeps the app independent and ad-free.'**
  String get supportIntro;

  /// Shown when the store offering cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Support options are unavailable right now.'**
  String get supportUnavailable;

  /// Header above the one-time tip options.
  ///
  /// In en, this message translates to:
  /// **'Leave a tip'**
  String get supportTipHeader;

  /// Label for the small consumable tip.
  ///
  /// In en, this message translates to:
  /// **'Small tip'**
  String get supportTipSmall;

  /// Label for the large consumable tip.
  ///
  /// In en, this message translates to:
  /// **'Large tip'**
  String get supportTipLarge;

  /// Title for the yearly supporter subscription.
  ///
  /// In en, this message translates to:
  /// **'Supporter — yearly'**
  String get supportSupporterYearly;

  /// Subtitle for yearly supporter; price is store-localized.
  ///
  /// In en, this message translates to:
  /// **'{price} / year · best value · supports development'**
  String supportSupporterYearlySubtitle(String price);

  /// Title for the monthly supporter subscription.
  ///
  /// In en, this message translates to:
  /// **'Supporter — monthly'**
  String get supportSupporterMonthly;

  /// Subtitle for monthly supporter; price is store-localized.
  ///
  /// In en, this message translates to:
  /// **'{price} / month · cancel anytime'**
  String supportSupporterMonthlySubtitle(String price);

  /// Progress while waiting for the native purchase sheet. Store is App Store or Google Play.
  ///
  /// In en, this message translates to:
  /// **'Opening {store}…'**
  String supportOpeningStore(String store);

  /// Progress while restoring store purchases.
  ///
  /// In en, this message translates to:
  /// **'Restoring purchases…'**
  String get supportRestoring;

  /// Title for the restore purchases row.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get supportRestore;

  /// Subtitle for restore row.
  ///
  /// In en, this message translates to:
  /// **'Already a supporter? Restore on this device.'**
  String get supportRestoreSubtitle;

  /// Auto-renewal disclosure shown under the supporter subscription rows.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions auto-renew until cancelled in Settings.'**
  String get supportAutoRenewNote;

  /// Row that opens the privacy policy web page.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyPolicy;

  /// Row that opens the Terms of Use (EULA) web page.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get legalTermsOfUse;

  /// Snackbar after a successful tip.
  ///
  /// In en, this message translates to:
  /// **'Thank you so much! 💙'**
  String get supportThanksTip;

  /// Snackbar after becoming a supporter.
  ///
  /// In en, this message translates to:
  /// **'You\'re a supporter now — thank you! 💙'**
  String get supportThanksSupporter;

  /// Snackbar after a restore that found a purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored. Welcome back! 💙'**
  String get supportRestored;

  /// Snackbar after a restore that found nothing.
  ///
  /// In en, this message translates to:
  /// **'No previous purchases found.'**
  String get supportRestoreNone;

  /// Supporter badge label for yearly subscribers.
  ///
  /// In en, this message translates to:
  /// **'Supporter · yearly'**
  String get supportBadgeYearly;

  /// Supporter badge label for monthly subscribers.
  ///
  /// In en, this message translates to:
  /// **'Supporter · monthly'**
  String get supportBadgeMonthly;

  /// Supporter badge label when plan is unknown.
  ///
  /// In en, this message translates to:
  /// **'Supporter'**
  String get supportBadgeGeneric;

  /// Subtitle under the supporter badge.
  ///
  /// In en, this message translates to:
  /// **'Thank you for keeping Trayzero independent.'**
  String get supportBadgeSubtitle;

  /// No description provided for @calendarLookupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your device calendars. Open your system Calendar app and check that your account is syncing, then return here and retry.'**
  String get calendarLookupFailed;

  /// No description provided for @calendarPermissionHelp.
  ///
  /// In en, this message translates to:
  /// **'If the permission prompt does not appear, open app settings and allow Calendar access, then return here.'**
  String get calendarPermissionHelp;

  /// No description provided for @calendarOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get calendarOpenSettings;

  /// No description provided for @calendarSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open app settings. Open your device Settings, find Trayzero, and allow Calendar access.'**
  String get calendarSettingsFailed;

  /// No description provided for @calendarSelectionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your previously selected calendar is no longer available. Choose a calendar to continue.'**
  String get calendarSelectionUnavailable;

  /// No description provided for @dockIconAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get dockIconAmber;

  /// No description provided for @dockIconSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get dockIconSystem;

  /// No description provided for @dockIcon.
  ///
  /// In en, this message translates to:
  /// **'Dock icon'**
  String get dockIcon;

  /// No description provided for @dockIconDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how Trayzero looks in the Dock while open. Your choice stays on this Mac through updates.'**
  String get dockIconDescription;

  /// No description provided for @finderIcon.
  ///
  /// In en, this message translates to:
  /// **'Use this icon in Finder and search'**
  String get finderIcon;

  /// No description provided for @finderIconInstructions.
  ///
  /// In en, this message translates to:
  /// **'Copy the icon and open Finder. With Trayzero selected, press ⌘I, click the small icon at the top left, then press ⌘V. You may need to repeat this after an update.'**
  String get finderIconInstructions;

  /// No description provided for @finderIconCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy the icon. Try again.'**
  String get finderIconCopyFailed;

  /// No description provided for @copyIconAndOpenFinder.
  ///
  /// In en, this message translates to:
  /// **'Copy icon and open Finder'**
  String get copyIconAndOpenFinder;

  /// No description provided for @appIcon.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get appIcon;

  /// No description provided for @appIconAndroidDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a Home screen icon independently of App color. Your launcher may take a moment to update or apply its own tint.'**
  String get appIconAndroidDescription;

  /// No description provided for @appIconDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose an icon independently of App color. Your device may apply its own tint. iOS shows a confirmation alert when the icon changes.'**
  String get appIconDescription;

  /// No description provided for @appIconChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the app icon. Try again while Trayzero is open.'**
  String get appIconChangeFailed;

  /// Desktop: Settings > Appearance group that sets the size of text and icons.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSizeLabel;

  /// Under Text size. The placeholders are shortcuts such as ⌘+ or Ctrl++.
  ///
  /// In en, this message translates to:
  /// **'Makes text and icons bigger or smaller on this computer. You can also press {bigger} and {smaller}.'**
  String textSizeDescription(String bigger, String smaller);

  /// Desktop: View menu item (⌘+), command palette action and button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Bigger text'**
  String get textSizeBigger;

  /// Desktop: View menu item (⌘−), command palette action and button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get textSizeSmaller;

  /// Desktop: View menu item (⌘0) and command palette action that returns to 100%.
  ///
  /// In en, this message translates to:
  /// **'Default text size'**
  String get textSizeDefault;

  /// Desktop: button beside the text size that returns it to 100%.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get textSizeReset;

  /// Never shown. Other words someone may type in the command palette to find the text size actions, comma separated.
  ///
  /// In en, this message translates to:
  /// **'zoom in, zoom out, enlarge, font size'**
  String get textSizeSearchTerms;

  /// No description provided for @appColor.
  ///
  /// In en, this message translates to:
  /// **'App color'**
  String get appColor;

  /// No description provided for @appColorDescription.
  ///
  /// In en, this message translates to:
  /// **'Works in light and dark mode. GTD list colors keep their meaning.'**
  String get appColorDescription;

  /// No description provided for @paletteAmber.
  ///
  /// In en, this message translates to:
  /// **'Trayzero amber — Default'**
  String get paletteAmber;

  /// No description provided for @paletteBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get paletteBlue;

  /// No description provided for @paletteCyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get paletteCyan;

  /// No description provided for @paletteTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get paletteTeal;

  /// No description provided for @paletteGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get paletteGreen;

  /// No description provided for @paletteViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get paletteViolet;

  /// No description provided for @paletteRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get paletteRose;

  /// No description provided for @appIconNotificationNote.
  ///
  /// In en, this message translates to:
  /// **'Android notification accents use your selected app icon color when reminders are scheduled. Existing notifications update when rescheduled. Some devices may display the original app icon.'**
  String get appIconNotificationNote;

  /// No description provided for @appearanceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your appearance. Your previous setting has been restored.'**
  String get appearanceSaveFailed;

  /// Calendar sync result when native event deletion failed and will be retried.
  ///
  /// In en, this message translates to:
  /// **'{count} calendar events still need cleanup. Sync again to retry.'**
  String mirrorOutPendingCleanup(int count);

  /// No description provided for @weeklyReviewResume.
  ///
  /// In en, this message translates to:
  /// **'Resume weekly review'**
  String get weeklyReviewResume;

  /// Button beside Resume on the weekly review card, and the confirm action: discard the unfinished review and begin again.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get weeklyReviewStartOver;

  /// Confirm dialog title before discarding an unfinished weekly review.
  ///
  /// In en, this message translates to:
  /// **'Start the weekly review over?'**
  String get weeklyReviewStartOverTitle;

  /// Confirm dialog body: the saved place is lost, but changes to items and projects stay.
  ///
  /// In en, this message translates to:
  /// **'Your place in this review will be cleared and you’ll begin again from the first step. Changes you’ve already made to items and projects are kept.'**
  String get weeklyReviewStartOverBody;

  /// No description provided for @weeklyReviewProgressSaved.
  ///
  /// In en, this message translates to:
  /// **'Your place is saved when you leave.'**
  String get weeklyReviewProgressSaved;

  /// No description provided for @weeklyReviewSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your progress. Please try again.'**
  String get weeklyReviewSaveError;

  /// No description provided for @weeklyReviewActionError.
  ///
  /// In en, this message translates to:
  /// **'Could not save this change. Please try again.'**
  String get weeklyReviewActionError;

  /// No description provided for @weeklyReviewListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review here.'**
  String get weeklyReviewListEmpty;

  /// No description provided for @weeklyReviewProjectAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting or scheduled work is moving this project forward.'**
  String get weeklyReviewProjectAwaiting;

  /// No description provided for @weeklyReviewProjectMoving.
  ///
  /// In en, this message translates to:
  /// **'Next action defined'**
  String get weeklyReviewProjectMoving;

  /// No description provided for @weeklyReviewOpenProject.
  ///
  /// In en, this message translates to:
  /// **'Open project'**
  String get weeklyReviewOpenProject;

  /// No description provided for @processTwoMinNo.
  ///
  /// In en, this message translates to:
  /// **'No — keep clarifying'**
  String get processTwoMinNo;

  /// No description provided for @twoMinRule.
  ///
  /// In en, this message translates to:
  /// **'The Two-Minute Rule: if it takes less time to do than to track, just do it.'**
  String get twoMinRule;

  /// No description provided for @delegateYes.
  ///
  /// In en, this message translates to:
  /// **'Yes — delegate & wait for them'**
  String get delegateYes;

  /// No description provided for @delegateNo.
  ///
  /// In en, this message translates to:
  /// **'No — it\'s on me'**
  String get delegateNo;

  /// No description provided for @singleStepQuestion.
  ///
  /// In en, this message translates to:
  /// **'Is this a single physical action?'**
  String get singleStepQuestion;

  /// No description provided for @singleStepYes.
  ///
  /// In en, this message translates to:
  /// **'Yes — single next action'**
  String get singleStepYes;

  /// No description provided for @singleStepProject.
  ///
  /// In en, this message translates to:
  /// **'No — this is a project'**
  String get singleStepProject;

  /// No description provided for @processCreateAndSetUpProject.
  ///
  /// In en, this message translates to:
  /// **'Create and set up project'**
  String get processCreateAndSetUpProject;

  /// No description provided for @processCreateProjectAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Create and continue'**
  String get processCreateProjectAndContinue;

  /// No description provided for @processBackToInbox.
  ///
  /// In en, this message translates to:
  /// **'Back to inbox processing'**
  String get processBackToInbox;

  /// No description provided for @projectOriginalCapture.
  ///
  /// In en, this message translates to:
  /// **'Original capture'**
  String get projectOriginalCapture;

  /// No description provided for @projectRule.
  ///
  /// In en, this message translates to:
  /// **'A project is any outcome that needs more than one action step and can finish within a year.'**
  String get projectRule;

  /// No description provided for @deferQuestion.
  ///
  /// In en, this message translates to:
  /// **'When can you do this?'**
  String get deferQuestion;

  /// No description provided for @deferAsap.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get deferAsap;

  /// No description provided for @deferCalendar.
  ///
  /// In en, this message translates to:
  /// **'On a specific day or time'**
  String get deferCalendar;

  /// No description provided for @deferChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Defer until a date'**
  String get deferChooseDate;

  /// No description provided for @processDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get processDetailsTitle;

  /// No description provided for @processFileNextAction.
  ///
  /// In en, this message translates to:
  /// **'File as next action'**
  String get processFileNextAction;

  /// No description provided for @processFileCalendar.
  ///
  /// In en, this message translates to:
  /// **'File to calendar'**
  String get processFileCalendar;

  /// Short duration label for a number of minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// Tightest duration in minutes, for desktop list columns and the Time filter, e.g. '15m'. Use the shortest common abbreviation in your language.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String minutesCompact(int minutes);

  /// Clarify detail summary with a date formatted in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'Deferred until {date}'**
  String deferredUntilSummary(String date);

  /// No description provided for @recurrenceDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get recurrenceDaily;

  /// No description provided for @recurrenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurrenceWeekly;

  /// No description provided for @recurrenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurrenceMonthly;

  /// No description provided for @recurrenceYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get recurrenceYearly;

  /// No description provided for @createProject.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createProject;

  /// No description provided for @projectPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to project'**
  String get projectPickerTitle;

  /// No description provided for @projectMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved to project.'**
  String get projectMoved;

  /// No description provided for @projectDetached.
  ///
  /// In en, this message translates to:
  /// **'Removed from project.'**
  String get projectDetached;

  /// No description provided for @noProject.
  ///
  /// In en, this message translates to:
  /// **'No project'**
  String get noProject;

  /// Validation for a repeat interval or occurrence count.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {minimum} to 999.'**
  String repeatNumberRangeError(int minimum);

  /// No description provided for @decreaseRepeatInterval.
  ///
  /// In en, this message translates to:
  /// **'Decrease repeat interval'**
  String get decreaseRepeatInterval;

  /// No description provided for @increaseRepeatInterval.
  ///
  /// In en, this message translates to:
  /// **'Increase repeat interval'**
  String get increaseRepeatInterval;

  /// No description provided for @decreaseRepeatCount.
  ///
  /// In en, this message translates to:
  /// **'Decrease repeat count'**
  String get decreaseRepeatCount;

  /// No description provided for @increaseRepeatCount.
  ///
  /// In en, this message translates to:
  /// **'Increase repeat count'**
  String get increaseRepeatCount;

  /// No description provided for @repeatOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat on'**
  String get repeatOn;

  /// No description provided for @repeatMonthlyOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get repeatMonthlyOn;

  /// No description provided for @repeatDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day of month'**
  String get repeatDayOfMonth;

  /// Chip: repeat monthly on this day of the month.
  ///
  /// In en, this message translates to:
  /// **'On day {day}'**
  String repeatOnDayNumber(int day);

  /// Chip: repeat monthly on every month’s last day.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get repeatLastDay;

  /// Under a monthly repeat: the first dates it falls on, already formatted and joined.
  ///
  /// In en, this message translates to:
  /// **'Dates: {dates}'**
  String repeatDatesPreview(String dates);

  /// No description provided for @repeatDayOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Day of week'**
  String get repeatDayOfWeek;

  /// No description provided for @repeatFirst.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get repeatFirst;

  /// No description provided for @repeatSecond.
  ///
  /// In en, this message translates to:
  /// **'Second'**
  String get repeatSecond;

  /// No description provided for @repeatThird.
  ///
  /// In en, this message translates to:
  /// **'Third'**
  String get repeatThird;

  /// No description provided for @repeatFourth.
  ///
  /// In en, this message translates to:
  /// **'Fourth'**
  String get repeatFourth;

  /// No description provided for @repeatFifth.
  ///
  /// In en, this message translates to:
  /// **'Fifth'**
  String get repeatFifth;

  /// No description provided for @repeatLast.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get repeatLast;

  /// No description provided for @repeatEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get repeatEnds;

  /// No description provided for @repeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNever;

  /// No description provided for @repeatOnDate.
  ///
  /// In en, this message translates to:
  /// **'On date'**
  String get repeatOnDate;

  /// No description provided for @repeatAfterCount.
  ///
  /// In en, this message translates to:
  /// **'After N times'**
  String get repeatAfterCount;

  /// No description provided for @weekdayListSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get weekdayListSeparator;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @reschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get reschedule;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @drop.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get drop;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{energy} energy'**
  String itemEnergyLabel(String energy);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'Waiting on {person}'**
  String waitingOnPerson(String person);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {days}d'**
  String dueOverdueDays(int days);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'Due today, {time}'**
  String dueTodayAt(String time);

  /// Desktop list row: the date column for a due date or scheduled day that is today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get itemRowToday;

  /// Desktop list row: the date column for a due date or scheduled day that is tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get itemRowTomorrow;

  /// Desktop Calendar list row: when a timed item is scheduled. day is 'Today', 'Tomorrow', a weekday or a short date; time is a clock time. Keep both placeholders.
  ///
  /// In en, this message translates to:
  /// **'{day} {time}'**
  String itemRowDayTime(String day, String time);

  /// Desktop Calendar list row: an item scheduled for a whole day. day is 'Today', 'Tomorrow', a weekday or a short date.
  ///
  /// In en, this message translates to:
  /// **'{day}, all day'**
  String itemRowAllDay(String day);

  /// Desktop list row menu: opens the project the item belongs to.
  ///
  /// In en, this message translates to:
  /// **'Open project'**
  String get itemRowOpenProject;

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'Select {title}'**
  String selectItem(String title);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'Mark {title} done'**
  String markItemDone(String title);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'Last on {date}'**
  String repeatLastOnDate(String date);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{After {count} occurrence} other{After {count} occurrences}}'**
  String repeatAfterOccurrences(int count);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{pattern} · until {date}'**
  String recurrenceUntilSummary(String pattern, String date);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{pattern} · {count} occurrence} other{{pattern} · {count} occurrences}}'**
  String recurrenceCountSummary(String pattern, int count);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{cadence} on {weekdays}'**
  String recurrenceOnWeekdays(String cadence, String weekdays);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{cadence} on the {ordinal, select, first{first} second{second} third{third} fourth{fourth} fifth{fifth} other{last}} {weekday}'**
  String recurrenceOnNthWeekday(String cadence, String ordinal, String weekday);

  /// Monthly repeat on every month’s last day; cadence is e.g. “Every month”.
  ///
  /// In en, this message translates to:
  /// **'{cadence} on the last day'**
  String recurrenceOnLastDay(String cadence);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String repeatEveryDays(int count);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every week} other{Every {count} weeks}}'**
  String repeatEveryWeeks(int count);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every month} other{Every {count} months}}'**
  String repeatEveryMonths(int count);

  /// Localized recurrence or item-card label; format dates and weekday names in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every year} other{Every {count} years}}'**
  String repeatEveryYears(int count);

  /// Save the current capture to the inbox and keep the sheet open for another item.
  ///
  /// In en, this message translates to:
  /// **'Add & continue'**
  String get captureAddContinue;

  /// Confirmation counts only Items saved during this capture sheet session, excluding the current unsaved draft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item added to inbox} other{{count} items added to inbox}}'**
  String captureAddedCount(int count);

  /// No description provided for @folderBackupChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose backup folder'**
  String get folderBackupChoose;

  /// No description provided for @folderBackupSaving.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get folderBackupSaving;

  /// No description provided for @folderBackupOff.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups are off.'**
  String get folderBackupOff;

  /// No description provided for @folderBackupNever.
  ///
  /// In en, this message translates to:
  /// **'No successful backup yet.'**
  String get folderBackupNever;

  /// No description provided for @folderBackupLastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String folderBackupLastSuccess(String date);

  /// No description provided for @folderBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed. Check folder access and free space, then try again.'**
  String get folderBackupFailed;

  /// No description provided for @folderBackupHistoryWarning.
  ///
  /// In en, this message translates to:
  /// **'Backup saved, but older backups could not be removed.'**
  String get folderBackupHistoryWarning;

  /// No description provided for @folderBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get folderBackupNow;

  /// Do tab segment: today's committed focus list.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get doViewToday;

  /// Do tab segment: all available next actions.
  ///
  /// In en, this message translates to:
  /// **'Next actions'**
  String get doViewNextActions;

  /// Card on Today inviting the daily plan.
  ///
  /// In en, this message translates to:
  /// **'Plan your day'**
  String get todayPlanCardTitle;

  /// Body of the plan-your-day card.
  ///
  /// In en, this message translates to:
  /// **'Pick what you’ll focus on today. It takes about two minutes.'**
  String get todayPlanCardBody;

  /// Button that opens the daily plan.
  ///
  /// In en, this message translates to:
  /// **'Plan today'**
  String get todayPlanAction;

  /// Line on the Today plan card: focused items left over from an earlier day need a keep-or-clear decision.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} from earlier needs a decision} other{{count} from earlier need a decision}}'**
  String todayCarryOverLine(int count);

  /// Heading of the focused items on Today.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get todayFocusHeader;

  /// Progress line: focused items completed today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} done today} other{{count} done today}}'**
  String todayDoneCount(int count);

  /// Spoken/accessible form of the total estimated time of today's open starred tasks. {duration} is e.g. '1 hour 57 minutes'. Shown visually as '≈ 1 h 57 min'.
  ///
  /// In en, this message translates to:
  /// **'Estimated: about {duration}'**
  String todayEstimateTotal(String duration);

  /// Part of the Today total line: open starred tasks that have no time estimate and are not counted in the total.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} without estimate} other{{count} without estimate}}'**
  String todayWithoutEstimate(int count);

  /// Compact duration of whole hours, e.g. '2 h'.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHoursShort(int hours);

  /// Compact duration, e.g. '1 h 57 min'.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutesShort(int hours, int minutes);

  /// Tightest duration of whole hours, for desktop list columns and the Time filter, e.g. '2h'.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String durationHoursCompact(int hours);

  /// Tightest hours-and-minutes duration, for desktop list columns, e.g. '1h 30m'.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationHoursMinutesCompact(int hours, int minutes);

  /// Spoken hours part of a duration, e.g. '1 hour'.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{{hours} hour} other{{hours} hours}}'**
  String durationHoursLong(int hours);

  /// Spoken minutes part of a duration, e.g. '57 minutes'.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{{minutes} minute} other{{minutes} minutes}}'**
  String durationMinutesLong(int minutes);

  /// Empty Today list title.
  ///
  /// In en, this message translates to:
  /// **'Nothing focused yet'**
  String get todayEmptyTitle;

  /// Empty Today list message.
  ///
  /// In en, this message translates to:
  /// **'Star next actions to commit to them today, or plan your day.'**
  String get todayEmptyMessage;

  /// Tooltip: star an item for Today.
  ///
  /// In en, this message translates to:
  /// **'Add to Today'**
  String get focusAddTooltip;

  /// Tooltip: unstar an item from Today.
  ///
  /// In en, this message translates to:
  /// **'Remove from Today'**
  String get focusRemoveTooltip;

  /// Screen-reader label for starring an item.
  ///
  /// In en, this message translates to:
  /// **'Add {title} to Today'**
  String focusAddItem(String title);

  /// Screen-reader label for unstarring an item.
  ///
  /// In en, this message translates to:
  /// **'Remove {title} from Today'**
  String focusRemoveItem(String title);

  /// Error when a Today focus change fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update Today. Try again.'**
  String get focusError;

  /// Intro text on the daily plan screen.
  ///
  /// In en, this message translates to:
  /// **'Star what you’ll commit to today. Keep it short — everything else stays on your lists.'**
  String get planTodayIntro;

  /// Plan section: items focused on an earlier day.
  ///
  /// In en, this message translates to:
  /// **'From earlier'**
  String get planSectionCarryOver;

  /// Explains what happens to carried-over items that are not kept.
  ///
  /// In en, this message translates to:
  /// **'Items you don’t keep go back to their lists when you start your day.'**
  String get planCarryOverHint;

  /// Keep every carried-over item for today.
  ///
  /// In en, this message translates to:
  /// **'Keep all'**
  String get planKeepAll;

  /// Plan section: calendar items due today or overdue.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get planSectionCalendar;

  /// Trailing label on a calendar item in the daily plan: it is on Today automatically.
  ///
  /// In en, this message translates to:
  /// **'On Today'**
  String get planOnToday;

  /// Plan section: waiting-for items whose follow-up date has arrived.
  ///
  /// In en, this message translates to:
  /// **'Waiting follow-ups'**
  String get planSectionWaiting;

  /// Plan section: deferred next actions that became available today.
  ///
  /// In en, this message translates to:
  /// **'Available from today'**
  String get planSectionAvailable;

  /// Daily plan with nothing to choose from.
  ///
  /// In en, this message translates to:
  /// **'Nothing to plan yet. Process your inbox to build your next actions.'**
  String get planEmpty;

  /// Count of items focused for today on the plan screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing focused yet} =1{{count} focused for today} other{{count} focused for today}}'**
  String planFocusedCount(int count);

  /// Finishes the daily plan.
  ///
  /// In en, this message translates to:
  /// **'Start my day'**
  String get planStartDay;

  /// Snackbar after finishing the daily plan.
  ///
  /// In en, this message translates to:
  /// **'Today is planned'**
  String get planDoneSnackbar;

  /// Snackbar: carried-over items not kept were returned to their lists.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Day planned · {count} item back on its list} other{Day planned · {count} items back on their lists}}'**
  String planClearedSnackbar(int count);

  /// Error when finishing the daily plan fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your plan. Try again.'**
  String get planSaveError;

  /// Capture helper (English UI): quick-capture syntax.
  ///
  /// In en, this message translates to:
  /// **'Tip: add @context, #project, +tag, or a date like “tomorrow” or “due fri”.'**
  String get captureTipDates;

  /// Capture helper (non-English UI): context and project shortcuts.
  ///
  /// In en, this message translates to:
  /// **'Tip: add @context, #project, or +tag.'**
  String get captureTipSigils;

  /// Chip: start (defer) date.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String startsOnDate(String date);

  /// Chip: due date recognized in capture.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOnDate(String date);

  /// Capture chip: recognized project.
  ///
  /// In en, this message translates to:
  /// **'Project: {name}'**
  String captureChipProject(String name);

  /// Delete action on a recognized capture chip: keep the words in the title.
  ///
  /// In en, this message translates to:
  /// **'Keep as text'**
  String get captureKeepAsText;

  /// Screen-reader label for the row of recognized capture details.
  ///
  /// In en, this message translates to:
  /// **'Recognized details'**
  String get captureRecognized;

  /// Process Inbox: keep the start date typed at capture.
  ///
  /// In en, this message translates to:
  /// **'Start on {date}'**
  String deferUseStartDate(String date);

  /// Weekly review: active project without action activity for N days.
  ///
  /// In en, this message translates to:
  /// **'No activity in {days}+ days'**
  String weeklyReviewProjectInactive(int days);

  /// Button: mark a project reviewed.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get weeklyReviewMarkReviewed;

  /// State after a project is marked reviewed this session.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get weeklyReviewReviewed;

  /// When the project was last reviewed.
  ///
  /// In en, this message translates to:
  /// **'Last reviewed {date}'**
  String weeklyReviewLastReviewed(String date);

  /// Project never marked reviewed.
  ///
  /// In en, this message translates to:
  /// **'Not reviewed yet'**
  String get weeklyReviewNeverReviewed;

  /// Desktop sidebar: the last Weekly Review was finished today.
  ///
  /// In en, this message translates to:
  /// **'Last finished today'**
  String get weeklyReviewLastFinishedToday;

  /// Desktop sidebar: the last Weekly Review was finished yesterday.
  ///
  /// In en, this message translates to:
  /// **'Last finished yesterday'**
  String get weeklyReviewLastFinishedYesterday;

  /// Desktop sidebar: days since the last Weekly Review was finished.
  ///
  /// In en, this message translates to:
  /// **'Last finished {days, plural, =1{{days} day} other{{days} days}} ago'**
  String weeklyReviewLastFinishedDaysAgo(int days);

  /// Projects reviewed so far in this weekly review.
  ///
  /// In en, this message translates to:
  /// **'Reviewed {done} of {total}'**
  String weeklyReviewReviewedProgress(int done, int total);

  /// Settings tile and screen title: import tasks from another to-do app.
  ///
  /// In en, this message translates to:
  /// **'Import from another app'**
  String get importFromApp;

  /// Source tile for plain text or TaskPaper lists.
  ///
  /// In en, this message translates to:
  /// **'Plain text / TaskPaper'**
  String get importSourcePlainText;

  /// How to export from Todoist. Menu names follow Todoist's English UI.
  ///
  /// In en, this message translates to:
  /// **'Project menu › Export as a template › CSV, or a backup ZIP from Settings › Backups.'**
  String get importHintTodoist;

  /// How to export from TickTick.
  ///
  /// In en, this message translates to:
  /// **'On the TickTick website: Settings › Account › Backup & Import › Generate Backup (CSV).'**
  String get importHintTickTick;

  /// How to export from Nirvana.
  ///
  /// In en, this message translates to:
  /// **'In the Nirvana web app, export your data as CSV or JSON.'**
  String get importHintNirvana;

  /// How to export from OmniFocus.
  ///
  /// In en, this message translates to:
  /// **'Select projects, then Edit › Copy as TaskPaper. Paste here or save as a file.'**
  String get importHintOmniFocus;

  /// How to bring tasks from Things or another text list.
  ///
  /// In en, this message translates to:
  /// **'Things: copy to-dos and paste here, one task per line. Basic text import only; Things database exports are not supported.'**
  String get importHintPlainText;

  /// Button: open the file picker.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get importChooseFile;

  /// Button: paste exported text instead of choosing a file.
  ///
  /// In en, this message translates to:
  /// **'Paste text'**
  String get importPasteText;

  /// Title of the paste dialog.
  ///
  /// In en, this message translates to:
  /// **'Paste tasks'**
  String get importPasteTitle;

  /// Hint in the paste text field.
  ///
  /// In en, this message translates to:
  /// **'One task per line. Indent tasks under a line ending in “:” to make a project.'**
  String get importPasteHint;

  /// Paste dialog button that shows the import preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get importPasteContinue;

  /// Preview reassurance that nothing is written yet.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been added yet.'**
  String get importPreviewNothingYet;

  /// Preview section: projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get importPreviewProjects;

  /// Badge: this project will be created.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get importProjectNew;

  /// Badge: actions go into a project the user already has.
  ///
  /// In en, this message translates to:
  /// **'Adds to existing'**
  String get importProjectExisting;

  /// Number of actions going into one project.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} action} other{{count} actions}}'**
  String importProjectActions(int count);

  /// Comma-separated names of contexts the import creates.
  ///
  /// In en, this message translates to:
  /// **'New: {names}'**
  String importContextsNew(String names);

  /// Comma-separated names of the user's existing contexts the import reuses.
  ///
  /// In en, this message translates to:
  /// **'Already yours: {names}'**
  String importContextsExisting(String names);

  /// Preview section listing what was skipped or changed.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get importGoodToKnow;

  /// Completed, dropped or cancelled tasks that are not imported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} completed or dropped task skipped} other{{count} completed or dropped tasks skipped}}'**
  String importWarnCompleted(int count);

  /// Open actions with a due date are placed in Calendar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} action with a due date goes to Calendar} other{{count} actions with a due date go to Calendar}}'**
  String importWarnCalendar(int count);

  /// Dates that could not be read are kept as text in notes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} date could not be read and is kept in notes} other{{count} dates could not be read and are kept in notes}}'**
  String importWarnDates(int count);

  /// Repeat rules that could not be mapped are kept in notes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} repeat rule is kept in notes} other{{count} repeat rules are kept in notes}}'**
  String importWarnRepeats(int count);

  /// Subtasks become separate actions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} subtask becomes a separate action} other{{count} subtasks become separate actions}}'**
  String importWarnSubtasks(int count);

  /// Section, heading or folder names kept in notes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} task notes its section or heading} other{{count} tasks note their section or heading}}'**
  String importWarnSections(int count);

  /// Priority, flag or assignee have no equivalent and are dropped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} task had a priority, flag or assignee that is not imported} other{{count} tasks had a priority, flag or assignee that is not imported}}'**
  String importWarnNotImported(int count);

  /// Rows without a title are skipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} row without a title skipped} other{{count} rows without a title skipped}}'**
  String importWarnUnreadable(int count);

  /// Projects that mixed sequential and parallel sections now run every section in order.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In {count} project that mixed sequential and parallel sections, every section now runs in order} other{In {count} projects that mixed sequential and parallel sections, every section now runs in order}}'**
  String importWarnSectionFlow(int count);

  /// Result after importing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} task added} other{{count} tasks added}}'**
  String importDoneTitle(int count);

  /// Card on an import source page that reopens the latest import from that source, where it can be reviewed or undone.
  ///
  /// In en, this message translates to:
  /// **'Last import'**
  String get importLastImport;

  /// No description provided for @importUndoConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo this import?'**
  String get importUndoConfirmTitle;

  /// No description provided for @importUndoHint.
  ///
  /// In en, this message translates to:
  /// **'Undo removes tasks that are still as imported. Tasks you’ve changed are kept.'**
  String get importUndoHint;

  /// No description provided for @importUndoKept.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Kept {count} task you changed.} other{Kept {count} tasks you changed.}}'**
  String importUndoKept(int count);

  /// Result explanation of Undo.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind? Undo removes exactly what this import added, and nothing else.'**
  String get importDoneBody;

  /// Shown on the import result when importing turned the action priorities setting on.
  ///
  /// In en, this message translates to:
  /// **'Action priorities are now on so the imported priorities show. Turn them off in More › Workflow.'**
  String get importPrioritiesTurnedOn;

  /// Button: remove everything the import added.
  ///
  /// In en, this message translates to:
  /// **'Undo import'**
  String get importUndo;

  /// Button: close the import screen.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get importFinish;

  /// Result after undoing an import.
  ///
  /// In en, this message translates to:
  /// **'Import undone'**
  String get importUndoneTitle;

  /// Explanation after undoing an import.
  ///
  /// In en, this message translates to:
  /// **'Everything this import added has been removed.'**
  String get importUndoneBody;

  /// No description provided for @importRemindersBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications to get reminders for your imported tasks.'**
  String get importRemindersBlockedBody;

  /// Some reminders could not be scheduled yet.
  ///
  /// In en, this message translates to:
  /// **'Some reminders could not be scheduled yet. They will be set the next time the app opens.'**
  String get importRemindersFailed;

  /// The chosen file is not an export of the selected app. {source} is the app name.
  ///
  /// In en, this message translates to:
  /// **'This does not look like a {source} export. Check the steps and try again.'**
  String importErrorUnrecognized(String source);

  /// The file has no open task.
  ///
  /// In en, this message translates to:
  /// **'No open tasks found to import.'**
  String get importErrorNoTasks;

  /// The file is binary, corrupt or too large.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be read. Choose a text, CSV or ZIP export.'**
  String get importErrorUnreadable;

  /// The Mindwtr JSON file cannot be parsed.
  ///
  /// In en, this message translates to:
  /// **'This Mindwtr file is damaged or incomplete. Export the backup again and try again.'**
  String get importErrorInvalidJson;

  /// The Mindwtr file is end-to-end encrypted.
  ///
  /// In en, this message translates to:
  /// **'This Mindwtr file is encrypted, so Trayzero cannot read it. In Mindwtr, choose Settings → Data → Export Backup (JSON) instead of using the sync file.'**
  String get importErrorEncrypted;

  /// Writing the import failed; nothing was added.
  ///
  /// In en, this message translates to:
  /// **'The import failed. Nothing was added.'**
  String get importErrorWrite;

  /// Undoing the import failed.
  ///
  /// In en, this message translates to:
  /// **'Could not undo the import. Try again.'**
  String get importErrorUndo;

  /// Settings row and screen title for managing tags and people (ADR 0010).
  ///
  /// In en, this message translates to:
  /// **'Tags & people'**
  String get tagsAndPeopleLabel;

  /// Empty state of the Tags & people screen.
  ///
  /// In en, this message translates to:
  /// **'Tags label items across lists. Mark a tag as a person to keep an agenda of things to discuss with them. Tip: type +tag when capturing.'**
  String get tagsEmptyMessage;

  /// Button/sheet title: create a tag.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get newTag;

  /// Sheet title: edit a tag.
  ///
  /// In en, this message translates to:
  /// **'Edit tag'**
  String get editTag;

  /// Switch: this tag is a person.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get tagPersonSwitch;

  /// Explains what marking a tag as a person does.
  ///
  /// In en, this message translates to:
  /// **'Keeps an agenda of things to discuss'**
  String get tagPersonSwitchHint;

  /// Number of open items carrying a tag.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No open items} =1{{count} open item} other{{count} open items}}'**
  String tagOpenItems(int count);

  /// Confirm deleting a tag.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteTagConfirmTitle(String name);

  /// Deleting a tag keeps the items.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No open item uses it.} =1{{count} open item uses it. It stays; only the tag is removed.} other{{count} open items use it. They stay; only the tag is removed.}}'**
  String deleteTagConfirmBody(int count);

  /// Dialog title when a rename collides with another tag.
  ///
  /// In en, this message translates to:
  /// **'Merge tags?'**
  String get tagMergeTitle;

  /// Rename collides: offer to merge source into the existing target.
  ///
  /// In en, this message translates to:
  /// **'“{target}” already exists. Merge “{source}” into it?'**
  String tagMergeBody(String source, String target);

  /// Button: merge tags.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get tagMergeAction;

  /// Chip/button: add a tag to an item.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// Tag picker search field hint.
  ///
  /// In en, this message translates to:
  /// **'Search or create a tag'**
  String get tagPickerHint;

  /// Picker row: create a tag with the typed name.
  ///
  /// In en, this message translates to:
  /// **'Create “{name}”'**
  String tagCreate(String name);

  /// Picker row: create a person tag with the typed name.
  ///
  /// In en, this message translates to:
  /// **'Create person “{name}”'**
  String tagCreatePerson(String name);

  /// Section header: tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsSection;

  /// Screen-reader label of a tag chip.
  ///
  /// In en, this message translates to:
  /// **'Tag: {name}'**
  String tagChipSemantics(String name);

  /// Screen-reader label of a person tag chip.
  ///
  /// In en, this message translates to:
  /// **'Person: {name}'**
  String personChipSemantics(String name);

  /// Tooltip: remove a tag from the item.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeTagTooltip(String name);

  /// Screen-reader label of the +N chip on a card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} more tag} other{{count} more tags}}'**
  String moreTags(int count);

  /// Do filter chip when no tag is selected.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get filterTag;

  /// Tag filter option: no tag constraint.
  ///
  /// In en, this message translates to:
  /// **'Any tag'**
  String get filterAnyTag;

  /// Review list: things to discuss per person (GTD Agendas).
  ///
  /// In en, this message translates to:
  /// **'Agendas'**
  String get agendasTitle;

  /// Agendas bucket subtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} person} other{{count} people}}'**
  String agendasPeopleCount(int count);

  /// Agenda screen: add a talking point.
  ///
  /// In en, this message translates to:
  /// **'Add something to discuss with {name}'**
  String agendaAddHint(String name);

  /// Button: add to the agenda.
  ///
  /// In en, this message translates to:
  /// **'Add to agenda'**
  String get agendaAddTooltip;

  /// Agenda screen empty state.
  ///
  /// In en, this message translates to:
  /// **'Nothing to discuss with {name} yet.'**
  String agendaEmpty(String name);

  /// Agenda screen for a deleted person.
  ///
  /// In en, this message translates to:
  /// **'This person no longer exists.'**
  String get agendaNotFound;

  /// Capture chip: a +word that creates a new tag.
  ///
  /// In en, this message translates to:
  /// **'New tag: {name}'**
  String captureChipNewTag(String name);

  /// How to export Google Tasks, and the list/completion mapping.
  ///
  /// In en, this message translates to:
  /// **'Google Takeout › select Tasks › export JSON. Unzip the download and choose Tasks.json. Lists stay in notes; completed tasks go to Done.'**
  String get importHintGoogleTasks;

  /// Non-blocking warning for previously committed identical import input on this device.
  ///
  /// In en, this message translates to:
  /// **'This exact input was imported before on this device. Importing again will add duplicate tasks. Cancel unless you want another copy.'**
  String get importDuplicateWarning;

  /// No description provided for @importHintThings.
  ///
  /// In en, this message translates to:
  /// **'Choose main.sqlite or a ZIP of an exported Things 3 database folder. iPhone/iPad: Settings › General › Diagnostics › Enter Code › 491348 › Send Things Database. Save to Files, unpack .aar, then compress the database folder to ZIP. On Mac, quit Things before copying its database. Recreate repeats and reminders after importing.'**
  String get importHintThings;

  /// No description provided for @importWarnDetailsInNotes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} task keeps additional details in notes} other{{count} tasks keep additional details in notes}}'**
  String importWarnDetailsInNotes(int count);

  /// No description provided for @importWarnThingsRecurrence.
  ///
  /// In en, this message translates to:
  /// **'Things repeat schedules are not imported. Recurring templates are skipped; recreate repeats for imported tasks.'**
  String get importWarnThingsRecurrence;

  /// No description provided for @importWarnSourceReminders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} source reminder setting is not imported} other{{count} source reminder settings are not imported}}'**
  String importWarnSourceReminders(int count);

  /// No description provided for @importAppleHint.
  ///
  /// In en, this message translates to:
  /// **'Choose reminder lists on this device. Only open reminders are imported.'**
  String get importAppleHint;

  /// No description provided for @importAppleChooseLists.
  ///
  /// In en, this message translates to:
  /// **'Choose lists'**
  String get importAppleChooseLists;

  /// No description provided for @importAppleReloadLists.
  ///
  /// In en, this message translates to:
  /// **'Reload lists'**
  String get importAppleReloadLists;

  /// No description provided for @importAppleNoLists.
  ///
  /// In en, this message translates to:
  /// **'No reminder lists are available on this device.'**
  String get importAppleNoLists;

  /// No description provided for @importAppleDenied.
  ///
  /// In en, this message translates to:
  /// **'Reminders access is off. Allow Trayzero to access Reminders in iOS Settings, then try again.'**
  String get importAppleDenied;

  /// No description provided for @importAppleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not read Apple Reminders. Try again.'**
  String get importAppleUnavailable;

  /// No description provided for @importAppleListsChanged.
  ///
  /// In en, this message translates to:
  /// **'A selected list is no longer available. Reload lists and select again.'**
  String get importAppleListsChanged;

  /// No description provided for @importAppleLimits.
  ///
  /// In en, this message translates to:
  /// **'Your Apple reminders stay unchanged. Apple tags, flags, attachments and subtask structure are not copied. Priorities and original alerts are not copied. Importing again can add duplicate tasks.'**
  String get importAppleLimits;

  /// No description provided for @importHintMicrosoftTodo.
  ///
  /// In en, this message translates to:
  /// **'Sign in to copy your lists and open tasks. Review before importing; importing again can create duplicates.'**
  String get importHintMicrosoftTodo;

  /// No description provided for @importMicrosoftUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Microsoft To Do import is unavailable in this build.'**
  String get importMicrosoftUnavailable;

  /// No description provided for @importMicrosoftSignInError.
  ///
  /// In en, this message translates to:
  /// **'Microsoft sign-in failed or expired. Please sign in again.'**
  String get importMicrosoftSignInError;

  /// No description provided for @importMicrosoftPermissionError.
  ///
  /// In en, this message translates to:
  /// **'Microsoft did not allow access to your tasks. Check account permissions or contact your organization.'**
  String get importMicrosoftPermissionError;

  /// No description provided for @importMicrosoftNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Could not read all Microsoft tasks. Nothing was imported. Check your connection and try again.'**
  String get importMicrosoftNetworkError;

  /// Tasks whose attachments, reminder settings or source statuses cannot be migrated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} task has attachments, reminder settings or a status that are not imported} other{{count} tasks have attachments, reminder settings or statuses that are not imported}}'**
  String importWarnSourceDetails(int count);

  /// No description provided for @moreGroupOrganize.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get moreGroupOrganize;

  /// No description provided for @moreGroupPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get moreGroupPreferences;

  /// No description provided for @skipDelegationTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip delegation in Clarify'**
  String get skipDelegationTitle;

  /// No description provided for @skipDelegationDescription.
  ///
  /// In en, this message translates to:
  /// **'Go straight to the single-action question after the two-minute step.'**
  String get skipDelegationDescription;

  /// No description provided for @todaySettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Today and daily planning'**
  String get todaySettingTitle;

  /// No description provided for @todaySettingDescription.
  ///
  /// In en, this message translates to:
  /// **'Adds a Today view to Do: star what you’ll focus on and plan each morning. Optional — GTD works without it.'**
  String get todaySettingDescription;

  /// No description provided for @moreGroupData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get moreGroupData;

  /// No description provided for @moreGroupWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get moreGroupWorkflow;

  /// No description provided for @moreRemindersSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All off} =1{{count} reminder on} other{{count} reminders on}}'**
  String moreRemindersSummary(int count);

  /// No description provided for @moreOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get moreOn;

  /// No description provided for @moreOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get moreOff;

  /// No description provided for @moreAppearanceSummary.
  ///
  /// In en, this message translates to:
  /// **'{theme} · {palette}'**
  String moreAppearanceSummary(String theme, String palette);

  /// No description provided for @moreRemindersBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders are blocked'**
  String get moreRemindersBlockedTitle;

  /// No description provided for @moreRemindersBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so reminders can\'t alert you.'**
  String get moreRemindersBlockedBody;

  /// No description provided for @moreBackupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup failed'**
  String get moreBackupFailedTitle;

  /// No description provided for @moreBackupFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup couldn\'t save. Check the folder and free space.'**
  String get moreBackupFailedBody;

  /// No description provided for @moreFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get moreFix;

  /// No description provided for @moreBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get moreBackupRestore;

  /// No description provided for @moreBackupSubtitleOff.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup is off'**
  String get moreBackupSubtitleOff;

  /// No description provided for @moreBackupSubtitleFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed'**
  String get moreBackupSubtitleFailed;

  /// No description provided for @moreImportSources.
  ///
  /// In en, this message translates to:
  /// **'Todoist, TickTick, OmniFocus and more'**
  String get moreImportSources;

  /// No description provided for @moreSupportTrailing.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get moreSupportTrailing;

  /// No description provided for @moreSupportTrailingSupporter.
  ///
  /// In en, this message translates to:
  /// **'Supporter'**
  String get moreSupportTrailingSupporter;

  /// No description provided for @moreAboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'About & privacy'**
  String get moreAboutPrivacy;

  /// No description provided for @moreHowGtdWorks.
  ///
  /// In en, this message translates to:
  /// **'How GTD works'**
  String get moreHowGtdWorks;

  /// No description provided for @moreNudgesGroup.
  ///
  /// In en, this message translates to:
  /// **'Nudges'**
  String get moreNudgesGroup;

  /// No description provided for @moreTimingGroup.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get moreTimingGroup;

  /// No description provided for @moreLeadOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get moreLeadOff;

  /// No description provided for @moreLead10.
  ///
  /// In en, this message translates to:
  /// **'10 minutes before'**
  String get moreLead10;

  /// No description provided for @moreLead30.
  ///
  /// In en, this message translates to:
  /// **'30 minutes before'**
  String get moreLead30;

  /// No description provided for @moreLead60.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get moreLead60;

  /// No description provided for @moreLead1440.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get moreLead1440;

  /// No description provided for @moreLeadOther.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before'**
  String moreLeadOther(int minutes);

  /// No description provided for @moreRestoredEntries.
  ///
  /// In en, this message translates to:
  /// **'Restored {count, plural, =1{{count} entry} other{{count} entries}}.'**
  String moreRestoredEntries(int count);

  /// No description provided for @moreBackupEmpty.
  ///
  /// In en, this message translates to:
  /// **'This backup has no entries to restore.'**
  String get moreBackupEmpty;

  /// No description provided for @moreCouldntOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open link'**
  String get moreCouldntOpenLink;

  /// No description provided for @moreVersionBuild.
  ///
  /// In en, this message translates to:
  /// **'{version} (build {build})'**
  String moreVersionBuild(String version, String build);

  /// No description provided for @supportBestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get supportBestValue;

  /// Intro above the list of import sources.
  ///
  /// In en, this message translates to:
  /// **'Pick where your tasks live now. You will see a preview before anything is added.'**
  String get importListIntro;

  /// Group label: sources read directly.
  ///
  /// In en, this message translates to:
  /// **'Connect directly'**
  String get importGroupDirect;

  /// Group label: sources imported from an export file.
  ///
  /// In en, this message translates to:
  /// **'From an export file'**
  String get importGroupFile;

  /// Group label: other sources such as plain text.
  ///
  /// In en, this message translates to:
  /// **'Anything else'**
  String get importGroupOther;

  /// Subtitle of the Google Tasks source row.
  ///
  /// In en, this message translates to:
  /// **'Takeout · ZIP, JSON'**
  String get importSubGoogleTasks;

  /// Subtitle of the Todoist source row.
  ///
  /// In en, this message translates to:
  /// **'CSV template or backup ZIP'**
  String get importSubTodoist;

  /// Subtitle of the Things 3 source row.
  ///
  /// In en, this message translates to:
  /// **'Database ZIP or main.sqlite'**
  String get importSubThings;

  /// Subtitle of the TickTick source row.
  ///
  /// In en, this message translates to:
  /// **'Backup CSV'**
  String get importSubTickTick;

  /// No description provided for @importMindwtrRepeatedRows.
  ///
  /// In en, this message translates to:
  /// **'Repeated rows skipped in this file: {count}.'**
  String importMindwtrRepeatedRows(int count);

  /// No description provided for @importMindwtrAlreadyImported.
  ///
  /// In en, this message translates to:
  /// **'Already imported: {count}. These tasks will be skipped.'**
  String importMindwtrAlreadyImported(int count);

  /// No description provided for @importMindwtrTotal.
  ///
  /// In en, this message translates to:
  /// **'{imported} of {total, plural, =1{{total} task} other{{total} tasks}} will import'**
  String importMindwtrTotal(int imported, int total);

  /// No description provided for @importArchivedTask.
  ///
  /// In en, this message translates to:
  /// **'“{title}” is archived and will be skipped.'**
  String importArchivedTask(String title);

  /// No description provided for @importArchivedTasks.
  ///
  /// In en, this message translates to:
  /// **'{count} archived tasks will be skipped'**
  String importArchivedTasks(int count);

  /// No description provided for @importCancelledTask.
  ///
  /// In en, this message translates to:
  /// **'“{title}” is cancelled and will be skipped.'**
  String importCancelledTask(String title);

  /// No description provided for @importCancelledTasks.
  ///
  /// In en, this message translates to:
  /// **'{count} cancelled tasks will be skipped'**
  String importCancelledTasks(int count);

  /// No description provided for @importOneTimeTask.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will import as a one-time task.'**
  String importOneTimeTask(String title);

  /// No description provided for @importOneTimeTasks.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks will import without repeats'**
  String importOneTimeTasks(int count);

  /// No description provided for @importStepMindwtr.
  ///
  /// In en, this message translates to:
  /// **'In Mindwtr, open Settings → Data → Export Backup (JSON). The CSV export also works.'**
  String get importStepMindwtr;

  /// No description provided for @importNoteMindwtr.
  ///
  /// In en, this message translates to:
  /// **'The first context becomes the task’s context. Additional contexts become tags.'**
  String get importNoteMindwtr;

  /// Subtitle of the Nirvana source row.
  ///
  /// In en, this message translates to:
  /// **'CSV or JSON export'**
  String get importSubNirvana;

  /// Subtitle of the OmniFocus source row.
  ///
  /// In en, this message translates to:
  /// **'TaskPaper file or paste'**
  String get importSubOmniFocus;

  /// Subtitle of the plain text source row.
  ///
  /// In en, this message translates to:
  /// **'Paste a list, one task per line'**
  String get importSubPlainText;

  /// Subtitle of the Apple Reminders source row.
  ///
  /// In en, this message translates to:
  /// **'Pick lists on this device'**
  String get importSubApple;

  /// Subtitle of the Microsoft To Do source row.
  ///
  /// In en, this message translates to:
  /// **'Lists and open tasks'**
  String get importSubMicrosoft;

  /// Chip on a source that is read on this device.
  ///
  /// In en, this message translates to:
  /// **'On device'**
  String get importChipOnDevice;

  /// Chip on a source that needs a sign-in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get importChipSignIn;

  /// Footer text before the Backup & restore link.
  ///
  /// In en, this message translates to:
  /// **'Restoring a Trayzero backup?'**
  String get importBackupFooter;

  /// Link to the Backup & restore screen.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get importBackupFooterLink;

  /// Things device toggle: iPhone or iPad.
  ///
  /// In en, this message translates to:
  /// **'iPhone / iPad'**
  String get importThingsDeviceIos;

  /// Things device toggle: Mac.
  ///
  /// In en, this message translates to:
  /// **'Mac'**
  String get importThingsDeviceMac;

  /// Tooltip of the copyable code chip.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get importCopyCode;

  /// Snackbar after copying a code.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get importCodeCopied;

  /// Primary button: connect to a sign-in source.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get importConnect;

  /// Google Tasks step 1.
  ///
  /// In en, this message translates to:
  /// **'Open Google Takeout and select only Tasks.'**
  String get importStepGoogleTasks1;

  /// Google Tasks step 2.
  ///
  /// In en, this message translates to:
  /// **'Export it, then download the ZIP when Google emails you.'**
  String get importStepGoogleTasks2;

  /// Google Tasks step 3.
  ///
  /// In en, this message translates to:
  /// **'Choose the ZIP below. No need to unzip it.'**
  String get importStepGoogleTasks3;

  /// Button under an import step; opens takeout.google.com.
  ///
  /// In en, this message translates to:
  /// **'Open Google Takeout'**
  String get importOpenTakeout;

  /// Shown when the browser could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the page. Go to {host} in your browser.'**
  String importOpenLinkFailed(String host);

  /// SplenDO row subtitle on the import list.
  ///
  /// In en, this message translates to:
  /// **'Through Google Tasks'**
  String get importSubSplendo;

  /// SplenDO step 1; the Google Tasks steps follow.
  ///
  /// In en, this message translates to:
  /// **'In SplenDO, turn on syncing with Google Tasks and let it finish.'**
  String get importStepSplendo1;

  /// SplenDO good-to-know note.
  ///
  /// In en, this message translates to:
  /// **'Times and repeats may not come across. Check those tasks after importing. Lists stay in notes; completed tasks go to Done.'**
  String get importNoteSplendo;

  /// Google Tasks good-to-know note.
  ///
  /// In en, this message translates to:
  /// **'Lists stay in notes; completed tasks go to Done.'**
  String get importNoteGoogleTasks;

  /// Todoist step 1.
  ///
  /// In en, this message translates to:
  /// **'Open a project menu and choose Export as a template (CSV).'**
  String get importStepTodoist1;

  /// Todoist step 2.
  ///
  /// In en, this message translates to:
  /// **'Or save a backup ZIP from Settings › Backups.'**
  String get importStepTodoist2;

  /// Todoist step 3.
  ///
  /// In en, this message translates to:
  /// **'Choose the file below.'**
  String get importStepTodoist3;

  /// TickTick step 1.
  ///
  /// In en, this message translates to:
  /// **'On the TickTick website, open Settings › Account.'**
  String get importStepTickTick1;

  /// TickTick step 2.
  ///
  /// In en, this message translates to:
  /// **'Open Backup & Import and tap Generate Backup (CSV).'**
  String get importStepTickTick2;

  /// TickTick step 3.
  ///
  /// In en, this message translates to:
  /// **'Choose the CSV below.'**
  String get importStepTickTick3;

  /// Nirvana step 1.
  ///
  /// In en, this message translates to:
  /// **'In the Nirvana web app, export your data as CSV or JSON.'**
  String get importStepNirvana1;

  /// Nirvana step 2.
  ///
  /// In en, this message translates to:
  /// **'Choose the file below.'**
  String get importStepNirvana2;

  /// OmniFocus step 1.
  ///
  /// In en, this message translates to:
  /// **'In OmniFocus, select your projects.'**
  String get importStepOmniFocus1;

  /// OmniFocus step 2.
  ///
  /// In en, this message translates to:
  /// **'Choose Edit › Copy as TaskPaper.'**
  String get importStepOmniFocus2;

  /// OmniFocus step 3.
  ///
  /// In en, this message translates to:
  /// **'Paste the text below, or save it as a file and choose it.'**
  String get importStepOmniFocus3;

  /// Plain text step 1.
  ///
  /// In en, this message translates to:
  /// **'Copy your tasks from any app, one task per line.'**
  String get importStepPlainText1;

  /// Plain text step 2.
  ///
  /// In en, this message translates to:
  /// **'Tap Paste text below and paste them.'**
  String get importStepPlainText2;

  /// Desktop variant of importStepPlainText2 (pointer wording).
  ///
  /// In en, this message translates to:
  /// **'Click Paste text below and paste them.'**
  String get importStepPlainText2Desktop;

  /// Plain text good-to-know note.
  ///
  /// In en, this message translates to:
  /// **'Basic text import only. Database exports from other apps are not supported.'**
  String get importNotePlainText;

  /// Apple Reminders step 1.
  ///
  /// In en, this message translates to:
  /// **'Tap Choose lists below.'**
  String get importStepApple1;

  /// Apple Reminders step 2.
  ///
  /// In en, this message translates to:
  /// **'Allow access to Reminders when asked.'**
  String get importStepApple2;

  /// Apple Reminders step 3.
  ///
  /// In en, this message translates to:
  /// **'Tick the lists you want to import.'**
  String get importStepApple3;

  /// Apple Reminders good-to-know note.
  ///
  /// In en, this message translates to:
  /// **'Only open reminders are imported. Your Apple reminders stay unchanged.'**
  String get importNoteApple;

  /// Microsoft To Do step 1.
  ///
  /// In en, this message translates to:
  /// **'Tap Connect and sign in to Microsoft.'**
  String get importStepMicrosoft1;

  /// Microsoft To Do step 2.
  ///
  /// In en, this message translates to:
  /// **'Trayzero copies your lists and open tasks.'**
  String get importStepMicrosoft2;

  /// Microsoft To Do step 3.
  ///
  /// In en, this message translates to:
  /// **'Review the preview before importing.'**
  String get importStepMicrosoft3;

  /// Microsoft To Do good-to-know note.
  ///
  /// In en, this message translates to:
  /// **'Importing again can create duplicates.'**
  String get importNoteMicrosoft;

  /// Things on iPhone/iPad step 1; code chip follows.
  ///
  /// In en, this message translates to:
  /// **'Open Settings › General › Diagnostics › Enter Code in Things, then enter:'**
  String get importStepThingsIos1;

  /// Things on iPhone/iPad step 2.
  ///
  /// In en, this message translates to:
  /// **'Tap Send Things Database and save it to Files.'**
  String get importStepThingsIos2;

  /// Things on iPhone/iPad step 3.
  ///
  /// In en, this message translates to:
  /// **'In Files, unpack the .aar, then compress the database folder to ZIP.'**
  String get importStepThingsIos3;

  /// Things on iPhone/iPad step 4.
  ///
  /// In en, this message translates to:
  /// **'Choose that ZIP below.'**
  String get importStepThingsIos4;

  /// Things on Mac step 1.
  ///
  /// In en, this message translates to:
  /// **'Quit Things on your Mac.'**
  String get importStepThingsMac1;

  /// Things on Mac step 2.
  ///
  /// In en, this message translates to:
  /// **'Copy Things Database.thingsdatabase from the Things folder, then compress the copy to ZIP.'**
  String get importStepThingsMac2;

  /// Things on Mac step 3.
  ///
  /// In en, this message translates to:
  /// **'Move the ZIP (or its main.sqlite) to this device and choose it below.'**
  String get importStepThingsMac3;

  /// Things good-to-know note.
  ///
  /// In en, this message translates to:
  /// **'Repeats and reminders don\'t carry over. Recreate them after importing.'**
  String get importNoteThings;

  /// App bar title of the import preview.
  ///
  /// In en, this message translates to:
  /// **'Review import'**
  String get importReviewTitle;

  /// Preview header: which app the import comes from.
  ///
  /// In en, this message translates to:
  /// **'From {source}'**
  String importFromSource(String source);

  /// Preview header: total tasks to import.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} task} other{{count} tasks}}'**
  String importTotalTasks(int count);

  /// Confirm button that writes the import, with the task count.
  ///
  /// In en, this message translates to:
  /// **'Import {count, plural, =1{{count} task} other{{count} tasks}}'**
  String importActionCount(int count);

  /// Collapsed card summary: how many items are new vs already the user's.
  ///
  /// In en, this message translates to:
  /// **'{newCount} new · {existingCount} existing'**
  String importNewExistingSummary(int newCount, int existingCount);

  /// Button expanding a truncated list to all items.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String importShowAll(int count);

  /// Title of the import preview checklist where the user ticks which tasks and projects to bring in.
  ///
  /// In en, this message translates to:
  /// **'Choose what to import'**
  String get importChooseTitle;

  /// Checklist summary when nothing is left out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} task ticked} other{All {count} tasks ticked}}'**
  String importChooseAllTicked(int count);

  /// Checklist summary: how many tasks the user unticked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} task left out} other{{count} tasks left out}}'**
  String importChooseLeftOut(int count);

  /// Button ticking every task in the import checklist.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get importSelectAll;

  /// Button unticking every task in the import checklist.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get importClearAll;

  /// Ticked tasks in one checklist group, e.g. 3 of 4.
  ///
  /// In en, this message translates to:
  /// **'{chosen} of {total}'**
  String importGroupCount(int chosen, int total);

  /// Import button when some tasks are unticked.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{Import {count} of {total} task} other{Import {count} of {total} tasks}}'**
  String importActionCountOf(int count, int total);

  /// Disabled import button when every task is unticked.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected'**
  String get importNothingChosen;

  /// Preview card title combining contexts and tags.
  ///
  /// In en, this message translates to:
  /// **'Contexts & tags'**
  String get importContextsAndTags;

  /// Collapsed Good to know summary: number of notes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} note} other{{count} notes}}'**
  String importNotesCount(int count);

  /// No description provided for @notificationStatusOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders on'**
  String get notificationStatusOnTitle;

  /// No description provided for @notificationStatusOnBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders will alert you on this device.'**
  String get notificationStatusOnBody;

  /// No description provided for @notificationStatusOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders off'**
  String get notificationStatusOffTitle;

  /// No description provided for @notificationStatusOffBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders are scheduled but won’t alert you until you allow notifications.'**
  String get notificationStatusOffBody;

  /// No description provided for @notificationStatusBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders blocked'**
  String get notificationStatusBlockedTitle;

  /// No description provided for @notificationStatusBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Trayzero in system settings. Reminders won’t alert you until you turn them back on there.'**
  String get notificationStatusBlockedBody;

  /// No description provided for @notificationActionEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationActionEnable;

  /// Short action on a calm banner that asks for notification permission (primer, then the OS prompt).
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notificationActionTurnOn;

  /// No description provided for @notificationActionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get notificationActionOpenSettings;

  /// No description provided for @notificationPrimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders?'**
  String get notificationPrimerTitle;

  /// No description provided for @notificationPrimerBody.
  ///
  /// In en, this message translates to:
  /// **'Trayzero reminds you about due dates and your weekly review by posting a notification on this device. Nothing is sent to a server — reminders are scheduled locally.\n\nYour device will now ask for permission to show notifications.'**
  String get notificationPrimerBody;

  /// No description provided for @notificationPrimerNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notificationPrimerNotNow;

  /// No description provided for @notificationPrimerContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get notificationPrimerContinue;

  /// No description provided for @notificationPromptFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the notification prompt.'**
  String get notificationPromptFailed;

  /// No description provided for @notificationAlreadyOn.
  ///
  /// In en, this message translates to:
  /// **'Reminders are already on.'**
  String get notificationAlreadyOn;

  /// No description provided for @notificationOpenedSettings.
  ///
  /// In en, this message translates to:
  /// **'Opened system settings — turn on Notifications for Trayzero.'**
  String get notificationOpenedSettings;

  /// No description provided for @notificationStayOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders stay off. You can enable them anytime in More → Reminders.'**
  String get notificationStayOff;

  /// No description provided for @notificationNowOn.
  ///
  /// In en, this message translates to:
  /// **'Reminders are on.'**
  String get notificationNowOn;

  /// No description provided for @notificationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for Trayzero.'**
  String get notificationBlocked;

  /// No description provided for @exactAlarmSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open exact alarm settings.'**
  String get exactAlarmSettingsFailed;

  /// No description provided for @exactAlarmAlreadyOn.
  ///
  /// In en, this message translates to:
  /// **'Precise reminder timing is already on.'**
  String get exactAlarmAlreadyOn;

  /// No description provided for @exactAlarmNowOn.
  ///
  /// In en, this message translates to:
  /// **'Precise reminder timing is on.'**
  String get exactAlarmNowOn;

  /// No description provided for @exactAlarmStaysOff.
  ///
  /// In en, this message translates to:
  /// **'Precise reminder timing stays off. Short reminders may be delayed.'**
  String get exactAlarmStaysOff;

  /// Snackbar after removing an attachment, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Attachment removed.'**
  String get attachmentRemoved;

  /// Dialog title when closing the capture sheet with unsaved text.
  ///
  /// In en, this message translates to:
  /// **'Discard this capture?'**
  String get discardCaptureTitle;

  /// Dialog body for discarding unsaved capture text.
  ///
  /// In en, this message translates to:
  /// **'What you typed will be lost.'**
  String get discardCaptureBody;

  /// Dialog button: go back to the capture sheet.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// Dialog button: throw away unsaved text.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// Snackbar after Process inbox files an item, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Filed.'**
  String get processFiledSnackbar;

  /// Shared error state title when a list or screen fails to load.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get errorLoadTitle;

  /// Shared error state body; reassures the user and suggests retrying.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe. Try again.'**
  String get errorLoadBody;

  /// Snackbar after text shared into the app was added to the Inbox.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added {count} item to Inbox} other{Added {count} items to Inbox}}'**
  String sharedAddedToInbox(int count);

  /// Title of the project filter bottom sheet in Search.
  ///
  /// In en, this message translates to:
  /// **'Filter by project'**
  String get filterByProject;

  /// Project status: active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get projectStatusActive;

  /// Project status: on hold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get projectStatusOnHold;

  /// Project status: someday/maybe.
  ///
  /// In en, this message translates to:
  /// **'Someday'**
  String get projectStatusSomeday;

  /// Project status: done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get projectStatusDone;

  /// Project status: dropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get projectStatusDropped;

  /// Project overflow menu item and dialog title for changing the project status.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get projectChangeStatus;

  /// Project overflow menu item: opens a sheet to send a one-way copy of the project as text through the system share sheet (ADR 0017).
  ///
  /// In en, this message translates to:
  /// **'Share a copy…'**
  String get projectShare;

  /// Heading of the sheet that shares a copy of a project as text.
  ///
  /// In en, this message translates to:
  /// **'Share a copy'**
  String get projectShareTitle;

  /// Share-a-copy sheet summary: number of open actions that will be included.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} open action} other{{count} open actions}}'**
  String projectShareActionCount(int count);

  /// Share-a-copy sheet summary: number of project sections that will be included.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} section} other{{count} sections}}'**
  String projectShareSectionCount(int count);

  /// Share-a-copy sheet switch: include the project outcome and action notes. On by default.
  ///
  /// In en, this message translates to:
  /// **'Include notes'**
  String get projectShareIncludeNotes;

  /// Share-a-copy sheet switch: include completed actions (marked done). Off by default.
  ///
  /// In en, this message translates to:
  /// **'Include completed'**
  String get projectShareIncludeCompleted;

  /// Share-a-copy sheet: explains that the recipient gets a copy and later edits do not sync.
  ///
  /// In en, this message translates to:
  /// **'Sends a copy. Later changes won\'t sync.'**
  String get projectShareCopyNote;

  /// Share-a-copy sheet primary button: opens the system share sheet with the project text.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get projectShareAction;

  /// Share-a-copy sheet secondary button: copies the project text to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get projectShareCopy;

  /// Last line of a project shared as text: a link that opens the list in Trayzero (ADR 0018). Keep the link placeholder at the end.
  ///
  /// In en, this message translates to:
  /// **'Open in Trayzero: {link}'**
  String projectShareOpenLink(String link);

  /// Snackbar after copying a project as text.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it into any message.'**
  String get projectShareCopied;

  /// Error shown in the share-a-copy sheet when the system share sheet could not open.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open sharing. Try Copy text instead.'**
  String get projectShareFailed;

  /// Import preview opened from text shared into the app that looks like a Trayzero project: explains the choice.
  ///
  /// In en, this message translates to:
  /// **'This shared text is a Trayzero project. Import it as a copy, or keep the text as one Inbox item.'**
  String get importSharedProjectNotice;

  /// Import preview button for shared project text: keep the shared text as a single Inbox item instead of importing it.
  ///
  /// In en, this message translates to:
  /// **'Add as 1 Inbox item'**
  String get importSharedAddToInbox;

  /// Project screen: banner body under the status name of a project that is on hold, someday, done or dropped; explains why its actions are missing from the Do tab.
  ///
  /// In en, this message translates to:
  /// **'Its actions are hidden from Do until the project is active again.'**
  String get projectInactiveBanner;

  /// Project screen: button on the inactive-status banner that sets the project back to Active.
  ///
  /// In en, this message translates to:
  /// **'Make active'**
  String get projectMakeActive;

  /// Snackbar after changing a project's status on its screen, with Undo. The status is the new ProjectStatus name.
  ///
  /// In en, this message translates to:
  /// **'{status, select, active{Project is active again} onHold{Project put on hold} someday{Project moved to Someday} done{Project marked done} dropped{Project dropped} other{Project status changed}}'**
  String projectStatusChanged(String status);

  /// No description provided for @projectModePhases.
  ///
  /// In en, this message translates to:
  /// **'Phases'**
  String get projectModePhases;

  /// No description provided for @projectPhaseProgress.
  ///
  /// In en, this message translates to:
  /// **'Phase {number} of {total}'**
  String projectPhaseProgress(int number, int total);

  /// No description provided for @projectPhasesHint.
  ///
  /// In en, this message translates to:
  /// **'Finish each section before the next starts. Unsectioned actions stay independent.'**
  String get projectPhasesHint;

  /// No description provided for @projectAllAtOnce.
  ///
  /// In en, this message translates to:
  /// **'All at once'**
  String get projectAllAtOnce;

  /// No description provided for @projectOneAtATime.
  ///
  /// In en, this message translates to:
  /// **'One at a time'**
  String get projectOneAtATime;

  /// Project screen: mode where every next action is available in Do at once.
  ///
  /// In en, this message translates to:
  /// **'Parallel'**
  String get projectModeParallel;

  /// Project screen: mode where only the first open step is available in Do.
  ///
  /// In en, this message translates to:
  /// **'Sequential'**
  String get projectModeSequential;

  /// Project screen: explains sequential mode while it is selected.
  ///
  /// In en, this message translates to:
  /// **'Only the first open step appears in Do. Drag to change the order.'**
  String get projectSequentialHint;

  /// Project screen: label on the current step of a sequential project.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get projectStepNext;

  /// Project screen and Weekly Review: label on a next action waiting behind an earlier step of a sequential project.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get projectStepQueued;

  /// Project screen: header of the ordered list of every open step of a sequential project.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get projectStepsSection;

  /// Project outline header: progress next to the bar, completed steps out of all steps.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String projectProgressDone(int done, int total);

  /// Project outline header: the project due date.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String projectDueOn(String date);

  /// Project outline: badge on a waiting-for step when nobody is named.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get projectStepWaiting;

  /// Project outline: asks for the first next action of a project that has none.
  ///
  /// In en, this message translates to:
  /// **'What is the very next physical step?'**
  String get projectNextActionPrompt;

  /// Project outline: hint on a reference item that is only a note, with no attachments.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get projectReferenceNote;

  /// Project screen overflow menu: adds a named section that groups the project's actions.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get projectAddSection;

  /// Project screen: title of the dialog that names a new section.
  ///
  /// In en, this message translates to:
  /// **'New section'**
  String get projectSectionNewTitle;

  /// Project section header menu: rename the section.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get projectSectionRename;

  /// Project screen: title of the dialog that renames a section.
  ///
  /// In en, this message translates to:
  /// **'Rename section'**
  String get projectSectionRenameTitle;

  /// Project screen: hint in the section name field.
  ///
  /// In en, this message translates to:
  /// **'Section name'**
  String get projectSectionNameHint;

  /// Project section header menu: move the section above the previous one.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get projectSectionMoveUp;

  /// Project section header menu: move the section below the next one.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get projectSectionMoveDown;

  /// Project section header menu: delete the section; its actions stay in the project.
  ///
  /// In en, this message translates to:
  /// **'Delete section'**
  String get projectSectionDelete;

  /// Snackbar after deleting a project section, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Section “{name}” deleted'**
  String projectSectionDeleted(String name);

  /// Tooltip of the add button on a project section header.
  ///
  /// In en, this message translates to:
  /// **'Add action to “{name}”'**
  String projectSectionAddAction(String name);

  /// Tooltip of the menu button on a project section header.
  ///
  /// In en, this message translates to:
  /// **'Section options'**
  String get projectSectionOptions;

  /// Project screen: explains sequential mode while the project has sections.
  ///
  /// In en, this message translates to:
  /// **'Each section shows its first open step in Do. Drag to change the order or the section.'**
  String get projectSequentialSectionsHint;

  /// Item editor: row that picks which section of the item's project it belongs to. Shown only when the project has sections.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get itemProjectSection;

  /// Item editor: the item is in none of its project's sections; also the picker option that removes it from its section.
  ///
  /// In en, this message translates to:
  /// **'No section'**
  String get itemProjectSectionNone;

  /// Tooltip on a project that is moving only through waiting/scheduled items.
  ///
  /// In en, this message translates to:
  /// **'Awaiting — in motion via waiting or scheduled items'**
  String get projectAwaitingTooltip;

  /// Tooltip on a project with no next action, waiting, or scheduled item.
  ///
  /// In en, this message translates to:
  /// **'Stalled — no next action, waiting, or scheduled item'**
  String get projectStalledTooltip;

  /// Banner on a stalled project detail screen.
  ///
  /// In en, this message translates to:
  /// **'Stalled — no next action, waiting, or scheduled item defined. Add a next action to get this moving.'**
  String get projectStalledBanner;

  /// Banner on a project detail screen that moves only through waiting/scheduled items.
  ///
  /// In en, this message translates to:
  /// **'This project is moving through waiting or scheduled items only. Consider adding a follow-up next action so it doesn\'t stall when those clear.'**
  String get projectAwaitingBanner;

  /// Project tile chip: number of next actions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} next action} other{{count} next actions}}'**
  String projectNextActionCount(int count);

  /// Project tile chip: number of waiting-for items.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} waiting} other{{count} waiting}}'**
  String projectWaitingCount(int count);

  /// Desktop Projects table: count of active projects, first part of the header summary.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String projectsActiveCount(int count);

  /// Desktop Projects page: accessibility label of the two-choice filter (All / No next action).
  ///
  /// In en, this message translates to:
  /// **'Filter projects'**
  String get projectsFilterLabel;

  /// Desktop Projects page filter: shows every project. The count follows it.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get projectsFilterAll;

  /// Desktop Projects page filter: shows only active projects without a next action. The count follows it.
  ///
  /// In en, this message translates to:
  /// **'No next action'**
  String get projectsFilterNoNextAction;

  /// Desktop Projects page: shown when the No next action filter is on and every active project has a next action or is waiting.
  ///
  /// In en, this message translates to:
  /// **'Every active project is moving'**
  String get projectsAllMovingTitle;

  /// Desktop Projects page: explains the empty filter result.
  ///
  /// In en, this message translates to:
  /// **'Each one has a next action or something it is waiting for.'**
  String get projectsAllMovingMessage;

  /// Desktop Projects page: button that turns the No next action filter off.
  ///
  /// In en, this message translates to:
  /// **'Show all projects'**
  String get projectsShowAll;

  /// Placeholder of the field in a project's row where its next action is written.
  ///
  /// In en, this message translates to:
  /// **'What\'s the next action?'**
  String get projectRowNextActionHint;

  /// Accessibility label of the blank and of the field for a project's next action.
  ///
  /// In en, this message translates to:
  /// **'Add next action to {project}'**
  String projectAddNextActionFor(String project);

  /// Desktop Projects row: 'Or' before the choices to move the project to Someday, put it on hold or mark it done.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get projectEditorOr;

  /// Desktop Projects row: puts the project on hold.
  ///
  /// In en, this message translates to:
  /// **'Put on hold'**
  String get projectPutOnHold;

  /// Desktop Projects row: marks the project done.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get projectMarkDone;

  /// Tooltip of the return key shown in the field: saves the action and opens the next project without one.
  ///
  /// In en, this message translates to:
  /// **'Save, then go to the next project without one'**
  String get projectNextActionSaveHint;

  /// Desktop Projects row: the project waits on items that name nobody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Waiting on {count} item} other{Waiting on {count} items}}'**
  String projectWaitingOnItems(int count);

  /// Desktop Projects row: the project's only movement is a step scheduled on the calendar.
  ///
  /// In en, this message translates to:
  /// **'A step is scheduled on the calendar'**
  String get projectScheduledStep;

  /// Desktop Projects table: how many more open next actions the project has besides the one shown.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String projectMoreSteps(int count);

  /// Desktop Projects table: the project has next actions but none has started yet (deferred).
  ///
  /// In en, this message translates to:
  /// **'Next action starts later'**
  String get projectNextActionLater;

  /// Do tab: shown when filters hide every next action.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} next action is hidden by your filters} other{{count} next actions are hidden by your filters}}'**
  String engageHiddenByFilters(int count);

  /// Desktop list status bar, after the shown count ("11 next actions · 2 hidden by filters"): how many next actions the filters hide.
  ///
  /// In en, this message translates to:
  /// **'{count} hidden by filters'**
  String statusBarHiddenByFilters(int count);

  /// Do tab: next actions hidden because they wait behind an earlier step of a sequential project.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} queued project step hidden} other{{count} queued project steps hidden}}'**
  String engageQueuedStepsHidden(int count);

  /// Snackbar after completing the current step of a sequential project; names the step that is now current.
  ///
  /// In en, this message translates to:
  /// **'Completed. Next up: {title}'**
  String completedNextUp(String title);

  /// Do tab: chip that clears all active filters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filterReset;

  /// Onboarding replay: shown under the sample-project switch when the user already has projects.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You already have {count} project.} other{You already have {count} projects.}}'**
  String onboardingSeedExisting(int count);

  /// Purchase error: billing not configured/available.
  ///
  /// In en, this message translates to:
  /// **'Purchases are not available right now.'**
  String get purchaseErrUnavailable;

  /// Purchase error: products could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load products. Check your connection and try again.'**
  String get purchaseErrProducts;

  /// Purchase error: the chosen product is unavailable.
  ///
  /// In en, this message translates to:
  /// **'That option is not available right now.'**
  String get purchaseErrOption;

  /// Purchase error: network problem.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your connection and try again.'**
  String get purchaseErrNetwork;

  /// Purchase error: purchases disabled on the device.
  ///
  /// In en, this message translates to:
  /// **'Purchases are not allowed on this device.'**
  String get purchaseErrNotAllowed;

  /// Purchase error: payment pending approval.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is pending approval.'**
  String get purchaseErrPending;

  /// Purchase error: product already owned.
  ///
  /// In en, this message translates to:
  /// **'You already own this — try Restore Purchases.'**
  String get purchaseErrAlreadyOwned;

  /// Purchase error: store service problem.
  ///
  /// In en, this message translates to:
  /// **'The store is having trouble. Please try again later.'**
  String get purchaseErrStore;

  /// Purchase error: generic.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the purchase. Please try again.'**
  String get purchaseErrUnknown;

  /// Backup import error: empty input.
  ///
  /// In en, this message translates to:
  /// **'The backup is empty — nothing to import.'**
  String get backupErrEmpty;

  /// Backup import error: not valid JSON.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t valid JSON. Make sure you selected a complete, unedited Trayzero backup file.'**
  String get backupErrInvalidJson;

  /// Backup import error: JSON is not a backup object.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Trayzero backup.'**
  String get backupErrNotBackup;

  /// Backup import error: backup made by a newer app version.
  ///
  /// In en, this message translates to:
  /// **'This backup was created by a newer version of the app. Update Trayzero, then try importing again.'**
  String get backupErrNewerVersion;

  /// Backup import error: file has none of the backup sections.
  ///
  /// In en, this message translates to:
  /// **'This file doesn\'t look like a Trayzero backup.'**
  String get backupErrUnrecognized;

  /// Backup import error: backup contains invalid data (technical detail is logged, not shown).
  ///
  /// In en, this message translates to:
  /// **'This backup contains invalid data and can\'t be imported.'**
  String get backupErrInvalidData;

  /// Backup restore: data restored but reminders could not be refreshed.
  ///
  /// In en, this message translates to:
  /// **'Your data was restored, but some reminders could not be refreshed. Retry the import to refresh them.'**
  String get backupErrReminders;

  /// Backup restore: generic failure (technical detail is logged, not shown).
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while restoring. Your existing data was not changed by this attempt.'**
  String get backupErrRestoreFailed;

  /// Backup preview: number of items.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item} other{{count} items}}'**
  String backupCountItems(int count);

  /// Backup preview: number of projects.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} project} other{{count} projects}}'**
  String backupCountProjects(int count);

  /// Backup preview: number of contexts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} context} other{{count} contexts}}'**
  String backupCountContexts(int count);

  /// Backup preview: number of areas.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} area} other{{count} areas}}'**
  String backupCountAreas(int count);

  /// Backup preview: number of attachments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} attachment} other{{count} attachments}}'**
  String backupCountAttachments(int count);

  /// Backup preview: number of reviews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} review} other{{count} reviews}}'**
  String backupCountReviews(int count);

  /// No description provided for @restoreFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup folder'**
  String get restoreFolderTitle;

  /// No description provided for @restoreFolderIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the folder where Trayzero saves backups, for example one kept by iCloud Drive, Google Drive or Syncthing. Restoring merges the backup into this device; it doesn\'t delete anything already here.'**
  String get restoreFolderIntro;

  /// No description provided for @restoreFolderChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose backup folder'**
  String get restoreFolderChoose;

  /// No description provided for @restoreFolderChange.
  ///
  /// In en, this message translates to:
  /// **'Choose a different folder'**
  String get restoreFolderChange;

  /// No description provided for @restoreFolderFrom.
  ///
  /// In en, this message translates to:
  /// **'Folder: {name}'**
  String restoreFolderFrom(String name);

  /// No description provided for @restoreFolderEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Trayzero backups found in this folder.'**
  String get restoreFolderEmpty;

  /// No description provided for @restoreFolderFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this folder. Check that it\'s still available, or choose it again.'**
  String get restoreFolderFailed;

  /// No description provided for @restoreFolderItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item} other{{count} items}}'**
  String restoreFolderItemCount(int count);

  /// No description provided for @restoreFolderUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read this file'**
  String get restoreFolderUnreadable;

  /// No description provided for @restoreFolderReading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get restoreFolderReading;

  /// No description provided for @onboardingRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore a Trayzero backup'**
  String get onboardingRestoreAction;

  /// No description provided for @folderBackupStale.
  ///
  /// In en, this message translates to:
  /// **'No fresh backup for {days, plural, =1{{days} day} other{{days} days}}.'**
  String folderBackupStale(int days);

  /// No description provided for @folderBackupRepairHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the folder again if backups have stopped working.'**
  String get folderBackupRepairHint;

  /// No description provided for @moreBackupSubtitleStale.
  ///
  /// In en, this message translates to:
  /// **'No fresh backup for {days, plural, =1{{days} day} other{{days} days}} · tap to repair'**
  String moreBackupSubtitleStale(int days);

  /// No description provided for @backupPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your tasks automatically'**
  String get backupPromptTitle;

  /// No description provided for @backupPromptBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve captured a lot. Pick a folder in your own cloud or sync app and Trayzero will keep the latest 10 backups there. It\'s backup, not sync.'**
  String get backupPromptBody;

  /// No description provided for @backupPromptAction.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get backupPromptAction;

  /// No description provided for @backupPromptDismiss.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get backupPromptDismiss;

  /// No description provided for @backupCardHealthy.
  ///
  /// In en, this message translates to:
  /// **'Backed up {date}'**
  String backupCardHealthy(String date);

  /// No description provided for @backupCardOffBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on to save a copy to a folder after every change.'**
  String get backupCardOffBody;

  /// No description provided for @backupCardTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get backupCardTurnOn;

  /// No description provided for @backupCardChooseAgain.
  ///
  /// In en, this message translates to:
  /// **'Choose folder again'**
  String get backupCardChooseAgain;

  /// No description provided for @backupCardTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get backupCardTryAgain;

  /// No description provided for @backupGroupBackUp.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupGroupBackUp;

  /// No description provided for @backupGroupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupGroupRestore;

  /// No description provided for @backupAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up automatically'**
  String get backupAutoTitle;

  /// No description provided for @backupAutoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'After each change'**
  String get backupAutoSubtitle;

  /// No description provided for @backupFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup folder'**
  String get backupFolderTitle;

  /// No description provided for @backupDesktopSave.
  ///
  /// In en, this message translates to:
  /// **'Save backup…'**
  String get backupDesktopSave;

  /// No description provided for @backupDesktopSaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Move your data with a backup file'**
  String get backupDesktopSaveSubtitle;

  /// No description provided for @backupDesktopOpen.
  ///
  /// In en, this message translates to:
  /// **'Open backup…'**
  String get backupDesktopOpen;

  /// No description provided for @backupDesktopFootnote.
  ///
  /// In en, this message translates to:
  /// **'To move your data, save a backup on one device and open it on the other.'**
  String get backupDesktopFootnote;

  /// No description provided for @backupDesktopReading.
  ///
  /// In en, this message translates to:
  /// **'Opening backup…'**
  String get backupDesktopReading;

  /// No description provided for @backupDesktopSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving backup…'**
  String get backupDesktopSaving;

  /// No description provided for @backupDesktopSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupDesktopSaved;

  /// No description provided for @backupDesktopOpenError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read the backup file. Check that it’s available and try again.'**
  String get backupDesktopOpenError;

  /// No description provided for @backupDesktopSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the backup file. Try again or choose another location.'**
  String get backupDesktopSaveError;

  /// Desktop: no backup file has been saved yet.
  ///
  /// In en, this message translates to:
  /// **'Never saved'**
  String get backupDesktopNeverSaved;

  /// No description provided for @backupDesktopLastSavedToday.
  ///
  /// In en, this message translates to:
  /// **'Last saved today'**
  String get backupDesktopLastSavedToday;

  /// No description provided for @backupDesktopLastSavedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Last saved yesterday'**
  String get backupDesktopLastSavedYesterday;

  /// No description provided for @backupDesktopLastSavedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Last saved {days, plural, =1{{days} day} other{{days} days}} ago'**
  String backupDesktopLastSavedDaysAgo(int days);

  /// No description provided for @backupDesktopPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Save a backup of your tasks'**
  String get backupDesktopPromptTitle;

  /// No description provided for @backupDesktopPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Your tasks are stored only on this computer. Save a backup file somewhere safe, such as a cloud folder or an external drive.'**
  String get backupDesktopPromptBody;

  /// No description provided for @backupDesktopPromptDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get backupDesktopPromptDismiss;

  /// No description provided for @backupExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export a copy'**
  String get backupExportTitle;

  /// No description provided for @backupExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share a backup file once'**
  String get backupExportSubtitle;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From your folder or a file'**
  String get backupRestoreRowSubtitle;

  /// No description provided for @backupRestoreSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Choose where your backup is. You\'ll see what\'s inside before anything changes.'**
  String get backupRestoreSheetBody;

  /// No description provided for @backupRestoreFromFolder.
  ///
  /// In en, this message translates to:
  /// **'From backup folder'**
  String get backupRestoreFromFolder;

  /// No description provided for @backupRestoreFromFolderHint.
  ///
  /// In en, this message translates to:
  /// **'Recommended — pick a saved backup'**
  String get backupRestoreFromFolderHint;

  /// No description provided for @backupRestoreFromFile.
  ///
  /// In en, this message translates to:
  /// **'From a file'**
  String get backupRestoreFromFile;

  /// No description provided for @backupRestoreFromFileHint.
  ///
  /// In en, this message translates to:
  /// **'A Trayzero backup (.json)'**
  String get backupRestoreFromFileHint;

  /// No description provided for @backupRestorePaste.
  ///
  /// In en, this message translates to:
  /// **'Paste backup text'**
  String get backupRestorePaste;

  /// No description provided for @backupFootnote.
  ///
  /// In en, this message translates to:
  /// **'Backup, not sync — your cloud or sync app carries the folder between devices.'**
  String get backupFootnote;

  /// No description provided for @backupCardJustNow.
  ///
  /// In en, this message translates to:
  /// **'Backed up just now'**
  String get backupCardJustNow;

  /// No description provided for @backupCardMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'Backed up {minutes, plural, =1{{minutes} minute} other{{minutes} minutes}} ago'**
  String backupCardMinutesAgo(int minutes);

  /// No description provided for @backupCardHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'Backed up {hours, plural, =1{{hours} hour} other{{hours} hours}} ago'**
  String backupCardHoursAgo(int hours);

  /// No description provided for @backupCardYesterday.
  ///
  /// In en, this message translates to:
  /// **'Backed up yesterday'**
  String get backupCardYesterday;

  /// No description provided for @backupHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get backupHowItWorks;

  /// No description provided for @backupHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How backup works'**
  String get backupHowTitle;

  /// No description provided for @backupHowSaves.
  ///
  /// In en, this message translates to:
  /// **'After you make changes, Trayzero saves a JSON copy of your data to the folder you choose, and keeps the latest 10 copies.'**
  String get backupHowSaves;

  /// No description provided for @backupHowSync.
  ///
  /// In en, this message translates to:
  /// **'Your cloud or sync app (for example iCloud Drive, Google Drive or Syncthing) carries that folder to your other devices. Trayzero itself never uploads or syncs anything.'**
  String get backupHowSync;

  /// No description provided for @backupHowMove.
  ///
  /// In en, this message translates to:
  /// **'To move to another device, choose Restore a backup, then From backup folder.'**
  String get backupHowMove;

  /// No description provided for @microphoneAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is off. Allow it in Settings to record a voice memo.'**
  String get microphoneAccessDenied;

  /// No description provided for @filterTimeEnergy.
  ///
  /// In en, this message translates to:
  /// **'Time & energy'**
  String get filterTimeEnergy;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @reorderHandle.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get reorderHandle;

  /// Snackbar after dragging an item in Today while Highest priority first was on; dragging turns that sort off so the manual order shows.
  ///
  /// In en, this message translates to:
  /// **'Highest priority first is off, so your order is kept.'**
  String get todayReorderPriorityOff;

  /// No description provided for @calendarConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar connection'**
  String get calendarConnectionTitle;

  /// No description provided for @calendarTogether.
  ///
  /// In en, this message translates to:
  /// **'Your plans, together.'**
  String get calendarTogether;

  /// No description provided for @calendarConnectionIntro.
  ///
  /// In en, this message translates to:
  /// **'See your Trayzero commitments alongside the rest of your day.'**
  String get calendarConnectionIntro;

  /// No description provided for @calendarConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect calendar'**
  String get calendarConnect;

  /// No description provided for @calendarScope.
  ///
  /// In en, this message translates to:
  /// **'Only scheduled items in Trayzero’s Calendar are published. Ordinary task deadlines stay in Trayzero.'**
  String get calendarScope;

  /// No description provided for @calendarAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic updates'**
  String get calendarAutomatic;

  /// No description provided for @calendarAutomaticHelp.
  ///
  /// In en, this message translates to:
  /// **'Updates while you use Trayzero and when you reopen it.'**
  String get calendarAutomaticHelp;

  /// No description provided for @calendarPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get calendarPaused;

  /// No description provided for @calendarConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get calendarConnected;

  /// No description provided for @calendarNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get calendarNeedsAttention;

  /// No description provided for @calendarPauseHelp.
  ///
  /// In en, this message translates to:
  /// **'Existing calendar events stay in place. Changes will wait until you resume updates or choose Update now.'**
  String get calendarPauseHelp;

  /// No description provided for @calendarLinkedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} linked events'**
  String calendarLinkedCount(int count);

  /// No description provided for @calendarLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {when}'**
  String calendarLastUpdated(String when);

  /// No description provided for @calendarChangesWaiting.
  ///
  /// In en, this message translates to:
  /// **'Changes waiting to update'**
  String get calendarChangesWaiting;

  /// No description provided for @calendarUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get calendarUpdateNow;

  /// No description provided for @calendarManage.
  ///
  /// In en, this message translates to:
  /// **'Manage connection'**
  String get calendarManage;

  /// No description provided for @calendarWorking.
  ///
  /// In en, this message translates to:
  /// **'Updating calendar connection…'**
  String get calendarWorking;

  /// No description provided for @calendarRestoreAccess.
  ///
  /// In en, this message translates to:
  /// **'Restore access'**
  String get calendarRestoreAccess;

  /// No description provided for @calendarUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Some changes could not be applied. Your last successful update is shown above. Try again to finish updating.'**
  String get calendarUpdateFailed;

  /// No description provided for @calendarRemovalPending.
  ///
  /// In en, this message translates to:
  /// **'Removal pending'**
  String get calendarRemovalPending;

  /// No description provided for @calendarRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} events could not be removed. Automatic updates are stopped. Retry removal, or disconnect and keep the remaining events.'**
  String calendarRemoveFailed(int count);

  /// No description provided for @calendarSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this change. Check the connection settings and try again.'**
  String get calendarSaveFailed;

  /// No description provided for @calendarNoWritable.
  ///
  /// In en, this message translates to:
  /// **'No writable calendars are available. Add a calendar in your device’s calendar settings, then try again.'**
  String get calendarNoWritable;

  /// No description provided for @calendarChangeDestination.
  ///
  /// In en, this message translates to:
  /// **'Change destination'**
  String get calendarChangeDestination;

  /// No description provided for @calendarChooseDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose your calendar'**
  String get calendarChooseDestination;

  /// No description provided for @calendarMoveHelp.
  ///
  /// In en, this message translates to:
  /// **'Linked events will move to the new calendar. Other calendar events stay where they are. Automatic updates keep your current setting.'**
  String get calendarMoveHelp;

  /// No description provided for @calendarSetupCount.
  ///
  /// In en, this message translates to:
  /// **'{count} scheduled items will be published. Previously linked events are reused where available.'**
  String calendarSetupCount(int count);

  /// No description provided for @calendarMoveEvents.
  ///
  /// In en, this message translates to:
  /// **'Move linked events'**
  String get calendarMoveEvents;

  /// No description provided for @calendarConnectAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Connect and add events'**
  String get calendarConnectAndAdd;

  /// No description provided for @calendarDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect calendar'**
  String get calendarDisconnect;

  /// No description provided for @calendarDisconnectQuestion.
  ///
  /// In en, this message translates to:
  /// **'Disconnect calendar?'**
  String get calendarDisconnectQuestion;

  /// No description provided for @calendarDisconnectHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose what happens to linked calendar events. Your Trayzero items and unrelated calendar events will remain.'**
  String get calendarDisconnectHelp;

  /// No description provided for @calendarKeepEvents.
  ///
  /// In en, this message translates to:
  /// **'Keep events in my calendar'**
  String get calendarKeepEvents;

  /// No description provided for @calendarKeepHelp.
  ///
  /// In en, this message translates to:
  /// **'Stop updates and leave events in place. Reconnecting can reuse these links.'**
  String get calendarKeepHelp;

  /// No description provided for @calendarRemoveEvents.
  ///
  /// In en, this message translates to:
  /// **'Remove {count} linked events'**
  String calendarRemoveEvents(int count);

  /// No description provided for @calendarRemoveHelp.
  ///
  /// In en, this message translates to:
  /// **'Remove only events linked to this connection. Failed removals remain available to retry.'**
  String get calendarRemoveHelp;

  /// No description provided for @calendarHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How linked events work'**
  String get calendarHowItWorks;

  /// No description provided for @calendarRules.
  ///
  /// In en, this message translates to:
  /// **'Trayzero publishes scheduled Calendar items to your chosen device calendar. Ordinary task deadlines are excluded.\n\nEdit linked titles, notes, times and recurrence in Trayzero. Updating can overwrite edits made in your calendar app. Events currently use a one-hour duration.\n\nCompleting, trashing or moving an item off Calendar removes its linked event on the next update. A recurring series advances to the next occurrence.\n\nPausing keeps events and their links. Disconnecting lets you keep or remove linked events. Trayzero items are never deleted by disconnecting.\n\nItems marked Just show up keep their event once they have taken place.'**
  String get calendarRules;

  /// No description provided for @calendarBringEvents.
  ///
  /// In en, this message translates to:
  /// **'Bring events into Trayzero'**
  String get calendarBringEvents;

  /// No description provided for @calendarImportCopies.
  ///
  /// In en, this message translates to:
  /// **'Choose events to copy into your Inbox or Calendar. Copies do not follow later changes to the original events. Originals stay unchanged.'**
  String get calendarImportCopies;

  /// No description provided for @calendarChooseEvents.
  ///
  /// In en, this message translates to:
  /// **'Choose events'**
  String get calendarChooseEvents;

  /// No description provided for @calendarImportSource.
  ///
  /// In en, this message translates to:
  /// **'Choose a source calendar'**
  String get calendarImportSource;

  /// No description provided for @calendarImportDestination.
  ///
  /// In en, this message translates to:
  /// **'Add selected events to'**
  String get calendarImportDestination;

  /// No description provided for @calendarAddSelected.
  ///
  /// In en, this message translates to:
  /// **'Add {count} events'**
  String calendarAddSelected(int count);

  /// No description provided for @calendarNoImportEvents.
  ///
  /// In en, this message translates to:
  /// **'No new events to import. Events already added or linked to Trayzero are excluded. The range is the past 7 days and the next year.'**
  String get calendarNoImportEvents;

  /// No description provided for @calendarImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import calendar events. Check calendar access and try again.'**
  String get calendarImportFailed;

  /// No description provided for @calendarDeviceHelp.
  ///
  /// In en, this message translates to:
  /// **'Uses your device’s calendar. No Trayzero account needed. A shared calendar may be visible to other people with access to it.'**
  String get calendarDeviceHelp;

  /// Daily plan metadata: date and optional time, formatted in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'Follow up {date}'**
  String planFollowUpOnDate(String date);

  /// Daily plan metadata: date and optional time, formatted in the selected app language.
  ///
  /// In en, this message translates to:
  /// **'Scheduled {date}'**
  String planScheduledOnDate(String date);

  /// No description provided for @rateTrayzero.
  ///
  /// In en, this message translates to:
  /// **'Rate Trayzero'**
  String get rateTrayzero;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get sendFeedback;

  /// Subject line of the feedback email.
  ///
  /// In en, this message translates to:
  /// **'Trayzero feedback'**
  String get feedbackEmailSubject;

  /// No description provided for @referenceBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse all'**
  String get referenceBrowse;

  /// No description provided for @referenceBrowseCount.
  ///
  /// In en, this message translates to:
  /// **'Browse all {count} references'**
  String referenceBrowseCount(int count);

  /// No description provided for @referenceNewSection.
  ///
  /// In en, this message translates to:
  /// **'New section'**
  String get referenceNewSection;

  /// No description provided for @referenceFile.
  ///
  /// In en, this message translates to:
  /// **'Choose section'**
  String get referenceFile;

  /// No description provided for @referenceSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get referenceSectionLabel;

  /// No description provided for @referenceAll.
  ///
  /// In en, this message translates to:
  /// **'All references'**
  String get referenceAll;

  /// No description provided for @referenceUnfiled.
  ///
  /// In en, this message translates to:
  /// **'Unfiled'**
  String get referenceUnfiled;

  /// No description provided for @referenceLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load references.'**
  String get referenceLoadError;

  /// No description provided for @backupReferenceSections.
  ///
  /// In en, this message translates to:
  /// **'Reference sections ({count})'**
  String backupReferenceSections(int count);

  /// Someday / Maybe sections (ADR 0025): the place of items in no section, in the move-to-section picker and the Review bucket.
  ///
  /// In en, this message translates to:
  /// **'No section'**
  String get somedayNoSection;

  /// Someday / Maybe: title of the section picker, and the tooltip of the selection bar's move button.
  ///
  /// In en, this message translates to:
  /// **'Move to section'**
  String get somedayMoveToSection;

  /// Someday / Maybe: menu item and batch action that open the section picker.
  ///
  /// In en, this message translates to:
  /// **'Move to section…'**
  String get somedayMoveToSectionAction;

  /// Review: button under the Someday / Maybe bucket's section rows that opens the whole list.
  ///
  /// In en, this message translates to:
  /// **'Open Someday / Maybe'**
  String get somedayOpenList;

  /// Review: Someday / Maybe bucket subtitle part after the item count, e.g. "12 items · 3 sections".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} section} other{{count} sections}}'**
  String somedaySectionCount(int count);

  /// Body of the dialog confirming removal of a Someday section.
  ///
  /// In en, this message translates to:
  /// **'Items that will move to No section: {count}.'**
  String somedayRemoveSectionBody(int count);

  /// Item editor: label of the Someday section field when the item's project has sections of its own.
  ///
  /// In en, this message translates to:
  /// **'Someday section'**
  String get somedaySectionLabel;

  /// No description provided for @backupSomedaySections.
  ///
  /// In en, this message translates to:
  /// **'Someday sections ({count})'**
  String backupSomedaySections(int count);

  /// No description provided for @prioritySection.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get prioritySection;

  /// No description provided for @actionPriorities.
  ///
  /// In en, this message translates to:
  /// **'Use action priorities'**
  String get actionPriorities;

  /// No description provided for @actionPrioritiesDescription.
  ///
  /// In en, this message translates to:
  /// **'Set priorities during Clarify and sort Next Actions by importance.'**
  String get actionPrioritiesDescription;

  /// No description provided for @highestPriorityFirst.
  ///
  /// In en, this message translates to:
  /// **'Highest priority first'**
  String get highestPriorityFirst;

  /// No description provided for @usualOrder.
  ///
  /// In en, this message translates to:
  /// **'Usual order'**
  String get usualOrder;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority: {level}'**
  String priorityLabel(String level);

  /// Title of the sheet shown after completing the last open step of an active project.
  ///
  /// In en, this message translates to:
  /// **'What’s next for {project}?'**
  String nextStepPromptTitle(String project);

  /// Explains the sheet: the completed item was the project's last next action, waiting-for or scheduled item.
  ///
  /// In en, this message translates to:
  /// **'That was the last open step in this project. Add the next action to keep it moving.'**
  String get nextStepPromptMessage;

  /// Sheet button that marks the whole project done.
  ///
  /// In en, this message translates to:
  /// **'Mark project complete'**
  String get nextStepPromptCompleteProject;

  /// Sheet button that closes it without changes; the project then shows as stalled in Review.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get nextStepPromptNotNow;

  /// No description provided for @projectAddReference.
  ///
  /// In en, this message translates to:
  /// **'Add reference'**
  String get projectAddReference;

  /// No description provided for @projectReferenceCount.
  ///
  /// In en, this message translates to:
  /// **'Reference ({count})'**
  String projectReferenceCount(int count);

  /// No description provided for @projectShowAllReferences.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} references'**
  String projectShowAllReferences(int count);

  /// No description provided for @projectShowFewerReferences.
  ///
  /// In en, this message translates to:
  /// **'Show fewer references'**
  String get projectShowFewerReferences;

  /// No description provided for @projectRemoveReference.
  ///
  /// In en, this message translates to:
  /// **'Remove from project'**
  String get projectRemoveReference;

  /// No description provided for @projectReferenceRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from project. Kept in Reference.'**
  String get projectReferenceRemoved;

  /// No description provided for @projectDeleteReference.
  ///
  /// In en, this message translates to:
  /// **'Delete reference'**
  String get projectDeleteReference;

  /// No description provided for @projectDeleteReferenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete reference?'**
  String get projectDeleteReferenceTitle;

  /// No description provided for @projectDeleteReferenceBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes the reference and all its attachments.'**
  String get projectDeleteReferenceBody;

  /// macOS Help menu item that opens the Trayzero website.
  ///
  /// In en, this message translates to:
  /// **'Trayzero Help'**
  String get trayzeroHelp;

  /// Switch on a Calendar item: it needs only attendance and completes itself once over (ADR 0016).
  ///
  /// In en, this message translates to:
  /// **'Just show up'**
  String get appointmentSwitch;

  /// No description provided for @appointmentSwitchHelp.
  ///
  /// In en, this message translates to:
  /// **'Done when it’s over'**
  String get appointmentSwitchHelp;

  /// Clarify, first step: a button under "Yes — there is something to do" that files the item to the Calendar as an appointment (done once it is over) after picking its date and time.
  ///
  /// In en, this message translates to:
  /// **'Appointment or event to attend'**
  String get clarifyAppointmentDoor;

  /// Desktop one-screen Clarify: the question beside the Appointment outcome in the actionable ladder.
  ///
  /// In en, this message translates to:
  /// **'Is it an appointment or event to attend?'**
  String get clarifyAppointmentQuestion;

  /// Desktop one-screen Clarify: the outcome that files the item to the Calendar as an appointment.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get clarifyAppointment;

  /// Chip after the Calendar length presets (15 min … 3 h) that asks for a custom number of minutes. Refers to another length.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get calendarLengthOther;

  /// No description provided for @calendarLengthOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Length in minutes'**
  String get calendarLengthOtherTitle;

  /// Shown under the minutes field when the number is out of range.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 to {max} minutes'**
  String calendarLengthOtherError(int max);

  /// Switch on a Calendar item: scheduled for a day with no time; stored as local midnight (ADR 0019).
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get allDaySwitch;

  /// No description provided for @allDaySwitchHelp.
  ///
  /// In en, this message translates to:
  /// **'For a day, not a time'**
  String get allDaySwitchHelp;

  /// Tooltip on the clear (x) button of a Calendar item's Scheduled date: removes the date and makes it a Next action (issue #18).
  ///
  /// In en, this message translates to:
  /// **'Unschedule'**
  String get unscheduleTooltip;

  /// Snackbar after a Calendar item's date was removed; offers Undo.
  ///
  /// In en, this message translates to:
  /// **'Unscheduled. Moved to Next actions.'**
  String get unscheduledSnackbar;

  /// Hint under a timed Calendar item's time estimate: it also sets the event length (ADR 0019).
  ///
  /// In en, this message translates to:
  /// **'Also sets how long it lasts. 1 hour when not set.'**
  String get calendarLengthHint;

  /// Weekly Review Calendar step: heading over Calendar items from the last seven days that are done.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days: anything to follow up?'**
  String get reviewCalendarLookBack;

  /// Weekly Review Calendar step: heading over open Calendar items and dated next actions due in the next two weeks, including overdue ones.
  ///
  /// In en, this message translates to:
  /// **'Open and coming up'**
  String get reviewCalendarAhead;

  /// Snack bar when a link to a list shared from Trayzero cannot be read (cut off, corrupted, or from a newer link format).
  ///
  /// In en, this message translates to:
  /// **'This shared list link is incomplete or needs a newer version of Trayzero.'**
  String get shareLinkBroken;

  /// Screen reader suffix on a date picker day that has Calendar items or deadlines (issue #12).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} thing scheduled or due} other{{count} things scheduled or due}}'**
  String datePickerDayItems(int count);

  /// Date picker: button under the selected day's first few Calendar items and deadlines that lists the rest; count is how many are hidden (issue #12).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show {count} more} other{Show {count} more}}'**
  String datePickerShowMore(int count);

  /// Date picker: the same button once every entry for the day is listed; collapses back to the first few.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get datePickerShowLess;

  /// Due date picker: the row under the calendar that adds an optional time to the chosen day.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get datePickerAddTime;

  /// Under 'Add a time' in the due date picker. 'One' is a time of day; {time} is when a due day without a time reminds, such as 9:00 AM.
  ///
  /// In en, this message translates to:
  /// **'Without one, you\'re reminded at {time}'**
  String datePickerNoTimeHelp(String time);

  /// Due date picker: tooltip of the × that removes the chosen time, leaving the day.
  ///
  /// In en, this message translates to:
  /// **'Remove time'**
  String get datePickerRemoveTime;

  /// Calm hint on a project just created from the inbox, in place of the Stalled warning.
  ///
  /// In en, this message translates to:
  /// **'Add the first next action. Each step can have its own Due by date.'**
  String get projectSetupFirstActionHint;

  /// Title of the device sync page and its row under More → Data.
  ///
  /// In en, this message translates to:
  /// **'Sync devices'**
  String get syncTitle;

  /// More hub: device sync is on and fine.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get syncRowOn;

  /// More hub: device sync has a problem.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get syncNeedsAttention;

  /// Device sync intro, before setup.
  ///
  /// In en, this message translates to:
  /// **'Keep Trayzero the same on your phone, tablet and computer. Changes travel through a folder you choose, such as one Syncthing keeps in step, encrypted so only your devices can read them. Nothing goes through Trayzero\'s servers.'**
  String get syncIntro;

  /// Text field label: how other devices list this one.
  ///
  /// In en, this message translates to:
  /// **'This device\'s name'**
  String get syncDeviceNameLabel;

  /// Button: pick the folder sync uses.
  ///
  /// In en, this message translates to:
  /// **'Choose sync folder'**
  String get syncChooseFolder;

  /// Help under the Choose sync folder button.
  ///
  /// In en, this message translates to:
  /// **'Pick an empty folder to start, or the folder your other devices already sync to.'**
  String get syncChooseFolderHelp;

  /// Dialog title: set up sync in an empty folder.
  ///
  /// In en, this message translates to:
  /// **'Start syncing here?'**
  String get syncCreateTitle;

  /// Dialog body. folder = folder name.
  ///
  /// In en, this message translates to:
  /// **'Trayzero will set up “{folder}” for syncing and add this device\'s lists to it. Add your other devices by choosing the same folder on them.'**
  String syncCreateBody(String folder);

  /// Dialog button: set up sync.
  ///
  /// In en, this message translates to:
  /// **'Start syncing'**
  String get syncCreateAction;

  /// Shown once after setting up sync.
  ///
  /// In en, this message translates to:
  /// **'Sync is on. Save your sync key somewhere safe: it lets a device join when no other is at hand.'**
  String get syncKeySavePrompt;

  /// Title of the page where this device asks to join.
  ///
  /// In en, this message translates to:
  /// **'Join your devices'**
  String get syncJoinTitle;

  /// Join page while waiting for another device.
  ///
  /// In en, this message translates to:
  /// **'Open Trayzero on one of your other devices and go to More → Sync devices. It will ask whether to let this device in.'**
  String get syncJoinWaiting;

  /// Join page: show the six-digit code.
  ///
  /// In en, this message translates to:
  /// **'Check that your other device shows this same code, then approve there.'**
  String get syncJoinCompareCode;

  /// Join page: the request was declined.
  ///
  /// In en, this message translates to:
  /// **'Your other device declined. You can try again.'**
  String get syncJoinDeclined;

  /// Join page: joined.
  ///
  /// In en, this message translates to:
  /// **'This device now syncs with your others.'**
  String get syncJoined;

  /// Button: join by typing the sync key.
  ///
  /// In en, this message translates to:
  /// **'Use a sync key instead'**
  String get syncJoinWithKey;

  /// Text field label for the sync key.
  ///
  /// In en, this message translates to:
  /// **'Sync key'**
  String get syncKeyFieldLabel;

  /// Error: the typed key does not parse.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a Trayzero sync key. Check for a typo.'**
  String get syncKeyInvalid;

  /// Error: the key belongs to another sync.
  ///
  /// In en, this message translates to:
  /// **'That key doesn\'t open the sync in this folder.'**
  String get syncKeyWrong;

  /// Button: join with the typed key.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get syncJoinAction;

  /// Error: the sync folder was written by a newer version.
  ///
  /// In en, this message translates to:
  /// **'Another device uses a newer Trayzero. Update Trayzero on this device first.'**
  String get syncNewerFormat;

  /// Status while a sync runs.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncSyncing;

  /// Status line. time = date and time.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String syncLastSynced(String time);

  /// Status before the first sync finishes.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNotYet;

  /// Desktop sidebar foot: the last sync finished less than a minute ago.
  ///
  /// In en, this message translates to:
  /// **'Synced just now'**
  String get syncSyncedJustNow;

  /// Desktop sidebar foot: when the last sync finished, short form.
  ///
  /// In en, this message translates to:
  /// **'Synced {minutes} min ago'**
  String syncSyncedMinutesAgo(int minutes);

  /// Desktop sidebar foot: when the last sync finished.
  ///
  /// In en, this message translates to:
  /// **'Synced {hours, plural, =1{{hours} hour} other{{hours} hours}} ago'**
  String syncSyncedHoursAgo(int hours);

  /// Desktop sidebar foot: sync has a problem; opens Sync devices.
  ///
  /// In en, this message translates to:
  /// **'Sync needs attention'**
  String get syncSidebarNeedsAttention;

  /// Desktop sidebar foot: another device has not synced for days. date = short day, e.g. Dec 9. Opens Sync devices.
  ///
  /// In en, this message translates to:
  /// **'{device} last synced {date}'**
  String syncSidebarDeviceLastSynced(String device, String date);

  /// Desktop sidebar foot: two or more other devices have not synced for days. Opens Sync devices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} device hasn\'t synced lately} other{{count} devices haven\'t synced lately}}'**
  String syncSidebarDevicesSilent(int count);

  /// Quiet note above the desktop Next actions list: device has not synced since date (short day, e.g. Dec 9).
  ///
  /// In en, this message translates to:
  /// **'Changes from {device} since {date} may be missing.'**
  String syncMissingChanges(String device, String date);

  /// Quiet note above the desktop Next actions list: two or more devices have not synced for days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Recent changes from {count} device may be missing.} other{Recent changes from {count} devices may be missing.}}'**
  String syncMissingChangesDevices(int count);

  /// Button: sync immediately.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// Label for the sync folder's name.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get syncFolderLabel;

  /// Button: point sync at its folder again.
  ///
  /// In en, this message translates to:
  /// **'Choose folder again'**
  String get syncChooseFolderAgain;

  /// Section heading: devices in the sync.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get syncDevices;

  /// Marks this device in the device list.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get syncThisDevice;

  /// Device list subtitle. time = date and time.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String syncLastSeen(String time);

  /// Card: another device asks to join. name = its name.
  ///
  /// In en, this message translates to:
  /// **'“{name}” wants to join'**
  String syncRequestTitle(String name);

  /// Button on the join request card.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get syncRequestReview;

  /// Approval page title.
  ///
  /// In en, this message translates to:
  /// **'Let “{name}” in?'**
  String syncApproveTitle(String name);

  /// Approval page while waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for “{name}” to show its code…'**
  String syncApproveWaiting(String name);

  /// Approval page: compare codes.
  ///
  /// In en, this message translates to:
  /// **'Approve only if “{name}” shows this same code.'**
  String syncApproveCompare(String name);

  /// Button: let the device join.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get syncApprove;

  /// Button: refuse the device.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get syncDecline;

  /// Approval page: answered elsewhere.
  ///
  /// In en, this message translates to:
  /// **'Another of your devices already answered.'**
  String get syncApproveElsewhere;

  /// Approval page: request withdrawn.
  ///
  /// In en, this message translates to:
  /// **'“{name}” stopped asking.'**
  String syncApproveWithdrawn(String name);

  /// Approval page: approved.
  ///
  /// In en, this message translates to:
  /// **'“{name}” can now sync.'**
  String syncApproved(String name);

  /// Row: show the sync key.
  ///
  /// In en, this message translates to:
  /// **'Show sync key'**
  String get syncShowKey;

  /// Sync key sheet.
  ///
  /// In en, this message translates to:
  /// **'With this key, a device can join even when no other device is at hand. Keep it private: anyone with it and the folder can read your lists.'**
  String get syncKeyExplain;

  /// Button: copy the sync key.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get syncCopyKey;

  /// Snack bar after copying the key.
  ///
  /// In en, this message translates to:
  /// **'Sync key copied'**
  String get syncKeyCopied;

  /// Row: leave sync.
  ///
  /// In en, this message translates to:
  /// **'Stop syncing on this device'**
  String get syncLeave;

  /// Leave confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Your lists stay on this device, and your other devices keep syncing without it. To sync again, join again.'**
  String get syncLeaveBody;

  /// Dialog button: leave sync.
  ///
  /// In en, this message translates to:
  /// **'Stop syncing'**
  String get syncLeaveAction;

  /// Notice after a cloned or restored device took a new id.
  ///
  /// In en, this message translates to:
  /// **'This device was restored from a copy, so it now syncs as a new device.'**
  String get syncReidentified;

  /// Sync issue.
  ///
  /// In en, this message translates to:
  /// **'Trayzero can\'t reach the sync folder. It may have moved, or access was removed.'**
  String get syncIssueLocation;

  /// Sync issue.
  ///
  /// In en, this message translates to:
  /// **'This device no longer has the sync key, for example after a restore. Stop syncing here, then join again.'**
  String get syncIssueMissingKey;

  /// Sync issue.
  ///
  /// In en, this message translates to:
  /// **'The folder now holds a different sync. Choose your sync folder again.'**
  String get syncIssueDifferentSpace;

  /// Sync issue.
  ///
  /// In en, this message translates to:
  /// **'A file in the sync folder can\'t be read yet. If your folder is still copying, this clears on its own.'**
  String get syncIssueDamaged;

  /// Sync issue.
  ///
  /// In en, this message translates to:
  /// **'The last sync didn\'t finish. Trayzero will try again.'**
  String get syncIssueFailed;

  /// Generic error for a sync action.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get syncActionFailed;

  /// Error: chose a folder of another sync when choosing again.
  ///
  /// In en, this message translates to:
  /// **'That folder holds a different sync.'**
  String get syncWrongFolder;

  /// Default device name.
  ///
  /// In en, this message translates to:
  /// **'Android phone'**
  String get syncDeviceNameAndroid;

  /// Default device name.
  ///
  /// In en, this message translates to:
  /// **'iPhone'**
  String get syncDeviceNameIos;

  /// Default device name.
  ///
  /// In en, this message translates to:
  /// **'Mac'**
  String get syncDeviceNameMac;

  /// Default device name.
  ///
  /// In en, this message translates to:
  /// **'Windows PC'**
  String get syncDeviceNameWindows;

  /// Default device name.
  ///
  /// In en, this message translates to:
  /// **'Linux computer'**
  String get syncDeviceNameLinux;

  /// Dialog title: rename this device in the sync list.
  ///
  /// In en, this message translates to:
  /// **'Rename this device'**
  String get syncRenameTitle;

  /// Sync key sheet: why a joining device can scan the code.
  ///
  /// In en, this message translates to:
  /// **'A device that is joining can scan this code instead of typing the key.'**
  String get syncKeyQrHint;

  /// Screen reader label for the QR code image; must not contain the key.
  ///
  /// In en, this message translates to:
  /// **'QR code of your sync key'**
  String get syncKeyQrLabel;

  /// Button: open the camera to scan a sync key QR code.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get syncScanKey;

  /// Title of the QR scanning screen.
  ///
  /// In en, this message translates to:
  /// **'Scan your sync key'**
  String get syncScanTitle;

  /// Instruction on the scanning screen.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code that “Show sync key” displays on a device that already syncs.'**
  String get syncScanHint;

  /// Error: the scanned QR code is not a sync key.
  ///
  /// In en, this message translates to:
  /// **'That QR code isn\'t a Trayzero sync key.'**
  String get syncScanNotKey;

  /// Error: camera permission was denied.
  ///
  /// In en, this message translates to:
  /// **'Trayzero needs camera access to scan the code. Allow it in your device\'s settings, or type the key instead.'**
  String get syncScanDenied;

  /// Error: no camera could be used.
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t available. Type the key instead.'**
  String get syncScanUnavailable;

  /// Button: leave the scanner and type the key.
  ///
  /// In en, this message translates to:
  /// **'Type the key instead'**
  String get syncScanType;

  /// Join screen: asks what happens to this device's existing data.
  ///
  /// In en, this message translates to:
  /// **'This device already has lists of its own. What should happen to them when it joins your other devices?'**
  String get syncJoinHasData;

  /// Join choice: merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get syncJoinMerge;

  /// Join choice help: merge.
  ///
  /// In en, this message translates to:
  /// **'Add what\'s here to your other devices\' lists. Where they already have the same item, their copy is kept. Items you made separately on each device stay separate. A backup is saved first.'**
  String get syncJoinMergeHelp;

  /// Join choice: replace this device's data.
  ///
  /// In en, this message translates to:
  /// **'Replace this device\'s data'**
  String get syncJoinReplace;

  /// Join choice help: replace.
  ///
  /// In en, this message translates to:
  /// **'Delete what is on this device and use your other devices\' lists instead. A backup is saved first.'**
  String get syncJoinReplaceHelp;

  /// Confirmation dialog title: replace data.
  ///
  /// In en, this message translates to:
  /// **'Replace this device\'s data?'**
  String get syncReplaceTitle;

  /// Confirmation dialog body: what replace deletes and keeps.
  ///
  /// In en, this message translates to:
  /// **'Everything in Trayzero on this device (items, projects, contexts, tags and attachments) will be deleted and replaced with the lists from your other devices. Settings, reminder preferences and calendar choices on this device stay.'**
  String get syncReplaceBody;

  /// Dialog line: backup goes to the automatic backup folder. folder = its name.
  ///
  /// In en, this message translates to:
  /// **'Before anything is deleted, Trayzero saves a backup of this device to your backup folder “{folder}”.'**
  String syncReplaceBackupFolder(String folder);

  /// Dialog line: backup via the share sheet (phones).
  ///
  /// In en, this message translates to:
  /// **'Before anything is deleted, Trayzero opens the share sheet so you can save a backup of this device somewhere safe. If you close it without saving, nothing is changed.'**
  String get syncReplaceBackupShare;

  /// Dialog line: backup via a save dialog (desktop).
  ///
  /// In en, this message translates to:
  /// **'Before anything is deleted, Trayzero asks where to save a backup of this device. If you cancel, nothing is changed.'**
  String get syncReplaceBackupFile;

  /// Confirm button: back up then replace (destructive).
  ///
  /// In en, this message translates to:
  /// **'Back up and replace'**
  String get syncReplaceAction;

  /// After replacing: backup is in the backup folder. folder = its name.
  ///
  /// In en, this message translates to:
  /// **'This device now has your other devices\' lists. Its earlier data is backed up in your backup folder “{folder}”. More → Backup & restore can bring it back.'**
  String syncReplacedInFolder(String folder);

  /// After replacing: person saved the backup themselves.
  ///
  /// In en, this message translates to:
  /// **'This device now has your other devices\' lists. Keep the backup you just saved: More → Backup & restore can bring the earlier data back.'**
  String get syncReplacedSaved;

  /// Error: the space has no data yet to replace with.
  ///
  /// In en, this message translates to:
  /// **'Your other devices haven\'t synced any lists yet, so there is nothing to replace this device\'s data with. Let one of them sync first, or choose Merge.'**
  String get syncReplaceNothing;

  /// Error: the space cannot be read whole yet.
  ///
  /// In en, this message translates to:
  /// **'Your other devices are still preparing their data. Nothing was changed. Try again in a few minutes.'**
  String get syncReplaceNotReady;

  /// Error: the backup was not saved so nothing changed.
  ///
  /// In en, this message translates to:
  /// **'The backup wasn\'t saved, so nothing was changed.'**
  String get syncReplaceNoBackup;

  /// Dialog title after sharing the safety backup: ask whether it was saved.
  ///
  /// In en, this message translates to:
  /// **'Is the backup saved?'**
  String get syncReplaceSavedTitle;

  /// Dialog body: the share sheet cannot confirm the backup was kept; replacing removes this device's data.
  ///
  /// In en, this message translates to:
  /// **'The share sheet cannot tell whether the file was kept. Replacing removes this device\'s data, so only continue if you saved the backup and can open it again.'**
  String get syncReplaceSavedBody;

  /// Button: the backup was not saved; go back without replacing.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get syncReplaceSavedNo;

  /// Button: confirm the backup is saved and continue replacing.
  ///
  /// In en, this message translates to:
  /// **'Yes, it\'s saved'**
  String get syncReplaceSavedYes;

  /// Error: something on this device was edited after the safety backup (before replacing, joining with Merge, or restoring), so nothing changed.
  ///
  /// In en, this message translates to:
  /// **'Something on this device was edited after the backup was made, so nothing was changed. Try again to make a new backup.'**
  String get syncReplaceChanged;

  /// Line before joining with Merge or restoring on a synced device: the safety backup goes to the automatic backup folder. folder = its name.
  ///
  /// In en, this message translates to:
  /// **'The backup goes to your backup folder “{folder}”.'**
  String syncSafetyBackupFolder(String folder);

  /// Line before joining with Merge or restoring on a synced device: the safety backup is saved through the share sheet (phones).
  ///
  /// In en, this message translates to:
  /// **'Trayzero opens the share sheet so you can save the backup somewhere safe. If you close it without saving, nothing is changed.'**
  String get syncSafetyBackupShare;

  /// Nearby join, after scanning a new pairing code: the backup saved for the previous code still covers this device, so no new one is asked for.
  ///
  /// In en, this message translates to:
  /// **'The backup you just saved is still up to date, so you don\'t need another.'**
  String get syncSafetyBackupStillGood;

  /// Line before joining with Merge or restoring on a synced device: the safety backup is saved through a save dialog (desktop).
  ///
  /// In en, this message translates to:
  /// **'Trayzero asks where to save the backup. If you cancel, nothing is changed.'**
  String get syncSafetyBackupFile;

  /// Dialog body after sharing a safety backup (joining with Merge, restoring on a synced device): the share sheet cannot confirm the file was kept.
  ///
  /// In en, this message translates to:
  /// **'The share sheet cannot tell whether the file was kept. Only continue if you saved the backup and can open it again.'**
  String get syncSafetyBackupSavedBody;

  /// After joining with Merge: how many items and projects only this device had, now also on the other devices. Not shown for 0.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item from this device was added to your other devices\' lists.} other{{count} items from this device were added to your other devices\' lists.}}'**
  String syncMergeAdded(int count);

  /// After joining with Merge: how many items and projects both sides had with a visible difference; this device now has the other devices' copy. Not shown for 0.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item here was different on your other devices, so it now has their copy.} other{{count} items here were different on your other devices, so they now have their copy.}}'**
  String syncMergeReplaced(int count);

  /// After joining with Merge: the backup made first is in the backup folder. folder = its name.
  ///
  /// In en, this message translates to:
  /// **'A backup from before joining is in your backup folder “{folder}”. More → Backup & restore can bring it back.'**
  String syncMergeBackupInFolder(String folder);

  /// After joining with Merge: the person saved the backup made first themselves.
  ///
  /// In en, this message translates to:
  /// **'Keep the backup you saved before joining: More → Backup & restore can bring it back.'**
  String get syncMergeBackupSaved;

  /// Restore confirmation, when this device syncs: the restore reaches every synced device and wins there; a safety backup is saved first.
  ///
  /// In en, this message translates to:
  /// **'Sync is on, so this restore reaches all your synced devices: the backup\'s version of each item replaces theirs. A backup of this device is saved first.'**
  String get syncRestoreAllDevices;

  /// No description provided for @syncSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'Keep your Trayzero lists in sync across devices. Choose how your devices will connect.'**
  String get syncSetupIntro;

  /// No description provided for @syncSharedFolder.
  ///
  /// In en, this message translates to:
  /// **'Shared folder'**
  String get syncSharedFolder;

  /// No description provided for @syncLanTitle.
  ///
  /// In en, this message translates to:
  /// **'Local device sync'**
  String get syncLanTitle;

  /// No description provided for @syncBluetoothFallback.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth fallback'**
  String get syncBluetoothFallback;

  /// No description provided for @syncBluetoothHostHelp.
  ///
  /// In en, this message translates to:
  /// **'Use Bluetooth when nearby devices can’t reach this Mac over Wi-Fi.'**
  String get syncBluetoothHostHelp;

  /// No description provided for @syncBluetoothHostFailed.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth and allow Trayzero in Mac System Settings, then try again.'**
  String get syncBluetoothHostFailed;

  /// No description provided for @syncBluetoothPermissionHelp.
  ///
  /// In en, this message translates to:
  /// **'Allow Bluetooth access for Trayzero to sync with your Mac, or connect both devices to the same Wi-Fi.'**
  String get syncBluetoothPermissionHelp;

  /// No description provided for @syncBluetoothOffHelp.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth on both devices or reconnect them to the same Wi-Fi.'**
  String get syncBluetoothOffHelp;

  /// No description provided for @syncBluetoothIdentityMismatch.
  ///
  /// In en, this message translates to:
  /// **'Trayzero couldn’t verify this Mac’s identity. Check that you’re connecting to the Mac you paired.'**
  String get syncBluetoothIdentityMismatch;

  /// No description provided for @syncBluetoothQrHelp.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi is unavailable. Keep the mobile device near this Mac with Bluetooth on.'**
  String get syncBluetoothQrHelp;

  /// No description provided for @syncBluetoothRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing over Bluetooth'**
  String get syncBluetoothRunning;

  /// No description provided for @syncBluetoothSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced over Bluetooth'**
  String get syncBluetoothSynced;

  /// No description provided for @syncLanHost.
  ///
  /// In en, this message translates to:
  /// **'Host sync on this Mac'**
  String get syncLanHost;

  /// No description provided for @syncLanHostHelp.
  ///
  /// In en, this message translates to:
  /// **'Pair a mobile device on the same Wi-Fi.'**
  String get syncLanHostHelp;

  /// No description provided for @syncLanScan.
  ///
  /// In en, this message translates to:
  /// **'Scan pairing QR code'**
  String get syncLanScan;

  /// No description provided for @syncLanScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the code shown by Trayzero on your Mac.'**
  String get syncLanScanHint;

  /// No description provided for @syncLanScanInvalid.
  ///
  /// In en, this message translates to:
  /// **'That QR code isn’t a Trayzero Wi-Fi pairing code.'**
  String get syncLanScanInvalid;

  /// No description provided for @syncLanCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access for Trayzero in system settings to scan the pairing code.'**
  String get syncLanCameraDenied;

  /// No description provided for @syncLanCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Trayzero couldn’t open your camera. Close other apps using it and try again.'**
  String get syncLanCameraUnavailable;

  /// No description provided for @syncLanPairDevice.
  ///
  /// In en, this message translates to:
  /// **'Pair a mobile device'**
  String get syncLanPairDevice;

  /// No description provided for @syncLanQrHint.
  ///
  /// In en, this message translates to:
  /// **'On iPhone or Android, open Sync devices in Trayzero and tap Connect to a Mac. On Android, you can also scan with your camera or WeChat.'**
  String get syncLanQrHint;

  /// No description provided for @syncLanQrLegacy.
  ///
  /// In en, this message translates to:
  /// **'Show code for older Trayzero versions'**
  String get syncLanQrLegacy;

  /// No description provided for @syncLanQrLegacyHint.
  ///
  /// In en, this message translates to:
  /// **'Open Sync devices in Trayzero and tap Connect to a Mac to scan this code.'**
  String get syncLanQrLegacyHint;

  /// No description provided for @syncLanQrLabel.
  ///
  /// In en, this message translates to:
  /// **'Trayzero device pairing QR code'**
  String get syncLanQrLabel;

  /// No description provided for @syncLanNewCode.
  ///
  /// In en, this message translates to:
  /// **'Refresh code'**
  String get syncLanNewCode;

  /// No description provided for @syncLanJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync your lists together?'**
  String get syncLanJoinTitle;

  /// No description provided for @syncLanJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Check that your Mac is awake with Trayzero open and both devices are on the same Wi-Fi, then scan a fresh code.'**
  String get syncLanJoinFailed;

  /// No description provided for @syncLanHostStatus.
  ///
  /// In en, this message translates to:
  /// **'Keep this Mac awake and Trayzero open when your devices sync.'**
  String get syncLanHostStatus;

  /// No description provided for @syncLanHostUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t start Wi-Fi sync on this Mac. Check its network connection and allow local network access for Trayzero in System Settings.'**
  String get syncLanHostUnavailable;

  /// No description provided for @syncLanAccessRevoked.
  ///
  /// In en, this message translates to:
  /// **'This device no longer has access to the Mac. Pair it again to resume syncing.'**
  String get syncLanAccessRevoked;

  /// No description provided for @syncLanRetryWifi.
  ///
  /// In en, this message translates to:
  /// **'Retry Wi-Fi'**
  String get syncLanRetryWifi;

  /// No description provided for @syncLanReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect with a QR code'**
  String get syncLanReconnect;

  /// No description provided for @syncLanReconnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reconnect. Use a fresh pairing code from the Mac you originally paired and check that both devices are on the same Wi-Fi.'**
  String get syncLanReconnectFailed;

  /// No description provided for @syncLanNoPeers.
  ///
  /// In en, this message translates to:
  /// **'No mobile devices paired yet'**
  String get syncLanNoPeers;

  /// Action and confirmation title for removing a Wi-Fi sync peer.
  ///
  /// In en, this message translates to:
  /// **'Remove “{device}”'**
  String syncLanRemove(String device);

  /// No description provided for @syncLanRemoveHelp.
  ///
  /// In en, this message translates to:
  /// **'This device will lose access to this Mac’s Wi-Fi sync. It keeps the lists it already has.'**
  String get syncLanRemoveHelp;

  /// No description provided for @syncLanStopHostingHelp.
  ///
  /// In en, this message translates to:
  /// **'mobile devices will stop syncing with this Mac. Each device keeps the lists it already has.'**
  String get syncLanStopHostingHelp;

  /// No description provided for @syncLanDevicesHeading.
  ///
  /// In en, this message translates to:
  /// **'Sync with your mobile devices'**
  String get syncLanDevicesHeading;

  /// No description provided for @syncLanMacHeading.
  ///
  /// In en, this message translates to:
  /// **'Sync with your Mac'**
  String get syncLanMacHeading;

  /// No description provided for @syncLanConnectMac.
  ///
  /// In en, this message translates to:
  /// **'Connect to a Mac'**
  String get syncLanConnectMac;

  /// No description provided for @syncLanRequirements.
  ///
  /// In en, this message translates to:
  /// **'Keep your Mac awake and Trayzero open. Use the same Wi-Fi, or stay nearby with Bluetooth enabled.'**
  String get syncLanRequirements;

  /// No description provided for @syncLanLinuxRequirements.
  ///
  /// In en, this message translates to:
  /// **'Keep this computer awake and Trayzero open. Use the same Wi-Fi or local network. If a firewall is on, allow TCP port 43871.'**
  String get syncLanLinuxRequirements;

  /// No description provided for @syncLanLinuxHostStatus.
  ///
  /// In en, this message translates to:
  /// **'Keep this computer awake and Trayzero open when your devices sync.'**
  String get syncLanLinuxHostStatus;

  /// No description provided for @syncLanLinuxHostUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t start Wi-Fi sync on this computer. Check its network connection, then try again.'**
  String get syncLanLinuxHostUnavailable;

  /// No description provided for @syncLanLinuxRemoveHelp.
  ///
  /// In en, this message translates to:
  /// **'This device will lose access to this computer’s Wi-Fi sync. It keeps the lists it already has.'**
  String get syncLanLinuxRemoveHelp;

  /// No description provided for @syncLanPhoneSetupHint.
  ///
  /// In en, this message translates to:
  /// **'On your Mac, open Trayzero → Settings → Data → Sync devices, then choose Pair a mobile device or Add device.'**
  String get syncLanPhoneSetupHint;

  /// No description provided for @syncLanScanMac.
  ///
  /// In en, this message translates to:
  /// **'Scan the code on your Mac'**
  String get syncLanScanMac;

  /// No description provided for @syncLanScanWithDevice.
  ///
  /// In en, this message translates to:
  /// **'Scan with your mobile device'**
  String get syncLanScanWithDevice;

  /// No description provided for @syncLanConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to your Mac…'**
  String get syncLanConnecting;

  /// No description provided for @syncLanFirstSync.
  ///
  /// In en, this message translates to:
  /// **'Syncing for the first time'**
  String get syncLanFirstSync;

  /// No description provided for @syncLanFirstSyncHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep Trayzero open while your mobile device and Mac exchange their lists.'**
  String get syncLanFirstSyncHelp;

  /// No description provided for @syncLanMergeHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep the lists on both devices and sync them together. Where both have the same item, the other device\'s copy is kept. Items you created separately stay separate. A backup of this device is saved first.'**
  String get syncLanMergeHelp;

  /// Added to the Merge choice help when this device left a sync space and kept the changes made since (ADR 0020 §9).
  ///
  /// In en, this message translates to:
  /// **'Changes made here since this device stopped syncing are kept where they\'re newer.'**
  String get syncMergeKeepsAwayChanges;

  /// No description provided for @syncLanPairAndSync.
  ///
  /// In en, this message translates to:
  /// **'Pair and sync'**
  String get syncLanPairAndSync;

  /// No description provided for @syncLanPairIssue.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the Mac'**
  String get syncLanPairIssue;

  /// No description provided for @syncLanScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan a new code'**
  String get syncLanScanAgain;

  /// No description provided for @syncLanOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get syncLanOpenSettings;

  /// No description provided for @syncLanCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'Pairing code expired'**
  String get syncLanCodeExpired;

  /// No description provided for @syncLanCodeExpiredHelp.
  ///
  /// In en, this message translates to:
  /// **'On the Mac, refresh the pairing code, then scan the new one here.'**
  String get syncLanCodeExpiredHelp;

  /// No description provided for @syncLanHostExpiredHelp.
  ///
  /// In en, this message translates to:
  /// **'Refresh the code to give your mobile device a new invitation.'**
  String get syncLanHostExpiredHelp;

  /// No description provided for @syncLanCodeCountdown.
  ///
  /// In en, this message translates to:
  /// **'Code expires in {time}'**
  String syncLanCodeCountdown(String time);

  /// No description provided for @syncLanPeerPaired.
  ///
  /// In en, this message translates to:
  /// **'{device} paired'**
  String syncLanPeerPaired(String device);

  /// No description provided for @syncLanPeerSynced.
  ///
  /// In en, this message translates to:
  /// **'{device} finished its first sync'**
  String syncLanPeerSynced(String device);

  /// No description provided for @syncLanPairMoreHelp.
  ///
  /// In en, this message translates to:
  /// **'You can close this window or add another device.'**
  String get syncLanPairMoreHelp;

  /// Nearby sync progress step: the two devices found each other and paired.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get syncProgressConnected;

  /// Nearby sync progress step: this device gives its list updates to the other device.
  ///
  /// In en, this message translates to:
  /// **'Sending your lists'**
  String get syncProgressSending;

  /// Nearby sync progress step: this device gets list updates from the other device.
  ///
  /// In en, this message translates to:
  /// **'Receiving changes'**
  String get syncProgressReceiving;

  /// Nearby sync progress step: attachment files (photos, documents) moving between the devices.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get syncProgressFiles;

  /// Count beside a nearby sync progress step: list update files moved so far. One update can hold many item changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} update} other{{count} updates}}'**
  String syncProgressUpdates(int count);

  /// Count beside the Attachments step: attachment files moved so far.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} file} other{{count} files}}'**
  String syncProgressFileCount(int count);

  /// Shown during a nearby sync when the other device has been silent for 20 seconds (45 over Bluetooth).
  ///
  /// In en, this message translates to:
  /// **'Nothing heard from the other device for a while. Check that Trayzero is still open on it and its screen is on.'**
  String get syncProgressStalled;

  /// After a nearby first sync: how long it took, as minutes:seconds.
  ///
  /// In en, this message translates to:
  /// **'Took {duration}'**
  String syncProgressTook(String duration);

  /// Title of the join dialog after the first nearby sync finished.
  ///
  /// In en, this message translates to:
  /// **'Your lists are in sync'**
  String get syncProgressDoneTitle;

  /// No description provided for @syncLanAddDevice.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get syncLanAddDevice;

  /// No description provided for @syncLanReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to sync'**
  String get syncLanReady;

  /// No description provided for @syncLanWaitingForMac.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {device}'**
  String syncLanWaitingForMac(String device);

  /// No description provided for @syncLanSyncedWith.
  ///
  /// In en, this message translates to:
  /// **'Lists synced with {device}'**
  String syncLanSyncedWith(String device);

  /// No description provided for @syncLanWaitingHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep your Mac awake with Trayzero open. Connect to the same Wi-Fi or move both devices closer with Bluetooth on.'**
  String get syncLanWaitingHelp;

  /// No description provided for @syncLanAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow access to sync with {device}'**
  String syncLanAccessTitle(String device);

  /// No description provided for @syncLanAccessTitleAny.
  ///
  /// In en, this message translates to:
  /// **'Allow access to sync'**
  String get syncLanAccessTitleAny;

  /// No description provided for @syncLanAccessHelp.
  ///
  /// In en, this message translates to:
  /// **'Android needs your OK before Trayzero can reach {device} over Wi-Fi.'**
  String syncLanAccessHelp(String device);

  /// No description provided for @syncLanAccessHostHelp.
  ///
  /// In en, this message translates to:
  /// **'Android needs your OK before your other devices can reach this one over Wi-Fi.'**
  String get syncLanAccessHostHelp;

  /// No description provided for @syncLanAccessBlockedHelp.
  ///
  /// In en, this message translates to:
  /// **'Turn on Nearby devices for Trayzero in Settings.'**
  String get syncLanAccessBlockedHelp;

  /// No description provided for @syncLanAllowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get syncLanAllowAccess;

  /// No description provided for @syncLanAccessHintMac.
  ///
  /// In en, this message translates to:
  /// **'Android will ask about nearby devices. Trayzero uses this to reach your Mac over Wi-Fi.'**
  String get syncLanAccessHintMac;

  /// No description provided for @syncLanAccessHintDevice.
  ///
  /// In en, this message translates to:
  /// **'Android will ask about nearby devices. Trayzero uses this to reach the other device over Wi-Fi.'**
  String get syncLanAccessHintDevice;

  /// No description provided for @syncLanNeedsAccess.
  ///
  /// In en, this message translates to:
  /// **'Needs access'**
  String get syncLanNeedsAccess;

  /// No description provided for @syncLanNoWifiTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to Wi-Fi to sync'**
  String get syncLanNoWifiTitle;

  /// No description provided for @syncLanNoWifiHelp.
  ///
  /// In en, this message translates to:
  /// **'Use the same Wi-Fi as {device}. Sync starts by itself once you’re connected.'**
  String syncLanNoWifiHelp(String device);

  /// No description provided for @syncLanNoWifiHostHelp.
  ///
  /// In en, this message translates to:
  /// **'Connect to Wi-Fi, or turn on this device’s hotspot and join it from your other devices. Sync starts by itself after that.'**
  String get syncLanNoWifiHostHelp;

  /// No description provided for @syncLanNoWifiHostStartHelp.
  ///
  /// In en, this message translates to:
  /// **'Connect to Wi-Fi, or turn on this device’s hotspot and join it from the other device.'**
  String get syncLanNoWifiHostStartHelp;

  /// No description provided for @syncLanNoWifiPairHelp.
  ///
  /// In en, this message translates to:
  /// **'Use the same Wi-Fi as the device showing the code.'**
  String get syncLanNoWifiPairHelp;

  /// No description provided for @syncLanOpenWifiSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Wi-Fi settings'**
  String get syncLanOpenWifiSettings;

  /// No description provided for @syncLanNotFound.
  ///
  /// In en, this message translates to:
  /// **'Can’t find {device}'**
  String syncLanNotFound(String device);

  /// No description provided for @syncLanNotFoundHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Trayzero on it and check that it’s on the same Wi-Fi. This device keeps looking while Trayzero is open.'**
  String get syncLanNotFoundHelp;

  /// Card title while looking again for a paired device that was not found.
  ///
  /// In en, this message translates to:
  /// **'Looking for {device}…'**
  String syncLanLookingFor(String device);

  /// No description provided for @syncLanTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get syncLanTryAgain;

  /// No description provided for @syncLanBluetoothAllowHelp.
  ///
  /// In en, this message translates to:
  /// **'You can also allow Bluetooth access to sync without Wi-Fi.'**
  String get syncLanBluetoothAllowHelp;

  /// No description provided for @syncLanBluetoothOffHelp.
  ///
  /// In en, this message translates to:
  /// **'You can also turn on Bluetooth on both devices to sync without Wi-Fi.'**
  String get syncLanBluetoothOffHelp;

  /// No description provided for @syncLanOpenBluetoothSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Bluetooth settings'**
  String get syncLanOpenBluetoothSettings;

  /// No description provided for @syncLanRemovedTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, phone{This phone was disconnected} other{This device was disconnected}}'**
  String syncLanRemovedTitle(String kind);

  /// No description provided for @syncLanRemovedHelp.
  ///
  /// In en, this message translates to:
  /// **'It was removed on {device}. {kind, select, phone{Your lists are still on this phone.} other{Your lists are still on this device.}}'**
  String syncLanRemovedHelp(String device, String kind);

  /// No description provided for @syncLanWrongCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'That code is from another device'**
  String get syncLanWrongCodeTitle;

  /// No description provided for @syncLanWrongCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Scan the code shown on {device}.'**
  String syncLanWrongCodeHelp(String device);

  /// No description provided for @syncLanScanSameAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get syncLanScanSameAgain;

  /// No description provided for @syncLanChangesSaved.
  ///
  /// In en, this message translates to:
  /// **'Your changes are saved on this device.'**
  String get syncLanChangesSaved;

  /// No description provided for @syncLanDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected from the Mac'**
  String get syncLanDisconnected;

  /// No description provided for @syncLanPairAgain.
  ///
  /// In en, this message translates to:
  /// **'Pair again'**
  String get syncLanPairAgain;

  /// No description provided for @syncLanPairAgainHelp.
  ///
  /// In en, this message translates to:
  /// **'Your lists stay on this device. Open the setup screen to scan a new code from your Mac.'**
  String get syncLanPairAgainHelp;

  /// No description provided for @syncLanReturnToSetup.
  ///
  /// In en, this message translates to:
  /// **'Open setup'**
  String get syncLanReturnToSetup;

  /// No description provided for @syncLanManagePeer.
  ///
  /// In en, this message translates to:
  /// **'Manage {device}'**
  String syncLanManagePeer(String device);

  /// No description provided for @syncLanNoPeerReport.
  ///
  /// In en, this message translates to:
  /// **'No sync confirmation yet'**
  String get syncLanNoPeerReport;

  /// No description provided for @syncSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get syncSetUp;

  /// No description provided for @assistantsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI assistants'**
  String get assistantsTitle;

  /// No description provided for @assistantsRowOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get assistantsRowOn;

  /// No description provided for @assistantsIntro.
  ///
  /// In en, this message translates to:
  /// **'Let Claude Code, Codex, Claude Desktop and other AI apps on this computer read your lists, capture to your Inbox and, if you allow it, change items.'**
  String get assistantsIntro;

  /// No description provided for @assistantsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Use AI assistants'**
  String get assistantsSwitch;

  /// No description provided for @assistantsCardLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Runs on this computer'**
  String get assistantsCardLocalTitle;

  /// No description provided for @assistantsCardLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Assistants connect to Trayzero here, not to a server. No Trayzero account, nothing sent to Trayzero.'**
  String get assistantsCardLocalBody;

  /// No description provided for @assistantsCardProviderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your assistant\'s provider sees what it reads'**
  String get assistantsCardProviderTitle;

  /// No description provided for @assistantsCardProviderBody.
  ///
  /// In en, this message translates to:
  /// **'Tasks an assistant reads go to its AI service, such as Anthropic or OpenAI.'**
  String get assistantsCardProviderBody;

  /// No description provided for @assistantsCardApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'You approve each app'**
  String get assistantsCardApproveTitle;

  /// No description provided for @assistantsCardApproveBody.
  ///
  /// In en, this message translates to:
  /// **'Each app asks once and gets its own access level. Disconnect it any time.'**
  String get assistantsCardApproveBody;

  /// No description provided for @assistantsCanDoHeading.
  ///
  /// In en, this message translates to:
  /// **'What an assistant can do'**
  String get assistantsCanDoHeading;

  /// No description provided for @assistantsCanRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get assistantsCanRead;

  /// No description provided for @assistantsCanReadBody.
  ///
  /// In en, this message translates to:
  /// **'Inbox, next actions, Today, projects, Waiting for, Someday, search and a review summary.'**
  String get assistantsCanReadBody;

  /// No description provided for @assistantsCanCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get assistantsCanCapture;

  /// No description provided for @assistantsCanCaptureBody.
  ///
  /// In en, this message translates to:
  /// **'Add items to your Inbox, never anywhere else. You still clarify them yourself.'**
  String get assistantsCanCaptureBody;

  /// No description provided for @assistantsNever.
  ///
  /// In en, this message translates to:
  /// **'Assistants never delete anything, and never see your backups or sync key.'**
  String get assistantsNever;

  /// No description provided for @assistantsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI assistants can\'t be turned on in this build of Trayzero.'**
  String get assistantsUnavailable;

  /// No description provided for @assistantsReasonNotOfficial.
  ///
  /// In en, this message translates to:
  /// **'This copy of Trayzero isn\'t an official build. Install the official one to use AI assistants.'**
  String get assistantsReasonNotOfficial;

  /// No description provided for @assistantsReasonIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Part of Trayzero is missing. Reinstall Trayzero to use AI assistants.'**
  String get assistantsReasonIncomplete;

  /// No description provided for @assistantsReasonMoveApp.
  ///
  /// In en, this message translates to:
  /// **'Move Trayzero to your Applications folder and open it again to use AI assistants.'**
  String get assistantsReasonMoveApp;

  /// No description provided for @assistantsReasonPathTooLong.
  ///
  /// In en, this message translates to:
  /// **'The path to your home folder is too long for the local connection AI assistants use.'**
  String get assistantsReasonPathTooLong;

  /// No description provided for @assistantsReasonPackage.
  ///
  /// In en, this message translates to:
  /// **'Other apps can\'t reach Trayzero when it is installed as a Flatpak, Snap or AppImage. Install the .deb package to use AI assistants.'**
  String get assistantsReasonPackage;

  /// No description provided for @assistantsNotOnThisDesktop.
  ///
  /// In en, this message translates to:
  /// **'AI assistants aren\'t available on this computer yet.'**
  String get assistantsNotOnThisDesktop;

  /// No description provided for @assistantsStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Trayzero couldn\'t start listening for assistants. Turn AI assistants off and on again.'**
  String get assistantsStartFailed;

  /// No description provided for @assistantsConnectHeading.
  ///
  /// In en, this message translates to:
  /// **'Connect an app'**
  String get assistantsConnectHeading;

  /// No description provided for @assistantsConnectIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick the app you use. It asks Trayzero for access the first time it connects.'**
  String get assistantsConnectIntro;

  /// No description provided for @assistantsOtherApp.
  ///
  /// In en, this message translates to:
  /// **'Other app'**
  String get assistantsOtherApp;

  /// No description provided for @assistantsStepRunInTerminal.
  ///
  /// In en, this message translates to:
  /// **'Run this in your terminal'**
  String get assistantsStepRunInTerminal;

  /// No description provided for @assistantsStepAddConfig.
  ///
  /// In en, this message translates to:
  /// **'Add this to the app\'s MCP settings'**
  String get assistantsStepAddConfig;

  /// No description provided for @assistantsHintClaudeCode.
  ///
  /// In en, this message translates to:
  /// **'--scope user makes Trayzero available in every project.'**
  String get assistantsHintClaudeCode;

  /// No description provided for @assistantsHintCodex.
  ///
  /// In en, this message translates to:
  /// **'Works in the Codex CLI, the Codex IDE extension and the ChatGPT desktop app, which share these settings.'**
  String get assistantsHintCodex;

  /// No description provided for @assistantsHintClaudeDesktop.
  ///
  /// In en, this message translates to:
  /// **'In Claude Desktop, open Settings, Developer, Edit Config. Add this to claude_desktop_config.json and restart Claude Desktop.'**
  String get assistantsHintClaudeDesktop;

  /// No description provided for @assistantsHintCursor.
  ///
  /// In en, this message translates to:
  /// **'Add this to ~/.cursor/mcp.json.'**
  String get assistantsHintCursor;

  /// No description provided for @assistantsHintOther.
  ///
  /// In en, this message translates to:
  /// **'Any app that runs local MCP servers. ChatGPT and Claude on the web and on phones can\'t.'**
  String get assistantsHintOther;

  /// No description provided for @assistantsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get assistantsCopy;

  /// No description provided for @assistantsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get assistantsCopied;

  /// No description provided for @assistantsStepAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask it something'**
  String get assistantsStepAsk;

  /// No description provided for @assistantsStepAskBody.
  ///
  /// In en, this message translates to:
  /// **'For example: \"What\'s in my Trayzero Inbox?\" or \"Add \'renew passport\' to my Inbox.\"'**
  String get assistantsStepAskBody;

  /// No description provided for @assistantsStepApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve it here'**
  String get assistantsStepApprove;

  /// No description provided for @assistantsStepApproveBody.
  ///
  /// In en, this message translates to:
  /// **'Trayzero shows which app is asking and lets you choose its access.'**
  String get assistantsStepApproveBody;

  /// No description provided for @assistantsNoHelper.
  ///
  /// In en, this message translates to:
  /// **'The trayzero-mcp helper wasn\'t found in this build, so there\'s nothing to copy yet.'**
  String get assistantsNoHelper;

  /// No description provided for @assistantsSetupAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Trayzero to {app}'**
  String assistantsSetupAdd(String app);

  /// No description provided for @assistantsInstallClaudeDesktop.
  ///
  /// In en, this message translates to:
  /// **'Install in Claude Desktop'**
  String get assistantsInstallClaudeDesktop;

  /// No description provided for @assistantsInstallClaudeDesktopHint.
  ///
  /// In en, this message translates to:
  /// **'Choose where to save the setup file. Claude Desktop then opens it and asks you to install.'**
  String get assistantsInstallClaudeDesktopHint;

  /// No description provided for @assistantsAddToCursor.
  ///
  /// In en, this message translates to:
  /// **'Add to Cursor'**
  String get assistantsAddToCursor;

  /// No description provided for @assistantsAddToCursorHint.
  ///
  /// In en, this message translates to:
  /// **'Cursor opens and asks you to confirm. Newer versions of Cursor are called Grok Build.'**
  String get assistantsAddToCursorHint;

  /// No description provided for @assistantsSetupFinish.
  ///
  /// In en, this message translates to:
  /// **'{app} is opening. Confirm there to finish.'**
  String assistantsSetupFinish(String app);

  /// No description provided for @assistantsSetupNotFound.
  ///
  /// In en, this message translates to:
  /// **'{app} wasn\'t found on this computer. Install it and try again, or set it up by hand.'**
  String assistantsSetupNotFound(String app);

  /// No description provided for @assistantsSetupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The setup file couldn\'t be saved. Try another folder, or set it up by hand.'**
  String get assistantsSetupNotSaved;

  /// No description provided for @assistantsSetupNotOpened.
  ///
  /// In en, this message translates to:
  /// **'The setup file is saved, but Claude Desktop couldn\'t open it. Drag it onto the Extensions page in Claude Desktop\'s settings, or set it up by hand.'**
  String get assistantsSetupNotOpened;

  /// No description provided for @assistantsSetupByHand.
  ///
  /// In en, this message translates to:
  /// **'Set up by hand'**
  String get assistantsSetupByHand;

  /// No description provided for @assistantsSetupMoved.
  ///
  /// In en, this message translates to:
  /// **'If you move Trayzero to another folder, set up your apps again.'**
  String get assistantsSetupMoved;

  /// No description provided for @assistantsSetupHelp.
  ///
  /// In en, this message translates to:
  /// **'Setup help and troubleshooting'**
  String get assistantsSetupHelp;

  /// No description provided for @assistantsConnectedHeading.
  ///
  /// In en, this message translates to:
  /// **'Connected apps'**
  String get assistantsConnectedHeading;

  /// No description provided for @assistantsNoApps.
  ///
  /// In en, this message translates to:
  /// **'No apps yet. Each app shows here after you allow it.'**
  String get assistantsNoApps;

  /// No description provided for @assistantsAccessRead.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get assistantsAccessRead;

  /// No description provided for @assistantsAccessReadBody.
  ///
  /// In en, this message translates to:
  /// **'See your lists and search them.'**
  String get assistantsAccessReadBody;

  /// No description provided for @assistantsAccessCapture.
  ///
  /// In en, this message translates to:
  /// **'Read and capture'**
  String get assistantsAccessCapture;

  /// No description provided for @assistantsAccessCaptureBody.
  ///
  /// In en, this message translates to:
  /// **'Also add items to your Inbox. Recommended.'**
  String get assistantsAccessCaptureBody;

  /// No description provided for @assistantsConnectedNow.
  ///
  /// In en, this message translates to:
  /// **'Connected now'**
  String get assistantsConnectedNow;

  /// No description provided for @assistantsLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used: {when}'**
  String assistantsLastUsed(String when);

  /// No description provided for @assistantsNeverUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used yet'**
  String get assistantsNeverUsed;

  /// No description provided for @assistantsDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get assistantsDisconnect;

  /// No description provided for @assistantsDisconnected.
  ///
  /// In en, this message translates to:
  /// **'{app} is disconnected. It asks again the next time it connects.'**
  String assistantsDisconnected(String app);

  /// No description provided for @assistantsAccessFor.
  ///
  /// In en, this message translates to:
  /// **'Access for {app}'**
  String assistantsAccessFor(String app);

  /// No description provided for @assistantsApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'{app} wants to use Trayzero'**
  String assistantsApproveTitle(String app);

  /// No description provided for @assistantsApproveFrom.
  ///
  /// In en, this message translates to:
  /// **'Started by {path}'**
  String assistantsApproveFrom(String path);

  /// No description provided for @assistantsApproveQuestion.
  ///
  /// In en, this message translates to:
  /// **'What can it do?'**
  String get assistantsApproveQuestion;

  /// No description provided for @assistantsApproveWarning.
  ///
  /// In en, this message translates to:
  /// **'Allow only apps you just set up. A request you don\'t expect may come from another program on this computer.'**
  String get assistantsApproveWarning;

  /// No description provided for @assistantsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get assistantsAllow;

  /// No description provided for @assistantsDontAllow.
  ///
  /// In en, this message translates to:
  /// **'Don\'t allow'**
  String get assistantsDontAllow;

  /// No description provided for @assistantsPhoneHeadline.
  ///
  /// In en, this message translates to:
  /// **'Talk to your lists from Claude or Codex'**
  String get assistantsPhoneHeadline;

  /// No description provided for @assistantsPhoneLead.
  ///
  /// In en, this message translates to:
  /// **'Ask what\'s on your plate or capture tasks from a chat. AI apps connect to Trayzero on your computer, and what they add syncs to this phone.'**
  String get assistantsPhoneLead;

  /// No description provided for @assistantsPhoneStepsHeading.
  ///
  /// In en, this message translates to:
  /// **'Set it up in three steps'**
  String get assistantsPhoneStepsHeading;

  /// No description provided for @assistantsPhoneStepInstall.
  ///
  /// In en, this message translates to:
  /// **'Install Trayzero on your computer'**
  String get assistantsPhoneStepInstall;

  /// No description provided for @assistantsPhoneStepInstallBody.
  ///
  /// In en, this message translates to:
  /// **'Mac or Linux, as a free preview.'**
  String get assistantsPhoneStepInstallBody;

  /// No description provided for @assistantsPhoneStepTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on AI assistants there'**
  String get assistantsPhoneStepTurnOn;

  /// No description provided for @assistantsPhoneStepTurnOnBody.
  ///
  /// In en, this message translates to:
  /// **'Open Settings, then AI assistants. Trayzero shows the steps for the app you use.'**
  String get assistantsPhoneStepTurnOnBody;

  /// No description provided for @assistantsPhoneStepSync.
  ///
  /// In en, this message translates to:
  /// **'Sync with this phone'**
  String get assistantsPhoneStepSync;

  /// No description provided for @assistantsPhoneStepSyncBody.
  ///
  /// In en, this message translates to:
  /// **'So what an assistant adds reaches you here.'**
  String get assistantsPhoneStepSyncBody;

  /// No description provided for @assistantsPhoneSyncingWith.
  ///
  /// In en, this message translates to:
  /// **'Syncing with {device}'**
  String assistantsPhoneSyncingWith(String device);

  /// No description provided for @assistantsPhoneSyncOn.
  ///
  /// In en, this message translates to:
  /// **'Device sync is on'**
  String get assistantsPhoneSyncOn;

  /// No description provided for @assistantsPhoneSetUpSync.
  ///
  /// In en, this message translates to:
  /// **'Set up sync'**
  String get assistantsPhoneSetUpSync;

  /// No description provided for @assistantsPhoneSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send setup link to my computer'**
  String get assistantsPhoneSendLink;

  /// No description provided for @assistantsPhoneShareText.
  ///
  /// In en, this message translates to:
  /// **'Set up AI assistants for Trayzero: {url}'**
  String assistantsPhoneShareText(String url);

  /// No description provided for @assistantsPhoneShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Trayzero AI assistant setup'**
  String get assistantsPhoneShareSubject;

  /// No description provided for @assistantsPhoneOpenGuide.
  ///
  /// In en, this message translates to:
  /// **'Open setup guide'**
  String get assistantsPhoneOpenGuide;

  /// No description provided for @assistantsPhoneShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share the link. Open the guide instead.'**
  String get assistantsPhoneShareFailed;

  /// No description provided for @assistantsPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Items an assistant added show its name until you clarify them.'**
  String get assistantsPhoneLabel;

  /// No description provided for @addedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Added by {app}'**
  String addedByLabel(String app);

  /// No description provided for @assistantsAccessChange.
  ///
  /// In en, this message translates to:
  /// **'Read and change'**
  String get assistantsAccessChange;

  /// No description provided for @assistantsAccessChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Also change items and add projects. You review every change first.'**
  String get assistantsAccessChangeBody;

  /// No description provided for @assistantsCanChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get assistantsCanChange;

  /// No description provided for @assistantsCanChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Complete, move, date and edit items, and add projects, if you allow it. You review every change first, unless you turn that off.'**
  String get assistantsCanChangeBody;

  /// Heading of the panel where the person reviews what an AI assistant wants to change.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{app} wants to make {count} change} other{{app} wants to make {count} changes}}'**
  String assistantsReviewTitle(String app, int count);

  /// Above the assistant's own reason for its changes, quoted.
  ///
  /// In en, this message translates to:
  /// **'{app} says'**
  String assistantsReviewSays(String app);

  /// No description provided for @assistantsReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing changes until you apply it. With no answer for 2 minutes, the changes are declined.'**
  String get assistantsReviewHint;

  /// No description provided for @assistantsReviewApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Apply {count} change} other{Apply {count} changes}}'**
  String assistantsReviewApply(int count);

  /// No description provided for @assistantsReviewDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline all'**
  String get assistantsReviewDecline;

  /// Read by screen readers for one change, e.g. "Context: from @home to @errands".
  ///
  /// In en, this message translates to:
  /// **'{field}: from {from} to {to}'**
  String assistantsReviewFromTo(String field, String from, String to);

  /// No description provided for @assistantsReviewShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get assistantsReviewShowAll;

  /// No description provided for @assistantsReviewShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get assistantsReviewShowLess;

  /// No description provided for @assistantsChangesApplied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Applied {count} change.} other{Applied {count} changes.}}'**
  String assistantsChangesApplied(int count);

  /// No description provided for @assistantsChangesNotApplied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} change couldn\'t be applied.} other{{count} changes couldn\'t be applied.}}'**
  String assistantsChangesNotApplied(int count);

  /// After Undo: changes left in place because the person edited those fields since.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} change stayed: you\'ve edited it since.} other{{count} changes stayed: you\'ve edited them since.}}'**
  String assistantsChangesKept(int count);

  /// No description provided for @assistantsMenuInUse.
  ///
  /// In en, this message translates to:
  /// **'Trayzero · in use by {apps}'**
  String assistantsMenuInUse(String apps);

  /// No description provided for @assistantsMenuOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Trayzero'**
  String get assistantsMenuOpen;

  /// No description provided for @assistantsMenuQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit Trayzero'**
  String get assistantsMenuQuit;

  /// macOS Settings group title for the menu-bar icon and the global capture shortcut.
  ///
  /// In en, this message translates to:
  /// **'Capture from anywhere'**
  String get quickCaptureSettingsGroup;

  /// macOS setting: show a Trayzero icon in the system menu bar that opens a small capture box.
  ///
  /// In en, this message translates to:
  /// **'Show in menu bar'**
  String get showInMenuBar;

  /// Subtitle of the Show in menu bar setting.
  ///
  /// In en, this message translates to:
  /// **'Capture from the menu bar icon. Closing the window keeps Trayzero running there.'**
  String get showInMenuBarDescription;

  /// macOS setting: a keyboard shortcut that works in every app and opens the capture box.
  ///
  /// In en, this message translates to:
  /// **'Capture shortcut'**
  String get captureShortcut;

  /// Subtitle of the capture shortcut setting. shortcut is the key combination, e.g. ⌃⌥⌘Space.
  ///
  /// In en, this message translates to:
  /// **'{shortcut} opens the capture box from any app'**
  String captureShortcutDescription(String shortcut);

  /// Shown when macOS refused the capture shortcut because something else holds it.
  ///
  /// In en, this message translates to:
  /// **'{shortcut} is in use by another app. Choose another shortcut.'**
  String captureShortcutUnavailable(String shortcut);

  /// Settings row that records a new capture shortcut.
  ///
  /// In en, this message translates to:
  /// **'Change shortcut…'**
  String get changeCaptureShortcut;

  /// Title of the dialog that waits for the new capture shortcut to be pressed.
  ///
  /// In en, this message translates to:
  /// **'New capture shortcut'**
  String get recordShortcutTitle;

  /// Body of the dialog that records the capture shortcut. ⌘, ⌥ and ⌃ are the Mac Command, Option and Control keys.
  ///
  /// In en, this message translates to:
  /// **'Press the new shortcut, including ⌘, ⌥ or ⌃. Esc cancels.'**
  String get recordShortcutBody;

  /// Button in the record-shortcut dialog that restores the default capture shortcut.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get useDefaultShortcut;

  /// Brief confirmation in the menu-bar capture box after saving.
  ///
  /// In en, this message translates to:
  /// **'Added to Inbox'**
  String get quickCaptureAdded;

  /// Button in the menu-bar capture box that shows the main window.
  ///
  /// In en, this message translates to:
  /// **'Open Trayzero'**
  String get openTrayzero;

  /// Button in the menu-bar capture box that quits the app.
  ///
  /// In en, this message translates to:
  /// **'Quit Trayzero'**
  String get quitTrayzero;

  /// No description provided for @batchSetContext.
  ///
  /// In en, this message translates to:
  /// **'Set context…'**
  String get batchSetContext;

  /// No description provided for @batchMoveToSomeday.
  ///
  /// In en, this message translates to:
  /// **'Move to Someday'**
  String get batchMoveToSomeday;

  /// No description provided for @batchMoveToNextActions.
  ///
  /// In en, this message translates to:
  /// **'Move to Next actions'**
  String get batchMoveToNextActions;

  /// No description provided for @batchClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get batchClearSelection;

  /// No description provided for @batchDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They move to the trash. You can undo right after.'**
  String get batchDeleteConfirmBody;

  /// No description provided for @batchDetachedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Took {count} item out of its project.} other{Took {count} items out of their projects.}}'**
  String batchDetachedSnackbar(int count);

  /// No description provided for @batchContextSetSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Set the context of {count} item.} other{Set the context of {count} items.}}'**
  String batchContextSetSnackbar(int count);

  /// No description provided for @batchDeferredSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deferred {count} item.} other{Deferred {count} items.}}'**
  String batchDeferredSnackbar(int count);

  /// Calendar items without a time moved to a day; date is a short localized day (Tue, Dec 29), which ends in a period in some languages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved {count} item to {date}.} other{Moved {count} items to {date}.}}'**
  String batchRescheduledSnackbar(int count, String date);

  /// As batchRescheduledSnackbar, when at least one item has a time, which it kept.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved {count} item to {date}. Time kept.} other{Moved {count} items to {date}. Times kept.}}'**
  String batchRescheduledTimesKeptSnackbar(int count, String date);

  /// No description provided for @batchActionsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Actions for {count} selected item} other{Actions for {count} selected items}}'**
  String batchActionsLabel(int count);

  /// macOS menu bar: the app menu item that asks Sparkle to check for a new version now. Keep the ellipsis: it opens a window.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates…'**
  String get menuCheckForUpdates;

  /// macOS menu bar: the File menu's title.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get menuFile;

  /// macOS menu bar: the Edit menu's title.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuEdit;

  /// macOS menu bar: the View menu's title.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get menuView;

  /// macOS menu bar: the Go menu's title (lists, Back, Search).
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get menuGo;

  /// macOS menu bar: the Window menu's title.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get menuWindow;

  /// macOS menu bar: the Help menu's title.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get menuHelp;

  /// macOS menu bar: the Edit menu's Speech submenu (Start/Stop Speaking).
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get menuSpeech;

  /// macOS File menu: close the topmost dialog or page, or the window (⌘W).
  ///
  /// In en, this message translates to:
  /// **'Close Window'**
  String get menuCloseWindow;

  /// macOS Edit menu: redo in a text field (⇧⌘Z).
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get menuRedo;

  /// macOS Edit menu: cut the selected text (⌘X).
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get menuCut;

  /// macOS Edit menu: copy the selected text (⌘C).
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get menuCopy;

  /// macOS Edit menu: paste (⌘V).
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get menuPaste;

  /// macOS Edit menu: select all text in the field (⌘A).
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get menuSelectAll;

  /// No description provided for @syncLanNearby.
  ///
  /// In en, this message translates to:
  /// **'Sync nearby'**
  String get syncLanNearby;

  /// No description provided for @syncLanNearbyHelp.
  ///
  /// In en, this message translates to:
  /// **'Connect your phones or a Mac on the same Wi-Fi. Keep Trayzero open on both devices while they sync.'**
  String get syncLanNearbyHelp;

  /// No description provided for @syncLanShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show a QR code'**
  String get syncLanShowQr;

  /// No description provided for @syncLanShowQrHelp.
  ///
  /// In en, this message translates to:
  /// **'Start on the phone you’ll keep open for sync.'**
  String get syncLanShowQrHelp;

  /// No description provided for @syncLanScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code'**
  String get syncLanScanQr;

  /// No description provided for @syncLanUseSharedFolder.
  ///
  /// In en, this message translates to:
  /// **'Use a shared folder'**
  String get syncLanUseSharedFolder;

  /// No description provided for @syncLanNearbyScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the pairing code shown in Trayzero on the other device.'**
  String get syncLanNearbyScanHint;

  /// No description provided for @syncLanNearbyConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the other device…'**
  String get syncLanNearbyConnecting;

  /// Title of the nearby join dialog while the safety backup is saved, before the device connects to the host.
  ///
  /// In en, this message translates to:
  /// **'Saving a backup first…'**
  String get syncLanSavingBackup;

  /// No description provided for @syncLanNearbyConnectHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep Trayzero open on the device showing the code.'**
  String get syncLanNearbyConnectHelp;

  /// No description provided for @syncLanNearbyFirstSyncHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep Trayzero open on both devices while they exchange their lists.'**
  String get syncLanNearbyFirstSyncHelp;

  /// No description provided for @syncLanNearbyExpiredHelp.
  ///
  /// In en, this message translates to:
  /// **'Refresh the code on the device showing it, then scan the new code.'**
  String get syncLanNearbyExpiredHelp;

  /// No description provided for @syncLanNearbyJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Keep Trayzero open on the device showing the code and check that both devices are on the same Wi-Fi. Allow local network access if prompted, then try a fresh code.'**
  String get syncLanNearbyJoinFailed;

  /// No description provided for @syncLanNearbyPairIssue.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t connect to the other device'**
  String get syncLanNearbyPairIssue;

  /// No description provided for @syncLanPhoneQrHint.
  ///
  /// In en, this message translates to:
  /// **'On the other phone, open Trayzero → Sync devices and tap Scan a QR code. Keep Trayzero open here whenever your devices need to sync.'**
  String get syncLanPhoneQrHint;

  /// No description provided for @syncLanMacQrHint.
  ///
  /// In en, this message translates to:
  /// **'On the other device, open Trayzero → Sync devices, then tap Scan a QR code or Connect to a Mac. On Android, you can also scan with your camera.'**
  String get syncLanMacQrHint;

  /// No description provided for @syncLanPhoneHostUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t start Wi-Fi sync on this phone. Connect to Wi-Fi and allow Trayzero to use the local network in app settings.'**
  String get syncLanPhoneHostUnavailable;

  /// No description provided for @syncLanPhoneHostStatus.
  ///
  /// In en, this message translates to:
  /// **'Keep Trayzero open on this phone whenever your devices need to sync.'**
  String get syncLanPhoneHostStatus;

  /// No description provided for @syncLanOtherPhone.
  ///
  /// In en, this message translates to:
  /// **'the phone showing the pairing code'**
  String get syncLanOtherPhone;

  /// No description provided for @syncLanPhoneRemoveHelp.
  ///
  /// In en, this message translates to:
  /// **'This device will stop syncing through this phone. It keeps the lists it already has.'**
  String get syncLanPhoneRemoveHelp;

  /// No description provided for @syncLanNearbyPairAgainHelp.
  ///
  /// In en, this message translates to:
  /// **'Your lists stay on this device. Open setup to scan a fresh code from the device you want to sync with.'**
  String get syncLanNearbyPairAgainHelp;

  /// No description provided for @syncLanNearbyStopHostingHelp.
  ///
  /// In en, this message translates to:
  /// **'Other devices will stop syncing through this device. Each device keeps its lists.'**
  String get syncLanNearbyStopHostingHelp;

  /// No description provided for @syncLanNearbyReconnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Use a fresh pairing code from the device you originally paired and check that both devices are on the same Wi-Fi.'**
  String get syncLanNearbyReconnectFailed;

  /// Settings › AI assistants: heading of the limits that apply to all connected AI apps.
  ///
  /// In en, this message translates to:
  /// **'Limits for every app'**
  String get assistantsLimitsHeading;

  /// Row and dialog title: Areas of focus that AI apps cannot see.
  ///
  /// In en, this message translates to:
  /// **'Hidden Areas'**
  String get assistantsHiddenAreas;

  /// Row value when no Area is hidden.
  ///
  /// In en, this message translates to:
  /// **'None. AI apps can see every Area.'**
  String get assistantsHiddenAreasNone;

  /// Row value: the hidden Areas, joined with commas.
  ///
  /// In en, this message translates to:
  /// **'Hidden from AI apps: {areas}'**
  String assistantsHiddenAreasSome(String areas);

  /// Row value when the person has no Areas at all.
  ///
  /// In en, this message translates to:
  /// **'You have no Areas yet.'**
  String get assistantsHiddenAreasNoAreas;

  /// Explains hiding an Area, above the list of Areas to check.
  ///
  /// In en, this message translates to:
  /// **'AI apps see nothing in an Area you check here: no items, projects, notes or Reference. Items and projects without an Area stay visible.'**
  String get assistantsHiddenAreasBody;

  /// Shown when a hidden Area was deleted, so its former contents have no Area. Keeps everything without an Area hidden until the person decides.
  ///
  /// In en, this message translates to:
  /// **'The hidden Area “{area}” was deleted or replaced, so what was in it may have no Area now. To keep that private, AI apps see nothing that has no Area of its own.'**
  String assistantsHiddenAreaLost(String area);

  /// Button below assistantsHiddenAreaLost: let AI apps see what has no Area again, including what was in the deleted Area.
  ///
  /// In en, this message translates to:
  /// **'Show what has no Area'**
  String get assistantsHiddenAreaLostShow;

  /// Added to the confirmation when deleting an Area that is hidden from AI apps.
  ///
  /// In en, this message translates to:
  /// **'This Area is hidden from AI apps. Once it is deleted, they see nothing without an Area of its own until you change that under AI assistants.'**
  String get assistantsHiddenAreaDelete;

  /// Switch: the person reviews an AI app's changes before they are made.
  ///
  /// In en, this message translates to:
  /// **'Ask before changes'**
  String get assistantsAskFirst;

  /// Switch subtitle, on.
  ///
  /// In en, this message translates to:
  /// **'You review changes before they are made.'**
  String get assistantsAskFirstOn;

  /// Switch subtitle, on with exceptions: app names joined with commas.
  ///
  /// In en, this message translates to:
  /// **'You review changes before they are made, except from {apps}.'**
  String assistantsAskFirstSome(String apps);

  /// Switch subtitle, off.
  ///
  /// In en, this message translates to:
  /// **'Changes are made at once. You can undo them under Recent activity.'**
  String get assistantsAskFirstOff;

  /// Switch subtitle while no connected app may change items; the switch is disabled.
  ///
  /// In en, this message translates to:
  /// **'You review changes before they are made. No connected app can change items now.'**
  String get assistantsAskFirstNoApps;

  /// Switch for one app, below Ask before changes.
  ///
  /// In en, this message translates to:
  /// **'Ask before changes by {app}'**
  String assistantsAskFirstApp(String app);

  /// Confirmation title when turning Ask before changes off for every connected app.
  ///
  /// In en, this message translates to:
  /// **'Make changes without asking?'**
  String get assistantsAskOffTitle;

  /// Confirmation title when turning it off for one app.
  ///
  /// In en, this message translates to:
  /// **'Let {app} make changes without asking?'**
  String assistantsAskOffTitleApp(String app);

  /// Confirmation body: what not asking means. Must be plain and complete.
  ///
  /// In en, this message translates to:
  /// **'Items are changed and projects added at once, without you seeing it first. If the assistant gets something wrong, or follows instructions hidden in text it read, you find out afterwards. Everything is listed under Recent activity, where you can undo it for 30 days. AI apps still can’t delete anything, and an app you connect later asks first.'**
  String get assistantsAskOffBody;

  /// Button that confirms not being asked.
  ///
  /// In en, this message translates to:
  /// **'Don’t ask'**
  String get assistantsAskOffConfirm;

  /// Checkbox in the review panel.
  ///
  /// In en, this message translates to:
  /// **'Don’t ask again for {app}'**
  String assistantsDontAskAgain(String app);

  /// Below the checkbox once it is checked: what applying will then mean.
  ///
  /// In en, this message translates to:
  /// **'From now on its changes are made at once, without you seeing them first. You can undo them under Recent activity, and turn asking back on in AI assistants.'**
  String get assistantsDontAskAgainBody;

  /// Switch: whether AI apps get notes.
  ///
  /// In en, this message translates to:
  /// **'Include notes'**
  String get assistantsIncludeNotes;

  /// Switch subtitle, on.
  ///
  /// In en, this message translates to:
  /// **'AI apps can read and search notes, project outcomes and attachment names.'**
  String get assistantsIncludeNotesOn;

  /// Switch subtitle, off.
  ///
  /// In en, this message translates to:
  /// **'AI apps get titles, dates, contexts and projects, but no notes, project outcomes or attachment names.'**
  String get assistantsIncludeNotesOff;

  /// Approval dialog: the Areas the app will not see, joined with commas.
  ///
  /// In en, this message translates to:
  /// **'It won’t see these hidden Areas: {areas}.'**
  String assistantsApproveHidden(String areas);

  /// Approval dialog when no Area is hidden.
  ///
  /// In en, this message translates to:
  /// **'No Areas are hidden. You can hide some in Settings, under AI assistants.'**
  String get assistantsApproveNoneHidden;

  /// Quiet message after an AI app changed items without asking, with Undo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{app} made {count} change.} other{{app} made {count} changes.}}'**
  String assistantsNotice(int count, String app);

  /// Heading and page title: what AI apps read and changed.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get assistantsActivity;

  /// Explains the activity list.
  ///
  /// In en, this message translates to:
  /// **'What AI apps read and changed. Kept for 30 days, on this computer only.'**
  String get assistantsActivityBody;

  /// Activity list while empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet.'**
  String get assistantsActivityEmpty;

  /// Row that opens the full activity list.
  ///
  /// In en, this message translates to:
  /// **'Show all activity'**
  String get assistantsActivityAll;

  /// Button that empties the activity list.
  ///
  /// In en, this message translates to:
  /// **'Clear activity'**
  String get assistantsActivityClear;

  /// Confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Clear activity?'**
  String get assistantsActivityClearTitle;

  /// Confirmation body.
  ///
  /// In en, this message translates to:
  /// **'This empties the list. Your items stay as they are, and changes AI apps made can no longer be undone from here.'**
  String get assistantsActivityClearBody;

  /// Activity entry: an AI app read a list, such as Inbox or Projects.
  ///
  /// In en, this message translates to:
  /// **'Read: {list}'**
  String assistantsActivityRead(String list);

  /// Activity entry, used as {list}: a summary of what needs attention.
  ///
  /// In en, this message translates to:
  /// **'Review summary'**
  String get assistantsActivityReviewSummary;

  /// Activity entry: an AI app searched for these words.
  ///
  /// In en, this message translates to:
  /// **'Searched for “{query}”'**
  String assistantsActivitySearch(String query);

  /// Activity entry: many different searches together.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} search} other{{count} searches}}'**
  String assistantsActivitySearches(int count);

  /// Activity entry, used as {list}: how many single items were read.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item} other{{count} items}}'**
  String assistantsActivityReadItems(int count);

  /// Activity entry, used as {list}: how many single projects were read.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} project} other{{count} projects}}'**
  String assistantsActivityReadProjects(int count);

  /// Activity entry: one item captured into the Inbox.
  ///
  /// In en, this message translates to:
  /// **'Captured “{title}”'**
  String assistantsActivityCaptured(String title);

  /// Activity entry: several items captured into the Inbox.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Captured {count} item} other{Captured {count} items}}'**
  String assistantsActivityCapturedMany(int count);

  /// Activity entry: one change made to an item.
  ///
  /// In en, this message translates to:
  /// **'Changed “{title}”'**
  String assistantsActivityChanged(String title);

  /// Activity entry: several changes made.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Made {count} change} other{Made {count} changes}}'**
  String assistantsActivityChangedMany(int count);

  /// Activity entry: a project was created.
  ///
  /// In en, this message translates to:
  /// **'Added the project “{title}”'**
  String assistantsActivityProject(String title);

  /// Activity entry: a change the app asked for that was not made.
  ///
  /// In en, this message translates to:
  /// **'Wanted to change “{title}”'**
  String assistantsActivityWanted(String title);

  /// Activity entry: several changes the app asked for that were not made.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Wanted to make {count} change} other{Wanted to make {count} changes}}'**
  String assistantsActivityWantedMany(int count);

  /// Activity entry: a project the app wanted to create that was not added.
  ///
  /// In en, this message translates to:
  /// **'Wanted to add the project “{title}”'**
  String assistantsActivityWantedProject(String title);

  /// Activity state: the person declined.
  ///
  /// In en, this message translates to:
  /// **'You declined'**
  String get assistantsActivityDeclined;

  /// Activity state: nobody answered, so nothing was changed.
  ///
  /// In en, this message translates to:
  /// **'No answer in time, nothing changed'**
  String get assistantsActivityTimedOut;

  /// Activity state: the app disconnected or gave up before the person answered.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn before you answered, nothing changed'**
  String get assistantsActivityWithdrawn;

  /// Activity state: accepted changes no longer fitted, so none was made.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t be applied'**
  String get assistantsActivityNotApplied;

  /// Activity detail: how many of the changes asked for were made.
  ///
  /// In en, this message translates to:
  /// **'{applied} of {total} applied'**
  String assistantsActivityApplied(int applied, int total);

  /// Activity state: undone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get assistantsActivityUndone;

  /// Activity state: undone except for what the person had edited since.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Partly undone: {count} stayed, edited since} other{Partly undone: {count} stayed, edited since}}'**
  String assistantsActivityPartlyUndone(int count);

  /// Activity detail: how many times the same thing was read.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} time} other{{count} times}}'**
  String assistantsActivityTimes(int count);

  /// Screen reader label of an entry's Undo button; what is the entry text.
  ///
  /// In en, this message translates to:
  /// **'Undo: {what}'**
  String assistantsActivityUndoFor(String what);

  /// Message when an entry can no longer be undone.
  ///
  /// In en, this message translates to:
  /// **'This can’t be undone any more.'**
  String get assistantsActivityCantUndo;

  /// Projects page and project picker: hint of the field that narrows the list to projects whose title, outcome or area matches.
  ///
  /// In en, this message translates to:
  /// **'Find a project'**
  String get projectsFindHint;

  /// Projects list (phone): quiet count of a project's open next actions at the end of its row.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} next} other{{count} next}}'**
  String projectNextShort(int count);

  /// Project picker: heading of the up to three projects most recently picked.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get projectPickerRecent;

  /// Project picker: shown when the find field matches no project; opens the new-project form with this title.
  ///
  /// In en, this message translates to:
  /// **'Create project \"{name}\"'**
  String projectPickerCreateNamed(String name);

  /// Project picker: heading of found projects that are on hold, someday, completed or dropped, which cannot be picked.
  ///
  /// In en, this message translates to:
  /// **'Not active'**
  String get projectPickerNotActive;

  /// Project picker: note under the Not active heading explaining why those projects cannot be picked.
  ///
  /// In en, this message translates to:
  /// **'Make a project active to move items into it.'**
  String get projectPickerNotActiveHint;

  /// Do page, desktop: chip on the day line standing for timed Calendar items too crowded to label. count is how many; start and end are times such as '7:00 PM'.
  ///
  /// In en, this message translates to:
  /// **'+{count} · {start}–{end}'**
  String dayLineMoreChip(int count, String start, String end);

  /// Do page, desktop: screen-reader label and tooltip of the day line's '+N' chip. start and end are times.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} more item, {start} to {end}} other{{count} more items, {start} to {end}}}'**
  String dayLineMoreLabel(int count, String start, String end);

  /// Do page, desktop: heading of the panel the day line's '+N' chip opens. start and end are times.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item · {start}–{end}} other{{count} items · {start}–{end}}}'**
  String dayLineClusterTitle(int count, String start, String end);

  /// Do page, desktop: link at the foot of the day line's '+N' panel that opens the Calendar list.
  ///
  /// In en, this message translates to:
  /// **'Open in Calendar'**
  String get dayLineOpenCalendar;

  /// Do page, desktop: second line of a day line label once a timed Calendar item's time has passed and it is still open. time is its start, such as '9:00 AM'.
  ///
  /// In en, this message translates to:
  /// **'{time} · not done'**
  String dayLineNotDone(String time);

  /// Do page, desktop: heading of the group of Calendar items that need attention now (past due, due today, or happening now).
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get doDueGroupTitle;

  /// Do page, desktop: after the Due group's count, how many of its items are late.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} late} other{{count} late}}'**
  String doDueGroupLate(int count);

  /// Desktop list row: how late a Calendar item due two or more days ago is.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day late} other{{count} days late}}'**
  String dueDaysLate(int count);

  /// Desktop list row: a repeating Calendar item last due two or more days ago and not done since. date is that day, such as 'Dec 10'. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Missed since {date}'**
  String dueMissedSince(String date);

  /// Desktop list row: a Calendar item that was due yesterday and is still open.
  ///
  /// In en, this message translates to:
  /// **'since yesterday'**
  String get dueSinceYesterday;

  /// Desktop list row: a Calendar item timed earlier today whose time has passed and that is still open. time is its start, such as '9:00 AM'.
  ///
  /// In en, this message translates to:
  /// **'since {time}'**
  String dueSinceTime(String time);

  /// Do page, desktop: date column of the pinned row for the Calendar item happening right now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get doPinnedNow;

  /// Do page, desktop: tooltip of the pinned row for the Calendar item happening right now. time is when it ends.
  ///
  /// In en, this message translates to:
  /// **'Now, until {time}'**
  String doPinnedNowUntil(String time);

  /// Do page, desktop: date column of the pinned row for the Calendar item starting soon. duration is compact, such as '20m'.
  ///
  /// In en, this message translates to:
  /// **'in {duration}'**
  String doPinnedNextIn(String duration);

  /// Next actions page header, desktop: how many next actions there are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No actions} =1{{count} action} other{{count} actions}}'**
  String doHeaderActions(int count);

  /// Next actions page header, desktop: after the action count, how many Calendar items are due now (the Due group's size).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} due} other{{count} due}}'**
  String doHeaderDue(int count);

  /// Desktop Settings switch: check the update feed once a day.
  ///
  /// In en, this message translates to:
  /// **'Check for updates automatically'**
  String get updatesAutomaticTitle;

  /// Under the automatic update switch: what the check sends.
  ///
  /// In en, this message translates to:
  /// **'Once a day, Trayzero asks trayzero.app for the latest version. Nothing about you or your lists is sent.'**
  String get updatesAutomaticSubtitle;

  /// Desktop Settings row and command palette action that checks for a new version now.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updatesCheckNow;

  /// Shown while an update check runs.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get updatesChecking;

  /// Message after a manual check finds no newer version.
  ///
  /// In en, this message translates to:
  /// **'You’re up to date'**
  String get updatesUpToDate;

  /// Message when the update check could not reach the feed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check for updates. Try again later.'**
  String get updatesCheckFailed;

  /// Desktop notice title when a newer version exists.
  ///
  /// In en, this message translates to:
  /// **'Trayzero {version} is available'**
  String updateAvailableTitle(String version);

  /// Desktop notice body for a regular update (Windows/Linux: the app opens the download).
  ///
  /// In en, this message translates to:
  /// **'Download the new version, then open it to install.'**
  String get updateAvailableBody;

  /// Desktop notice body for an update marked critical.
  ///
  /// In en, this message translates to:
  /// **'This update fixes an important problem. Please install it soon.'**
  String get updateCriticalBody;

  /// Notice button: open the new version's download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get updateDownload;

  /// Notice button: never show this version again.
  ///
  /// In en, this message translates to:
  /// **'Skip this version'**
  String get updateSkipVersion;

  /// Notice button: hide the notice for a day.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// Notice button: open the release notes.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get updateReleaseNotes;

  /// Do page, desktop filter bar: the Context chip's value while no context is chosen, after the label 'Context' (so it reads 'Context  All').
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterContextAll;

  /// Do page, desktop filter bar: tooltip of the ✕ on the Context chip, which shows every context again.
  ///
  /// In en, this message translates to:
  /// **'Clear context filter'**
  String get filterClearContext;

  /// Do page, desktop filter bar: label of the Area chip, before its choice (so it reads 'Area  All'). Short: an Area of focus.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get filterArea;

  /// Do page, desktop filter bar: the Area chip's value while every Area is shown, after the label 'Area' (so it reads 'Area  All').
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAreaAll;

  /// Do page (desktop filter bar) and Inbox, while a filter is on. shown is how many next actions or Inbox items the filters leave; total is how many there are.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} shown'**
  String filterShownOfTotal(int shown, int total);

  /// Label of the filter chip that chooses whose items or projects show, before its choice (so it reads 'Added by  Anyone'). Shown on Next actions, Inbox and Projects only while an AI assistant added something there. Short.
  ///
  /// In en, this message translates to:
  /// **'Added by'**
  String get filterAddedBy;

  /// The same filter's chip on phones while it filters. who is 'Me', 'Assistants' or an app's name such as 'Claude Code'.
  ///
  /// In en, this message translates to:
  /// **'Added by: {who}'**
  String filterAddedByValue(String who);

  /// Choice of the 'Added by' filter that shows everything, whoever added it. Follows the label 'Added by'.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get filterAddedByAnyone;

  /// Choice of the 'Added by' filter: only what the user added. Follows the label 'Added by'.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get filterAddedByMe;

  /// Choice of the 'Added by' filter: only what AI assistants such as Claude Code added. Follows the label 'Added by'.
  ///
  /// In en, this message translates to:
  /// **'Assistants'**
  String get filterAddedByAssistants;

  /// Inbox and Projects: button that turns the 'Added by' filter off, so every item or project shows again.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get filterShowAll;

  /// Inbox and Projects: title of the empty list when the 'Added by' filter is on 'Me' and the user added none of what is there.
  ///
  /// In en, this message translates to:
  /// **'You added nothing here'**
  String get filterNothingAddedByYou;

  /// Inbox: button beside the 'Added by' filter while it shows only AI assistants' items. Selects every item shown, to file or delete them together.
  ///
  /// In en, this message translates to:
  /// **'Select these'**
  String get inboxSelectThese;

  /// Do page, desktop: after '2 upcoming actions' on the link to them, when the first one starts, joined with ' · '. date is a short date such as 'Dec 12'.
  ///
  /// In en, this message translates to:
  /// **'starts {date}'**
  String engageUpcomingStarts(String date);

  /// Desktop Do list row: tooltip and spoken label of the dash in the time column of an action whose time estimate is not set.
  ///
  /// In en, this message translates to:
  /// **'No time estimate'**
  String get itemRowNoEstimate;

  /// Projects page: tooltip and screen-reader label of the menu that chooses how projects are ordered within their sections.
  ///
  /// In en, this message translates to:
  /// **'Sort projects'**
  String get projectsSortTooltip;

  /// Projects page, desktop bar: the sort menu's button. order is the current choice, projectsSortName or projectsSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Sort: {order}'**
  String projectsSortButton(String order);

  /// Projects page sort menu: projects in alphabetical order by title (the default).
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get projectsSortName;

  /// Projects page sort menu: the most recently edited projects first.
  ///
  /// In en, this message translates to:
  /// **'Recently changed'**
  String get projectsSortRecent;

  /// Name of the checklist inside a task (ADR 0037); heading in the editor and label of the 1/3 pill. Never call its items steps or actions: those belong to projects.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklistTitle;

  /// How many checklist items are ticked, beside the Checklist heading, e.g. 1 of 3.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String checklistProgress(int done, int total);

  /// Button in the item editor that starts a checklist.
  ///
  /// In en, this message translates to:
  /// **'Add checklist'**
  String get checklistAdd;

  /// Button after the last checklist item.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get checklistAddItem;

  /// Placeholder of an empty checklist item.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get checklistNewItem;

  /// Tooltip of the button that removes one checklist item.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get checklistRemoveItem;

  /// Snackbar with Undo after removing one checklist item.
  ///
  /// In en, this message translates to:
  /// **'Item removed.'**
  String get checklistItemRemoved;

  /// Checklist menu: clears every tick.
  ///
  /// In en, this message translates to:
  /// **'Untick all'**
  String get checklistUntickAll;

  /// Checklist menu: removes the whole checklist, not the task.
  ///
  /// In en, this message translates to:
  /// **'Delete checklist'**
  String get checklistDelete;

  /// Snackbar with Undo.
  ///
  /// In en, this message translates to:
  /// **'Checklist deleted.'**
  String get checklistDeleted;

  /// Checklist menu: the task becomes a project and each open checklist item one of its actions.
  ///
  /// In en, this message translates to:
  /// **'Turn into project'**
  String get checklistTurnIntoProject;

  /// Snackbar with Undo after Turn into project.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Turned into a project with {count} action.} other{Turned into a project with {count} actions.}}'**
  String checklistBecameProject(int count);

  /// Button under the notes when they contain [ ] or [x] lines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Turn {count} line into a checklist} other{Turn {count} lines into a checklist}}'**
  String checklistFromNotes(int count);

  /// Snackbar with Undo after turning lines of the notes into a checklist.
  ///
  /// In en, this message translates to:
  /// **'Moved from notes to the checklist.'**
  String get checklistFromNotesDone;

  /// Shown after the last checklist item, followed by a Mark complete button.
  ///
  /// In en, this message translates to:
  /// **'All ticked.'**
  String get checklistAllTicked;

  /// Row menu: opens the checklist under the row; also the tooltip of the 1/3 pill.
  ///
  /// In en, this message translates to:
  /// **'Show checklist'**
  String get checklistShow;

  /// Row menu: closes the checklist under the row.
  ///
  /// In en, this message translates to:
  /// **'Hide checklist'**
  String get checklistHide;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'ko',
    'pl',
    'pt',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
