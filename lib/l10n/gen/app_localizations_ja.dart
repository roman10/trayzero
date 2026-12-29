// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get assistantsPlanPhase => '進行中のフェーズ';

  @override
  String get assistantsPlanLeaving => '次のアクションから外れる項目';

  @override
  String get assistantsPlanEntering => '次のアクションに加わる項目';

  @override
  String get assistantsPlanEnd => '末尾';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get add => '追加';

  @override
  String get ok => 'OK';

  @override
  String get next => '次へ';

  @override
  String get back => '戻る';

  @override
  String get skip => 'スキップ';

  @override
  String get done => '完了';

  @override
  String get undo => '元に戻す';

  @override
  String get retry => '再試行';

  @override
  String get settings => '設定';

  @override
  String get enable => '有効にする';

  @override
  String get none => 'なし';

  @override
  String get notSet => '未設定';

  @override
  String get search => '検索';

  @override
  String get select => '選択';

  @override
  String get selectItemsHint => '変更する項目をタップ';

  @override
  String get selectAll => 'すべて選択';

  @override
  String get selectNone => '選択解除';

  @override
  String get inbox => '受信箱';

  @override
  String get projects => 'プロジェクト';

  @override
  String get review => 'レビュー';

  @override
  String get more => 'その他';

  @override
  String get navInbox => '受信箱';

  @override
  String get navDo => '実行';

  @override
  String get navProjects => 'プロジェクト';

  @override
  String get navReview => 'レビュー';

  @override
  String get navMore => 'その他';

  @override
  String get capture => '収集';

  @override
  String get clarify => '処理';

  @override
  String get organize => '整理';

  @override
  String get reflect => 'レビュー';

  @override
  String get engage => '実行';

  @override
  String get nextAction => '次の行動';

  @override
  String get waitingFor => '連絡待ち';

  @override
  String get someday => 'いつか';

  @override
  String get somedayMaybe => 'いつか / たぶん';

  @override
  String get reference => '資料';

  @override
  String get calendar => 'カレンダー';

  @override
  String get project => 'プロジェクト';

  @override
  String get completed => '完了済み';

  @override
  String get scheduled => '予定済み';

  @override
  String get needsClarifying => '要処理';

  @override
  String get howGtdWorks => 'GTDの仕組み';

  @override
  String get whatIsGtd => 'GTDとは？';

  @override
  String get onboardingPage1Title => '頭の中を空にしよう';

  @override
  String get onboardingPage1Body =>
      '気になっていること——タスク、アイデア、心配ごと——をすべて受信箱に入れましょう。整理するのは後で。まずは頭の中を空にすることが大切です。';

  @override
  String get onboardingPage2Title => '一つずつ処理していく';

  @override
  String get onboardingPage2Body =>
      '処理フローでは、収集した項目を一つずつGTDの判断ツリーに沿って整理します。行動できる？2分以内で終わる？人に任せる？プロジェクト？それとも次の行動？';

  @override
  String get onboardingPage3Title => '時間があるときに実行';

  @override
  String get onboardingPage3Body =>
      '「実行」タブでは、状況・エネルギー・使える時間で次の行動を絞り込めます。今やれることがいつでも一目でわかります。';

  @override
  String get onboardingPage4Title => 'レビューで信頼できる仕組みに';

  @override
  String get onboardingPage4Body =>
      '週次レビューがシステムを健全に保ちます。週に一度、すべてのリストに目を通し、受信箱を空にして、先を見渡しましょう。';

  @override
  String get onboardingSeedTitle => '準備完了です';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return 'デフォルトの状況（@phone、@computer、@errands、@home、@office、@anywhere、@waiting）を最初から用意しています。$more → $contexts からいつでも追加・編集できます。';
  }

  @override
  String get onboardingSeedSampleLabel => 'サンプルプロジェクトを追加';

  @override
  String get onboardingSeedSampleSubtitle =>
      'スタータープロジェクトといくつかの項目を追加して、空っぽの状態を解消します。';

  @override
  String get projectSectionActive => '進行中';

  @override
  String get projectSectionUnfiled => '未分類';

  @override
  String get projectSectionOnHold => '保留中';

  @override
  String get projectSectionDropped => '中止';

  @override
  String get sampleProjectTitle => 'GTDを最大限に活用する';

  @override
  String get sampleProjectOutcome => '毎日受信箱をゼロにし、毎週金曜日に週次レビューを行う。';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return '$moreの「$guide」を読む';
  }

  @override
  String get sampleItemEmptyEmail => 'メールの受信箱をここへ空にする';

  @override
  String get sampleItemScheduleReview => '毎週金曜日の週次レビューを繰り返し予定に入れる';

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
  String get onboardingFinish => 'はじめる';

  @override
  String get inboxEmptyTitle => '受信箱ゼロ';

  @override
  String get inboxEmptyMessage =>
      '処理する項目はありません。気になっていることを頭から出すには「収集」をタップ——あとでまとめて処理できます。';

  @override
  String get inboxEmptyMessageDesktop =>
      '処理する項目はありません。気になっていることを頭から出すには「収集」をクリック——あとでまとめて処理できます。';

  @override
  String get inboxEmptyAction => '何か収集する';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '処理待ち $count 件',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => 'すべての詳細を編集';

  @override
  String get processInbox => '受信箱を処理';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を削除しますか？',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody => '添付ファイルも含めて完全に削除されます。この操作は取り消せません。';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を削除しました。',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を完了しました。',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件をプロジェクトに振り分けました。',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件をプロジェクトに関連付けました。処理するまで受信箱に残ります。',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を$destinationに移動しました。',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return '$count 件選択中';
  }

  @override
  String captureShowProjects(int count) {
    return '$count件のプロジェクトをすべて表示';
  }

  @override
  String get captureTitle => '頭の中を空に';

  @override
  String get captureHint => '気になっていることは？';

  @override
  String get captureToInbox => '受信箱に収集';

  @override
  String get captureNotesHint => 'メモ（任意）';

  @override
  String get captureEmptyError => '収集する内容を入力してください';

  @override
  String get captureSubmit => '受信箱に追加';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を受信箱に追加',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件（1行に1件）',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => '1件にまとめる';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'カンマで$count件に分けますか？',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => '分ける';

  @override
  String get captureNotesEachItem => 'メモは各項目に追加されます';

  @override
  String get dictate => '音声入力';

  @override
  String get stopDictation => '音声入力を停止';

  @override
  String get dictationUnavailable => '音声入力を利用できません。引き続き文字を入力できます。';

  @override
  String get processTitle => '受信箱を処理';

  @override
  String get processCompleteTitle => '受信箱ゼロ！';

  @override
  String get processCompleteNoItems => '処理する項目はありません。';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return '$filed 件を振り分け、$doneNow 件を2分以内で片付け、$trashed 件を削除しました。お疲れさまでした。';
  }

  @override
  String processStepCounter(int step, int total) {
    return 'ステップ $step / $total';
  }

  @override
  String processItemsRemaining(int count) {
    return '残り $count 件';
  }

  @override
  String get previousStepTooltip => '前のステップ';

  @override
  String get skipItemTooltip => 'スキップ';

  @override
  String get actionableQuestion => '行動を起こす必要がありますか？';

  @override
  String get actionableYes => 'はい——やることがある';

  @override
  String get thirdTab => '3番目のタブ';

  @override
  String get referenceInReview => '資料はレビューから開けます。';

  @override
  String get projectsInMore => 'プロジェクトは「その他」から開けます。';

  @override
  String get referenceRename => 'セクション名を変更';

  @override
  String get referenceRemove => 'セクションを削除';

  @override
  String referenceRemoveTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String referenceRemoveBody(int count) {
    return '未分類に戻る資料の件数：$count。';
  }

  @override
  String get referenceNameTaken => '同じ名前のセクションが既にあります。';

  @override
  String get referenceFindSection => 'セクションを検索';

  @override
  String get referenceSearchHint => 'セクション、項目、メモを検索';

  @override
  String referenceCreateNamed(String name) {
    return '「$name」を作成';
  }

  @override
  String get referenceNewSectionAction => '新しいセクション…';

  @override
  String get actionableReference => 'いいえ——資料として残す';

  @override
  String get actionableSomeday => 'いいえ——いつか / たぶん';

  @override
  String get actionableTrash => '削除';

  @override
  String get twoMinQuestion => '2分以内で終わりますか？';

  @override
  String get twoMinYes => 'はい——今すぐやる';

  @override
  String get delegateQuestion => '誰かに任せられますか？';

  @override
  String get waitingOnPromptTitle => '誰の連絡待ちですか？';

  @override
  String get waitingOnPromptHint => '名前またはシステム';

  @override
  String get recurrencePrompt => '繰り返す？';

  @override
  String get recurrenceOff => '繰り返さない';

  @override
  String get capturedLabel => '収集済み';

  @override
  String get processEditCaptured => 'タイトルとメモを編集';

  @override
  String get clarifyNotActionable => '行動不要';

  @override
  String get clarifyActionableLadder => '行動が必要：最初に「はい」と答える質問';

  @override
  String get clarifyMultiStepQuestion => '複数のステップが必要ですか？';

  @override
  String get clarifyDayQuestion => '特定の日に行うことですか？';

  @override
  String get clarifyDoItNow => '今すぐやる';

  @override
  String get clarifyKeepAsReference => '資料として残す';

  @override
  String get clarifyFileWaiting => '連絡待ちに移動';

  @override
  String clarifyCapturedOn(String date) {
    return '収集日時：$date';
  }

  @override
  String get clarifyMoveHint => '別の項目へ移動';

  @override
  String get listKeysMoveHint => '移動';

  @override
  String get showKeyHints => 'キーのヒントを表示';

  @override
  String get hideKeyHints => 'キーのヒントを隠す';

  @override
  String get keySpace => 'スペース';

  @override
  String get engageTitle => '今すぐ実行';

  @override
  String engageUpcomingCount(int count) {
    return '今後の行動 $count 件';
  }

  @override
  String engageNextAvailable(String date) {
    return '次に開始できるのは$dateです。';
  }

  @override
  String get engageViewUpcoming => '今後の行動を見る';

  @override
  String get engageUpcomingTitle => '今後の行動';

  @override
  String get engageEmptyTitle => '次の行動はまだありません';

  @override
  String get engageEmptyMessage => '何かを収集するか、受信箱を処理して次の行動リストを作りましょう。';

  @override
  String get engageInlineEmpty => '次の行動はまだありません — 何か収集するか、受信箱を処理しましょう。';

  @override
  String get engageOpenInbox => '受信箱を開く';

  @override
  String get engageNoMatchTitle => '一致するものがありません';

  @override
  String get hardLandscape => 'カレンダー';

  @override
  String get hardLandscapeSubtitle => '今日が期限・期限超過';

  @override
  String get filterAllContexts => 'すべての状況';

  @override
  String get filterNoContext => '状況なし';

  @override
  String get filterAnyTime => '時間問わず';

  @override
  String get filterUnder5m => '< 5分';

  @override
  String get filterUnder15m => '< 15分';

  @override
  String get filterUnder30m => '< 30分';

  @override
  String get filterUnder1h => '< 1時間';

  @override
  String get filterAnyEnergy => 'エネルギー問わず';

  @override
  String get filterTime => '時間';

  @override
  String get filterTimeAny => '指定なし';

  @override
  String get filterEnergyAny => '指定なし';

  @override
  String get dayLineLabel => '今日の予定';

  @override
  String dayLineFitButton(String duration, String title) {
    return '$titleまであと$duration。収まるものを表示';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '$titleまであと$duration';
  }

  @override
  String dayLineFitActive(String duration) {
    return '$duration以内に収まるものを表示中';
  }

  @override
  String dayLineNow(String time) {
    return '現在 $time';
  }

  @override
  String get energyLow => '低';

  @override
  String get energyMedium => '中';

  @override
  String get energyHigh => '高';

  @override
  String get projectsTitle => 'プロジェクト';

  @override
  String get newProject => '新規プロジェクト';

  @override
  String get organizeLooseActionsTooltip => '未整理の行動を整理';

  @override
  String get projectsEmptyTitle => 'プロジェクトはまだありません';

  @override
  String get projectsEmptyMessage =>
      'プロジェクトとは、複数の行動が必要な成果のことです。関連する次の行動をまとめ、目指す結果に向けて進めるために作成しましょう。';

  @override
  String get projectMissingNextAction => '次の行動が未設定です';

  @override
  String get organizeActionsTitle => '行動を整理';

  @override
  String get organizeEmptyTitle => '未整理のものはありません';

  @override
  String get organizeEmptyMessage =>
      'すべての次の行動がプロジェクトに紐づいています。新しく未割り当ての行動が出てきたら、ここで整理できます。';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件をプロジェクトに割り当て',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => '次の行動を追加';

  @override
  String get addNextActionHint => '例：サラにスケジュールをメール';

  @override
  String projectActionAdded(String title) {
    return '追加しました：$title';
  }

  @override
  String get addExistingActions => '既存の行動を追加';

  @override
  String get noUnassignedActionsMessage => '取り込める未割り当ての次の行動はありません。';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を追加',
    );
    return '$_temp0';
  }

  @override
  String get editProject => 'プロジェクトを編集';

  @override
  String get projectName => 'プロジェクト名';

  @override
  String get projectNameHint => '例：新しいウェブサイトを公開する';

  @override
  String get projectNameRequired => 'プロジェクト名を入力してください';

  @override
  String get areaOfFocusOptional => '関心領域（任意）';

  @override
  String get projectDefaultContext => '新しい行動のデフォルトの状況';

  @override
  String get unfiledOption => '— 未分類 —';

  @override
  String get dueDate => '期限';

  @override
  String get deleteProjectConfirmTitle => 'プロジェクトを削除しますか？';

  @override
  String get deleteProjectWarning => '紐づいた項目は宙に浮きますが、削除はされません。';

  @override
  String get addActionFab => '行動を追加';

  @override
  String get projectOutcomeHint => '「完了」とはどんな状態？';

  @override
  String get outcomeSection => '成果';

  @override
  String get nextActionsSection => '次の行動';

  @override
  String get noNextActionsMessage => '次の行動はまだありません。';

  @override
  String get statusTooltip => 'ステータス';

  @override
  String get reviewTitle => 'レビュー';

  @override
  String get weeklyReviewCardTitle => '週次レビュー';

  @override
  String get weeklyReviewCardSubtitle =>
      '受信箱、リスト、プロジェクトを一通り見直しましょう。システムを信頼し続けるための習慣です。';

  @override
  String get calendarEmpty => '特定の日に紐づいた項目はありません。';

  @override
  String get waitingForEmpty => '依頼中の項目はありません。';

  @override
  String get somedayEmpty => 'いつか / たぶんの項目はありません。';

  @override
  String get referenceEmpty => '資料はまだありません';

  @override
  String get referenceEmptyMessage =>
      '受信箱の項目を「資料」として処理すると、ここに保存されます。セクションに分けることもできます。';

  @override
  String get completedThisWeek => '今週完了したもの';

  @override
  String get completedThisWeekEmpty => '今週はまだ完了した項目がありません。';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => '要再判断';

  @override
  String get calendarTodayAndUpcoming => '今日とこれから';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件が期限切れ',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => '頭の中を空にする';

  @override
  String get reviewStep1Body => '気になっていることをすべて受信箱に入れて、システムを信頼できる状態にしましょう。';

  @override
  String get reviewStep2Title => '受信箱をゼロまで処理';

  @override
  String get reviewStep2Body => '判断ツリーに沿って一つずつ処理し、受信箱を空にします。';

  @override
  String get reviewStep3Title => '次の行動を見直す';

  @override
  String get reviewStep3Body =>
      'すべての行動にざっと目を通します。終わった？完了にチェック。古い？編集または削除。まだ有効？そのままで。';

  @override
  String get reviewStep4Title => '連絡待ちリストを見直す';

  @override
  String get reviewStep4Body => '返事は来ていますか？フォローアップが必要ですか？更新するか削除しましょう。';

  @override
  String get reviewStep5Title => 'すべてのプロジェクトを見直す';

  @override
  String get reviewStep5Body =>
      '各プロジェクトの成果を確認しましょう。停滞しているプロジェクトに次のアクションを追加するか、保留または完了にします。連絡待ちや予定済みの作業も進捗として扱います。';

  @override
  String get reviewStep6Title => '振り返りと見通し';

  @override
  String get reviewStep6Body =>
      '先週のカレンダーで、フォローアップが必要なものはありますか？今後2週間に向けて、今のうちに準備できることはありますか？';

  @override
  String get reviewStep7Title => 'いつか / たぶんを見直す';

  @override
  String get reviewStep7Body => '今こそ取り組むべきものはありますか？プロジェクトや次の行動に格上げしましょう。';

  @override
  String reviewStepCounter(int step, int total) {
    return 'ステップ $step / $total';
  }

  @override
  String reviewNextStep(String step) {
    return '次へ: $step';
  }

  @override
  String get finishReview => 'レビューを終える';

  @override
  String get reviewCompleteSnackbar => '週次レビュー完了';

  @override
  String get searchHint => '項目・メモを検索';

  @override
  String get commandPaletteTitle => '検索とコマンド';

  @override
  String get commandPaletteHint => '項目を検索、またはコマンドを入力';

  @override
  String get commandPaletteGoTo => '移動';

  @override
  String get commandPaletteActions => 'アクション';

  @override
  String get commandPaletteItems => '項目';

  @override
  String get commandPaletteShowAllInSearch => '検索ですべて表示';

  @override
  String get commandPaletteStartReview => '週次レビューを開始';

  @override
  String get commandPaletteSelectedItem => '選択中の項目';

  @override
  String get commandPaletteSetDueDate => '期限を設定';

  @override
  String get searchMinChars => '2文字以上入力してください';

  @override
  String get clearFilters => 'フィルターをクリア';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String searchNoResults(String query) {
    return '「$query」に一致するものがありません';
  }

  @override
  String get searchNoMatchTitle => '一致するものがありません';

  @override
  String get searchNoMatchMessage =>
      '現在のフィルター条件に合う結果がありません。条件を広げるかフィルターを解除してください。';

  @override
  String get filterAllProjects => 'すべてのプロジェクト';

  @override
  String get filterCompleted => '完了済み';

  @override
  String get statusInbox => '受信箱';

  @override
  String get statusNext => '次の行動';

  @override
  String get statusWaiting => '連絡待ち';

  @override
  String get statusSomeday => 'いつか';

  @override
  String get statusReference => '資料';

  @override
  String get appearanceSection => '外観';

  @override
  String get themeLabel => 'テーマ';

  @override
  String get themeFollowSystem => 'システム設定';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get hapticFeedback => '触覚フィードバック';

  @override
  String get homeScreenWidgetsSection => 'ホーム画面ウィジェット';

  @override
  String get widgetAuto => '自動';

  @override
  String get widgetBackground => '背景';

  @override
  String get widgetOpacity => '背景の不透明度';

  @override
  String get widgetForeground => '文字とアイコン';

  @override
  String get widgetTransparent => '透明';

  @override
  String get widgetSolid => '不透明';

  @override
  String get widgetResetColors => '色をリセット';

  @override
  String get widgetContrastOverride =>
      '不透明度が75%以上の場合、文字とアイコンの色は背景に合わせて自動で調整されます。';

  @override
  String get widgetContrastHint => '壁紙に合わせて、読みやすい文字色を選んでください。';

  @override
  String get widgetClockLabel => '時刻と日付を表示';

  @override
  String get widgetTextLabel => 'ウィジェットの文字';

  @override
  String get widgetTextStandard => '標準';

  @override
  String get widgetTextCompact => 'コンパクト';

  @override
  String get widgetTextDescription =>
      'コンパクトにすると、より多くのタスクを表示できます。ウィジェットは引き続き端末の文字サイズに従います。';

  @override
  String get languageLabel => '言語';

  @override
  String get languageFollowSystem => 'システムのデフォルト';

  @override
  String get firstWeekdayLabel => '週の始まり';

  @override
  String get firstWeekdaySystem => '自動';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day（デバイスの地域に基づく）';
  }

  @override
  String get contextsLabel => '状況';

  @override
  String get areasOfFocusLabel => '関心領域';

  @override
  String get sidebarActiveProjects => '進行中のプロジェクト';

  @override
  String get widenSidebar => 'サイドバーを広げる';

  @override
  String get narrowSidebar => 'サイドバーを狭める';

  @override
  String get sidebarWidth => 'サイドバーの幅';

  @override
  String get calendarSyncLabel => 'カレンダー同期';

  @override
  String get remindersSection => 'リマインダー';

  @override
  String get weeklyReviewNudge => '週次レビューのお知らせ';

  @override
  String get weeklyReviewNudgeDescription => '毎週金曜日の16時にリマインドします。';

  @override
  String get remindBeforeDue => '期限の前にリマインドする';

  @override
  String get remindBeforeDueOff => 'オフ・期限時刻にのみ通知';

  @override
  String get deferSurfaceLabel => '時刻のない項目を通知する時刻';

  @override
  String get deferSurfaceDescription => '開始日、期限、終日の項目が対象です';

  @override
  String get checkingNotificationStatus => '通知ステータスを確認中…';

  @override
  String exportBackupError(String error) {
    return '書き出しに失敗しました：$error';
  }

  @override
  String get weeklyBackupReminder => '毎週バックアップを促す';

  @override
  String get weeklyBackupReminderDescription => '毎週日曜の朝に、書き出して保存するようお知らせします。';

  @override
  String notificationDueTitle(String title) {
    return '期限：$title';
  }

  @override
  String notificationSoonTitle(String title) {
    return 'まもなく：$title';
  }

  @override
  String notificationReadyTitle(String title) {
    return '開始可能：$title';
  }

  @override
  String get notificationReadyBody => '延期された項目が利用可能になりました。';

  @override
  String get notificationWeeklyReviewTitle => '週次レビューの時間です';

  @override
  String get notificationWeeklyReviewBody =>
      '受信箱・リスト・プロジェクトを見直して、システムを信頼できる状態に保ちましょう。';

  @override
  String get notificationBackupTitle => 'Trayzero のデータをバックアップしましょう';

  @override
  String notificationBackupBody(String more, String backup) {
    return '$more → $backup を開いて、この端末以外の場所にコピーを保存しましょう。';
  }

  @override
  String get notificationActionSnooze => '1日スヌーズ';

  @override
  String get notificationActionSnooze10Minutes => '10分スヌーズ';

  @override
  String get notificationActionSnooze1Hour => '1時間スヌーズ';

  @override
  String get notificationActionSnoozeTomorrow => '明日までスヌーズ';

  @override
  String get notificationActionDoneShort => '完了';

  @override
  String get notificationActionSnooze1HourShort => '1時間後';

  @override
  String get notificationActionSnoozeTomorrowShort => '明日';

  @override
  String get snoozeRemindsAgain => '再通知';

  @override
  String get snoozeCancel => 'スヌーズを解除';

  @override
  String get notificationActionDone => '完了にする';

  @override
  String get notificationActionMoveToNextActions => '次の行動へ移動';

  @override
  String get notificationActionStartReview => 'レビューを始める';

  @override
  String get notificationActionBackUpNow => '今すぐバックアップ';

  @override
  String get notificationChannelName => 'リマインダー';

  @override
  String get notificationChannelDescription => 'タスクとレビューに関する Trayzero のリマインダー';

  @override
  String get importConfirmTitle => 'このバックアップを読み込みますか？';

  @override
  String importConfirmBody(String sections) {
    return '$sections が追加または更新されます。\n\n同じIDの既存データはバックアップの内容で上書きされます。この操作は取り消せません。';
  }

  @override
  String get importButton => '読み込み';

  @override
  String get importFromPasteTitle => 'バックアップJSONを貼り付け';

  @override
  String get importFromPasteDescription => '代わりにバックアップのテキストを貼り付けます。';

  @override
  String get pasteBackupHint => 'バックアップJSONを貼り付け…';

  @override
  String get crashReports => 'クラッシュレポートを送信';

  @override
  String get crashReportsDescription =>
      'Sentry経由でクラッシュとエラーの匿名レポートを送信します。個人情報は収集しません。初期設定はオフです。';

  @override
  String get crashReportsEnabled => '次回起動時からクラッシュレポートが送信されます';

  @override
  String get crashReportsDisabled => 'クラッシュレポートを無効にしました';

  @override
  String get showOnboardingAgain => 'オンボーディングをもう一度表示';

  @override
  String get versionLabel => 'バージョン';

  @override
  String get settingsFooter =>
      'ローカルファースト。データはこの端末に保存されます。デビッド・アレン氏の「Getting Things Done」メソッドにインスパイアされました。';

  @override
  String get editTitle => '編集';

  @override
  String get saveError => '変更を保存できませんでした。もう一度お試しください。';

  @override
  String get itemDeletedWhileEditing => 'この項目は削除されたため、最新の変更は保存されませんでした。';

  @override
  String get savedIndicator => '保存済み';

  @override
  String get inspectorSaving => '保存中…';

  @override
  String get inspectorNotSaved => '未保存';

  @override
  String get titleLabel => 'タイトル';

  @override
  String get titleRequired => 'タイトルを入力してください';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return 'タイトルは必須です。このまま離れると「$title」のままになります。';
  }

  @override
  String get notesLabel => 'メモ';

  @override
  String get statusSection => 'ステータス';

  @override
  String get contextSection => '状況';

  @override
  String get energySection => 'エネルギー';

  @override
  String get timeEstimateSection => '所要時間';

  @override
  String get waitingOnSection => '連絡待ち';

  @override
  String get waitingOnHint => '誰の・何の連絡待ちですか？';

  @override
  String get projectSection => 'プロジェクト';

  @override
  String get datesSection => '日付';

  @override
  String get dueLabel => '期限';

  @override
  String get dueByLabel => '期限';

  @override
  String dueByDate(String date) {
    return '$dateまで';
  }

  @override
  String get deadlineBeforeStart => '期限は開始日以降にしてください。';

  @override
  String get deferUntilLabel => '保留期限';

  @override
  String get repeatSection => '繰り返し';

  @override
  String get recurrenceNeedsDeferHint =>
      '繰り返しを有効にするには、上の「保留期限」を設定してください——繰り返しはその日付を進めることで機能します。';

  @override
  String get recurrenceNeedsDueDateHint =>
      '繰り返しを有効にするには、上の「期限」または「保留期限」を設定してください——繰り返しはその日付を進めることで機能します。';

  @override
  String get recurrenceExplanation => 'この項目を完了すると、日付がずれた次のインスタンスが作成されます。';

  @override
  String get recurrenceNoDateNextActionError =>
      '繰り返しが設定されていますが、「保留期限」がないため、完了しても次の繰り返しは作成されません。上で保留期限を設定するか、繰り返しをオフにしてください。';

  @override
  String get recurrenceNoDateError =>
      '繰り返しが設定されていますが、「期限」または「保留期限」がないため、完了しても次の繰り返しは作成されません。上で日付を設定するか、繰り返しをオフにしてください。';

  @override
  String get attachmentsSection => '添付ファイル';

  @override
  String get markComplete => '完了にする';

  @override
  String get inspectorMove => '移動…';

  @override
  String get moreDetails => 'その他の詳細';

  @override
  String get reopen => '再開';

  @override
  String get deleteItemConfirmTitle => '項目を削除しますか？';

  @override
  String get deleteItemConfirmBody => 'この操作は取り消せません。';

  @override
  String get completeError => 'この項目を完了にできませんでした。';

  @override
  String get reopenError => 'この項目を再開できませんでした。';

  @override
  String get remindersBlockedWarning => 'システム設定で通知がブロックされています——通知は届きません。';

  @override
  String get remindersOffWarning => '通知がオフになっています——通知は届きません。';

  @override
  String get preciseReminderOffWarning =>
      '精密な通知タイミングがオフです——短い時間のリマインダーは遅れる可能性があります。';

  @override
  String get allowExactAlarms => '正確なアラームを許可';

  @override
  String get noContextsAvailable => '状況がまだありません——設定から追加してください。';

  @override
  String get noActiveProjects => '進行中のプロジェクトはまだありません。';

  @override
  String get attachmentPhoto => '写真';

  @override
  String get attachmentCamera => 'カメラ';

  @override
  String get attachmentVoiceMemo => 'ボイスメモ';

  @override
  String get attachmentStop => '停止';

  @override
  String get remove => '削除';

  @override
  String get imageViewerClose => '閉じる';

  @override
  String imageViewerCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String attachmentPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真$count枚',
    );
    return '$_temp0';
  }

  @override
  String attachmentAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ボイスメモ$count件',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ファイル$count件',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => '関心領域';

  @override
  String get useProjectArea => 'プロジェクトの領域を使う';

  @override
  String projectAreaName(String name) {
    return '$name（プロジェクトから継承）';
  }

  @override
  String get filterNoArea => '領域なし';

  @override
  String get filterAllAreas => 'すべての領域';

  @override
  String get areasUsage =>
      'タスクやプロジェクトの詳細で領域を設定できます。次のアクションではフィルターで領域を切り替えられます。';

  @override
  String get areasTitle => '関心領域';

  @override
  String get newArea => '新規領域';

  @override
  String get renameArea => '領域の名前を変更';

  @override
  String get areasEmptyMessage => '家事、学校、個人などの領域を作成して、タスクやプロジェクトをまとめましょう。';

  @override
  String get areaNameHint => '例：健康、キャリア、家族';

  @override
  String deleteAreaConfirmTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get deleteAreaWarning => 'タスクやプロジェクトは保持され、この領域への割り当てが解除されます。';

  @override
  String get contextsTitle => '状況';

  @override
  String get newContext => '新規状況';

  @override
  String get editContext => '状況を編集';

  @override
  String get contextsEmptyMessage =>
      '状況はまだありません。状況は、どこで・何を使って行動できるかをタグ付けします（@phone、@home、@errands）。';

  @override
  String get nameLabel => '名前';

  @override
  String get iconLabel => 'アイコン';

  @override
  String get colorLabel => '色';

  @override
  String deleteContextConfirmTitle(String name) {
    return '$name を削除しますか？';
  }

  @override
  String get deleteContextWarning => 'この状況を使っている項目からは外されます。';

  @override
  String get contextNameTaken => '同じ名前の状況が既にあります。';

  @override
  String get calendarSyncTitle => 'カレンダー同期';

  @override
  String get calendarSyncIntro =>
      '期限のある項目をシステムカレンダーに反映し、「#gtd」とタグ付けされた予定をTrayzeroの受信箱に取り込みます。';

  @override
  String get enableCalendarSync => 'カレンダー同期を有効にする';

  @override
  String get targetCalendar => '対象のカレンダー';

  @override
  String get calendarAccessDenied =>
      'カレンダーへのアクセスが拒否されています。対象カレンダーを選ぶには許可してください。';

  @override
  String get grantCalendarAccess => 'カレンダーへのアクセスを許可';

  @override
  String get noCalendarsAvailable =>
      '利用可能なカレンダーがまだありません。先ほどアクセスを許可した場合は、少し待ってから再試行してください。また、システムのカレンダー / アカウント設定で、アカウントの同期がオンになっているか確認してください。';

  @override
  String get mirrorOutAction => '項目をカレンダーに反映';

  @override
  String get importInAction => '#gtd の予定を受信箱に取り込み';

  @override
  String mirrorOutSuccess(int written) {
    return '$written 件をカレンダーに反映しました';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return '$written 件を反映、$removed 件の古いものを削除しました';
  }

  @override
  String importInSuccess(int count) {
    return '$count 件のカレンダー予定を取り込みました';
  }

  @override
  String get mirroringProgress => '反映中…';

  @override
  String get importingProgress => '取り込み中…';

  @override
  String get calendarSyncTip =>
      'ヒント：カレンダー予定のタイトルのどこかに「#gtd」と書いておくと、次の同期時にTrayzeroの受信箱に表示されます。';

  @override
  String get gtdDiagramTitle => 'GTDの仕組み';

  @override
  String get gtdDiagramSubtitle =>
      '気になることをすべて頭から出し、信頼できる仕組みに収める5つのステップ。ハイライトされたリストをタップするとそこに移動できます。';

  @override
  String get gtdDiagramSubtitleDesktop =>
      '気になることをすべて頭から出し、信頼できる仕組みに収める5つのステップ。ハイライトされたリストをクリックするとそこに移動できます。';

  @override
  String get gtdAttribution => 'メソッド：デビッド・アレン · gettingthingsdone.com';

  @override
  String get youAreHere => '現在地';

  @override
  String get gtdStage1Body =>
      '気になっていること——タスク、アイデア、心配ごと——をすべて受信箱に入れます。まだ整理もフィルタリングもしません。';

  @override
  String get captureHomeScreenTitle => 'ホーム画面から取り込む';

  @override
  String get captureAndroidWidgetHelp =>
      '受信箱ウィジェットを追加すると、思いついたことを取り込んでホーム画面に戻れます。項目名も表示するには、ウィジェット一覧から「受信箱リスト」を選びます。';

  @override
  String get captureWidgetManual =>
      'ホーム画面を長押しし、「ウィジェット」→「Trayzero」→「Trayzero 受信箱」を選びます。';

  @override
  String get captureAddWidget => '受信箱ウィジェットを追加';

  @override
  String get captureIosWidgetHelp =>
      'ホーム画面を長押しし、「編集」→「ウィジェットを追加」をタップします。「Trayzero」を検索して受信箱ウィジェットを選びます。項目名も表示するには、ウィジェット一覧から「受信箱リスト」を選びます。';

  @override
  String get capturePinShortcutHelp =>
      'ワンタップで使うには、Trayzeroの「受信箱に追加」アクションでショートカットを作成します。「テキスト」を「毎回尋ねる」に設定し、メニューから「ホーム画面に追加」を選びます。';

  @override
  String get captureShortcutsHelp =>
      'ショートカットでTrayzeroを探し、「受信箱に追加」を実行すると、Trayzeroを開かずにテキストを取り込めます。';

  @override
  String get captureOpenShortcuts => 'ショートカットを開く';

  @override
  String get gtdStage2Body =>
      '一つずつ取り上げて、それが何なのかを判断します。処理フローでは、各項目を次の判断ツリーに沿って整理します：';

  @override
  String get gtdStage3Body => '結果は適切なリストに収まり、頭の中に残るものはなくなります。';

  @override
  String get gtdStage3Footnote => '連絡待ち / カレンダー / いつか / 資料 は「レビュー」にあります。';

  @override
  String get gtdStage4Body => 'リストを定期的に見直しましょう——特に週次レビューで——システムを信頼できる状態に保てます。';

  @override
  String get gtdStage5Body =>
      'あとは実行するだけ——状況・時間・エネルギー・優先度から行動を選び、すっきりした頭で取り組みます。';

  @override
  String get decisionNotActionableQ => '行動を起こす必要がない？';

  @override
  String get decisionNotActionableA => 'ゴミ箱、いつか / たぶん、または資料へ';

  @override
  String get decisionTwoMinQ => '2分以内で終わる？';

  @override
  String get decisionTwoMinA => '今すぐやる';

  @override
  String get decisionDelegateQ => '誰かに任せるべき？';

  @override
  String get decisionDelegateA => '依頼 → 連絡待ち';

  @override
  String get decisionMultiStepQ => '複数のステップが必要？';

  @override
  String get decisionMultiStepA => 'プロジェクトにする';

  @override
  String get decisionOtherwiseQ => 'それ以外は';

  @override
  String get decisionOtherwiseA => '次の行動を定義する';

  @override
  String get supportTitle => 'Trayzero を応援';

  @override
  String get supportIntro =>
      'Trayzero は無料で、すべての機能が使えます。役に立ったら、少しだけ支援できます。アプリを独立した広告なしの状態で保つのに役立ちます。';

  @override
  String get supportUnavailable => '現在、支援のオプションを利用できません。';

  @override
  String get supportTipHeader => 'チップを贈る';

  @override
  String get supportTipSmall => '少額のチップ';

  @override
  String get supportTipLarge => '高額のチップ';

  @override
  String get supportSupporterYearly => 'サポーター — 年額';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / 年 · 一番お得 · 開発を応援';
  }

  @override
  String get supportSupporterMonthly => 'サポーター — 月額';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / 月 · いつでも解約可能';
  }

  @override
  String supportOpeningStore(String store) {
    return '$storeを開いています…';
  }

  @override
  String get supportRestoring => '購入を復元しています…';

  @override
  String get supportRestore => '購入を復元';

  @override
  String get supportRestoreSubtitle => 'すでにサポーターですか？この端末で復元します。';

  @override
  String get supportAutoRenewNote => 'サブスクリプションは設定で解約するまで自動更新されます。';

  @override
  String get legalPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get legalTermsOfUse => '利用規約';

  @override
  String get supportThanksTip => '本当にありがとうございます！💙';

  @override
  String get supportThanksSupporter => 'サポーターになりました — ありがとうございます！💙';

  @override
  String get supportRestored => '購入を復元しました。おかえりなさい！💙';

  @override
  String get supportRestoreNone => '以前の購入は見つかりませんでした。';

  @override
  String get supportBadgeYearly => 'サポーター · 年額';

  @override
  String get supportBadgeMonthly => 'サポーター · 月額';

  @override
  String get supportBadgeGeneric => 'サポーター';

  @override
  String get supportBadgeSubtitle => 'Trayzero を独立した状態に保ってくれてありがとう。';

  @override
  String get calendarLookupFailed =>
      '端末のカレンダーを読み込めませんでした。カレンダーアプリでアカウントの同期を確認してから、再試行してください。';

  @override
  String get calendarPermissionHelp =>
      '許可の確認が表示されない場合は、アプリの設定でカレンダーへのアクセスを許可してから戻ってください。';

  @override
  String get calendarOpenSettings => 'アプリの設定を開く';

  @override
  String get calendarSettingsFailed =>
      'アプリの設定を開けませんでした。端末の設定で Trayzero のカレンダーへのアクセスを許可してください。';

  @override
  String get calendarSelectionUnavailable =>
      '以前選択したカレンダーは利用できません。別のカレンダーを選択してください。';

  @override
  String get dockIconAmber => 'アンバー';

  @override
  String get dockIconSystem => 'システム';

  @override
  String get dockIcon => 'Dock アイコン';

  @override
  String get dockIconDescription =>
      'Trayzero の起動中に Dock に表示するアイコンを選びます。アップデート後もこの Mac で設定が保持されます。';

  @override
  String get finderIcon => 'Finder と検索でもこのアイコンを使う';

  @override
  String get finderIconInstructions =>
      'アイコンをコピーして Finder を開きます。Trayzero を選択した状態で ⌘I を押し、左上の小さなアイコンをクリックして ⌘V を押します。アップデート後は再設定が必要な場合があります。';

  @override
  String get finderIconCopyFailed => 'アイコンをコピーできませんでした。もう一度お試しください。';

  @override
  String get copyIconAndOpenFinder => 'アイコンをコピーして Finder を開く';

  @override
  String get appIcon => 'アプリアイコン';

  @override
  String get appIconAndroidDescription =>
      'アプリカラーとは別にホーム画面のアイコンを選べます。ランチャーの更新に少し時間がかかったり、端末の色合いが適用されたりする場合があります。';

  @override
  String get appIconDescription =>
      'アプリカラーとは別にアイコンを選べます。端末の色合いが適用される場合があります。iOSでは変更時に確認通知が表示されます。';

  @override
  String get appIconChangeFailed =>
      'アイコンを変更できませんでした。Trayzeroを開いた状態でもう一度お試しください。';

  @override
  String get textSizeLabel => '文字サイズ';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return 'このコンピュータで文字とアイコンを拡大・縮小します。$bigger と $smaller キーでも変更できます。';
  }

  @override
  String get textSizeBigger => '文字を大きく';

  @override
  String get textSizeSmaller => '文字を小さく';

  @override
  String get textSizeDefault => '標準の文字サイズ';

  @override
  String get textSizeReset => 'リセット';

  @override
  String get textSizeSearchTerms => 'ズーム, zoom, 拡大, 縮小, フォント';

  @override
  String get appColor => 'アプリの色';

  @override
  String get appColorDescription => 'ライトモードとダークモードで使えます。GTDリストの色の意味は変わりません。';

  @override
  String get paletteAmber => 'Trayzeroのアンバー — 標準';

  @override
  String get paletteBlue => 'ブルー';

  @override
  String get paletteCyan => 'シアン';

  @override
  String get paletteTeal => 'ティール';

  @override
  String get paletteGreen => 'グリーン';

  @override
  String get paletteViolet => 'バイオレット';

  @override
  String get paletteRose => 'ローズ';

  @override
  String get appIconNotificationNote =>
      'Androidの通知はリマインダーの設定時に選択中のアプリアイコンの色を使います。既存の通知は再設定時に更新されます。一部の端末では元のアプリアイコンが表示される場合があります。';

  @override
  String get appearanceSaveFailed => '外観を保存できませんでした。以前の設定に戻しました。';

  @override
  String mirrorOutPendingCleanup(int count) {
    return 'カレンダーの$count件の予定をまだ削除できていません。もう一度同期してください。';
  }

  @override
  String get weeklyReviewResume => '週次レビューを再開';

  @override
  String get weeklyReviewStartOver => '最初からやり直す';

  @override
  String get weeklyReviewStartOverTitle => '週次レビューを最初からやり直しますか？';

  @override
  String get weeklyReviewStartOverBody =>
      'このレビューの進捗は消去され、最初のステップからやり直します。項目やプロジェクトに加えた変更はそのまま残ります。';

  @override
  String get weeklyReviewProgressSaved => '画面を離れても進捗は保存されます。';

  @override
  String get weeklyReviewSaveError => '進捗を保存できませんでした。もう一度お試しください。';

  @override
  String get weeklyReviewActionError => '変更を保存できませんでした。もう一度お試しください。';

  @override
  String get weeklyReviewListEmpty => 'ここにはレビューする項目がありません。';

  @override
  String get weeklyReviewProjectAwaiting => '待機中または予定済みの作業でプロジェクトが進んでいます。';

  @override
  String get weeklyReviewProjectMoving => '次のアクションを設定済み';

  @override
  String get weeklyReviewOpenProject => 'プロジェクトを開く';

  @override
  String get processTwoMinNo => 'いいえ — 整理を続ける';

  @override
  String get twoMinRule => '2分ルール：記録するより実行する方が早ければ、その場で実行しましょう。';

  @override
  String get delegateYes => 'はい — 任せて返答を待つ';

  @override
  String get delegateNo => 'いいえ — 自分で行う';

  @override
  String get singleStepQuestion => '具体的な行動は1つだけですか？';

  @override
  String get singleStepYes => 'はい — 1つの次の行動';

  @override
  String get singleStepProject => 'いいえ — プロジェクトです';

  @override
  String get processCreateAndSetUpProject => 'プロジェクトを作成して設定';

  @override
  String get processCreateProjectAndContinue => '作成して続ける';

  @override
  String get processBackToInbox => '受信トレイの処理に戻る';

  @override
  String get projectOriginalCapture => '元の入力';

  @override
  String get projectRule => 'プロジェクトとは、複数の行動が必要で、1年以内に達成できる成果のことです。';

  @override
  String get deferQuestion => 'いつ取りかかれますか？';

  @override
  String get deferAsap => '今すぐ着手できる';

  @override
  String get deferCalendar => '特定の日や時刻に行う';

  @override
  String get deferChooseDate => '指定日まで延期する';

  @override
  String get processDetailsTitle => '詳細を追加';

  @override
  String get processFileNextAction => '次の行動として保存';

  @override
  String get processFileCalendar => 'カレンダーに保存';

  @override
  String minutesShort(int minutes) {
    return '$minutes分';
  }

  @override
  String minutesCompact(int minutes) {
    return '$minutes分';
  }

  @override
  String deferredUntilSummary(String date) {
    return '$dateまで延期';
  }

  @override
  String get recurrenceDaily => '毎日';

  @override
  String get recurrenceWeekly => '毎週';

  @override
  String get recurrenceMonthly => '毎月';

  @override
  String get recurrenceYearly => '毎年';

  @override
  String get createProject => '作成';

  @override
  String get projectPickerTitle => 'プロジェクトに移動';

  @override
  String get projectMoved => 'プロジェクトに移動しました。';

  @override
  String get projectDetached => 'プロジェクトから外しました。';

  @override
  String get noProject => 'プロジェクトなし';

  @override
  String repeatNumberRangeError(int minimum) {
    return '$minimum〜999の数値を入力してください。';
  }

  @override
  String get decreaseRepeatInterval => '繰り返し間隔を短くする';

  @override
  String get increaseRepeatInterval => '繰り返し間隔を長くする';

  @override
  String get decreaseRepeatCount => '繰り返し回数を減らす';

  @override
  String get increaseRepeatCount => '繰り返し回数を増やす';

  @override
  String get repeatOn => '繰り返す曜日';

  @override
  String get repeatMonthlyOn => '繰り返す日';

  @override
  String get repeatDayOfMonth => '日付で指定';

  @override
  String repeatOnDayNumber(int day) {
    return '$day日';
  }

  @override
  String get repeatLastDay => '月末';

  @override
  String repeatDatesPreview(String dates) {
    return '日付: $dates';
  }

  @override
  String get repeatDayOfWeek => '曜日で指定';

  @override
  String get repeatFirst => '第1';

  @override
  String get repeatSecond => '第2';

  @override
  String get repeatThird => '第3';

  @override
  String get repeatFourth => '第4';

  @override
  String get repeatFifth => '第5';

  @override
  String get repeatLast => '最終';

  @override
  String get repeatEnds => '終了条件';

  @override
  String get repeatNever => '無期限';

  @override
  String get repeatOnDate => '日付を指定';

  @override
  String get repeatAfterCount => '回数を指定';

  @override
  String get weekdayListSeparator => '、';

  @override
  String get dueToday => '今日が期限';

  @override
  String get reschedule => '日程を変更';

  @override
  String get complete => '完了';

  @override
  String get drop => '取りやめる';

  @override
  String get trash => 'ゴミ箱';

  @override
  String itemEnergyLabel(String energy) {
    return 'エネルギー：$energy';
  }

  @override
  String waitingOnPerson(String person) {
    return '$personの対応待ち';
  }

  @override
  String dueOverdueDays(int days) {
    return '期限超過 · $days日';
  }

  @override
  String dueTodayAt(String time) {
    return '今日が期限、$time';
  }

  @override
  String get itemRowToday => '今日';

  @override
  String get itemRowTomorrow => '明日';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day、終日';
  }

  @override
  String get itemRowOpenProject => 'プロジェクトを開く';

  @override
  String selectItem(String title) {
    return '「$title」を選択';
  }

  @override
  String markItemDone(String title) {
    return '「$title」を完了にする';
  }

  @override
  String repeatLastOnDate(String date) {
    return '最終日：$date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    return '$count回で終了';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · $dateまで';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    return '$pattern · $count回';
  }

  @override
  String recurrenceOnWeekdays(String cadence, String weekdays) {
    return '$cadenceの$weekdays';
  }

  @override
  String recurrenceOnNthWeekday(
    String cadence,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'first': '第1',
      'second': '第2',
      'third': '第3',
      'fourth': '第4',
      'fifth': '第5',
      'other': '最終',
    });
    return '$cadenceの$_temp0$weekday';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadenceの末日';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日ごと',
      one: '毎日',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週間ごと',
      one: '毎週',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countか月ごと',
      one: '毎月',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年ごと',
      one: '毎年',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => '追加して続ける';

  @override
  String captureAddedCount(int count) {
    return '受信箱に$count件追加しました';
  }

  @override
  String get folderBackupChoose => 'バックアップフォルダを選択';

  @override
  String get folderBackupSaving => 'バックアップ中…';

  @override
  String get folderBackupOff => '自動バックアップはオフです。';

  @override
  String get folderBackupNever => 'まだバックアップが完了していません。';

  @override
  String folderBackupLastSuccess(String date) {
    return '最終バックアップ：$date';
  }

  @override
  String get folderBackupFailed =>
      'バックアップに失敗しました。フォルダへのアクセスと空き容量を確認し、再試行してください。';

  @override
  String get folderBackupHistoryWarning =>
      'バックアップを保存しましたが、古いバックアップを削除できませんでした。';

  @override
  String get folderBackupNow => '今すぐバックアップ';

  @override
  String get doViewToday => '今日';

  @override
  String get doViewNextActions => '次のアクション';

  @override
  String get todayPlanCardTitle => '今日の計画を立てる';

  @override
  String get todayPlanCardBody => '今日集中することを選びましょう。2分ほどで終わります。';

  @override
  String get todayPlanAction => '今日を計画';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '以前の項目$count件について判断が必要です',
    );
    return '$_temp0';
  }

  @override
  String get todayFocusHeader => 'フォーカス';

  @override
  String todayDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日$count件完了',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return '見積もり 約$duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '見積もりなし $count件',
    );
    return '$_temp0';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours時間';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String durationHoursCompact(int hours) {
    return '$hours時間';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String durationHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours時間',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes分',
    );
    return '$_temp0';
  }

  @override
  String get todayEmptyTitle => 'まだ集中する項目がありません';

  @override
  String get todayEmptyMessage => '次のアクションに星を付けて今日やると決めるか、今日の計画を立てましょう。';

  @override
  String get focusAddTooltip => '今日に追加';

  @override
  String get focusRemoveTooltip => '今日から外す';

  @override
  String focusAddItem(String title) {
    return '$titleを今日に追加';
  }

  @override
  String focusRemoveItem(String title) {
    return '$titleを今日から外す';
  }

  @override
  String get focusError => '今日を更新できませんでした。もう一度お試しください。';

  @override
  String get planTodayIntro => '今日やると決めたものに星を付けましょう。少なめに。それ以外はリストに残ります。';

  @override
  String get planSectionCarryOver => '以前から';

  @override
  String get planCarryOverHint => '残さなかった項目は、1日を始めると元のリストに戻ります。';

  @override
  String get planKeepAll => 'すべて残す';

  @override
  String get planSectionCalendar => 'カレンダー';

  @override
  String get planOnToday => '今日に表示';

  @override
  String get planSectionWaiting => '待ち項目のフォローアップ';

  @override
  String get planSectionAvailable => '今日から着手可能';

  @override
  String get planEmpty => 'まだ計画するものがありません。インボックスを処理して次のアクションを作りましょう。';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日の集中: $count件',
      zero: 'まだ集中する項目がありません',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => '1日を始める';

  @override
  String get planDoneSnackbar => '今日の計画ができました';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '計画完了 · $count件をリストに戻しました',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError => '計画を保存できませんでした。もう一度お試しください。';

  @override
  String get captureTipDates =>
      'ヒント: @コンテキスト、#プロジェクト、+タグ、または「tomorrow」のような英語の日付を追加できます。';

  @override
  String get captureTipSigils => 'ヒント: @コンテキスト、#プロジェクト、+タグを追加できます。';

  @override
  String startsOnDate(String date) {
    return '開始 $date';
  }

  @override
  String dueOnDate(String date) {
    return '期限 $date';
  }

  @override
  String captureChipProject(String name) {
    return 'プロジェクト: $name';
  }

  @override
  String get captureKeepAsText => 'テキストのままにする';

  @override
  String get captureRecognized => '認識された詳細';

  @override
  String deferUseStartDate(String date) {
    return '$dateから開始';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return '$days日以上動きなし';
  }

  @override
  String get weeklyReviewMarkReviewed => 'レビュー済みにする';

  @override
  String get weeklyReviewReviewed => 'レビュー済み';

  @override
  String weeklyReviewLastReviewed(String date) {
    return '最終レビュー $date';
  }

  @override
  String get weeklyReviewNeverReviewed => '未レビュー';

  @override
  String get weeklyReviewLastFinishedToday => '前回の完了：今日';

  @override
  String get weeklyReviewLastFinishedYesterday => '前回の完了：昨日';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    return '前回の完了：$days日前';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return '$total件中$done件レビュー済み';
  }

  @override
  String get importFromApp => '他のアプリから読み込む';

  @override
  String get importSourcePlainText => 'テキスト / TaskPaper';

  @override
  String get importHintTodoist =>
      'プロジェクトメニュー › テンプレートとしてエクスポート › CSV、または 設定 › バックアップ のZIP。';

  @override
  String get importHintTickTick =>
      'TickTick のウェブサイト：設定 › アカウント › バックアップとインポート › バックアップを生成（CSV）。';

  @override
  String get importHintNirvana =>
      'Nirvana のウェブアプリでデータを CSV または JSON でエクスポートします。';

  @override
  String get importHintOmniFocus =>
      'プロジェクトを選択し、編集 › TaskPaper としてコピー。ここに貼り付けるかファイルに保存します。';

  @override
  String get importHintPlainText =>
      'Things：To-Do をコピーし、1行に1タスクで貼り付けます。基本的なテキストのみ対応し、Things のデータベース書き出しには対応していません。';

  @override
  String get importChooseFile => 'ファイルを選択';

  @override
  String get importPasteText => 'テキストを貼り付け';

  @override
  String get importPasteTitle => 'タスクを貼り付け';

  @override
  String get importPasteHint => '1行に1タスク。「:」で終わる行の下にインデントするとプロジェクトになります。';

  @override
  String get importPasteContinue => 'プレビュー';

  @override
  String get importPreviewNothingYet => 'まだ何も追加されていません。';

  @override
  String get importPreviewProjects => 'プロジェクト';

  @override
  String get importProjectNew => '新規';

  @override
  String get importProjectExisting => '既存に追加';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアクション',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return '新規：$names';
  }

  @override
  String importContextsExisting(String names) {
    return '既存：$names';
  }

  @override
  String get importGoodToKnow => '補足';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完了・中止済みの$count件はスキップ',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '期限付きのアクション$count件はカレンダーへ',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '読めない日付$count件はメモに保持',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '繰り返しルール$count件はメモに保持',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'サブタスク$count件は個別のアクションに',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のタスクはセクション名をメモに記載',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のタスクの優先度・フラグ・担当者は読み込まれません',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'タイトルのない$count行はスキップ',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count件のプロジェクトで順番どおりのセクションと並行のセクションが混在していたため、すべてのセクションを順番どおりにしました',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のタスクを追加しました',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => '前回の読み込み';

  @override
  String get importUndoConfirmTitle => 'この読み込みを取り消しますか？';

  @override
  String get importUndoHint =>
      '読み込みを取り消すと、読み込み後に変更していないタスクが削除されます。変更したタスクは残ります。';

  @override
  String importUndoKept(int count) {
    return '変更したタスク $count 件を残しました。';
  }

  @override
  String get importDoneBody => '気が変わったら、取り消すとこの読み込みで追加したものだけを削除します。';

  @override
  String get importPrioritiesTurnedOn =>
      '読み込んだ優先度が表示されるよう、アクションの優先度をオンにしました。「その他」›「ワークフロー」でオフにできます。';

  @override
  String get importUndo => '読み込みを取り消す';

  @override
  String get importFinish => '完了';

  @override
  String get importUndoneTitle => '読み込みを取り消しました';

  @override
  String get importUndoneBody => 'この読み込みで追加したものはすべて削除されました。';

  @override
  String get importRemindersBlockedBody =>
      '読み込んだタスクのリマインダーを受け取るには、通知をオンにしてください。';

  @override
  String get importRemindersFailed =>
      '一部のリマインダーはまだ設定できませんでした。次回アプリを開いたときに設定されます。';

  @override
  String importErrorUnrecognized(String source) {
    return '$source のエクスポートではないようです。手順を確認して、もう一度お試しください。';
  }

  @override
  String get importErrorNoTasks => '読み込める未完了タスクがありません。';

  @override
  String get importErrorUnreadable =>
      'このファイルは読み込めません。テキスト、CSV、ZIP のエクスポートを選んでください。';

  @override
  String get importErrorInvalidJson =>
      'このMindwtrのファイルは破損しているか不完全です。バックアップをもう一度エクスポートしてください。';

  @override
  String get importErrorEncrypted =>
      'このMindwtrのファイルは暗号化されているため、Trayzeroでは読み込めません。同期ファイルではなく、Mindwtrの「設定」→「データ」→「バックアップをエクスポート (JSON)」を使ってください。';

  @override
  String get importErrorWrite => '読み込みに失敗しました。何も追加されていません。';

  @override
  String get importErrorUndo => '読み込みを取り消せませんでした。もう一度お試しください。';

  @override
  String get tagsAndPeopleLabel => 'タグと人';

  @override
  String get tagsEmptyMessage =>
      'タグはリストをまたいで項目に付けられます。タグを「人」にすると、その人と話すことのアジェンダを管理できます。ヒント: 記録時に +タグ と入力できます。';

  @override
  String get newTag => '新しいタグ';

  @override
  String get editTag => 'タグを編集';

  @override
  String get tagPersonSwitch => '人';

  @override
  String get tagPersonSwitchHint => '話すことのアジェンダを管理します';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未完了 $count 件',
      zero: '未完了の項目なし',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未完了の $count 件が使っています。項目は残り、タグだけが外れます。',
      zero: 'このタグを使う未完了の項目はありません。',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => 'タグを統合しますか？';

  @override
  String tagMergeBody(String source, String target) {
    return '「$target」はすでにあります。「$source」を統合しますか？';
  }

  @override
  String get tagMergeAction => '統合';

  @override
  String get addTag => 'タグを追加';

  @override
  String get tagPickerHint => 'タグを検索または作成';

  @override
  String tagCreate(String name) {
    return '「$name」を作成';
  }

  @override
  String tagCreatePerson(String name) {
    return '人「$name」を作成';
  }

  @override
  String get tagsSection => 'タグ';

  @override
  String tagChipSemantics(String name) {
    return 'タグ: $name';
  }

  @override
  String personChipSemantics(String name) {
    return '人: $name';
  }

  @override
  String removeTagTooltip(String name) {
    return '$name を外す';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ほか $count 個のタグ',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => 'タグ';

  @override
  String get filterAnyTag => 'すべてのタグ';

  @override
  String get agendasTitle => 'アジェンダ';

  @override
  String agendasPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人',
    );
    return '$_temp0';
  }

  @override
  String agendaAddHint(String name) {
    return '$name と話すことを追加';
  }

  @override
  String get agendaAddTooltip => 'アジェンダに追加';

  @override
  String agendaEmpty(String name) {
    return '$name と話すことはまだありません。';
  }

  @override
  String get agendaNotFound => 'この人は存在しません。';

  @override
  String captureChipNewTag(String name) {
    return '新しいタグ: $name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › Tasks を選択 › JSON をエクスポート。ダウンロードを解凍して Tasks.json を選びます。リスト名はメモに保存され、完了したタスクは「完了」に入ります。';

  @override
  String get importDuplicateWarning =>
      '同じデータはこの端末ですでにインポートされています。再度インポートするとタスクが重複します。別のコピーが不要ならキャンセルしてください。';

  @override
  String get importHintThings =>
      'main.sqlite または Things 3 の書き出したデータベースフォルダの ZIP を選択します。iPhone/iPad：設定 › 一般 › 診断 › コードを入力 › 491348 › データベースを送信。「ファイル」に保存して .aar を展開し、フォルダを ZIP に圧縮してください。Mac ではコピー前に Things を終了してください。繰り返しと通知は再設定が必要です。';

  @override
  String importWarnDetailsInNotes(int count) {
    return '$count 件のタスクの追加情報をメモに保持します';
  }

  @override
  String get importWarnThingsRecurrence =>
      'Things の繰り返し設定は読み込まれません。テンプレートはスキップされます。読み込んだタスクの繰り返しを再設定してください。';

  @override
  String importWarnSourceReminders(int count) {
    return '元の通知設定 $count 件は読み込まれません';
  }

  @override
  String get importAppleHint => 'このデバイスのリマインダーリストを選択します。未完了のリマインダーのみ取り込みます。';

  @override
  String get importAppleChooseLists => 'リストを選択';

  @override
  String get importAppleReloadLists => 'リストを再読み込み';

  @override
  String get importAppleNoLists => 'このデバイスに利用可能なリマインダーリストはありません。';

  @override
  String get importAppleDenied =>
      'リマインダーへのアクセスがオフです。iOSの設定でTrayzeroへのアクセスを許可し、もう一度お試しください。';

  @override
  String get importAppleUnavailable => 'Appleのリマインダーを読み込めませんでした。もう一度お試しください。';

  @override
  String get importAppleListsChanged =>
      '選択したリストが利用できなくなりました。リストを再読み込みして選び直してください。';

  @override
  String get importAppleLimits =>
      '元のAppleのリマインダーは変更されません。Appleのタグ、フラグ、添付ファイル、サブタスク構造、優先度、元の通知はコピーされません。再度取り込むとタスクが重複する場合があります。';

  @override
  String get importHintMicrosoftTodo =>
      'サインインしてリストと未完了のタスクをコピーします。取り込む前に確認してください。再度取り込むと重複する場合があります。';

  @override
  String get importMicrosoftUnavailable => 'このビルドでは Microsoft To Do から取り込めません。';

  @override
  String get importMicrosoftSignInError =>
      'Microsoft へのサインインに失敗したか、有効期限が切れました。もう一度サインインしてください。';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft がタスクへのアクセスを許可しませんでした。権限を確認するか、所属組織にお問い合わせください。';

  @override
  String get importMicrosoftNetworkError =>
      'Microsoft のすべてのタスクを読み込めませんでした。何も取り込まれていません。接続を確認して再試行してください。';

  @override
  String importWarnSourceDetails(int count) {
    return '$count 件のタスクに、取り込まれない添付ファイル、リマインダー設定、またはステータスがあります。';
  }

  @override
  String get moreGroupOrganize => '整理';

  @override
  String get moreGroupPreferences => '環境設定';

  @override
  String get skipDelegationTitle => '明確化で委任のステップを省略';

  @override
  String get skipDelegationDescription => '2分ルールの次に、1つの行動で済むかを確認します。';

  @override
  String get todaySettingTitle => '今日と1日の計画';

  @override
  String get todaySettingDescription =>
      '実行に「今日」ビューを追加します。集中する項目にスターを付け、毎朝計画を立てます。任意です。GTDはこれがなくても機能します。';

  @override
  String get moreGroupData => 'データ';

  @override
  String get moreGroupWorkflow => 'ワークフロー';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件オン',
      zero: 'すべてオフ',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => 'オン';

  @override
  String get moreOff => 'オフ';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => 'リマインダーがブロックされています';

  @override
  String get moreRemindersBlockedBody => '通知がオフのため、リマインダーでお知らせできません。';

  @override
  String get moreBackupFailedTitle => 'バックアップに失敗しました';

  @override
  String get moreBackupFailedBody => '自動バックアップを保存できませんでした。フォルダと空き容量を確認してください。';

  @override
  String get moreFix => '修正';

  @override
  String get moreBackupRestore => 'バックアップと復元';

  @override
  String get moreBackupSubtitleOff => '自動バックアップはオフです';

  @override
  String get moreBackupSubtitleFailed => 'バックアップに失敗しました';

  @override
  String get moreImportSources => 'Todoist、TickTick、OmniFocus など';

  @override
  String get moreSupportTrailing => '任意';

  @override
  String get moreSupportTrailingSupporter => 'サポーター';

  @override
  String get moreAboutPrivacy => '情報とプライバシー';

  @override
  String get moreHowGtdWorks => 'GTDの仕組み';

  @override
  String get moreNudgesGroup => 'お知らせ';

  @override
  String get moreTimingGroup => 'タイミング';

  @override
  String get moreLeadOff => 'オフ';

  @override
  String get moreLead10 => '10分前';

  @override
  String get moreLead30 => '30分前';

  @override
  String get moreLead60 => '1時間前';

  @override
  String get moreLead1440 => '1日前';

  @override
  String moreLeadOther(int minutes) {
    return '$minutes分前';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '$_temp0を復元しました。';
  }

  @override
  String get moreBackupEmpty => 'このバックアップには復元できる項目がありません。';

  @override
  String get moreCouldntOpenLink => 'リンクを開けませんでした';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version（ビルド $build）';
  }

  @override
  String get supportBestValue => 'いちばんお得';

  @override
  String get importListIntro => 'いまタスクがある場所を選んでください。追加する前にプレビューを確認できます。';

  @override
  String get importGroupDirect => '直接接続';

  @override
  String get importGroupFile => 'エクスポートファイルから';

  @override
  String get importGroupOther => 'その他';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'CSVテンプレートまたはバックアップZIP';

  @override
  String get importSubThings => 'データベースZIPまたはmain.sqlite';

  @override
  String get importSubTickTick => 'バックアップCSV';

  @override
  String importMindwtrRepeatedRows(int count) {
    return 'ファイル内の重複行を $count 件スキップします。';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return 'インポート済み：$count 件。これらのタスクはスキップされます。';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    return '$total 件中 $imported 件のタスクを取り込みます';
  }

  @override
  String importArchivedTask(String title) {
    return '「$title」はアーカイブ済みのためスキップします。';
  }

  @override
  String importArchivedTasks(int count) {
    return 'アーカイブ済みのタスク $count 件をスキップします';
  }

  @override
  String importCancelledTask(String title) {
    return '「$title」はキャンセル済みのためスキップします。';
  }

  @override
  String importCancelledTasks(int count) {
    return 'キャンセル済みのタスク $count 件をスキップします';
  }

  @override
  String importOneTimeTask(String title) {
    return '「$title」は繰り返しなしで取り込みます。';
  }

  @override
  String importOneTimeTasks(int count) {
    return '$count 件のタスクを繰り返しなしで取り込みます';
  }

  @override
  String get importStepMindwtr =>
      'Mindwtrで「設定」→「データ」→「バックアップをエクスポート (JSON)」を選びます。CSVエクスポートも使えます。';

  @override
  String get importNoteMindwtr => '最初のコンテキストをタスクに設定し、残りはタグとして保存します。';

  @override
  String get importSubNirvana => 'CSVまたはJSONのエクスポート';

  @override
  String get importSubOmniFocus => 'TaskPaperファイルまたは貼り付け';

  @override
  String get importSubPlainText => 'リストを貼り付け（1行に1タスク）';

  @override
  String get importSubApple => 'このデバイスのリストを選択';

  @override
  String get importSubMicrosoft => 'リストと未完了タスク';

  @override
  String get importChipOnDevice => '端末内';

  @override
  String get importChipSignIn => 'サインイン';

  @override
  String get importBackupFooter => 'Trayzeroのバックアップを復元しますか？';

  @override
  String get importBackupFooterLink => 'バックアップと復元';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => 'コードをコピー';

  @override
  String get importCodeCopied => 'コードをコピーしました';

  @override
  String get importConnect => '接続';

  @override
  String get importStepGoogleTasks1 => 'Google Takeoutを開き、Tasksだけを選択します。';

  @override
  String get importStepGoogleTasks2 => 'エクスポートし、Googleからメールが届いたらZIPをダウンロードします。';

  @override
  String get importStepGoogleTasks3 => '下でZIPを選択します。展開は不要です。';

  @override
  String get importOpenTakeout => 'Google Takeoutを開く';

  @override
  String importOpenLinkFailed(String host) {
    return 'ページを開けませんでした。ブラウザで $host を開いてください。';
  }

  @override
  String get importSubSplendo => 'Google Tasks経由';

  @override
  String get importStepSplendo1 => 'SplenDOでGoogle Tasksとの同期をオンにし、完了するまで待ちます。';

  @override
  String get importNoteSplendo =>
      '時刻と繰り返しは引き継がれない場合があります。インポート後に確認してください。リストはメモに残り、完了したタスクは「完了」に入ります。';

  @override
  String get importNoteGoogleTasks => 'リストはメモに残り、完了したタスクは「完了」に入ります。';

  @override
  String get importStepTodoist1 =>
      'プロジェクトのメニューを開き、「テンプレートとしてエクスポート」(CSV)を選びます。';

  @override
  String get importStepTodoist2 => 'または「設定 › バックアップ」からバックアップZIPを保存します。';

  @override
  String get importStepTodoist3 => '下でファイルを選択します。';

  @override
  String get importStepTickTick1 => 'TickTickのWebサイトで「設定 › アカウント」を開きます。';

  @override
  String get importStepTickTick2 =>
      '「バックアップとインポート」を開き、「バックアップを生成」(CSV)をタップします。';

  @override
  String get importStepTickTick3 => '下でCSVを選択します。';

  @override
  String get importStepNirvana1 => 'NirvanaのWebアプリでデータをCSVまたはJSONでエクスポートします。';

  @override
  String get importStepNirvana2 => '下でファイルを選択します。';

  @override
  String get importStepOmniFocus1 => 'OmniFocusでプロジェクトを選択します。';

  @override
  String get importStepOmniFocus2 => '「編集 › TaskPaperとしてコピー」を選びます。';

  @override
  String get importStepOmniFocus3 => '下に貼り付けるか、ファイルとして保存して選択します。';

  @override
  String get importStepPlainText1 => 'どのアプリからでもタスクをコピーします（1行に1タスク）。';

  @override
  String get importStepPlainText2 => '下の「テキストを貼り付け」をタップして貼り付けます。';

  @override
  String get importStepPlainText2Desktop => '下の「テキストを貼り付け」をクリックして貼り付けます。';

  @override
  String get importNotePlainText =>
      '基本的なテキスト取り込みのみ。他アプリのデータベースエクスポートには対応していません。';

  @override
  String get importStepApple1 => '下の「リストを選択」をタップします。';

  @override
  String get importStepApple2 => '求められたら、リマインダーへのアクセスを許可します。';

  @override
  String get importStepApple3 => '取り込みたいリストにチェックを付けます。';

  @override
  String get importNoteApple => '未完了のリマインダーのみ取り込みます。Appleのリマインダーは変更されません。';

  @override
  String get importStepMicrosoft1 => '「接続」をタップしてMicrosoftにサインインします。';

  @override
  String get importStepMicrosoft2 => 'Trayzeroがリストと未完了タスクをコピーします。';

  @override
  String get importStepMicrosoft3 => '取り込む前にプレビューを確認します。';

  @override
  String get importNoteMicrosoft => 'もう一度取り込むと重複する場合があります。';

  @override
  String get importStepThingsIos1 =>
      'Thingsで「設定 › 一般 › 診断 › コードを入力」を開き、次を入力します：';

  @override
  String get importStepThingsIos2 => '「Thingsデータベースを送信」をタップし、「ファイル」に保存します。';

  @override
  String get importStepThingsIos3 => '「ファイル」で.aarを展開し、データベースのフォルダをZIPに圧縮します。';

  @override
  String get importStepThingsIos4 => '下でそのZIPを選択します。';

  @override
  String get importStepThingsMac1 => 'MacでThingsを終了します。';

  @override
  String get importStepThingsMac2 =>
      'ThingsのフォルダからThings Database.thingsdatabaseをコピーし、そのコピーをZIPに圧縮します。';

  @override
  String get importStepThingsMac3 => 'ZIP（またはmain.sqlite）をこのデバイスに移し、下で選択します。';

  @override
  String get importNoteThings => '繰り返しとリマインダーは引き継がれません。取り込んだあとに作り直してください。';

  @override
  String get importReviewTitle => 'インポートの確認';

  @override
  String importFromSource(String source) {
    return '$sourceから';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のタスク',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のタスクをインポート',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return '新規$newCount件・既存$existingCount件';
  }

  @override
  String importShowAll(int count) {
    return '$count件すべて表示';
  }

  @override
  String get importChooseTitle => 'インポートする項目を選択';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件すべて選択中',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を除外',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => 'すべて選択';

  @override
  String get importClearAll => 'すべて解除';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen/$total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total件中$count件をインポート',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => '何も選択されていません';

  @override
  String get importContextsAndTags => 'コンテキストとタグ';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のメモ',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => 'リマインダーはオン';

  @override
  String get notificationStatusOnBody => 'リマインダーはこの端末でお知らせします。';

  @override
  String get notificationStatusOffTitle => 'リマインダーはオフ';

  @override
  String get notificationStatusOffBody => 'リマインダーは設定されていますが、通知を許可するまでお知らせしません。';

  @override
  String get notificationStatusBlockedTitle => 'リマインダーはブロック中';

  @override
  String get notificationStatusBlockedBody =>
      'システム設定でTrayzeroの通知がオフになっています。そこでオンに戻すまで、リマインダーはお知らせしません。';

  @override
  String get notificationActionEnable => '通知を有効にする';

  @override
  String get notificationActionTurnOn => 'オンにする';

  @override
  String get notificationActionOpenSettings => '設定を開く';

  @override
  String get notificationPrimerTitle => 'リマインダーをオンにしますか？';

  @override
  String get notificationPrimerBody =>
      'Trayzeroは、この端末に通知を表示して、期限日や週次レビューをお知らせします。サーバーには何も送信されず、リマインダーは端末内で設定されます。\n\n次に、端末が通知の表示を許可するか確認します。';

  @override
  String get notificationPrimerNotNow => '今はしない';

  @override
  String get notificationPrimerContinue => '続ける';

  @override
  String get notificationPromptFailed => '通知の確認画面を開けませんでした。';

  @override
  String get notificationAlreadyOn => 'リマインダーはすでにオンです。';

  @override
  String get notificationOpenedSettings =>
      'システム設定を開きました。Trayzeroの通知をオンにしてください。';

  @override
  String get notificationStayOff =>
      'リマインダーはオフのままです。「その他」→「リマインダー」からいつでも有効にできます。';

  @override
  String get notificationNowOn => 'リマインダーをオンにしました。';

  @override
  String get notificationBlocked => 'Trayzeroの通知はブロックされています。';

  @override
  String get exactAlarmSettingsFailed => '正確なアラームの設定を開けませんでした。';

  @override
  String get exactAlarmAlreadyOn => '正確なリマインダー時刻はすでにオンです。';

  @override
  String get exactAlarmNowOn => '正確なリマインダー時刻をオンにしました。';

  @override
  String get exactAlarmStaysOff =>
      '正確なリマインダー時刻はオフのままです。短い間隔のリマインダーは遅れることがあります。';

  @override
  String get attachmentRemoved => '添付ファイルを削除しました。';

  @override
  String get discardCaptureTitle => 'このキャプチャを破棄しますか？';

  @override
  String get discardCaptureBody => '入力した内容は失われます。';

  @override
  String get keepEditing => '編集を続ける';

  @override
  String get discard => '破棄';

  @override
  String get processFiledSnackbar => '整理しました。';

  @override
  String get errorLoadTitle => '読み込めませんでした';

  @override
  String get errorLoadBody => 'データは安全です。もう一度お試しください。';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を受信箱に追加しました',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => 'プロジェクトで絞り込み';

  @override
  String get projectStatusActive => '進行中';

  @override
  String get projectStatusOnHold => '保留中';

  @override
  String get projectStatusSomeday => 'いつか';

  @override
  String get projectStatusDone => '完了';

  @override
  String get projectStatusDropped => '中止';

  @override
  String get projectChangeStatus => 'ステータスを変更';

  @override
  String get projectShare => 'コピーを共有…';

  @override
  String get projectShareTitle => 'コピーを共有';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未完了のアクション$count件',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'セクション$count個',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => 'メモを含める';

  @override
  String get projectShareIncludeCompleted => '完了済みを含める';

  @override
  String get projectShareCopyNote => 'コピーを送信します。後からの変更は同期されません。';

  @override
  String get projectShareAction => '共有';

  @override
  String get projectShareCopy => 'テキストをコピー';

  @override
  String projectShareOpenLink(String link) {
    return 'Trayzeroで開く: $link';
  }

  @override
  String get projectShareCopied => 'コピーしました。メッセージに貼り付けてください。';

  @override
  String get projectShareFailed => '共有を開けませんでした。「テキストをコピー」をお使いください。';

  @override
  String get importSharedProjectNotice =>
      '共有されたテキストはTrayzeroのプロジェクトです。コピーとして読み込むか、テキストを受信箱の1件として残せます。';

  @override
  String get importSharedAddToInbox => '受信箱に1件として追加';

  @override
  String get projectInactiveBanner => 'プロジェクトが再び進行中になるまで、そのアクションは「実行」に表示されません。';

  @override
  String get projectMakeActive => '進行中にする';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': 'プロジェクトを進行中に戻しました',
      'onHold': 'プロジェクトを保留にしました',
      'someday': 'プロジェクトを「いつか」に移動しました',
      'done': 'プロジェクトを完了にしました',
      'dropped': 'プロジェクトを中止しました',
      'other': 'プロジェクトのステータスを変更しました',
    });
    return '$_temp0';
  }

  @override
  String get projectModePhases => 'フェーズ';

  @override
  String projectPhaseProgress(int number, int total) {
    return '第$numberフェーズ（全$total）';
  }

  @override
  String get projectPhasesHint => 'セクションが完了すると次が始まります。セクション外のアクションは独立しています。';

  @override
  String get projectAllAtOnce => 'すべて同時に';

  @override
  String get projectOneAtATime => '1つずつ';

  @override
  String get projectModeParallel => '並行';

  @override
  String get projectModeSequential => '順番';

  @override
  String get projectSequentialHint =>
      '「実行」には最初の未完了ステップだけが表示されます。ドラッグで順序を変更できます。';

  @override
  String get projectStepNext => '次';

  @override
  String get projectStepQueued => '順番待ち';

  @override
  String get projectStepsSection => 'ステップ';

  @override
  String projectProgressDone(int done, int total) {
    return '$total件中$done件完了';
  }

  @override
  String projectDueOn(String date) {
    return '期限 $date';
  }

  @override
  String get projectStepWaiting => '待ち';

  @override
  String get projectNextActionPrompt => '次にやる具体的な一歩は何ですか？';

  @override
  String get projectReferenceNote => 'メモ';

  @override
  String get projectAddSection => 'セクションを追加';

  @override
  String get projectSectionNewTitle => '新しいセクション';

  @override
  String get projectSectionRename => '名前を変更';

  @override
  String get projectSectionRenameTitle => 'セクション名を変更';

  @override
  String get projectSectionNameHint => 'セクション名';

  @override
  String get projectSectionMoveUp => '上へ移動';

  @override
  String get projectSectionMoveDown => '下へ移動';

  @override
  String get projectSectionDelete => 'セクションを削除';

  @override
  String projectSectionDeleted(String name) {
    return 'セクション「$name」を削除しました';
  }

  @override
  String projectSectionAddAction(String name) {
    return '「$name」に行動を追加';
  }

  @override
  String get projectSectionOptions => 'セクションのオプション';

  @override
  String get projectSequentialSectionsHint =>
      '「実行」には各セクションの最初の未完了ステップが表示されます。ドラッグで順序やセクションを変更できます。';

  @override
  String get itemProjectSection => 'セクション';

  @override
  String get itemProjectSectionNone => 'セクションなし';

  @override
  String get projectAwaitingTooltip => '待機中：待ち・予定の項目で進行しています';

  @override
  String get projectStalledTooltip => '停滞中：次のアクション・待ち・予定の項目がありません';

  @override
  String get projectStalledBanner =>
      '停滞中：次のアクション・待ち・予定の項目がありません。次のアクションを追加して動かしましょう。';

  @override
  String get projectAwaitingBanner =>
      'このプロジェクトは待ち・予定の項目だけで進んでいます。それらが片付いても止まらないよう、フォローアップの次のアクションを追加しましょう。';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '次のアクション $count 件',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '待ち $count 件',
    );
    return '$_temp0';
  }

  @override
  String projectsActiveCount(int count) {
    return '稼働中 $count 件';
  }

  @override
  String get projectsFilterLabel => 'プロジェクトを絞り込む';

  @override
  String get projectsFilterAll => 'すべて';

  @override
  String get projectsFilterNoNextAction => '次の行動なし';

  @override
  String get projectsAllMovingTitle => '進行中のプロジェクトはすべて動いています';

  @override
  String get projectsAllMovingMessage => 'どのプロジェクトにも次の行動があるか、何かを待っています。';

  @override
  String get projectsShowAll => 'すべてのプロジェクトを表示';

  @override
  String get projectRowNextActionHint => '次の行動は？';

  @override
  String projectAddNextActionFor(String project) {
    return '「$project」に次の行動を追加';
  }

  @override
  String get projectEditorOr => 'または';

  @override
  String get projectPutOnHold => '保留にする';

  @override
  String get projectMarkDone => '完了にする';

  @override
  String get projectNextActionSaveHint => '保存して、次の行動がない次のプロジェクトへ';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の連絡待ち',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => 'カレンダーに予定された行動があります';

  @override
  String projectMoreSteps(int count) {
    return 'ほか $count 件';
  }

  @override
  String get projectNextActionLater => '次の行動は開始日待ちです';

  @override
  String engageHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'フィルターにより次のアクション $count 件が非表示です',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    return 'フィルターで $count 件非表示';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '順番待ちのプロジェクトステップ $count 件を非表示',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return '完了しました。次は：$title';
  }

  @override
  String get filterReset => 'リセット';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'すでに $count 件のプロジェクトがあります。',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable => '現在、購入はご利用いただけません。';

  @override
  String get purchaseErrProducts => '商品を読み込めませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get purchaseErrOption => 'この選択肢は現在ご利用いただけません。';

  @override
  String get purchaseErrNetwork => 'ネットワークエラーです。接続を確認して、もう一度お試しください。';

  @override
  String get purchaseErrNotAllowed => 'このデバイスでは購入が許可されていません。';

  @override
  String get purchaseErrPending => '購入は承認待ちです。';

  @override
  String get purchaseErrAlreadyOwned => 'すでに購入済みです。「購入を復元」をお試しください。';

  @override
  String get purchaseErrStore => 'ストアに問題が発生しています。しばらくしてからもう一度お試しください。';

  @override
  String get purchaseErrUnknown => '購入中に問題が発生しました。もう一度お試しください。';

  @override
  String get backupErrEmpty => 'バックアップが空のため、読み込むものがありません。';

  @override
  String get backupErrInvalidJson =>
      '有効な JSON ではありません。完全で未編集の Trayzero バックアップファイルを選択したか確認してください。';

  @override
  String get backupErrNotBackup => 'このファイルは Trayzero のバックアップではありません。';

  @override
  String get backupErrNewerVersion =>
      'このバックアップは新しいバージョンのアプリで作成されました。Trayzero を更新してから、もう一度読み込んでください。';

  @override
  String get backupErrUnrecognized => 'このファイルは Trayzero のバックアップではないようです。';

  @override
  String get backupErrInvalidData => 'このバックアップには無効なデータが含まれているため、読み込めません。';

  @override
  String get backupErrReminders =>
      'データは復元されましたが、一部のリマインダーを更新できませんでした。もう一度読み込むと更新されます。';

  @override
  String get backupErrRestoreFailed => '復元中に問題が発生しました。今回の操作で既存のデータは変更されていません。';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '項目 $count 件',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'プロジェクト $count 件',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'コンテキスト $count 件',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'エリア $count 件',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '添付ファイル $count 件',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'レビュー $count 件',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => 'バックアップフォルダから復元';

  @override
  String get restoreFolderIntro =>
      'Trayzero がバックアップを保存するフォルダ（iCloud Drive、Google Drive、Syncthing などで管理しているフォルダなど）を選んでください。復元ではバックアップがこの端末のデータに統合され、すでにあるデータは削除されません。';

  @override
  String get restoreFolderChoose => 'バックアップフォルダを選択';

  @override
  String get restoreFolderChange => '別のフォルダを選択';

  @override
  String restoreFolderFrom(String name) {
    return 'フォルダ：$name';
  }

  @override
  String get restoreFolderEmpty => 'このフォルダには Trayzero のバックアップがありません。';

  @override
  String get restoreFolderFailed =>
      'このフォルダを開けませんでした。まだ利用できるか確認するか、もう一度選択してください。';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => 'このファイルを読み込めません';

  @override
  String get restoreFolderReading => '読み込み中…';

  @override
  String get onboardingRestoreAction => 'Trayzeroのバックアップを復元';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
    );
    return '$_temp0間、新しいバックアップがありません。';
  }

  @override
  String get folderBackupRepairHint => 'バックアップが動作しなくなった場合は、フォルダをもう一度選択してください。';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
    );
    return '$_temp0間、新しいバックアップがありません · タップして修復';
  }

  @override
  String get backupPromptTitle => 'タスクを自動でバックアップ';

  @override
  String get backupPromptBody =>
      'たくさん記録しましたね。お使いのクラウドや同期アプリ内のフォルダを選ぶと、Trayzero が最新の10件のバックアップをそこに保存します。同期ではなくバックアップです。';

  @override
  String get backupPromptAction => 'フォルダを選択';

  @override
  String get backupPromptDismiss => '今はしない';

  @override
  String backupCardHealthy(String date) {
    return '$dateにバックアップ済み';
  }

  @override
  String get backupCardOffBody => 'オンにすると、変更のたびにフォルダへコピーを保存します。';

  @override
  String get backupCardTurnOn => 'オンにする';

  @override
  String get backupCardChooseAgain => 'フォルダを選び直す';

  @override
  String get backupCardTryAgain => '再試行';

  @override
  String get backupGroupBackUp => 'バックアップ';

  @override
  String get backupGroupRestore => '復元';

  @override
  String get backupAutoTitle => '自動でバックアップ';

  @override
  String get backupAutoSubtitle => '変更のたびに';

  @override
  String get backupFolderTitle => 'バックアップフォルダ';

  @override
  String get backupDesktopSave => 'バックアップを保存…';

  @override
  String get backupDesktopSaveSubtitle => 'バックアップファイルでデータを移行';

  @override
  String get backupDesktopOpen => 'バックアップを開く…';

  @override
  String get backupDesktopFootnote =>
      'データを移行するには、一方のデバイスでバックアップを保存し、もう一方で開きます。';

  @override
  String get backupDesktopReading => 'バックアップを開いています…';

  @override
  String get backupDesktopSaving => 'バックアップを保存しています…';

  @override
  String get backupDesktopSaved => 'バックアップを保存しました。';

  @override
  String get backupDesktopOpenError =>
      'バックアップファイルを読み込めませんでした。ファイルにアクセスできることを確認して、もう一度お試しください。';

  @override
  String get backupDesktopSaveError =>
      'バックアップファイルを保存できませんでした。もう一度試すか、別の保存先を選択してください。';

  @override
  String get backupDesktopNeverSaved => '未保存';

  @override
  String get backupDesktopLastSavedToday => '最終保存：今日';

  @override
  String get backupDesktopLastSavedYesterday => '最終保存：昨日';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    return '最終保存：$days日前';
  }

  @override
  String get backupDesktopPromptTitle => 'タスクのバックアップを保存';

  @override
  String get backupDesktopPromptBody =>
      'タスクはこのコンピュータにのみ保存されています。クラウドフォルダや外付けドライブなど、安全な場所にバックアップファイルを保存してください。';

  @override
  String get backupDesktopPromptDismiss => '後で';

  @override
  String get backupExportTitle => 'コピーを書き出し';

  @override
  String get backupExportSubtitle => 'バックアップファイルを一度だけ共有';

  @override
  String get backupRestoreTitle => 'バックアップを復元';

  @override
  String get backupRestoreRowSubtitle => 'フォルダまたはファイルから';

  @override
  String get backupRestoreSheetBody => 'バックアップの場所を選びます。変更される前に、中身を確認できます。';

  @override
  String get backupRestoreFromFolder => 'バックアップフォルダから';

  @override
  String get backupRestoreFromFolderHint => 'おすすめ — 保存済みのバックアップを選択';

  @override
  String get backupRestoreFromFile => 'ファイルから';

  @override
  String get backupRestoreFromFileHint => 'Trayzeroのバックアップ(.json)';

  @override
  String get backupRestorePaste => 'バックアップのテキストを貼り付け';

  @override
  String get backupFootnote =>
      'これは同期ではなくバックアップです。デバイス間のフォルダの受け渡しは、お使いのクラウドや同期アプリが行います。';

  @override
  String get backupCardJustNow => 'たった今バックアップ済み';

  @override
  String backupCardMinutesAgo(int minutes) {
    return '$minutes分前にバックアップ済み';
  }

  @override
  String backupCardHoursAgo(int hours) {
    return '$hours時間前にバックアップ済み';
  }

  @override
  String get backupCardYesterday => '昨日バックアップ済み';

  @override
  String get backupHowItWorks => 'しくみ';

  @override
  String get backupHowTitle => 'バックアップのしくみ';

  @override
  String get backupHowSaves =>
      '変更を加えるたびに、Trayzero は選んだフォルダにデータの JSON コピーを保存し、最新の 10 件を保持します。';

  @override
  String get backupHowSync =>
      'iCloud Drive、Google ドライブ、Syncthing などのクラウドや同期アプリが、そのフォルダを他の端末へ運びます。Trayzero 自体は何もアップロードも同期もしません。';

  @override
  String get backupHowMove => '別の端末へ移行するには、「バックアップを復元」から「バックアップフォルダから」を選びます。';

  @override
  String get microphoneAccessDenied =>
      'マイクへのアクセスがオフです。ボイスメモを録音するには、設定で許可してください。';

  @override
  String get filterTimeEnergy => '時間とエネルギー';

  @override
  String get clearDate => '日付をクリア';

  @override
  String get reorderHandle => 'ドラッグして並べ替え';

  @override
  String get todayReorderPriorityOff => '並べた順を保つため、「優先度が高い順」をオフにしました。';

  @override
  String get calendarConnectionTitle => 'カレンダー接続';

  @override
  String get calendarTogether => '予定をひとつの場所に。';

  @override
  String get calendarConnectionIntro => 'Trayzero の予定を、その日のほかの予定と一緒に確認できます。';

  @override
  String get calendarConnect => 'カレンダーを接続';

  @override
  String get calendarScope =>
      'Trayzero のカレンダーで日付を設定した項目だけを公開します。通常のタスクの期限は Trayzero 内に残ります。';

  @override
  String get calendarAutomatic => '自動更新';

  @override
  String get calendarAutomaticHelp => 'Trayzero の使用中と、アプリを再び開いたときに更新します。';

  @override
  String get calendarPaused => '一時停止中';

  @override
  String get calendarConnected => '接続済み';

  @override
  String get calendarNeedsAttention => '対応が必要です';

  @override
  String get calendarPauseHelp => '既存の予定は残ります。変更は、更新を再開するか「今すぐ更新」を選ぶまで保留されます。';

  @override
  String calendarLinkedCount(int count) {
    return 'リンク済みの予定：$count 件';
  }

  @override
  String calendarLastUpdated(String when) {
    return '最終更新：$when';
  }

  @override
  String get calendarChangesWaiting => '更新待ちの変更があります';

  @override
  String get calendarUpdateNow => '今すぐ更新';

  @override
  String get calendarManage => '接続を管理';

  @override
  String get calendarWorking => 'カレンダー接続を更新中…';

  @override
  String get calendarRestoreAccess => 'アクセスを復元';

  @override
  String get calendarUpdateFailed =>
      '一部の変更を反映できませんでした。上に前回成功した更新時刻を表示しています。もう一度お試しください。';

  @override
  String get calendarRemovalPending => '削除待ち';

  @override
  String calendarRemoveFailed(int count) {
    return '$count 件の予定を削除できませんでした。自動更新は停止しています。削除を再試行するか、残りの予定を保持して接続を解除してください。';
  }

  @override
  String get calendarSaveFailed => '変更を保存できませんでした。接続設定を確認して、もう一度お試しください。';

  @override
  String get calendarNoWritable =>
      '書き込み可能なカレンダーがありません。端末のカレンダー設定で追加してから、もう一度お試しください。';

  @override
  String get calendarChangeDestination => '接続先を変更';

  @override
  String get calendarChooseDestination => 'カレンダーを選択';

  @override
  String get calendarMoveHelp =>
      'リンク済みの予定を新しいカレンダーに移動します。ほかの予定はそのまま残ります。自動更新の現在の設定は維持されます。';

  @override
  String calendarSetupCount(int count) {
    return '日付設定済みの $count 件を公開します。以前のリンクが利用できる場合は再利用します。';
  }

  @override
  String get calendarMoveEvents => 'リンク済みの予定を移動';

  @override
  String get calendarConnectAndAdd => '接続して予定を追加';

  @override
  String get calendarDisconnect => 'カレンダーの接続を解除';

  @override
  String get calendarDisconnectQuestion => 'カレンダーの接続を解除しますか？';

  @override
  String get calendarDisconnectHelp =>
      'リンク済みの予定をどうするか選んでください。Trayzero の項目と、ほかの予定は残ります。';

  @override
  String get calendarKeepEvents => 'カレンダーに予定を残す';

  @override
  String get calendarKeepHelp => '更新を停止し、予定を残します。再接続時にリンクを再利用できます。';

  @override
  String calendarRemoveEvents(int count) {
    return 'リンク済みの $count 件を削除';
  }

  @override
  String get calendarRemoveHelp => 'この接続にリンクした予定だけを削除します。削除に失敗した予定は再試行できます。';

  @override
  String get calendarHowItWorks => 'リンク済みの予定の仕組み';

  @override
  String get calendarRules =>
      'Trayzero は日付設定済みのカレンダー項目を端末の選択したカレンダーに公開します。通常のタスクの期限は対象外です。\n\nタイトル、メモ、時刻、繰り返しは Trayzero で編集してください。更新時にカレンダーアプリでの編集が上書きされる場合があります。予定の長さは現在 1 時間です。\n\n項目を完了、ごみ箱へ移動、またはカレンダーから移動すると、次の更新でリンクした予定を削除します。繰り返しは次の回に進みます。\n\n一時停止すると予定とリンクが残ります。接続解除時はリンクした予定を残すか削除するか選べます。Trayzero の項目は削除されません。\n\n「出席するだけ」の項目は、終わった後も予定が残ります。';

  @override
  String get calendarBringEvents => '予定を Trayzero に取り込む';

  @override
  String get calendarImportCopies =>
      '受信箱またはカレンダーにコピーする予定を選びます。コピーは元の予定の変更には追従しません。元の予定は変更しません。';

  @override
  String get calendarChooseEvents => '予定を選択';

  @override
  String get calendarImportSource => '取り込み元のカレンダーを選択';

  @override
  String get calendarImportDestination => '選択した予定の追加先';

  @override
  String calendarAddSelected(int count) {
    return '$count 件の予定を追加';
  }

  @override
  String get calendarNoImportEvents =>
      '取り込める新しい予定がありません。追加済みや Trayzero にリンク済みの予定は除外されます。範囲は過去 7 日から今後 1 年です。';

  @override
  String get calendarImportFailed =>
      '予定を取り込めませんでした。カレンダーへのアクセスを確認して、もう一度お試しください。';

  @override
  String get calendarDeviceHelp =>
      '端末のカレンダーを使用します。Trayzero アカウントは不要です。共有カレンダーの予定は、アクセス権のあるほかの人にも表示される場合があります。';

  @override
  String planFollowUpOnDate(String date) {
    return 'フォローアップ：$date';
  }

  @override
  String planScheduledOnDate(String date) {
    return '予定：$date';
  }

  @override
  String get rateTrayzero => 'Trayzeroを評価';

  @override
  String get sendFeedback => 'フィードバックを送信';

  @override
  String get feedbackEmailSubject => 'Trayzero へのフィードバック';

  @override
  String get referenceBrowse => 'すべて見る';

  @override
  String referenceBrowseCount(int count) {
    return '全$count件の参考資料を見る';
  }

  @override
  String get referenceNewSection => '新しいセクション';

  @override
  String get referenceFile => 'セクションを選択';

  @override
  String get referenceSectionLabel => 'セクション';

  @override
  String get referenceAll => 'すべての参考資料';

  @override
  String get referenceUnfiled => '未分類';

  @override
  String get referenceLoadError => '参考資料を読み込めませんでした。';

  @override
  String backupReferenceSections(int count) {
    return '参考資料のセクション ($count)';
  }

  @override
  String get somedayNoSection => 'セクションなし';

  @override
  String get somedayMoveToSection => 'セクションに移動';

  @override
  String get somedayMoveToSectionAction => 'セクションに移動…';

  @override
  String get somedayOpenList => '「いつか / たぶん」を開く';

  @override
  String somedaySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count セクション',
    );
    return '$_temp0';
  }

  @override
  String somedayRemoveSectionBody(int count) {
    return 'セクションなしに戻る項目：$count 件。';
  }

  @override
  String get somedaySectionLabel => '「いつか」のセクション';

  @override
  String backupSomedaySections(int count) {
    return '「いつか / たぶん」のセクション ($count)';
  }

  @override
  String get prioritySection => '優先度';

  @override
  String get actionPriorities => 'アクションの優先度を使う';

  @override
  String get actionPrioritiesDescription => '明確化の際に優先度を設定し、次のアクションを重要度順に並べます。';

  @override
  String get highestPriorityFirst => '優先度が高い順';

  @override
  String get usualOrder => '通常の順序';

  @override
  String get priorityLow => '低';

  @override
  String get priorityMedium => '中';

  @override
  String get priorityHigh => '高';

  @override
  String priorityLabel(String level) {
    return '優先度：$level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return '$projectの次は？';
  }

  @override
  String get nextStepPromptMessage =>
      'これがこのプロジェクトで最後の未完了ステップでした。次の行動を追加して前に進めましょう。';

  @override
  String get nextStepPromptCompleteProject => 'プロジェクトを完了にする';

  @override
  String get nextStepPromptNotNow => '今はしない';

  @override
  String get projectAddReference => '資料を追加';

  @override
  String projectReferenceCount(int count) {
    return '資料（$count件）';
  }

  @override
  String projectShowAllReferences(int count) {
    return '$count件の資料をすべて表示';
  }

  @override
  String get projectShowFewerReferences => '表示する資料を減らす';

  @override
  String get projectRemoveReference => 'プロジェクトから外す';

  @override
  String get projectReferenceRemoved => 'プロジェクトから外しました。資料には残ります。';

  @override
  String get projectDeleteReference => '資料を削除';

  @override
  String get projectDeleteReferenceTitle => '資料を削除しますか？';

  @override
  String get projectDeleteReferenceBody => '資料とすべての添付ファイルが完全に削除されます。';

  @override
  String get trayzeroHelp => 'Trayzero ヘルプ';

  @override
  String get appointmentSwitch => '出席するだけ';

  @override
  String get appointmentSwitchHelp => '終わったら自動で完了';

  @override
  String get clarifyAppointmentDoor => '出席する予定やイベント';

  @override
  String get clarifyAppointmentQuestion => '出席する予定やイベントですか？';

  @override
  String get clarifyAppointment => '予定';

  @override
  String get calendarLengthOther => 'その他';

  @override
  String get calendarLengthOtherTitle => '長さ（分）';

  @override
  String calendarLengthOtherError(int max) {
    return '1〜$max分で入力してください';
  }

  @override
  String get allDaySwitch => '終日';

  @override
  String get allDaySwitchHelp => '時刻ではなく日付で予定';

  @override
  String get unscheduleTooltip => '予定を解除';

  @override
  String get unscheduledSnackbar => '予定を解除しました。次の行動に移動しました。';

  @override
  String get calendarLengthHint => '所要時間にもなります。未設定なら1時間。';

  @override
  String get reviewCalendarLookBack => '過去7日間：フォローアップが必要なものは？';

  @override
  String get reviewCalendarAhead => '未完了と今後の予定';

  @override
  String get shareLinkBroken => 'この共有リストのリンクは不完全か、新しいバージョンの Trayzero が必要です。';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '予定・期限 $count 件',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'さらに $count 件を表示',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => '表示を減らす';

  @override
  String get datePickerAddTime => '時刻を追加';

  @override
  String datePickerNoTimeHelp(String time) {
    return '時刻を指定しない場合は$timeに通知します';
  }

  @override
  String get datePickerRemoveTime => '時刻を削除';

  @override
  String get projectSetupFirstActionHint =>
      '最初の次の行動を追加しましょう。各ステップに個別の期限を設定できます。';

  @override
  String get syncTitle => 'デバイス同期';

  @override
  String get syncRowOn => 'オン';

  @override
  String get syncNeedsAttention => '要確認';

  @override
  String get syncIntro =>
      'スマートフォン、タブレット、パソコンでTrayzeroを同じ状態に保てます。変更は、Syncthingなどで同期しているフォルダなど、あなたが選んだフォルダを通じて、あなたの端末だけが読めるよう暗号化されて届きます。Trayzeroのサーバーは経由しません。';

  @override
  String get syncDeviceNameLabel => 'この端末の名前';

  @override
  String get syncChooseFolder => '同期フォルダを選択';

  @override
  String get syncChooseFolderHelp =>
      '最初は空のフォルダを選ぶか、他の端末がすでに同期しているフォルダを選んでください。';

  @override
  String get syncCreateTitle => 'ここで同期を始めますか？';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzeroは「$folder」を同期用に設定し、この端末のリストを追加します。他の端末でも同じフォルダを選ぶと追加できます。';
  }

  @override
  String get syncCreateAction => '同期を開始';

  @override
  String get syncKeySavePrompt =>
      '同期がオンになりました。同期キーは安全な場所に保管してください。他の端末が手元にないときでも、このキーで端末を参加させられます。';

  @override
  String get syncJoinTitle => '端末を参加させる';

  @override
  String get syncJoinWaiting =>
      '他の端末でTrayzeroを開き、その他 → デバイス同期 へ進んでください。この端末を参加させるか確認が表示されます。';

  @override
  String get syncJoinCompareCode => '他の端末に同じコードが表示されているか確認し、そちらで承認してください。';

  @override
  String get syncJoinDeclined => '他の端末が拒否しました。もう一度お試しください。';

  @override
  String get syncJoined => 'この端末は他の端末と同期するようになりました。';

  @override
  String get syncJoinWithKey => '代わりに同期キーを使う';

  @override
  String get syncKeyFieldLabel => '同期キー';

  @override
  String get syncKeyInvalid => 'Trayzeroの同期キーではありません。入力ミスがないか確認してください。';

  @override
  String get syncKeyWrong => 'このキーでは、このフォルダの同期を開けません。';

  @override
  String get syncJoinAction => '参加';

  @override
  String get syncNewerFormat =>
      '別の端末がより新しいTrayzeroを使っています。まずこの端末のTrayzeroを更新してください。';

  @override
  String get syncSyncing => '同期中…';

  @override
  String syncLastSynced(String time) {
    return '最終同期：$time';
  }

  @override
  String get syncNotYet => 'まだ同期していません';

  @override
  String get syncSyncedJustNow => 'たった今同期済み';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return '$minutes分前に同期済み';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    return '$hours時間前に同期済み';
  }

  @override
  String get syncSidebarNeedsAttention => '同期を確認してください';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '$device の最終同期：$date';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count台のデバイスがしばらく同期していません',
      one: '$count台のデバイスがしばらく同期していません',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return '$date以降の $device での変更が反映されていない可能性があります。';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count台のデバイスでの最近の変更が反映されていない可能性があります。',
      one: '$count台のデバイスでの最近の変更が反映されていない可能性があります。',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => '今すぐ同期';

  @override
  String get syncFolderLabel => 'フォルダ';

  @override
  String get syncChooseFolderAgain => 'フォルダを選び直す';

  @override
  String get syncDevices => 'デバイス';

  @override
  String get syncThisDevice => 'この端末';

  @override
  String syncLastSeen(String time) {
    return '最終確認：$time';
  }

  @override
  String syncRequestTitle(String name) {
    return '「$name」が参加を希望しています';
  }

  @override
  String get syncRequestReview => '確認';

  @override
  String syncApproveTitle(String name) {
    return '「$name」を参加させますか？';
  }

  @override
  String syncApproveWaiting(String name) {
    return '「$name」がコードを表示するのを待っています…';
  }

  @override
  String syncApproveCompare(String name) {
    return '「$name」に同じコードが表示されている場合のみ承認してください。';
  }

  @override
  String get syncApprove => '承認';

  @override
  String get syncDecline => '拒否';

  @override
  String get syncApproveElsewhere => '他の端末がすでに応答しました。';

  @override
  String syncApproveWithdrawn(String name) {
    return '「$name」は参加リクエストを取り下げました。';
  }

  @override
  String syncApproved(String name) {
    return '「$name」が同期できるようになりました。';
  }

  @override
  String get syncShowKey => '同期キーを表示';

  @override
  String get syncKeyExplain =>
      'このキーがあれば、他の端末が手元になくても端末を参加させられます。他人に知られないようにしてください。キーとフォルダの両方を持つ人は、あなたのリストを読めます。';

  @override
  String get syncCopyKey => 'キーをコピー';

  @override
  String get syncKeyCopied => '同期キーをコピーしました';

  @override
  String get syncLeave => 'この端末での同期を停止';

  @override
  String get syncLeaveBody =>
      'リストはこの端末に残り、他の端末はこの端末なしで同期を続けます。再び同期するには、もう一度参加してください。';

  @override
  String get syncLeaveAction => '同期を停止';

  @override
  String get syncReidentified => 'この端末はコピーから復元されたため、新しい端末として同期するようになりました。';

  @override
  String get syncIssueLocation =>
      'Trayzeroが同期フォルダにアクセスできません。移動されたか、アクセス権が削除された可能性があります。';

  @override
  String get syncIssueMissingKey =>
      'この端末には同期キーがありません（復元後などに起こります）。ここでの同期を停止し、もう一度参加してください。';

  @override
  String get syncIssueDifferentSpace =>
      'フォルダの中身が別の同期に変わっています。同期フォルダを選び直してください。';

  @override
  String get syncIssueDamaged =>
      '同期フォルダ内のファイルをまだ読み込めません。フォルダのコピー中であれば、自然に解消されます。';

  @override
  String get syncIssueFailed => '前回の同期は完了しませんでした。Trayzeroが再試行します。';

  @override
  String get syncActionFailed => 'うまくいきませんでした。もう一度お試しください。';

  @override
  String get syncWrongFolder => 'そのフォルダは別の同期のものです。';

  @override
  String get syncDeviceNameAndroid => 'Androidスマートフォン';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'Windows PC';

  @override
  String get syncDeviceNameLinux => 'Linuxコンピュータ';

  @override
  String get syncRenameTitle => 'このデバイスの名前を変更';

  @override
  String get syncKeyQrHint => '参加するデバイスは、キーを入力する代わりにこのコードをスキャンできます。';

  @override
  String get syncKeyQrLabel => '同期キーのQRコード';

  @override
  String get syncScanKey => 'QRコードをスキャン';

  @override
  String get syncScanTitle => '同期キーをスキャン';

  @override
  String get syncScanHint => 'すでに同期しているデバイスで「同期キーを表示」に出るQRコードにカメラを向けてください。';

  @override
  String get syncScanNotKey => 'このQRコードはTrayzeroの同期キーではありません。';

  @override
  String get syncScanDenied =>
      'コードをスキャンするには、Trayzeroにカメラへのアクセスが必要です。デバイスの設定で許可するか、代わりにキーを入力してください。';

  @override
  String get syncScanUnavailable => 'カメラを使用できません。代わりにキーを入力してください。';

  @override
  String get syncScanType => '代わりにキーを入力';

  @override
  String get syncJoinHasData =>
      'このデバイスには、すでに独自のリストがあります。ほかのデバイスに参加するとき、それらをどうしますか？';

  @override
  String get syncJoinMerge => '統合';

  @override
  String get syncJoinMergeHelp =>
      'ここにあるものをほかのデバイスのリストに加えます。同じ項目がすでにある場合は、ほかのデバイスの内容が残ります。各デバイスで別々に作った項目は別々のまま残ります。先にバックアップが保存されます。';

  @override
  String get syncJoinReplace => 'このデバイスのデータを置き換える';

  @override
  String get syncJoinReplaceHelp =>
      'このデバイスのデータを削除し、代わりにほかのデバイスのリストを使います。先にバックアップが保存されます。';

  @override
  String get syncReplaceTitle => 'このデバイスのデータを置き換えますか？';

  @override
  String get syncReplaceBody =>
      'このデバイスのTrayzeroにあるすべて（項目、プロジェクト、状況、タグ、添付ファイル）が削除され、ほかのデバイスのリストに置き換わります。このデバイスの設定、リマインダーの設定、カレンダーの選択は残ります。';

  @override
  String syncReplaceBackupFolder(String folder) {
    return '何かを削除する前に、Trayzeroはこのデバイスのバックアップをバックアップフォルダ「$folder」に保存します。';
  }

  @override
  String get syncReplaceBackupShare =>
      '何かを削除する前に、Trayzeroは共有シートを開きます。このデバイスのバックアップを安全な場所に保存してください。保存せずに閉じた場合、何も変更されません。';

  @override
  String get syncReplaceBackupFile =>
      '何かを削除する前に、Trayzeroはこのデバイスのバックアップの保存先を尋ねます。キャンセルした場合、何も変更されません。';

  @override
  String get syncReplaceAction => 'バックアップして置き換える';

  @override
  String syncReplacedInFolder(String folder) {
    return 'このデバイスには、ほかのデバイスのリストが入りました。以前のデータはバックアップフォルダ「$folder」にバックアップされています。「その他」→「バックアップと復元」で元に戻せます。';
  }

  @override
  String get syncReplacedSaved =>
      'このデバイスには、ほかのデバイスのリストが入りました。いま保存したバックアップは保管してください。「その他」→「バックアップと復元」で以前のデータを元に戻せます。';

  @override
  String get syncReplaceNothing =>
      'ほかのデバイスはまだリストを同期していないため、このデバイスのデータを置き換えるものがありません。いずれかのデバイスで先に同期するか、「統合」を選んでください。';

  @override
  String get syncReplaceNotReady =>
      'ほかのデバイスはまだデータを準備中です。何も変更されていません。数分後にもう一度お試しください。';

  @override
  String get syncReplaceNoBackup => 'バックアップが保存されなかったため、何も変更されていません。';

  @override
  String get syncReplaceSavedTitle => 'バックアップは保存できましたか？';

  @override
  String get syncReplaceSavedBody =>
      '共有シートでは、ファイルが保存されたかどうかを確認できません。置き換えるとこのデバイスのデータが削除されます。バックアップを保存し、再び開けることを確認できた場合のみ続けてください。';

  @override
  String get syncReplaceSavedNo => '保存していない';

  @override
  String get syncReplaceSavedYes => 'はい、保存しました';

  @override
  String get syncReplaceChanged =>
      'バックアップの作成後にこのデバイスで編集があったため、何も変更していません。もう一度やり直して、新しいバックアップを作成してください。';

  @override
  String syncSafetyBackupFolder(String folder) {
    return 'バックアップはバックアップフォルダ「$folder」に保存されます。';
  }

  @override
  String get syncSafetyBackupShare =>
      'Trayzeroは共有シートを開きます。バックアップを安全な場所に保存してください。保存せずに閉じた場合、何も変更されません。';

  @override
  String get syncSafetyBackupStillGood =>
      '先ほど保存したバックアップは最新のままなので、もう一度保存する必要はありません。';

  @override
  String get syncSafetyBackupFile =>
      'Trayzeroはバックアップの保存先を尋ねます。キャンセルした場合、何も変更されません。';

  @override
  String get syncSafetyBackupSavedBody =>
      '共有シートでは、ファイルが保存されたかどうかを確認できません。バックアップを保存し、再び開けることを確認できた場合のみ続けてください。';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このデバイスの$count件の項目を、ほかのデバイスのリストに追加しました。',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ここにある$count件の項目はほかのデバイスと内容が違っていたため、ほかのデバイスの内容になりました。',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return '参加する前のバックアップがバックアップフォルダ「$folder」にあります。「その他」→「バックアップと復元」で元に戻せます。';
  }

  @override
  String get syncMergeBackupSaved =>
      '参加する前に保存したバックアップは保管してください。「その他」→「バックアップと復元」で元に戻せます。';

  @override
  String get syncRestoreAllDevices =>
      '同期がオンなので、この復元は同期しているすべてのデバイスに反映され、バックアップ内の各項目の内容がそれらのデバイスの内容に置き換わります。先にこのデバイスのバックアップが保存されます。';

  @override
  String get syncSetupIntro =>
      '複数のデバイスで Trayzero のリストを同期します。デバイスの接続方法を選択してください。';

  @override
  String get syncSharedFolder => '共有フォルダ';

  @override
  String get syncLanTitle => 'ローカル Wi-Fi';

  @override
  String get syncBluetoothFallback => 'Bluetooth への切り替え';

  @override
  String get syncBluetoothHostHelp =>
      '近くのデバイスが Wi-Fi でこの Mac に接続できないときは Bluetooth を使います。';

  @override
  String get syncBluetoothHostFailed =>
      'Bluetooth をオンにし、Mac のシステム設定で Trayzero を許可してから、もう一度お試しください。';

  @override
  String get syncBluetoothPermissionHelp =>
      'Mac と同期するには Trayzero に Bluetooth へのアクセスを許可するか、両方のデバイスを同じ Wi-Fi に接続してください。';

  @override
  String get syncBluetoothOffHelp =>
      '両方のデバイスで Bluetooth をオンにするか、同じ Wi-Fi に接続し直してください。';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero はこの Mac を確認できませんでした。ペアリングした Mac に接続しているか確認してください。';

  @override
  String get syncBluetoothQrHelp =>
      'Wi-Fi を利用できません。Bluetooth をオンにしたモバイルデバイスをこの Mac の近くに置いてください。';

  @override
  String get syncBluetoothRunning => 'Bluetooth で同期中';

  @override
  String get syncBluetoothSynced => 'Bluetooth で同期しました';

  @override
  String get syncLanHost => 'この Mac を同期ホストにする';

  @override
  String get syncLanHostHelp => '同じ Wi-Fi に接続している モバイルデバイスをペアリングします。';

  @override
  String get syncLanScan => 'ペアリング用 QR コードを読み取る';

  @override
  String get syncLanScanHint =>
      '同じ Wi-Fi に接続し、Mac の Trayzero に表示されるペアリング用コードを読み取ります。';

  @override
  String get syncLanScanInvalid =>
      'この QR コードは Trayzero の Wi-Fi ペアリング用コードではありません。';

  @override
  String get syncLanCameraDenied =>
      'ペアリング用コードを読み取るには、端末の設定で Trayzero にカメラへのアクセスを許可してください。';

  @override
  String get syncLanCameraUnavailable =>
      'Trayzero がカメラを起動できませんでした。カメラを使用しているほかのアプリを閉じて、やり直してください。';

  @override
  String get syncLanPairDevice => 'モバイルデバイスをペアリング';

  @override
  String get syncLanQrHint =>
      'Android のカメラまたは WeChat で読み取ります。Trayzero の「デバイス同期」で「Mac に接続」をタップして読み取ることもできます。';

  @override
  String get syncLanQrLegacy => '旧バージョンの Trayzero 用コードを表示';

  @override
  String get syncLanQrLegacyHint =>
      'iOS / Android の Trayzero で「デバイス同期」を開き、「Mac に接続」をタップしてこのコードを読み取ります。';

  @override
  String get syncLanQrLabel => 'Trayzero の Wi-Fi ペアリング用 QR コード';

  @override
  String get syncLanNewCode => '新しいコード';

  @override
  String get syncLanJoinTitle => 'Mac の同期スペースに参加しますか？';

  @override
  String get syncLanJoinFailed =>
      'Mac に接続できませんでした。Mac で Trayzero を開いたまま、両方のデバイスが同じ Wi-Fi に接続していることを確認し、新しいコードでやり直してください。';

  @override
  String get syncLanHostStatus =>
      'デバイスを同期するときは、この Mac をスリープさせず、Trayzero を開いたままにしてください。';

  @override
  String get syncLanHostUnavailable =>
      'この Mac で Wi-Fi 同期を開始できませんでした。ネットワーク接続を確認し、システム設定で Trayzero にローカルネットワークへのアクセスを許可してください。';

  @override
  String get syncLanAccessRevoked =>
      'この Android デバイスのアクセス権がなくなりました。ここで同期を停止し、Mac の新しいペアリング用コードを読み取ってください。';

  @override
  String get syncLanRetryWifi => 'Wi-Fi で再試行';

  @override
  String get syncLanReconnect => 'QR コードで再接続';

  @override
  String get syncLanReconnectFailed =>
      '再接続できませんでした。最初にペアリングした Mac の新しいコードを使用し、両方のデバイスが同じ Wi-Fi に接続していることを確認してください。';

  @override
  String get syncLanNoPeers => 'ペアリング済みの モバイルデバイスはありません';

  @override
  String syncLanRemove(String device) {
    return '「$device」を削除';
  }

  @override
  String get syncLanRemoveHelp =>
      'このデバイスはこの Mac と Wi-Fi で同期できなくなります。既存のリストは残ります。';

  @override
  String get syncLanStopHostingHelp =>
      'モバイルデバイスとこの Mac の同期が停止します。既存のリストは各デバイスに残ります。';

  @override
  String get syncLanDevicesHeading => 'モバイルデバイスと同期';

  @override
  String get syncLanMacHeading => 'Mac と同期';

  @override
  String get syncLanConnectMac => 'Mac に接続';

  @override
  String get syncLanRequirements =>
      'Mac をスリープさせず、Trayzero を開いたままにしてください。同じ Wi-Fi を使うか、Bluetooth をオンにして近くにいてください。';

  @override
  String get syncLanLinuxRequirements =>
      'このコンピュータをスリープさせず、Trayzero を開いたままにしてください。同じ Wi-Fi またはローカルネットワークを使ってください。ファイアウォールが有効な場合は、TCP ポート 43871 を許可してください。';

  @override
  String get syncLanLinuxHostStatus =>
      'デバイスを同期するときは、このコンピュータをスリープさせず、Trayzero を開いたままにしてください。';

  @override
  String get syncLanLinuxHostUnavailable =>
      'このコンピュータで Wi-Fi 同期を開始できませんでした。ネットワーク接続を確認して、もう一度お試しください。';

  @override
  String get syncLanLinuxRemoveHelp =>
      'このデバイスはこのコンピュータと Wi-Fi で同期できなくなります。既存のリストは残ります。';

  @override
  String get syncLanPhoneSetupHint =>
      'Mac で Trayzero → 設定 → データ → デバイス同期 を開き、「モバイルデバイスをペアリング」または「デバイスを追加」を選んでください。';

  @override
  String get syncLanScanMac => 'Mac に表示されたコードをスキャン';

  @override
  String get syncLanScanWithDevice => 'モバイルデバイスでスキャン';

  @override
  String get syncLanConnecting => 'Mac に接続中…';

  @override
  String get syncLanFirstSync => '初回の同期中';

  @override
  String get syncLanFirstSyncHelp =>
      'モバイルデバイスと Mac がリストを交換する間、Trayzero を開いたままにしてください。';

  @override
  String get syncLanMergeHelp =>
      '両方のデバイスのリストを残して一緒に同期します。同じ項目が両方にある場合は、もう一方のデバイスの内容が残ります。別々に作った項目は別々のままです。先にこのデバイスのバックアップが保存されます。';

  @override
  String get syncMergeKeepsAwayChanges =>
      'このデバイスの同期が止まってからここで行った変更は、より新しい場合に残ります。';

  @override
  String get syncLanPairAndSync => 'ペアリングして同期';

  @override
  String get syncLanPairIssue => 'Mac に接続できませんでした';

  @override
  String get syncLanScanAgain => '新しいコードをスキャン';

  @override
  String get syncLanOpenSettings => 'アプリの設定を開く';

  @override
  String get syncLanCodeExpired => 'ペアリングコードの期限が切れました';

  @override
  String get syncLanCodeExpiredHelp =>
      'Mac でペアリングコードを更新し、新しいコードをここでスキャンしてください。';

  @override
  String get syncLanHostExpiredHelp => 'コードを更新して、モバイルデバイスに新しい招待を送ってください。';

  @override
  String syncLanCodeCountdown(String time) {
    return 'コードの有効期限まで $time';
  }

  @override
  String syncLanPeerPaired(String device) {
    return '$device をペアリングしました';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '$device の初回同期が完了しました';
  }

  @override
  String get syncLanPairMoreHelp => 'このウインドウを閉じるか、別のデバイスを追加できます。';

  @override
  String get syncProgressConnected => '接続済み';

  @override
  String get syncProgressSending => 'リストを送信中';

  @override
  String get syncProgressReceiving => '変更を受信中';

  @override
  String get syncProgressFiles => '添付ファイル';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '更新 $count 件',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ファイル $count 件',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      'しばらく相手のデバイスから応答がありません。そちらで Trayzero が開いていて、画面がオンになっているか確認してください。';

  @override
  String syncProgressTook(String duration) {
    return '所要時間 $duration';
  }

  @override
  String get syncProgressDoneTitle => 'リストが同期されました';

  @override
  String get syncLanAddDevice => 'デバイスを追加';

  @override
  String get syncLanReady => '同期の準備ができました';

  @override
  String syncLanWaitingForMac(String device) {
    return '$device を待っています';
  }

  @override
  String syncLanSyncedWith(String device) {
    return '$device とリストを同期しました';
  }

  @override
  String get syncLanWaitingHelp =>
      'Mac をスリープさせず、Trayzero を開いたままにしてください。同じ Wi-Fi に接続するか、Bluetooth をオンにして両方のデバイスを近づけてください。';

  @override
  String syncLanAccessTitle(String device) {
    return '$device と同期するにはアクセスを許可してください';
  }

  @override
  String get syncLanAccessTitleAny => '同期するにはアクセスを許可してください';

  @override
  String syncLanAccessHelp(String device) {
    return 'Trayzero が Wi-Fi で $device に接続するには、Android での許可が必要です。';
  }

  @override
  String get syncLanAccessHostHelp =>
      'ほかのデバイスが Wi-Fi でこのデバイスに接続するには、Android での許可が必要です。';

  @override
  String get syncLanAccessBlockedHelp => '設定で Trayzero の「付近のデバイス」をオンにしてください。';

  @override
  String get syncLanAllowAccess => 'アクセスを許可';

  @override
  String get syncLanAccessHintMac =>
      'Android が付近のデバイスについて確認します。Trayzero は Wi-Fi で Mac に接続するためにこれを使います。';

  @override
  String get syncLanAccessHintDevice =>
      'Android が付近のデバイスについて確認します。Trayzero は Wi-Fi でもう一方のデバイスに接続するためにこれを使います。';

  @override
  String get syncLanNeedsAccess => '許可が必要';

  @override
  String get syncLanNoWifiTitle => '同期するには Wi-Fi に接続してください';

  @override
  String syncLanNoWifiHelp(String device) {
    return '$device と同じ Wi-Fi を使ってください。接続すると自動で同期が始まります。';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      'Wi-Fi に接続するか、このデバイスのテザリングをオンにして、ほかのデバイスをそこに接続してください。その後、自動で同期が始まります。';

  @override
  String get syncLanNoWifiHostStartHelp =>
      'Wi-Fi に接続するか、このデバイスのテザリングをオンにして、もう一方のデバイスをそこに接続してください。';

  @override
  String get syncLanNoWifiPairHelp => 'コードを表示しているデバイスと同じ Wi-Fi を使ってください。';

  @override
  String get syncLanOpenWifiSettings => 'Wi-Fi 設定を開く';

  @override
  String syncLanNotFound(String device) {
    return '$device が見つかりません';
  }

  @override
  String get syncLanNotFoundHelp =>
      'そのデバイスで Trayzero を開き、同じ Wi-Fi に接続しているか確認してください。Trayzero を開いている間、このデバイスは探し続けます。';

  @override
  String syncLanLookingFor(String device) {
    return '$device を探しています…';
  }

  @override
  String get syncLanTryAgain => '再試行';

  @override
  String get syncLanBluetoothAllowHelp =>
      'Bluetooth へのアクセスを許可すると、Wi-Fi なしでも同期できます。';

  @override
  String get syncLanBluetoothOffHelp =>
      '両方のデバイスで Bluetooth をオンにすると、Wi-Fi なしでも同期できます。';

  @override
  String get syncLanOpenBluetoothSettings => 'Bluetooth 設定を開く';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'このスマートフォンの接続が解除されました',
      'other': 'このデバイスの接続が解除されました',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'リストはこのスマートフォンに残っています。',
      'other': 'リストはこのデバイスに残っています。',
    });
    return '$device で削除されました。$_temp0';
  }

  @override
  String get syncLanWrongCodeTitle => '別のデバイスのコードです';

  @override
  String syncLanWrongCodeHelp(String device) {
    return '$device に表示されているコードをスキャンしてください。';
  }

  @override
  String get syncLanScanSameAgain => 'もう一度スキャン';

  @override
  String get syncLanChangesSaved => '変更はこのデバイスに保存されています。';

  @override
  String get syncLanDisconnected => 'Mac との接続が切れました';

  @override
  String get syncLanPairAgain => 'もう一度ペアリング';

  @override
  String get syncLanPairAgainHelp =>
      'リストはこのデバイスに残ります。設定画面を開いて、Mac の新しいコードをスキャンしてください。';

  @override
  String get syncLanReturnToSetup => '設定画面を開く';

  @override
  String syncLanManagePeer(String device) {
    return '$device を管理';
  }

  @override
  String get syncLanNoPeerReport => '同期の確認はまだありません';

  @override
  String get syncSetUp => '設定する';

  @override
  String get assistantsTitle => 'AIアシスタント';

  @override
  String get assistantsRowOn => 'オン';

  @override
  String get assistantsIntro =>
      'このコンピュータの Claude Code、Codex、Claude Desktop などの AI アプリが、リストを読み、受信箱に収集し、許可した場合は項目を変更できるようにします。';

  @override
  String get assistantsSwitch => 'AIアシスタントを使う';

  @override
  String get assistantsCardLocalTitle => 'このコンピュータで動作';

  @override
  String get assistantsCardLocalBody =>
      'アシスタントはサーバーではなく、ここで Trayzero に接続します。Trayzero のアカウントは不要で、Trayzero には何も送信されません。';

  @override
  String get assistantsCardProviderTitle => 'アシスタントの提供元は読んだ内容を見ます';

  @override
  String get assistantsCardProviderBody =>
      'アシスタントが読んだタスクは、Anthropic や OpenAI などの AI サービスに送られます。';

  @override
  String get assistantsCardApproveTitle => 'アプリごとに承認します';

  @override
  String get assistantsCardApproveBody =>
      '各アプリは一度だけ許可を求め、それぞれのアクセスレベルを持ちます。いつでも接続を解除できます。';

  @override
  String get assistantsCanDoHeading => 'アシスタントができること';

  @override
  String get assistantsCanRead => '読む';

  @override
  String get assistantsCanReadBody =>
      '受信箱、次のアクション、今日、プロジェクト、連絡待ち、いつか、検索、レビューの概要。';

  @override
  String get assistantsCanCapture => '収集';

  @override
  String get assistantsCanCaptureBody => '受信箱にだけ項目を追加します。明確化はこれまでどおりあなたが行います。';

  @override
  String get assistantsNever => 'アシスタントは何も削除せず、バックアップや同期キーを見ることもありません。';

  @override
  String get assistantsUnavailable => 'この Trayzero のビルドでは AI アシスタントをオンにできません。';

  @override
  String get assistantsReasonNotOfficial =>
      'この Trayzero は公式ビルドではありません。AI アシスタントを使うには公式版をインストールしてください。';

  @override
  String get assistantsReasonIncomplete =>
      'Trayzero の一部が見つかりません。AI アシスタントを使うには Trayzero を再インストールしてください。';

  @override
  String get assistantsReasonMoveApp =>
      'AI アシスタントを使うには、Trayzero をアプリケーションフォルダに移動して開き直してください。';

  @override
  String get assistantsReasonPathTooLong =>
      'ホームフォルダのパスが長すぎるため、AI アシスタントが使うローカル接続を作成できません。';

  @override
  String get assistantsReasonPackage =>
      'Flatpak、Snap、AppImage でインストールした Trayzero には、ほかのアプリから接続できません。AI アシスタントを使うには .deb パッケージをインストールしてください。';

  @override
  String get assistantsNotOnThisDesktop => 'このコンピュータではまだ AI アシスタントを使えません。';

  @override
  String get assistantsStartFailed =>
      'Trayzero はアシスタントの待ち受けを開始できませんでした。AI アシスタントをオフにしてから再度オンにしてください。';

  @override
  String get assistantsConnectHeading => 'アプリを接続';

  @override
  String get assistantsConnectIntro =>
      '使っているアプリを選んでください。初めて接続するときに Trayzero へのアクセスを求めます。';

  @override
  String get assistantsOtherApp => 'その他のアプリ';

  @override
  String get assistantsStepRunInTerminal => 'ターミナルでこれを実行';

  @override
  String get assistantsStepAddConfig => 'アプリの MCP 設定にこれを追加';

  @override
  String get assistantsHintClaudeCode =>
      '--scope user を付けると、すべてのプロジェクトで Trayzero を使えます。';

  @override
  String get assistantsHintCodex =>
      'Codex CLI、Codex の IDE 拡張機能、ChatGPT デスクトップアプリで使えます。これらは同じ設定を共有します。';

  @override
  String get assistantsHintClaudeDesktop =>
      'Claude Desktop で 設定、開発者、構成を編集 を開き、claude_desktop_config.json にこれを追加して Claude Desktop を再起動します。';

  @override
  String get assistantsHintCursor => '~/.cursor/mcp.json にこれを追加します。';

  @override
  String get assistantsHintOther =>
      'ローカルの MCP サーバーを実行できるアプリならどれでも使えます。Web 版とスマートフォン版の ChatGPT と Claude では使えません。';

  @override
  String get assistantsCopy => 'コピー';

  @override
  String get assistantsCopied => 'コピーしました';

  @override
  String get assistantsStepAsk => '質問してみる';

  @override
  String get assistantsStepAskBody =>
      '例:「Trayzero の受信箱には何がある?」「『パスポートを更新』を受信箱に追加して」';

  @override
  String get assistantsStepApprove => 'ここで承認';

  @override
  String get assistantsStepApproveBody =>
      'Trayzero がどのアプリからの要求かを表示し、アクセスを選べます。';

  @override
  String get assistantsNoHelper =>
      'このビルドには trayzero-mcp ヘルパーがないため、まだコピーするものはありません。';

  @override
  String assistantsSetupAdd(String app) {
    return '$app に Trayzero を追加';
  }

  @override
  String get assistantsInstallClaudeDesktop => 'Claude Desktop にインストール';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      '設定ファイルの保存先を選びます。続いて Claude Desktop がファイルを開き、インストールするか確認します。';

  @override
  String get assistantsAddToCursor => 'Cursor に追加';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor が開き、確認を求めます。新しいバージョンの Cursor は Grok Build という名前です。';

  @override
  String assistantsSetupFinish(String app) {
    return '$app を開いています。そちらで確認すると完了します。';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return 'このコンピュータに $app が見つかりません。インストールしてからもう一度試すか、手動で設定してください。';
  }

  @override
  String get assistantsSetupNotSaved =>
      '設定ファイルを保存できませんでした。別のフォルダを試すか、手動で設定してください。';

  @override
  String get assistantsSetupNotOpened =>
      '設定ファイルは保存しましたが、Claude Desktop で開けませんでした。Claude Desktop の設定にある拡張機能のページにファイルをドラッグするか、手動で設定してください。';

  @override
  String get assistantsSetupByHand => '手動で設定';

  @override
  String get assistantsSetupMoved => 'Trayzero を別のフォルダに移動したら、アプリをもう一度設定してください。';

  @override
  String get assistantsSetupHelp => '設定のヘルプとトラブルシューティング';

  @override
  String get assistantsConnectedHeading => '接続済みのアプリ';

  @override
  String get assistantsNoApps => 'まだアプリはありません。許可したアプリがここに表示されます。';

  @override
  String get assistantsAccessRead => '読み取りのみ';

  @override
  String get assistantsAccessReadBody => 'リストを見て検索します。';

  @override
  String get assistantsAccessCapture => '読み取りと収集';

  @override
  String get assistantsAccessCaptureBody => '受信箱への追加もできます。推奨。';

  @override
  String get assistantsConnectedNow => '接続中';

  @override
  String assistantsLastUsed(String when) {
    return '最終使用: $when';
  }

  @override
  String get assistantsNeverUsed => '未使用';

  @override
  String get assistantsDisconnect => '接続を解除';

  @override
  String assistantsDisconnected(String app) {
    return '$app の接続を解除しました。次に接続するときに再び許可を求めます。';
  }

  @override
  String assistantsAccessFor(String app) {
    return '$app のアクセス';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app が Trayzero の使用を求めています';
  }

  @override
  String assistantsApproveFrom(String path) {
    return '起動元: $path';
  }

  @override
  String get assistantsApproveQuestion => '何を許可しますか?';

  @override
  String get assistantsApproveWarning =>
      '設定したばかりのアプリだけを許可してください。心当たりのない要求は、このコンピュータの別のプログラムから来ている可能性があります。';

  @override
  String get assistantsAllow => '許可';

  @override
  String get assistantsDontAllow => '許可しない';

  @override
  String get assistantsPhoneHeadline => 'Claude や Codex からリストを使う';

  @override
  String get assistantsPhoneLead =>
      'やることを尋ねたり、チャットからタスクを記録したりできます。AI アプリはコンピュータ上の Trayzero に接続し、追加した内容はこのスマートフォンに同期されます。';

  @override
  String get assistantsPhoneStepsHeading => '3 ステップで設定';

  @override
  String get assistantsPhoneStepInstall => 'コンピュータに Trayzero をインストール';

  @override
  String get assistantsPhoneStepInstallBody => 'Mac と Linux に対応（無料プレビュー版）。';

  @override
  String get assistantsPhoneStepTurnOn => 'そこで AI アシスタントをオンにする';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      '設定を開き、AI アシスタントを選びます。使っているアプリ向けの手順が表示されます。';

  @override
  String get assistantsPhoneStepSync => 'このスマートフォンと同期';

  @override
  String get assistantsPhoneStepSyncBody => 'アシスタントが追加した内容がここに届きます。';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return '$device と同期中';
  }

  @override
  String get assistantsPhoneSyncOn => 'デバイス同期はオンです';

  @override
  String get assistantsPhoneSetUpSync => '同期を設定';

  @override
  String get assistantsPhoneSendLink => '設定リンクをコンピュータに送る';

  @override
  String assistantsPhoneShareText(String url) {
    return 'Trayzero の AI アシスタントを設定: $url';
  }

  @override
  String get assistantsPhoneShareSubject => 'Trayzero の AI アシスタント設定';

  @override
  String get assistantsPhoneOpenGuide => '設定ガイドを開く';

  @override
  String get assistantsPhoneShareFailed => 'リンクを共有できませんでした。ガイドを開いてください。';

  @override
  String get assistantsPhoneLabel => 'アシスタントが追加した項目には、明確化するまでその名前が表示されます。';

  @override
  String addedByLabel(String app) {
    return '$app が追加';
  }

  @override
  String get assistantsAccessChange => '読み取りと変更';

  @override
  String get assistantsAccessChangeBody =>
      '項目の変更とプロジェクトの追加もできます。変更はすべて、先にあなたが確認します。';

  @override
  String get assistantsCanChange => '変更';

  @override
  String get assistantsCanChangeBody =>
      '許可した場合に、項目の完了、移動、日付の設定、編集と、プロジェクトの追加を行います。オフにしない限り、変更はすべて先にあなたが確認します。';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app が $count 件の変更を求めています',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app の説明';
  }

  @override
  String get assistantsReviewHint => '適用するまで何も変わりません。2 分間応答がないと、変更は拒否されます。';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の変更を適用',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => 'すべて拒否';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field: $from から $to へ';
  }

  @override
  String get assistantsReviewShowAll => 'すべて表示';

  @override
  String get assistantsReviewShowLess => '表示を減らす';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の変更を適用しました。',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の変更を適用できませんでした。',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の変更は、その後あなたが編集したため、そのままです。',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · $apps が使用中';
  }

  @override
  String get assistantsMenuOpen => 'Trayzero を開く';

  @override
  String get assistantsMenuQuit => 'Trayzero を終了';

  @override
  String get quickCaptureSettingsGroup => 'どこからでも収集';

  @override
  String get showInMenuBar => 'メニューバーに表示';

  @override
  String get showInMenuBarDescription =>
      'メニューバーのアイコンから収集できます。ウインドウを閉じても Trayzero はメニューバーで動作し続けます。';

  @override
  String get captureShortcut => '収集のショートカット';

  @override
  String captureShortcutDescription(String shortcut) {
    return '$shortcut でどのアプリからでも収集欄を開けます';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut は別のアプリで使われています。別のショートカットを選んでください。';
  }

  @override
  String get changeCaptureShortcut => 'ショートカットを変更…';

  @override
  String get recordShortcutTitle => '新しい収集のショートカット';

  @override
  String get recordShortcutBody =>
      '⌘、⌥、⌃ のいずれかを含む新しいショートカットを押してください。Esc でキャンセルします。';

  @override
  String get useDefaultShortcut => 'デフォルトに戻す';

  @override
  String get quickCaptureAdded => '受信箱に追加しました';

  @override
  String get openTrayzero => 'Trayzero を開く';

  @override
  String get quitTrayzero => 'Trayzero を終了';

  @override
  String get batchSetContext => '状況を設定…';

  @override
  String get batchMoveToSomeday => '「いつか / たぶん」に移動';

  @override
  String get batchMoveToNextActions => '次のアクションに移動';

  @override
  String get batchClearSelection => '選択を解除';

  @override
  String get batchDeleteConfirmBody => 'ゴミ箱に移動します。直後なら取り消せます。';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件をプロジェクトから外しました。',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の状況を設定しました。',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を延期しました。',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を$dateに移動しました。',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を$dateに移動しました。時刻はそのままです。',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '選択した $count 件の操作',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => 'アップデートを確認…';

  @override
  String get menuFile => 'ファイル';

  @override
  String get menuEdit => '編集';

  @override
  String get menuView => '表示';

  @override
  String get menuGo => '移動';

  @override
  String get menuWindow => 'ウインドウ';

  @override
  String get menuHelp => 'ヘルプ';

  @override
  String get menuSpeech => 'スピーチ';

  @override
  String get menuCloseWindow => 'ウインドウを閉じる';

  @override
  String get menuRedo => 'やり直す';

  @override
  String get menuCut => 'カット';

  @override
  String get menuCopy => 'コピー';

  @override
  String get menuPaste => 'ペースト';

  @override
  String get menuSelectAll => 'すべてを選択';

  @override
  String get syncLanNearby => '近くのデバイスと同期';

  @override
  String get syncLanNearbyHelp =>
      '同じ Wi-Fi にあるスマートフォンや Mac をつなぎます。同期中は両方のデバイスで Trayzero を開いたままにしてください。';

  @override
  String get syncLanShowQr => 'QR コードを表示';

  @override
  String get syncLanShowQrHelp => '同期のために開いたままにしておくスマートフォンで始めてください。';

  @override
  String get syncLanScanQr => 'QR コードをスキャン';

  @override
  String get syncLanUseSharedFolder => '共有フォルダを使う';

  @override
  String get syncLanNearbyScanHint =>
      'もう一方のデバイスの Trayzero に表示されたペアリングコードにカメラを向けてください。';

  @override
  String get syncLanNearbyConnecting => 'もう一方のデバイスに接続中…';

  @override
  String get syncLanSavingBackup => '先にバックアップを保存中…';

  @override
  String get syncLanNearbyConnectHelp =>
      'コードを表示しているデバイスで Trayzero を開いたままにしてください。';

  @override
  String get syncLanNearbyFirstSyncHelp =>
      '両方のデバイスがリストを交換する間、Trayzero を開いたままにしてください。';

  @override
  String get syncLanNearbyExpiredHelp =>
      'コードを表示しているデバイスでコードを更新し、新しいコードをスキャンしてください。';

  @override
  String get syncLanNearbyJoinFailed =>
      'コードを表示しているデバイスで Trayzero を開いたままにし、両方のデバイスが同じ Wi-Fi にあるか確認してください。確認が表示されたらローカルネットワークへのアクセスを許可し、新しいコードでもう一度お試しください。';

  @override
  String get syncLanNearbyPairIssue => 'もう一方のデバイスに接続できませんでした';

  @override
  String get syncLanPhoneQrHint =>
      'もう一方のスマートフォンで Trayzero → デバイス同期 を開き、「QR コードをスキャン」をタップしてください。デバイスを同期するときは、こちらで Trayzero を開いたままにしてください。';

  @override
  String get syncLanMacQrHint =>
      'もう一方のデバイスで Trayzero → デバイス同期 を開き、「QR コードをスキャン」または「Mac に接続」をタップしてください。Android ではカメラでもスキャンできます。';

  @override
  String get syncLanPhoneHostUnavailable =>
      'このスマートフォンで Wi-Fi 同期を開始できませんでした。Wi-Fi に接続し、アプリの設定で Trayzero にローカルネットワークの使用を許可してください。';

  @override
  String get syncLanPhoneHostStatus =>
      'デバイスを同期するときは、このスマートフォンで Trayzero を開いたままにしてください。';

  @override
  String get syncLanOtherPhone => 'ペアリングコードを表示しているスマートフォン';

  @override
  String get syncLanPhoneRemoveHelp =>
      'このデバイスは、このスマートフォンを通じた同期をやめます。すでにあるリストはそのまま残ります。';

  @override
  String get syncLanNearbyPairAgainHelp =>
      'リストはこのデバイスに残ります。設定画面を開いて、同期したいデバイスの新しいコードをスキャンしてください。';

  @override
  String get syncLanNearbyStopHostingHelp =>
      'ほかのデバイスは、このデバイスを通じた同期をやめます。各デバイスのリストはそのまま残ります。';

  @override
  String get syncLanNearbyReconnectFailed =>
      '最初にペアリングしたデバイスで新しいペアリングコードを表示し、両方のデバイスが同じ Wi-Fi にあるか確認してください。';

  @override
  String get assistantsLimitsHeading => 'すべてのアプリの制限';

  @override
  String get assistantsHiddenAreas => '非表示の領域';

  @override
  String get assistantsHiddenAreasNone => 'なし。AI アプリはすべての領域を見られます。';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return 'AI アプリに非表示：$areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => '領域はまだありません。';

  @override
  String get assistantsHiddenAreasBody =>
      'ここでチェックした領域の内容は、項目、プロジェクト、メモ、資料のどれも AI アプリから見えません。領域のない項目とプロジェクトは見えるままです。';

  @override
  String assistantsHiddenAreaLost(String area) {
    return '非表示の領域「$area」が削除または置き換えられたため、その内容には領域がなくなっている可能性があります。非公開に保つため、自身の領域を持たないものは AI アプリに表示されません。';
  }

  @override
  String get assistantsHiddenAreaLostShow => '領域のないものを表示';

  @override
  String get assistantsHiddenAreaDelete =>
      'この領域は AI アプリに非表示です。削除すると、「AIアシスタント」で変更するまで、自身の領域を持たないものは AI アプリに表示されません。';

  @override
  String get assistantsAskFirst => '変更の前に確認';

  @override
  String get assistantsAskFirstOn => '変更が行われる前にあなたが確認します。';

  @override
  String assistantsAskFirstSome(String apps) {
    return '変更が行われる前にあなたが確認します。ただし $apps を除きます。';
  }

  @override
  String get assistantsAskFirstOff => '変更はすぐに行われます。「最近のアクティビティ」で元に戻せます。';

  @override
  String get assistantsAskFirstNoApps =>
      '変更が行われる前にあなたが確認します。今、項目を変更できる接続済みアプリはありません。';

  @override
  String assistantsAskFirstApp(String app) {
    return '$app の変更の前に確認';
  }

  @override
  String get assistantsAskOffTitle => '確認せずに変更しますか？';

  @override
  String assistantsAskOffTitleApp(String app) {
    return '$app が確認なしで変更することを許可しますか？';
  }

  @override
  String get assistantsAskOffBody =>
      '事前にあなたが見ることなく、項目の変更とプロジェクトの追加がすぐに行われます。アシスタントが間違えたり、読んだテキストに隠された指示に従ったりしても、気づくのは後になります。すべて「最近のアクティビティ」に記録され、30 日間は元に戻せます。AI アプリが何かを削除することは引き続きできません。後から接続するアプリは、先に確認します。';

  @override
  String get assistantsAskOffConfirm => '確認しない';

  @override
  String assistantsDontAskAgain(String app) {
    return '$app については今後確認しない';
  }

  @override
  String get assistantsDontAskAgainBody =>
      '今後このアプリの変更は、事前にあなたが見ることなくすぐに行われます。「最近のアクティビティ」で元に戻せ、「AIアシスタント」で確認を再びオンにできます。';

  @override
  String get assistantsIncludeNotes => 'メモを含める';

  @override
  String get assistantsIncludeNotesOn =>
      'AI アプリはメモとプロジェクトの成果、添付ファイル名を読み取り、検索できます。';

  @override
  String get assistantsIncludeNotesOff =>
      'AI アプリにはタイトル、日付、状況、プロジェクトが渡されますが、メモ、プロジェクトの成果、添付ファイル名は渡されません。';

  @override
  String assistantsApproveHidden(String areas) {
    return '次の非表示の領域は見えません：$areas';
  }

  @override
  String get assistantsApproveNoneHidden =>
      '非表示の領域はありません。設定の「AIアシスタント」で非表示にできます。';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app が $count 件の変更を行いました。',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => '最近のアクティビティ';

  @override
  String get assistantsActivityBody =>
      'AI アプリが読んだものと変更したもの。このコンピュータにだけ 30 日間保存されます。';

  @override
  String get assistantsActivityEmpty => 'まだ何もありません。';

  @override
  String get assistantsActivityAll => 'すべてのアクティビティを表示';

  @override
  String get assistantsActivityClear => 'アクティビティを消去';

  @override
  String get assistantsActivityClearTitle => 'アクティビティを消去しますか？';

  @override
  String get assistantsActivityClearBody =>
      'リストが空になります。項目はそのまま残り、AI アプリによる変更はここから元に戻せなくなります。';

  @override
  String assistantsActivityRead(String list) {
    return '読み取り：$list';
  }

  @override
  String get assistantsActivityReviewSummary => 'レビューの概要';

  @override
  String assistantsActivitySearch(String query) {
    return '「$query」を検索';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の検索',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の項目',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のプロジェクト',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return '「$title」を収集';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を収集',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return '「$title」を変更';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を変更',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return 'プロジェクト「$title」を追加';
  }

  @override
  String assistantsActivityWanted(String title) {
    return '「$title」の変更を要求';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の変更を要求',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return 'プロジェクト「$title」の追加を要求';
  }

  @override
  String get assistantsActivityDeclined => 'あなたが拒否';

  @override
  String get assistantsActivityTimedOut => '時間内に応答がなく、変更なし';

  @override
  String get assistantsActivityWithdrawn => '応答の前に取り下げられ、変更なし';

  @override
  String get assistantsActivityNotApplied => '適用できませんでした';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return '$total 件中 $applied 件を適用';
  }

  @override
  String get assistantsActivityUndone => '元に戻しました';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '一部を元に戻しました：その後編集された $count 件はそのまま',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return '元に戻す：$what';
  }

  @override
  String get assistantsActivityCantUndo => 'これはもう元に戻せません。';

  @override
  String get projectsFindHint => 'プロジェクトを検索';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '次 $count 件',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => '最近使ったもの';

  @override
  String projectPickerCreateNamed(String name) {
    return 'プロジェクト「$name」を作成';
  }

  @override
  String get projectPickerNotActive => '進行中でないもの';

  @override
  String get projectPickerNotActiveHint => '項目を移動するには、プロジェクトを進行中にしてください。';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ほか $count 件、$start〜$end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件 · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => 'カレンダーで開く';

  @override
  String dayLineNotDone(String time) {
    return '$time · 未完了';
  }

  @override
  String get doDueGroupTitle => '期限';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件遅れ',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日遅れ',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return '$dateから未実施';
  }

  @override
  String get dueSinceYesterday => '昨日から';

  @override
  String dueSinceTime(String time) {
    return '$time から';
  }

  @override
  String get doPinnedNow => '進行中';

  @override
  String doPinnedNowUntil(String time) {
    return '進行中、$time まで';
  }

  @override
  String doPinnedNextIn(String duration) {
    return '$duration 後';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'アクション $count 件',
      zero: 'アクションなし',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '期限 $count 件',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => 'アップデートを自動で確認';

  @override
  String get updatesAutomaticSubtitle =>
      '1日に1回、Trayzero が trayzero.app に最新バージョンを問い合わせます。あなたやリストに関する情報は送信されません。';

  @override
  String get updatesCheckNow => 'アップデートを確認';

  @override
  String get updatesChecking => '確認中…';

  @override
  String get updatesUpToDate => '最新の状態です';

  @override
  String get updatesCheckFailed => 'アップデートを確認できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String updateAvailableTitle(String version) {
    return 'Trayzero $version が利用可能です';
  }

  @override
  String get updateAvailableBody => '新しいバージョンをダウンロードし、開いてインストールしてください。';

  @override
  String get updateCriticalBody => 'このアップデートは重要な問題を修正します。早めにインストールしてください。';

  @override
  String get updateDownload => 'ダウンロード';

  @override
  String get updateSkipVersion => 'このバージョンをスキップ';

  @override
  String get updateLater => '後で';

  @override
  String get updateReleaseNotes => 'リリースノート';

  @override
  String get filterContextAll => 'すべて';

  @override
  String get filterClearContext => '状況の絞り込みを解除';

  @override
  String get filterArea => '領域';

  @override
  String get filterAreaAll => 'すべて';

  @override
  String filterShownOfTotal(int shown, int total) {
    return '$total 件中 $shown 件を表示';
  }

  @override
  String get filterAddedBy => '追加した人';

  @override
  String filterAddedByValue(String who) {
    return '追加した人: $who';
  }

  @override
  String get filterAddedByAnyone => 'すべて';

  @override
  String get filterAddedByMe => '自分';

  @override
  String get filterAddedByAssistants => 'アシスタント';

  @override
  String get filterShowAll => 'すべて表示';

  @override
  String get filterNothingAddedByYou => '自分で追加したものはありません';

  @override
  String get inboxSelectThese => 'これらを選択';

  @override
  String engageUpcomingStarts(String date) {
    return '$date から';
  }

  @override
  String get itemRowNoEstimate => '所要時間の見積もりなし';

  @override
  String get projectsSortTooltip => 'プロジェクトを並べ替え';

  @override
  String projectsSortButton(String order) {
    return '並べ替え: $order';
  }

  @override
  String get projectsSortName => '名前';

  @override
  String get projectsSortRecent => '最近の変更';

  @override
  String get checklistTitle => 'チェックリスト';

  @override
  String checklistProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get checklistAdd => 'チェックリストを追加';

  @override
  String get checklistAddItem => '項目を追加';

  @override
  String get checklistNewItem => '新しい項目';

  @override
  String get checklistRemoveItem => '項目を削除';

  @override
  String get checklistItemRemoved => '項目を削除しました。';

  @override
  String get checklistUntickAll => 'すべてのチェックを外す';

  @override
  String get checklistDelete => 'チェックリストを削除';

  @override
  String get checklistDeleted => 'チェックリストを削除しました。';

  @override
  String get checklistTurnIntoProject => 'プロジェクトに変換';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアクションがあるプロジェクトに変換しました。',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count行をチェックリストに変換',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone => 'メモからチェックリストに移しました。';

  @override
  String get checklistAllTicked => 'すべてチェック済みです。';

  @override
  String get checklistShow => 'チェックリストを表示';

  @override
  String get checklistHide => 'チェックリストを隠す';
}
