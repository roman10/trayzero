// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get assistantsPlanPhase => '当前阶段';

  @override
  String get assistantsPlanLeaving => '移出下一步行动';

  @override
  String get assistantsPlanEntering => '加入下一步行动';

  @override
  String get assistantsPlanEnd => '末尾';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get add => '添加';

  @override
  String get ok => '确定';

  @override
  String get next => '下一步';

  @override
  String get back => '返回';

  @override
  String get skip => '跳过';

  @override
  String get done => '完成';

  @override
  String get undo => '撤销';

  @override
  String get retry => '重试';

  @override
  String get settings => '设置';

  @override
  String get enable => '启用';

  @override
  String get none => '无';

  @override
  String get notSet => '未设置';

  @override
  String get search => '搜索';

  @override
  String get select => '选择';

  @override
  String get selectItemsHint => '点按要更改的项目';

  @override
  String get selectAll => '全选';

  @override
  String get selectNone => '取消全选';

  @override
  String get inbox => '收件箱';

  @override
  String get projects => '项目';

  @override
  String get review => '回顾';

  @override
  String get more => '更多';

  @override
  String get navInbox => '收件箱';

  @override
  String get navDo => '执行';

  @override
  String get navProjects => '项目';

  @override
  String get navReview => '回顾';

  @override
  String get navMore => '更多';

  @override
  String get capture => '收集';

  @override
  String get clarify => '厘清';

  @override
  String get organize => '整理';

  @override
  String get reflect => '回顾';

  @override
  String get engage => '执行';

  @override
  String get nextAction => '下一步行动';

  @override
  String get waitingFor => '等待中';

  @override
  String get someday => '将来';

  @override
  String get somedayMaybe => '将来 / 也许';

  @override
  String get reference => '参考资料';

  @override
  String get calendar => '日历';

  @override
  String get project => '项目';

  @override
  String get completed => '已完成';

  @override
  String get scheduled => '已排期';

  @override
  String get needsClarifying => '待厘清';

  @override
  String get howGtdWorks => 'GTD 怎么运作';

  @override
  String get whatIsGtd => '什么是 GTD？';

  @override
  String get onboardingPage1Title => '把它从脑袋里清出来';

  @override
  String get onboardingPage1Body =>
      '任何让你分心的事情——一件任务、一个点子、一份担忧——都先放进收件箱。目的是腾空脑袋，不是急着整理。';

  @override
  String get onboardingPage2Title => '一次厘清一件事';

  @override
  String get onboardingPage2Body =>
      '处理流程会带你按 GTD 决策树逐项厘清：可执行吗？两分钟内能搞定？要委派？是项目？还是下一步行动？';

  @override
  String get onboardingPage3Title => '有时间就去执行';

  @override
  String get onboardingPage3Body => '「执行」标签会按情境、精力和可用时间筛选下一步行动，让你随时知道现在可以做什么。';

  @override
  String get onboardingPage4Title => '回顾让系统值得信赖';

  @override
  String get onboardingPage4Body => '每周回顾让系统保持诚实。每周一次，过一遍所有清单，清空收件箱，预览未来。';

  @override
  String get onboardingSeedTitle => '准备就绪';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return '默认情境（@phone、@computer、@errands、@home、@office、@anywhere、@waiting）已经为你预置好。可以在「$more → $contexts」里增加或修改。';
  }

  @override
  String get onboardingSeedSampleLabel => '添加示例项目';

  @override
  String get onboardingSeedSampleSubtitle => '添加一个入门项目和几个事项，让 App 不至于一片空白。';

  @override
  String get projectSectionActive => '进行中';

  @override
  String get projectSectionUnfiled => '未归类';

  @override
  String get projectSectionOnHold => '搁置';

  @override
  String get projectSectionDropped => '已放弃';

  @override
  String get sampleProjectTitle => '充分利用 GTD';

  @override
  String get sampleProjectOutcome => '每天把收件箱处理到零，并在每周五进行每周回顾。';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return '在「$more」中阅读「$guide」';
  }

  @override
  String get sampleItemEmptyEmail => '把我的邮件收件箱清空到这里';

  @override
  String get sampleItemScheduleReview => '安排每周五重复的每周回顾';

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
  String get onboardingFinish => '开始吧';

  @override
  String get inboxEmptyTitle => '收件箱清零';

  @override
  String get inboxEmptyMessage => '没有需要厘清的事项。点「收集」把脑子里的事情全倒出来——稍后再处理。';

  @override
  String get inboxEmptyMessageDesktop => '没有需要厘清的事项。点击「收集」把脑子里的事情全倒出来——稍后再处理。';

  @override
  String get inboxEmptyAction => '去收集一些';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项待厘清',
      one: '$count 项待厘清',
      zero: '没有待厘清的事项',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => '编辑全部详情';

  @override
  String get processInbox => '处理收件箱';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '删除 $count 项？',
      one: '删除 $count 项？',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody => '这会永久删除事项及其附件，无法撤销。';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除 $count 项。',
      one: '已删除 $count 项。',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已完成 $count 项。',
      one: '已完成 $count 项。',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已归入项目 $count 项。',
      one: '已归入项目 $count 项。',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 项关联到项目，仍留在收件箱待厘清。',
      one: '已将 $count 项关联到项目，仍留在收件箱待厘清。',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 项移至$destination。',
      one: '已将 $count 项移至$destination。',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return '已选 $count 项';
  }

  @override
  String captureShowProjects(int count) {
    return '查看全部 $count 个项目';
  }

  @override
  String get captureTitle => '清空大脑';

  @override
  String get captureHint => '你在想什么？';

  @override
  String get captureToInbox => '收集到收件箱';

  @override
  String get captureNotesHint => '备注（可选）';

  @override
  String get captureEmptyError => '请输入要收集的内容';

  @override
  String get captureSubmit => '加入收件箱';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将 $count 项加入收件箱',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项，每行一项',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => '保留为一项';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '按逗号拆分为 $count 项？',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => '拆分';

  @override
  String get captureNotesEachItem => '备注会添加到每一项';

  @override
  String get dictate => '语音输入';

  @override
  String get stopDictation => '停止语音输入';

  @override
  String get dictationUnavailable => '语音输入暂不可用。你仍然可以输入要收集的内容。';

  @override
  String get processTitle => '处理收件箱';

  @override
  String get processCompleteTitle => '收件箱清零！';

  @override
  String get processCompleteNoItems => '没有需要厘清的事项。';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return '你归档了 $filed 项，2 分钟内顺手做掉 $doneNow 项，扔掉 $trashed 项。干得漂亮。';
  }

  @override
  String processStepCounter(int step, int total) {
    return '第 $step 步 / 共 $total 步';
  }

  @override
  String processItemsRemaining(int count) {
    return '剩 $count 项';
  }

  @override
  String get previousStepTooltip => '上一步';

  @override
  String get skipItemTooltip => '跳过';

  @override
  String get actionableQuestion => '需要采取行动吗？';

  @override
  String get actionableYes => '需要——有事要做';

  @override
  String get thirdTab => '第三个标签页';

  @override
  String get referenceInReview => '可从「回顾」打开参考资料。';

  @override
  String get projectsInMore => '可从「更多」打开项目。';

  @override
  String get referenceRename => '重命名分组';

  @override
  String get referenceRemove => '移除分组';

  @override
  String referenceRemoveTitle(String name) {
    return '移除“$name”？';
  }

  @override
  String referenceRemoveBody(int count) {
    return '将返回未分组的参考资料：$count 条。';
  }

  @override
  String get referenceNameTaken => '已有同名分组。';

  @override
  String get referenceFindSection => '查找分组';

  @override
  String get referenceSearchHint => '搜索分组、事项和备注';

  @override
  String referenceCreateNamed(String name) {
    return '创建“$name”';
  }

  @override
  String get referenceNewSectionAction => '新建分组…';

  @override
  String get actionableReference => '不需要——留作参考';

  @override
  String get actionableSomeday => '不需要——将来 / 也许';

  @override
  String get actionableTrash => '丢弃';

  @override
  String get twoMinQuestion => '可以在 2 分钟内完成吗？';

  @override
  String get twoMinYes => '能——我现在就做';

  @override
  String get delegateQuestion => '可以让别人去做吗？';

  @override
  String get waitingOnPromptTitle => '在等谁？';

  @override
  String get waitingOnPromptHint => '人名或系统';

  @override
  String get recurrencePrompt => '重复？';

  @override
  String get recurrenceOff => '不重复';

  @override
  String get capturedLabel => '已收集';

  @override
  String get processEditCaptured => '编辑标题和备注';

  @override
  String get clarifyNotActionable => '无需行动';

  @override
  String get clarifyActionableLadder => '需要行动：第一个回答“是”的问题';

  @override
  String get clarifyMultiStepQuestion => '需要多个步骤吗？';

  @override
  String get clarifyDayQuestion => '需要在特定日期做吗？';

  @override
  String get clarifyDoItNow => '现在就做';

  @override
  String get clarifyKeepAsReference => '留作参考';

  @override
  String get clarifyFileWaiting => '移到等待中';

  @override
  String clarifyCapturedOn(String date) {
    return '收集于 $date';
  }

  @override
  String get clarifyMoveHint => '跳到其他事项';

  @override
  String get listKeysMoveHint => '移动';

  @override
  String get showKeyHints => '显示按键提示';

  @override
  String get hideKeyHints => '隐藏按键提示';

  @override
  String get keySpace => '空格';

  @override
  String get engageTitle => '现在去做';

  @override
  String engageUpcomingCount(int count) {
    return '$count 个待开始的行动';
  }

  @override
  String engageNextAvailable(String date) {
    return '下一项行动可于$date开始。';
  }

  @override
  String get engageViewUpcoming => '查看待开始的行动';

  @override
  String get engageUpcomingTitle => '待开始的行动';

  @override
  String get engageEmptyTitle => '还没有下一步行动';

  @override
  String get engageEmptyMessage => '先收集一些事项或处理收件箱，下一步行动清单就会建立起来。';

  @override
  String get engageInlineEmpty => '暂无下一步行动 — 先收集一些事项或处理收件箱。';

  @override
  String get engageOpenInbox => '打开收件箱';

  @override
  String get engageNoMatchTitle => '没有匹配项';

  @override
  String get hardLandscape => '日历';

  @override
  String get hardLandscapeSubtitle => '今日到期及逾期';

  @override
  String get filterAllContexts => '全部情境';

  @override
  String get filterNoContext => '无情境';

  @override
  String get filterAnyTime => '任意时长';

  @override
  String get filterUnder5m => '< 5 分钟';

  @override
  String get filterUnder15m => '< 15 分钟';

  @override
  String get filterUnder30m => '< 30 分钟';

  @override
  String get filterUnder1h => '< 1 小时';

  @override
  String get filterAnyEnergy => '任意精力';

  @override
  String get filterTime => '时间';

  @override
  String get filterTimeAny => '不限';

  @override
  String get filterEnergyAny => '不限';

  @override
  String get dayLineLabel => '今日日历';

  @override
  String dayLineFitButton(String duration, String title) {
    return '距离$title还有$duration。显示用时合适的事项';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '距离$title还有$duration';
  }

  @override
  String dayLineFitActive(String duration) {
    return '正在显示 $duration 内可完成的事项';
  }

  @override
  String dayLineNow(String time) {
    return '现在 $time';
  }

  @override
  String get energyLow => '低';

  @override
  String get energyMedium => '中';

  @override
  String get energyHigh => '高';

  @override
  String get projectsTitle => '项目';

  @override
  String get newProject => '新建项目';

  @override
  String get organizeLooseActionsTooltip => '整理散落的行动';

  @override
  String get projectsEmptyTitle => '还没有项目';

  @override
  String get projectsEmptyMessage =>
      '项目是任何需要多步才能达成的成果。创建项目把相关的下一步行动归到一起，朝着明确的结果稳步推进。';

  @override
  String get projectMissingNextAction => '未定义下一步行动';

  @override
  String get organizeActionsTitle => '整理行动';

  @override
  String get organizeEmptyTitle => '没有散落的行动';

  @override
  String get organizeEmptyMessage => '每个下一步行动都已归属到项目。新的未归属行动会出现在这里等待整理。';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将 $count 项归入项目',
      one: '将 $count 项归入项目',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => '添加下一步行动';

  @override
  String get addNextActionHint => '例如：把时间表邮件发给小李';

  @override
  String projectActionAdded(String title) {
    return '已添加：$title';
  }

  @override
  String get addExistingActions => '加入已有的行动';

  @override
  String get noUnassignedActionsMessage => '没有可加入的未归属行动。';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '添加 $count 项',
      one: '添加 $count 项',
    );
    return '$_temp0';
  }

  @override
  String get editProject => '编辑项目';

  @override
  String get projectName => '项目名称';

  @override
  String get projectNameHint => '例如：上线新官网';

  @override
  String get projectNameRequired => '请输入项目名称';

  @override
  String get areaOfFocusOptional => '职责范围（可选）';

  @override
  String get projectDefaultContext => '新行动的默认情境';

  @override
  String get unfiledOption => '— 未归类 —';

  @override
  String get dueDate => '截止日期';

  @override
  String get deleteProjectConfirmTitle => '删除项目？';

  @override
  String get deleteProjectWarning => '归属到此项目的事项会变成游离状态，但不会被删除。';

  @override
  String get addActionFab => '添加行动';

  @override
  String get projectOutcomeHint => '「完成」是什么样子？';

  @override
  String get outcomeSection => '成果';

  @override
  String get nextActionsSection => '下一步行动';

  @override
  String get noNextActionsMessage => '还没有下一步行动。';

  @override
  String get statusTooltip => '状态';

  @override
  String get reviewTitle => '回顾';

  @override
  String get weeklyReviewCardTitle => '每周回顾';

  @override
  String get weeklyReviewCardSubtitle => '过一遍收件箱、清单和项目。让系统始终值得信赖的仪式。';

  @override
  String get calendarEmpty => '没有与特定日期挂钩的事项。';

  @override
  String get waitingForEmpty => '没有委派出去的事项。';

  @override
  String get somedayEmpty => '没有「将来 / 也许」的事项。';

  @override
  String get referenceEmpty => '还没有参考资料';

  @override
  String get referenceEmptyMessage => '将收集箱中的条目厘清为参考资料，即可保存在这里，也可以放入分区。';

  @override
  String get completedThisWeek => '本周已完成';

  @override
  String get completedThisWeekEmpty => '本周还没有完成任何事项。';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项',
      one: '$count 项',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => '需要重新决定';

  @override
  String get calendarTodayAndUpcoming => '今天及之后';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项已逾期',
      one: '$count 项已逾期',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => '腾空脑袋';

  @override
  String get reviewStep1Body => '把所有让你分心的事情都收集到收件箱里，系统才值得信赖。';

  @override
  String get reviewStep2Title => '把收件箱处理到零';

  @override
  String get reviewStep2Body => '按决策树厘清每一条收集到的事项，直到收件箱清空。';

  @override
  String get reviewStep3Title => '回顾下一步行动清单';

  @override
  String get reviewStep3Body => '把每条行动都过一遍。做完了？标记完成。过时了？修改或删除。仍是下一步？保留。';

  @override
  String get reviewStep4Title => '回顾等待清单';

  @override
  String get reviewStep4Body => '对方有回应了吗？要不要催一下？更新或移除。';

  @override
  String get reviewStep5Title => '回顾每一个项目';

  @override
  String get reviewStep5Body =>
      '回顾每个项目的预期成果。为停滞的项目添加下一步行动、暂停项目，或标记为完成。等待中的事项和已安排的工作也算作进展。';

  @override
  String get reviewStep6Title => '回顾与展望';

  @override
  String get reviewStep6Body => '上周的日历事项有需要跟进的吗？接下来两周有什么现在可以提前准备的吗？';

  @override
  String get reviewStep7Title => '回顾「将来 / 也许」';

  @override
  String get reviewStep7Body => '里面有哪些值得现在投入？把它们升级成项目或下一步行动。';

  @override
  String reviewStepCounter(int step, int total) {
    return '第 $step 步 / 共 $total 步';
  }

  @override
  String reviewNextStep(String step) {
    return '下一步：$step';
  }

  @override
  String get finishReview => '完成回顾';

  @override
  String get reviewCompleteSnackbar => '每周回顾已完成';

  @override
  String get searchHint => '搜索事项、备注';

  @override
  String get commandPaletteTitle => '搜索和命令';

  @override
  String get commandPaletteHint => '搜索事项，或输入命令';

  @override
  String get commandPaletteGoTo => '前往';

  @override
  String get commandPaletteActions => '操作';

  @override
  String get commandPaletteItems => '事项';

  @override
  String get commandPaletteShowAllInSearch => '在搜索中查看全部';

  @override
  String get commandPaletteStartReview => '开始每周回顾';

  @override
  String get commandPaletteSelectedItem => '所选事项';

  @override
  String get commandPaletteSetDueDate => '设置截止日期';

  @override
  String get searchMinChars => '至少输入两个字符';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get clearSearch => '清除搜索';

  @override
  String searchNoResults(String query) {
    return '没有匹配「$query」的结果';
  }

  @override
  String get searchNoMatchTitle => '没有匹配项';

  @override
  String get searchNoMatchMessage => '当前筛选条件下没有结果。试着放宽筛选或清除筛选。';

  @override
  String get filterAllProjects => '全部项目';

  @override
  String get filterCompleted => '已完成';

  @override
  String get statusInbox => '收件箱';

  @override
  String get statusNext => '下一步';

  @override
  String get statusWaiting => '等待中';

  @override
  String get statusSomeday => '将来';

  @override
  String get statusReference => '参考资料';

  @override
  String get appearanceSection => '外观';

  @override
  String get themeLabel => '主题';

  @override
  String get themeFollowSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get hapticFeedback => '触感反馈';

  @override
  String get homeScreenWidgetsSection => '主屏幕小组件';

  @override
  String get widgetAuto => '自动';

  @override
  String get widgetBackground => '背景';

  @override
  String get widgetOpacity => '背景不透明度';

  @override
  String get widgetForeground => '文字和图标';

  @override
  String get widgetTransparent => '透明';

  @override
  String get widgetSolid => '不透明';

  @override
  String get widgetResetColors => '重置颜色';

  @override
  String get widgetContrastOverride => '不透明度达到 75% 时，文字和图标会自动调整颜色，以便与背景形成对比。';

  @override
  String get widgetContrastHint => '请根据壁纸选择对比鲜明的浅色或深色文字。';

  @override
  String get widgetClockLabel => '显示时间和日期';

  @override
  String get widgetTextLabel => '小组件文字';

  @override
  String get widgetTextStandard => '标准';

  @override
  String get widgetTextCompact => '紧凑';

  @override
  String get widgetTextDescription => '紧凑模式可显示更多任务。小组件仍会跟随手机的文字大小。';

  @override
  String get languageLabel => '语言';

  @override
  String get languageFollowSystem => '跟随系统';

  @override
  String get firstWeekdayLabel => '每周的第一天';

  @override
  String get firstWeekdaySystem => '自动';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day（根据设备地区）';
  }

  @override
  String get contextsLabel => '情境';

  @override
  String get areasOfFocusLabel => '职责范围';

  @override
  String get sidebarActiveProjects => '进行中的项目';

  @override
  String get widenSidebar => '加宽侧边栏';

  @override
  String get narrowSidebar => '缩窄侧边栏';

  @override
  String get sidebarWidth => '侧边栏宽度';

  @override
  String get calendarSyncLabel => '日历同步';

  @override
  String get remindersSection => '提醒';

  @override
  String get weeklyReviewNudge => '每周回顾提醒';

  @override
  String get weeklyReviewNudgeDescription => '每周五下午 4 点轻轻提醒一下。';

  @override
  String get remindBeforeDue => '在到期前提醒我';

  @override
  String get remindBeforeDueOff => '关闭 · 仅在到期时提醒';

  @override
  String get deferSurfaceLabel => '未设时间的事项提醒时间';

  @override
  String get deferSurfaceDescription => '适用于开始日期、截止日期和全天事项';

  @override
  String get checkingNotificationStatus => '正在检查通知状态…';

  @override
  String exportBackupError(String error) {
    return '导出失败：$error';
  }

  @override
  String get weeklyBackupReminder => '每周备份提醒';

  @override
  String get weeklyBackupReminderDescription => '每周日早上提醒我导出并保存备份。';

  @override
  String notificationDueTitle(String title) {
    return '截止：$title';
  }

  @override
  String notificationSoonTitle(String title) {
    return '即将截止：$title';
  }

  @override
  String notificationReadyTitle(String title) {
    return '可以开始：$title';
  }

  @override
  String get notificationReadyBody => '延迟的事项现在可以处理了。';

  @override
  String get notificationWeeklyReviewTitle => '每周回顾时间到了';

  @override
  String get notificationWeeklyReviewBody => '过一遍收件箱、清单和项目，让你的系统保持可靠。';

  @override
  String get notificationBackupTitle => '备份你的 Trayzero 数据';

  @override
  String notificationBackupBody(String more, String backup) {
    return '打开$more → $backup，把副本保存到这台设备以外的地方。';
  }

  @override
  String get notificationActionSnooze => '1 天后提醒';

  @override
  String get notificationActionSnooze10Minutes => '10 分钟后提醒';

  @override
  String get notificationActionSnooze1Hour => '1 小时后提醒';

  @override
  String get notificationActionSnoozeTomorrow => '明天提醒';

  @override
  String get notificationActionDoneShort => '完成';

  @override
  String get notificationActionSnooze10MinutesShort => '10 分钟后';

  @override
  String get notificationActionSnooze1HourShort => '1 小时后';

  @override
  String get notificationActionSnoozeTomorrowShort => '明天';

  @override
  String get snoozeRemindsAgain => '再次提醒';

  @override
  String get snoozeCancel => '取消再次提醒';

  @override
  String get notificationActionDone => '标记为完成';

  @override
  String get notificationActionMoveToNextActions => '移到下一步行动';

  @override
  String get notificationActionStartReview => '开始回顾';

  @override
  String get notificationActionBackUpNow => '立即备份';

  @override
  String get notificationChannelName => '提醒';

  @override
  String get notificationChannelDescription => 'Trayzero 的任务和回顾提醒';

  @override
  String get importConfirmTitle => '导入这份备份？';

  @override
  String importConfirmBody(String sections) {
    return '这将新增或更新 $sections。\n\n相同 id 的现有条目会被备份中的版本覆盖，无法撤销。';
  }

  @override
  String get importButton => '导入';

  @override
  String get importFromPasteTitle => '粘贴备份 JSON';

  @override
  String get importFromPasteDescription => '也可以直接粘贴备份文本。';

  @override
  String get pasteBackupHint => '粘贴备份 JSON…';

  @override
  String get crashReports => '发送崩溃报告';

  @override
  String get crashReportsDescription =>
      '通过 Sentry 发送匿名的崩溃与错误报告。不收集任何个人数据。默认关闭。';

  @override
  String get crashReportsEnabled => '崩溃报告将在下次启动时发送';

  @override
  String get crashReportsDisabled => '已关闭崩溃报告';

  @override
  String get showOnboardingAgain => '重新查看引导';

  @override
  String get versionLabel => '版本';

  @override
  String get settingsFooter =>
      '本地优先。你的数据存储在这台设备上。灵感来自 David Allen 的《搞定》（GTD）方法论。';

  @override
  String get editTitle => '编辑';

  @override
  String get saveError => '无法保存更改，请重试。';

  @override
  String get savedIndicator => '已保存';

  @override
  String get inspectorSaving => '正在保存…';

  @override
  String get inspectorNotSaved => '未保存';

  @override
  String get titleLabel => '标题';

  @override
  String get titleRequired => '请输入标题';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return '标题不能为空。离开后将保留“$title”。';
  }

  @override
  String get notesLabel => '备注';

  @override
  String get statusSection => '状态';

  @override
  String get contextSection => '情境';

  @override
  String get energySection => '精力';

  @override
  String get timeEstimateSection => '预估耗时';

  @override
  String get waitingOnSection => '等待对象';

  @override
  String get waitingOnHint => '你在等谁或等什么？';

  @override
  String get projectSection => '项目';

  @override
  String get datesSection => '日期';

  @override
  String get dueLabel => '截止';

  @override
  String get dueByLabel => '完成期限';

  @override
  String dueByDate(String date) {
    return '须在 $date 前完成';
  }

  @override
  String get deadlineBeforeStart => '截止日期不能早于开始日期。';

  @override
  String get deferUntilLabel => '延迟到';

  @override
  String get repeatSection => '重复';

  @override
  String get recurrenceNeedsDeferHint => '在上方添加「延迟到」日期才能启用重复——重复机制是把这个日期往后顺延。';

  @override
  String get recurrenceNeedsDueDateHint =>
      '在上方添加截止或延迟日期才能启用重复——重复机制是把这个日期往后顺延。';

  @override
  String get recurrenceExplanation => '完成这一项后，下一个实例会按顺延后的日期出现。';

  @override
  String get recurrenceNoDateNextActionError =>
      '这一项设置了重复，但没有「延迟到」日期，完成后不会生成下一次。请在上方添加延迟日期，或把重复设为关闭。';

  @override
  String get recurrenceNoDateError =>
      '这一项设置了重复，但没有截止或延迟日期，完成后不会生成下一次。请在上方添加日期，或把重复设为关闭。';

  @override
  String get attachmentsSection => '附件';

  @override
  String get markComplete => '标记完成';

  @override
  String get inspectorMove => '移动…';

  @override
  String get moreDetails => '更多详情';

  @override
  String get reopen => '重新打开';

  @override
  String get deleteItemConfirmTitle => '删除该事项？';

  @override
  String get deleteItemConfirmBody => '此操作无法撤销。';

  @override
  String get completeError => '无法完成此事项。';

  @override
  String get reopenError => '无法重新打开此事项。';

  @override
  String get remindersBlockedWarning => '系统设置中已屏蔽通知——这条不会提醒你。';

  @override
  String get remindersOffWarning => '提醒已关闭——这条不会提醒你。';

  @override
  String get preciseReminderOffWarning => '精确提醒时间已关闭——短时提醒可能延迟。';

  @override
  String get allowExactAlarms => '允许精确闹钟';

  @override
  String get noContextsAvailable => '还没有情境——可以在「设置」里添加。';

  @override
  String get noActiveProjects => '还没有进行中的项目。';

  @override
  String get attachmentPhoto => '照片';

  @override
  String get attachmentCamera => '相机';

  @override
  String get attachmentVoiceMemo => '语音备忘';

  @override
  String get attachmentStop => '停止';

  @override
  String get remove => '移除';

  @override
  String get imageViewerClose => '关闭';

  @override
  String imageViewerCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String attachmentPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张照片',
    );
    return '$_temp0';
  }

  @override
  String attachmentAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条语音备忘',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => '关注领域';

  @override
  String get useProjectArea => '使用项目的领域';

  @override
  String projectAreaName(String name) {
    return '$name（继承自项目）';
  }

  @override
  String get filterNoArea => '无领域';

  @override
  String get filterAllAreas => '所有领域';

  @override
  String get areasUsage => '在任务和项目详情中设置领域。在下一步行动中使用领域筛选器切换。';

  @override
  String get areasTitle => '职责范围';

  @override
  String get newArea => '新建范围';

  @override
  String get renameArea => '重命名范围';

  @override
  String get areasEmptyMessage => '创建家庭、学习或个人等领域，对任务和项目进行分组。';

  @override
  String get areaNameHint => '例如：健康、事业、家庭';

  @override
  String deleteAreaConfirmTitle(String name) {
    return '删除「$name」？';
  }

  @override
  String get deleteAreaWarning => '任务和项目会保留，与此领域的关联将被清除。';

  @override
  String get contextsTitle => '情境';

  @override
  String get newContext => '新建情境';

  @override
  String get editContext => '编辑情境';

  @override
  String get contextsEmptyMessage =>
      '还没有情境。情境用来标记行动要在哪里或借助什么完成（@phone、@home、@errands）。';

  @override
  String get nameLabel => '名称';

  @override
  String get iconLabel => '图标';

  @override
  String get colorLabel => '颜色';

  @override
  String deleteContextConfirmTitle(String name) {
    return '删除 $name？';
  }

  @override
  String get deleteContextWarning => '使用此情境的事项会失去该情境。';

  @override
  String get contextNameTaken => '已有同名情境。';

  @override
  String get calendarSyncTitle => '日历同步';

  @override
  String get calendarSyncIntro =>
      '把带截止日期的事项同步到系统日历，并把标记「#gtd」的日历事件拉回 Trayzero 收件箱。';

  @override
  String get enableCalendarSync => '启用日历同步';

  @override
  String get targetCalendar => '目标日历';

  @override
  String get calendarAccessDenied => '已拒绝访问日历。请授予权限才能选择目标日历。';

  @override
  String get grantCalendarAccess => '授予日历访问权限';

  @override
  String get noCalendarsAvailable =>
      '暂时没有可用的日历。如果你刚刚授权，请稍等再重试。也请确认系统「日历 / 账户」设置里你的账户已开启同步。';

  @override
  String get mirrorOutAction => '把事项同步 → 日历';

  @override
  String get importInAction => '导入 #gtd 事件 → 收件箱';

  @override
  String mirrorOutSuccess(int written) {
    return '已同步 $written 项到日历';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return '已同步 $written 项到日历，清理了 $removed 条过期数据';
  }

  @override
  String importInSuccess(int count) {
    return '已导入 $count 条日历事件';
  }

  @override
  String get mirroringProgress => '正在同步…';

  @override
  String get importingProgress => '正在导入…';

  @override
  String get calendarSyncTip =>
      '小贴士：在日历事件标题里任意位置输入「#gtd」，下次同步时它就会出现在你的 Trayzero 收件箱里。';

  @override
  String get gtdDiagramTitle => 'GTD 怎么运作';

  @override
  String get gtdDiagramSubtitle => '用五步把所有未了之事从脑袋里搬到一个值得信赖的系统里。点击高亮的清单可以直接跳转。';

  @override
  String get gtdDiagramSubtitleDesktop =>
      '用五步把所有未了之事从脑袋里搬到一个值得信赖的系统里。点击高亮的清单可以直接跳转。';

  @override
  String get gtdAttribution => '方法源自 David Allen · gettingthingsdone.com';

  @override
  String get youAreHere => '你在这里';

  @override
  String get gtdStage1Body => '把所有让你分心的事情——任务、点子、担忧——都扔进收件箱。先不筛选，也不整理。';

  @override
  String get captureHomeScreenTitle => '从主屏幕收集';

  @override
  String get captureAndroidWidgetHelp =>
      '添加收件箱小组件，即可记录想法并返回主屏幕。如需显示条目标题，请在小组件列表中选择“收件箱列表”。';

  @override
  String get captureWidgetManual => '长按主屏幕，选择“小组件”→“Trayzero”→“Trayzero 收件箱”。';

  @override
  String get captureAddWidget => '添加收件箱小组件';

  @override
  String get captureIosWidgetHelp =>
      '长按主屏幕，轻点“编辑”→“添加小组件”，搜索“Trayzero”并选择收件箱小组件。如需显示条目标题，请在小组件列表中选择“收件箱列表”。';

  @override
  String get capturePinShortcutHelp =>
      '若要一键访问，请创建包含 Trayzero“添加到收件箱”操作的快捷指令。将“文本”设为“每次询问”，再从快捷指令菜单选择“添加到主屏幕”。';

  @override
  String get captureShortcutsHelp =>
      '在“快捷指令”中找到 Trayzero，运行“添加到收件箱”，无需打开 Trayzero 即可记录文字。';

  @override
  String get captureOpenShortcuts => '打开快捷指令';

  @override
  String get gtdStage2Body => '一次拿一件，决定它是什么。处理流程会带你走完这棵决策树：';

  @override
  String get gtdStage3Body => '结果会落到正确的清单上，从此不再装在脑袋里。';

  @override
  String get gtdStage3Footnote => '等待 / 日历 / 将来 / 参考资料都在「回顾」下。';

  @override
  String get gtdStage4Body => '定期回顾你的清单——尤其是每周回顾——让系统始终值得信赖。';

  @override
  String get gtdStage5Body => '放心去做——按情境、时间、精力和优先级挑选行动，心无旁骛。';

  @override
  String get decisionNotActionableQ => '不可执行？';

  @override
  String get decisionNotActionableA => '丢弃、将来 / 也许，或参考资料';

  @override
  String get decisionTwoMinQ => '2 分钟内能搞定？';

  @override
  String get decisionTwoMinA => '现在就做';

  @override
  String get decisionDelegateQ => '该让别人做？';

  @override
  String get decisionDelegateA => '委派 → 等待中';

  @override
  String get decisionMultiStepQ => '需要多个步骤？';

  @override
  String get decisionMultiStepA => '变成一个项目';

  @override
  String get decisionOtherwiseQ => '其他情况';

  @override
  String get decisionOtherwiseA => '定义最具体的下一步行动';

  @override
  String get supportTitle => '支持 Trayzero';

  @override
  String get supportIntro =>
      'Trayzero 完全免费，所有功能都已解锁。如果它帮到了你，你可以略表心意——这有助于让应用保持独立、无广告。';

  @override
  String get supportUnavailable => '支持选项暂时无法使用。';

  @override
  String get supportTipHeader => '打赏一下';

  @override
  String get supportTipSmall => '小额打赏';

  @override
  String get supportTipLarge => '大额打赏';

  @override
  String get supportSupporterYearly => '支持者 — 按年';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / 年 · 最划算 · 支持开发';
  }

  @override
  String get supportSupporterMonthly => '支持者 — 按月';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / 月 · 随时取消';
  }

  @override
  String supportOpeningStore(String store) {
    return '正在打开$store…';
  }

  @override
  String get supportRestoring => '正在恢复购买…';

  @override
  String get supportRestore => '恢复购买';

  @override
  String get supportRestoreSubtitle => '已经是支持者了？在此设备上恢复。';

  @override
  String get supportAutoRenewNote => '订阅会自动续期，直到你在“设置”中取消。';

  @override
  String get legalPrivacyPolicy => '隐私政策';

  @override
  String get legalTermsOfUse => '使用条款';

  @override
  String get supportThanksTip => '非常感谢！💙';

  @override
  String get supportThanksSupporter => '你现在是支持者了——谢谢你！💙';

  @override
  String get supportRestored => '购买已恢复。欢迎回来！💙';

  @override
  String get supportRestoreNone => '未找到以往的购买记录。';

  @override
  String get supportBadgeYearly => '支持者 · 按年';

  @override
  String get supportBadgeMonthly => '支持者 · 按月';

  @override
  String get supportBadgeGeneric => '支持者';

  @override
  String get supportBadgeSubtitle => '感谢你让 Trayzero 保持独立。';

  @override
  String get calendarLookupFailed => '无法加载设备日历。请在系统日历应用中检查账户同步，然后返回重试。';

  @override
  String get calendarPermissionHelp => '如果没有出现权限提示，请在应用设置中允许访问日历，然后返回此处。';

  @override
  String get calendarOpenSettings => '打开应用设置';

  @override
  String get calendarSettingsFailed => '无法打开应用设置。请在设备设置中找到 Trayzero 并允许访问日历。';

  @override
  String get calendarSelectionUnavailable => '之前选择的日历已不可用。请选择其他日历。';

  @override
  String get dockIconAmber => '琥珀色';

  @override
  String get dockIconSystem => '系统';

  @override
  String get dockIcon => '程序坞图标';

  @override
  String get dockIconDescription =>
      '选择 Trayzero 运行时在程序坞中显示的图标。更新后，这台 Mac 上的选择会保留。';

  @override
  String get finderIcon => '在访达和搜索中也使用此图标';

  @override
  String get finderIconInstructions =>
      '复制图标并打开访达。选中 Trayzero 后按 ⌘I，点按左上角的小图标，再按 ⌘V。更新后可能需要重复此操作。';

  @override
  String get finderIconCopyFailed => '无法复制图标。请重试。';

  @override
  String get copyIconAndOpenFinder => '复制图标并打开访达';

  @override
  String get appIcon => '应用图标';

  @override
  String get appIconAndroidDescription =>
      '主屏幕图标可独立于应用颜色选择。启动器可能需要片刻才能更新，也可能应用自己的色调。';

  @override
  String get appIconDescription =>
      '图标可独立于应用颜色选择。设备可能应用自己的色调。iOS 会在图标更改时显示确认提示。';

  @override
  String get appIconChangeFailed => '无法更改应用图标。请在 Trayzero 打开时重试。';

  @override
  String get textSizeLabel => '文字大小';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return '在这台电脑上放大或缩小文字和图标。也可以按 $bigger 和 $smaller。';
  }

  @override
  String get textSizeBigger => '放大文字';

  @override
  String get textSizeSmaller => '缩小文字';

  @override
  String get textSizeDefault => '默认文字大小';

  @override
  String get textSizeReset => '重置';

  @override
  String get textSizeSearchTerms => '缩放, zoom, 字体, 字号';

  @override
  String get appColor => '应用颜色';

  @override
  String get appColorDescription => '适用于浅色和深色模式。GTD 列表颜色的含义保持不变。';

  @override
  String get paletteAmber => 'Trayzero 琥珀色 — 默认';

  @override
  String get paletteBlue => '蓝色';

  @override
  String get paletteCyan => '青蓝色';

  @override
  String get paletteTeal => '青色';

  @override
  String get paletteGreen => '绿色';

  @override
  String get paletteViolet => '紫色';

  @override
  String get paletteRose => '玫瑰色';

  @override
  String get appIconNotificationNote =>
      'Android 通知在安排提醒时使用所选应用图标的颜色。现有通知会在重新安排时更新。部分设备可能显示原始应用图标。';

  @override
  String get appearanceSaveFailed => '无法保存外观设置，已恢复之前的设置。';

  @override
  String mirrorOutPendingCleanup(int count) {
    return '还有 $count 个日历事件需要清理。请再次同步以重试。';
  }

  @override
  String get weeklyReviewResume => '继续每周回顾';

  @override
  String get weeklyReviewStartOver => '重新开始';

  @override
  String get weeklyReviewStartOverTitle => '要重新开始每周回顾吗？';

  @override
  String get weeklyReviewStartOverBody =>
      '这次回顾的进度将被清除，并从第一步重新开始。你对事项和项目所做的更改会保留。';

  @override
  String get weeklyReviewProgressSaved => '离开页面后，回顾进度仍会保留。';

  @override
  String get weeklyReviewSaveError => '无法保存回顾进度，请重试。';

  @override
  String get weeklyReviewActionError => '无法保存此项更改，请重试。';

  @override
  String get weeklyReviewListEmpty => '这里没有需要回顾的事项。';

  @override
  String get weeklyReviewProjectAwaiting => '等待中或已安排的事项正在推动此项目。';

  @override
  String get weeklyReviewProjectMoving => '已确定下一步行动';

  @override
  String get weeklyReviewOpenProject => '打开项目';

  @override
  String get processTwoMinNo => '否 — 继续理清';

  @override
  String get twoMinRule => '两分钟法则：如果完成比记录更省时，就马上做。';

  @override
  String get delegateYes => '是 — 委派给他人并等待回复';

  @override
  String get delegateNo => '否 — 由我来做';

  @override
  String get singleStepQuestion => '这是一个具体的单步行动吗？';

  @override
  String get singleStepYes => '是 — 一个下一步行动';

  @override
  String get singleStepProject => '否 — 这是一个项目';

  @override
  String get processCreateAndSetUpProject => '创建并设置项目';

  @override
  String get processCreateProjectAndContinue => '创建并继续';

  @override
  String get processBackToInbox => '返回收件箱处理';

  @override
  String get projectOriginalCapture => '原始记录';

  @override
  String get projectRule => '项目是需要多个行动步骤、并能在一年内完成的成果。';

  @override
  String get deferQuestion => '什么时候可以做？';

  @override
  String get deferAsap => '现在可做';

  @override
  String get deferCalendar => '在特定日期或时间';

  @override
  String get deferChooseDate => '延迟到指定日期';

  @override
  String get processDetailsTitle => '添加详情';

  @override
  String get processFileNextAction => '保存为下一步行动';

  @override
  String get processFileCalendar => '保存到日历';

  @override
  String minutesShort(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String minutesCompact(int minutes) {
    return '$minutes分钟';
  }

  @override
  String deferredUntilSummary(String date) {
    return '延迟到 $date';
  }

  @override
  String get recurrenceDaily => '每天';

  @override
  String get recurrenceWeekly => '每周';

  @override
  String get recurrenceMonthly => '每月';

  @override
  String get recurrenceYearly => '每年';

  @override
  String get createProject => '创建';

  @override
  String get projectPickerTitle => '移入项目';

  @override
  String get projectMoved => '已移入项目。';

  @override
  String get projectDetached => '已从项目移除。';

  @override
  String get noProject => '无项目';

  @override
  String repeatNumberRangeError(int minimum) {
    return '请输入 $minimum 到 999 之间的数字。';
  }

  @override
  String get decreaseRepeatInterval => '缩短重复间隔';

  @override
  String get increaseRepeatInterval => '延长重复间隔';

  @override
  String get decreaseRepeatCount => '减少重复次数';

  @override
  String get increaseRepeatCount => '增加重复次数';

  @override
  String get repeatOn => '重复星期';

  @override
  String get repeatMonthlyOn => '重复日期';

  @override
  String get repeatDayOfMonth => '按日期';

  @override
  String repeatOnDayNumber(int day) {
    return '$day 日';
  }

  @override
  String get repeatLastDay => '最后一天';

  @override
  String repeatDatesPreview(String dates) {
    return '日期：$dates';
  }

  @override
  String get repeatDayOfWeek => '按星期';

  @override
  String get repeatFirst => '第一个';

  @override
  String get repeatSecond => '第二个';

  @override
  String get repeatThird => '第三个';

  @override
  String get repeatFourth => '第四个';

  @override
  String get repeatFifth => '第五个';

  @override
  String get repeatLast => '最后一个';

  @override
  String get repeatEnds => '结束条件';

  @override
  String get repeatNever => '永不结束';

  @override
  String get repeatOnDate => '指定日期';

  @override
  String get repeatAfterCount => '指定次数';

  @override
  String get weekdayListSeparator => '、';

  @override
  String get dueToday => '今天到期';

  @override
  String get reschedule => '重新安排';

  @override
  String get complete => '完成';

  @override
  String get drop => '放弃';

  @override
  String get trash => '回收站';

  @override
  String itemEnergyLabel(String energy) {
    return '精力：$energy';
  }

  @override
  String waitingOnPerson(String person) {
    return '等待 $person';
  }

  @override
  String dueOverdueDays(int days) {
    return '已逾期 · $days 天';
  }

  @override
  String dueTodayAt(String time) {
    return '今天到期，$time';
  }

  @override
  String get itemRowToday => '今天';

  @override
  String get itemRowTomorrow => '明天';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day，全天';
  }

  @override
  String get itemRowOpenProject => '打开项目';

  @override
  String selectItem(String title) {
    return '选择 $title';
  }

  @override
  String markItemDone(String title) {
    return '将 $title 标记为完成';
  }

  @override
  String repeatLastOnDate(String date) {
    return '最后一次：$date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    return '重复 $count 次后结束';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · 截至 $date';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    return '$pattern · 共 $count 次';
  }

  @override
  String recurrenceOnWeekdays(String cadence, String weekdays) {
    return '$cadence的$weekdays';
  }

  @override
  String recurrenceOnNthWeekday(
    String cadence,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'first': '第一个',
      'second': '第二个',
      'third': '第三个',
      'fourth': '第四个',
      'fifth': '第五个',
      'other': '最后一个',
    });
    return '$cadence的$_temp0$weekday';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadence的最后一天';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 天',
      one: '每天',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 周',
      one: '每周',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 个月',
      one: '每月',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 年',
      one: '每年',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => '添加并继续';

  @override
  String captureAddedCount(int count) {
    return '已添加 $count 项到收件箱';
  }

  @override
  String get folderBackupChoose => '选择备份文件夹';

  @override
  String get folderBackupSaving => '正在备份…';

  @override
  String get folderBackupOff => '自动备份已关闭。';

  @override
  String get folderBackupNever => '尚无成功的备份。';

  @override
  String folderBackupLastSuccess(String date) {
    return '上次备份：$date';
  }

  @override
  String get folderBackupFailed => '备份失败。请检查文件夹访问权限和可用空间，然后重试。';

  @override
  String get folderBackupHistoryWarning => '备份已保存，但无法删除较早的备份。';

  @override
  String get folderBackupNow => '立即备份';

  @override
  String get doViewToday => '今天';

  @override
  String get doViewNextActions => '下一步行动';

  @override
  String get todayPlanCardTitle => '规划今天';

  @override
  String get todayPlanCardBody => '选出今天要专注的事情，大约只需两分钟。';

  @override
  String get todayPlanAction => '规划今天';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 项之前的事项需要决定',
    );
    return '$_temp0';
  }

  @override
  String get todayFocusHeader => '专注';

  @override
  String todayDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天已完成 $count 项',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return '预计约 $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项未估时',
    );
    return '$_temp0';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours 小时';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String durationHoursCompact(int hours) {
    return '$hours小时';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '$hours小时$minutes分钟';
  }

  @override
  String durationHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours 小时',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes 分钟',
    );
    return '$_temp0';
  }

  @override
  String get todayEmptyTitle => '还没有专注事项';

  @override
  String get todayEmptyMessage => '为下一步行动加星标，承诺今天完成，或者规划今天。';

  @override
  String get focusAddTooltip => '加入今天';

  @override
  String get focusRemoveTooltip => '从今天移除';

  @override
  String focusAddItem(String title) {
    return '将“$title”加入今天';
  }

  @override
  String focusRemoveItem(String title) {
    return '将“$title”从今天移除';
  }

  @override
  String get focusError => '无法更新今天，请重试。';

  @override
  String get planTodayIntro => '为今天要做的事加星标。保持简短，其他事项仍留在你的清单中。';

  @override
  String get planSectionCarryOver => '之前的';

  @override
  String get planCarryOverHint => '开始今天后，未保留的事项会回到各自的清单。';

  @override
  String get planKeepAll => '全部保留';

  @override
  String get planSectionCalendar => '日历';

  @override
  String get planOnToday => '已在今日';

  @override
  String get planSectionWaiting => '需要跟进的等待事项';

  @override
  String get planSectionAvailable => '今天起可做';

  @override
  String get planEmpty => '暂时没有可规划的事项。处理收件箱以建立下一步行动。';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天专注 $count 项',
      zero: '还没有专注事项',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => '开始今天';

  @override
  String get planDoneSnackbar => '今天已规划好';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已规划 · $count 项已回到清单',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError => '无法保存计划，请重试。';

  @override
  String get captureTipDates => '提示：可添加 @情境、#项目、+标签，或英文日期如“tomorrow”。';

  @override
  String get captureTipSigils => '提示：可添加 @情境、#项目 或 +标签。';

  @override
  String startsOnDate(String date) {
    return '开始于 $date';
  }

  @override
  String dueOnDate(String date) {
    return '截止 $date';
  }

  @override
  String captureChipProject(String name) {
    return '项目：$name';
  }

  @override
  String get captureKeepAsText => '保留为文字';

  @override
  String get captureRecognized => '识别出的详情';

  @override
  String deferUseStartDate(String date) {
    return '于 $date 开始';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return '$days 天以上无进展';
  }

  @override
  String get weeklyReviewMarkReviewed => '标记为已回顾';

  @override
  String get weeklyReviewReviewed => '已回顾';

  @override
  String weeklyReviewLastReviewed(String date) {
    return '上次回顾 $date';
  }

  @override
  String get weeklyReviewNeverReviewed => '尚未回顾';

  @override
  String get weeklyReviewLastFinishedToday => '上次完成：今天';

  @override
  String get weeklyReviewLastFinishedYesterday => '上次完成：昨天';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    return '上次完成：$days 天前';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return '已回顾 $done/$total';
  }

  @override
  String get importFromApp => '从其他应用导入';

  @override
  String get importSourcePlainText => '纯文本 / TaskPaper';

  @override
  String get importHintTodoist => '项目菜单 › 导出为模板 › CSV，或在 设置 › 备份 中下载 ZIP。';

  @override
  String get importHintTickTick =>
      '在 TickTick 网站上：设置 › 账户 › 备份与导入 › 生成备份（CSV）。';

  @override
  String get importHintNirvana => '在 Nirvana 网页版中将数据导出为 CSV 或 JSON。';

  @override
  String get importHintOmniFocus => '选中项目，然后 编辑 › 拷贝为 TaskPaper。粘贴到这里或存为文件。';

  @override
  String get importHintPlainText =>
      'Things：复制待办事项并粘贴到这里，每行一个任务。仅支持基础文本导入，不支持 Things 数据库导出文件。';

  @override
  String get importChooseFile => '选择文件';

  @override
  String get importPasteText => '粘贴文本';

  @override
  String get importPasteTitle => '粘贴任务';

  @override
  String get importPasteHint => '每行一个任务。在以“:”结尾的行下缩进即可组成项目。';

  @override
  String get importPasteContinue => '预览';

  @override
  String get importPreviewNothingYet => '目前还没有添加任何内容。';

  @override
  String get importPreviewProjects => '项目';

  @override
  String get importProjectNew => '新建';

  @override
  String get importProjectExisting => '加入已有项目';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个行动',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return '新建：$names';
  }

  @override
  String importContextsExisting(String names) {
    return '已有：$names';
  }

  @override
  String get importGoodToKnow => '须知';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '跳过 $count 个已完成或已放弃的任务',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个有截止日期的行动放入日历',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个无法识别的日期保留在备注中',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条重复规则保留在备注中',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个子任务变为独立行动',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务在备注中记下所属分组',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务的优先级、旗标或负责人不会导入',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '跳过 $count 行无标题的记录',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目混用了顺序和并行分区，现在所有分区都按顺序进行',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 $count 个任务',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => '上次导入';

  @override
  String get importUndoConfirmTitle => '撤销此次导入？';

  @override
  String get importUndoHint => '撤销导入会移除导入后未更改的任务。你更改过的任务会保留。';

  @override
  String importUndoKept(int count) {
    return '已保留你更改过的 $count 个任务。';
  }

  @override
  String get importDoneBody => '改主意了？撤销只会移除这次导入添加的内容，不影响其他。';

  @override
  String get importPrioritiesTurnedOn =>
      '已开启行动优先级，以便显示导入的优先级。可在“更多”›“工作流程”中关闭。';

  @override
  String get importUndo => '撤销导入';

  @override
  String get importFinish => '完成';

  @override
  String get importUndoneTitle => '已撤销导入';

  @override
  String get importUndoneBody => '这次导入添加的所有内容都已移除。';

  @override
  String get importRemindersBlockedBody => '开启通知即可收到已导入任务的提醒。';

  @override
  String get importRemindersFailed => '部分提醒暂时无法设置，将在下次打开应用时设置。';

  @override
  String importErrorUnrecognized(String source) {
    return '这看起来不是 $source 的导出文件。请检查步骤后重试。';
  }

  @override
  String get importErrorNoTasks => '没有可导入的未完成任务。';

  @override
  String get importErrorUnreadable => '无法读取此文件。请选择文本、CSV 或 ZIP 导出文件。';

  @override
  String get importErrorInvalidJson => '此 Mindwtr 文件已损坏或不完整。请重新导出备份后再试。';

  @override
  String get importErrorEncrypted =>
      '此 Mindwtr 文件已加密，Trayzero 无法读取。请在 Mindwtr 中使用设置 → 数据 → 导出备份 (JSON)，而不是同步文件。';

  @override
  String get importErrorWrite => '导入失败，未添加任何内容。';

  @override
  String get importErrorUndo => '无法撤销导入，请重试。';

  @override
  String get tagsAndPeopleLabel => '标签和人员';

  @override
  String get tagsEmptyMessage =>
      '标签可跨列表标记事项。把标签设为人员，就能为其保留一份要讨论事项的议程。提示：记录时输入 +标签。';

  @override
  String get newTag => '新建标签';

  @override
  String get editTag => '编辑标签';

  @override
  String get tagPersonSwitch => '人员';

  @override
  String get tagPersonSwitchHint => '保留一份要讨论事项的议程';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个未完成事项',
      zero: '没有未完成事项',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个未完成事项使用它。事项会保留，只移除标签。',
      zero: '没有未完成事项使用它。',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => '合并标签？';

  @override
  String tagMergeBody(String source, String target) {
    return '“$target”已存在。要将“$source”合并进去吗？';
  }

  @override
  String get tagMergeAction => '合并';

  @override
  String get addTag => '添加标签';

  @override
  String get tagPickerHint => '搜索或创建标签';

  @override
  String tagCreate(String name) {
    return '创建“$name”';
  }

  @override
  String tagCreatePerson(String name) {
    return '创建人员“$name”';
  }

  @override
  String get tagsSection => '标签';

  @override
  String tagChipSemantics(String name) {
    return '标签：$name';
  }

  @override
  String personChipSemantics(String name) {
    return '人员：$name';
  }

  @override
  String removeTagTooltip(String name) {
    return '移除 $name';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另外 $count 个标签',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => '标签';

  @override
  String get filterAnyTag => '任意标签';

  @override
  String get agendasTitle => '议程';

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
    return '添加要与 $name 讨论的事';
  }

  @override
  String get agendaAddTooltip => '添加到议程';

  @override
  String agendaEmpty(String name) {
    return '暂时没有要与 $name 讨论的事。';
  }

  @override
  String get agendaNotFound => '此人员已不存在。';

  @override
  String captureChipNewTag(String name) {
    return '新标签：$name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › 选择 Tasks › 导出 JSON。解压下载文件并选择 Tasks.json。列表名称保留在备注中，已完成任务进入“已完成”。';

  @override
  String get importDuplicateWarning =>
      '此设备之前已导入过完全相同的数据。再次导入会添加重复任务。如果不需要另一份副本，请取消。';

  @override
  String get importHintThings =>
      '选择 main.sqlite 或 Things 3 导出数据库文件夹的 ZIP。iPhone/iPad：设置 › 通用 › 诊断 › 输入代码 › 491348 › 发送 Things 数据库。保存到“文件”，解压 .aar，再将数据库文件夹压缩为 ZIP。Mac：复制前退出 Things。导入后需重新设置重复规则和提醒。';

  @override
  String importWarnDetailsInNotes(int count) {
    return '$count 个任务的附加信息保留在备注中';
  }

  @override
  String get importWarnThingsRecurrence =>
      '不导入 Things 重复规则。将跳过重复模板；请为导入的任务重新设置重复规则。';

  @override
  String importWarnSourceReminders(int count) {
    return '$count 个来源提醒设置未导入';
  }

  @override
  String get importAppleHint => '选择此设备上的提醒事项列表。仅导入未完成的提醒事项。';

  @override
  String get importAppleChooseLists => '选择列表';

  @override
  String get importAppleReloadLists => '重新加载列表';

  @override
  String get importAppleNoLists => '此设备上没有可用的提醒事项列表。';

  @override
  String get importAppleDenied =>
      '提醒事项访问权限已关闭。请在 iOS 设置中允许 Trayzero 访问提醒事项，然后重试。';

  @override
  String get importAppleUnavailable => '无法读取 Apple 提醒事项，请重试。';

  @override
  String get importAppleListsChanged => '所选列表已不可用。请重新加载列表并再次选择。';

  @override
  String get importAppleLimits =>
      '原有 Apple 提醒事项保持不变。Apple 标签、旗标、附件、子任务结构、优先级及原有提醒通知不会复制。再次导入可能产生重复任务。';

  @override
  String get importHintMicrosoftTodo => '登录以复制列表和未完成的任务。导入前可先预览；重复导入可能产生重复任务。';

  @override
  String get importMicrosoftUnavailable => '此版本暂不支持从 Microsoft To Do 导入。';

  @override
  String get importMicrosoftSignInError => 'Microsoft 登录失败或已过期，请重新登录。';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft 未允许访问你的任务。请检查账户权限或联系所属组织。';

  @override
  String get importMicrosoftNetworkError =>
      '无法读取全部 Microsoft 任务，未导入任何内容。请检查网络连接后重试。';

  @override
  String importWarnSourceDetails(int count) {
    return '$count 个任务包含不会导入的附件、提醒设置或状态。';
  }

  @override
  String get moreGroupOrganize => '整理';

  @override
  String get moreGroupPreferences => '偏好设置';

  @override
  String get skipDelegationTitle => '理清时跳过委派';

  @override
  String get skipDelegationDescription => '在两分钟规则之后，直接询问是否只需一步行动。';

  @override
  String get todaySettingTitle => '今天和每日规划';

  @override
  String get todaySettingDescription =>
      '在“执行”中添加“今天”视图：为要专注的事项加星，并在每天早上规划。可选——不用它，GTD 也照样可行。';

  @override
  String get moreGroupData => '数据';

  @override
  String get moreGroupWorkflow => '工作流程';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已开启 $count 项',
      zero: '全部关闭',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => '开';

  @override
  String get moreOff => '关';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => '提醒已被屏蔽';

  @override
  String get moreRemindersBlockedBody => '通知已关闭，提醒无法通知你。';

  @override
  String get moreBackupFailedTitle => '备份失败';

  @override
  String get moreBackupFailedBody => '自动备份无法保存。请检查文件夹和可用空间。';

  @override
  String get moreFix => '修复';

  @override
  String get moreBackupRestore => '备份与恢复';

  @override
  String get moreBackupSubtitleOff => '自动备份已关闭';

  @override
  String get moreBackupSubtitleFailed => '备份失败';

  @override
  String get moreImportSources => 'Todoist、TickTick、OmniFocus 等';

  @override
  String get moreSupportTrailing => '可选';

  @override
  String get moreSupportTrailingSupporter => '支持者';

  @override
  String get moreAboutPrivacy => '关于与隐私';

  @override
  String get moreHowGtdWorks => 'GTD 如何运作';

  @override
  String get moreNudgesGroup => '提醒推送';

  @override
  String get moreTimingGroup => '时间';

  @override
  String get moreLeadOff => '关';

  @override
  String get moreLead10 => '提前 10 分钟';

  @override
  String get moreLead30 => '提前 30 分钟';

  @override
  String get moreLead60 => '提前 1 小时';

  @override
  String get moreLead1440 => '提前 1 天';

  @override
  String moreLeadOther(int minutes) {
    return '提前 $minutes 分钟';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条',
    );
    return '已恢复 $_temp0记录。';
  }

  @override
  String get moreBackupEmpty => '此备份中没有可恢复的条目。';

  @override
  String get moreCouldntOpenLink => '无法打开链接';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version（构建 $build）';
  }

  @override
  String get supportBestValue => '最超值';

  @override
  String get importListIntro => '选择你现在使用的任务应用。添加任何内容之前，你都会先看到预览。';

  @override
  String get importGroupDirect => '直接连接';

  @override
  String get importGroupFile => '从导出文件';

  @override
  String get importGroupOther => '其他';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'CSV 模板或备份 ZIP';

  @override
  String get importSubThings => '数据库 ZIP 或 main.sqlite';

  @override
  String get importSubTickTick => '备份 CSV';

  @override
  String importMindwtrRepeatedRows(int count) {
    return '将跳过文件中的 $count 个重复行。';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return '已导入 $count 项。这些任务将被跳过。';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    return '将导入 $total 个任务中的 $imported 个';
  }

  @override
  String importArchivedTask(String title) {
    return '“$title”已归档，将跳过。';
  }

  @override
  String importArchivedTasks(int count) {
    return '将跳过 $count 个已归档的任务';
  }

  @override
  String importCancelledTask(String title) {
    return '“$title”已取消，将跳过。';
  }

  @override
  String importCancelledTasks(int count) {
    return '将跳过 $count 个已取消的任务';
  }

  @override
  String importOneTimeTask(String title) {
    return '“$title”将作为一次性任务导入。';
  }

  @override
  String importOneTimeTasks(int count) {
    return '$count 个任务将作为一次性任务导入';
  }

  @override
  String get importStepMindwtr =>
      '在 Mindwtr 中打开设置 → 数据 → 导出备份 (JSON)。也可以使用 CSV 导出。';

  @override
  String get importNoteMindwtr => '第一个情境将设为任务情境，其余情境将保存为标签。';

  @override
  String get importSubNirvana => 'CSV 或 JSON 导出';

  @override
  String get importSubOmniFocus => 'TaskPaper 文件或粘贴';

  @override
  String get importSubPlainText => '粘贴列表，每行一个任务';

  @override
  String get importSubApple => '选择此设备上的列表';

  @override
  String get importSubMicrosoft => '列表和未完成任务';

  @override
  String get importChipOnDevice => '本机';

  @override
  String get importChipSignIn => '登录';

  @override
  String get importBackupFooter => '要恢复 Trayzero 备份？';

  @override
  String get importBackupFooterLink => '备份与恢复';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => '复制代码';

  @override
  String get importCodeCopied => '已复制代码';

  @override
  String get importConnect => '连接';

  @override
  String get importStepGoogleTasks1 => '打开 Google Takeout，只选择 Tasks。';

  @override
  String get importStepGoogleTasks2 => '导出后，等 Google 发来邮件再下载 ZIP。';

  @override
  String get importStepGoogleTasks3 => '在下方选择 ZIP，无需解压。';

  @override
  String get importOpenTakeout => '打开 Google Takeout';

  @override
  String importOpenLinkFailed(String host) {
    return '无法打开页面。请在浏览器中访问 $host。';
  }

  @override
  String get importSubSplendo => '通过 Google Tasks';

  @override
  String get importStepSplendo1 => '在 SplenDO 中开启与 Google Tasks 的同步，并等待完成。';

  @override
  String get importNoteSplendo =>
      '时间和重复设置可能不会带过来，请在导入后检查这些任务。列表会保留在备注中；已完成的任务会进入“完成”。';

  @override
  String get importNoteGoogleTasks => '列表会保留在备注中；已完成的任务会进入“完成”。';

  @override
  String get importStepTodoist1 => '打开项目菜单，选择“导出为模板”(CSV)。';

  @override
  String get importStepTodoist2 => '或在“设置 › 备份”中保存备份 ZIP。';

  @override
  String get importStepTodoist3 => '在下方选择该文件。';

  @override
  String get importStepTickTick1 => '在 TickTick 网站上打开“设置 › 账户”。';

  @override
  String get importStepTickTick2 => '打开“备份与导入”，点击“生成备份”(CSV)。';

  @override
  String get importStepTickTick3 => '在下方选择该 CSV。';

  @override
  String get importStepNirvana1 => '在 Nirvana 网页版中将数据导出为 CSV 或 JSON。';

  @override
  String get importStepNirvana2 => '在下方选择该文件。';

  @override
  String get importStepOmniFocus1 => '在 OmniFocus 中选择你的项目。';

  @override
  String get importStepOmniFocus2 => '选择“编辑 › 拷贝为 TaskPaper”。';

  @override
  String get importStepOmniFocus3 => '在下方粘贴文本，或将其保存为文件后选择。';

  @override
  String get importStepPlainText1 => '从任意应用复制任务，每行一个。';

  @override
  String get importStepPlainText2 => '点击下方的“粘贴文本”并粘贴。';

  @override
  String get importStepPlainText2Desktop => '点击下方的“粘贴文本”并粘贴。';

  @override
  String get importNotePlainText => '仅支持基本文本导入，不支持其他应用的数据库导出。';

  @override
  String get importStepApple1 => '点击下方的“选择列表”。';

  @override
  String get importStepApple2 => '出现提示时，允许访问“提醒事项”。';

  @override
  String get importStepApple3 => '勾选要导入的列表。';

  @override
  String get importNoteApple => '仅导入未完成的提醒事项。你的 Apple 提醒事项保持不变。';

  @override
  String get importStepMicrosoft1 => '点击“连接”并登录 Microsoft。';

  @override
  String get importStepMicrosoft2 => 'Trayzero 会复制你的列表和未完成任务。';

  @override
  String get importStepMicrosoft3 => '导入前先查看预览。';

  @override
  String get importNoteMicrosoft => '再次导入可能会产生重复项。';

  @override
  String get importStepThingsIos1 => '在 Things 中打开“设置 › 通用 › 诊断 › 输入代码”，然后输入：';

  @override
  String get importStepThingsIos2 => '点击“发送 Things 数据库”并存储到“文件”。';

  @override
  String get importStepThingsIos3 => '在“文件”中解压 .aar，然后将数据库文件夹压缩为 ZIP。';

  @override
  String get importStepThingsIos4 => '在下方选择该 ZIP。';

  @override
  String get importStepThingsMac1 => '在 Mac 上退出 Things。';

  @override
  String get importStepThingsMac2 =>
      '从 Things 文件夹复制 Things Database.thingsdatabase，并将副本压缩为 ZIP。';

  @override
  String get importStepThingsMac3 => '将 ZIP（或其中的 main.sqlite）传到此设备，并在下方选择。';

  @override
  String get importNoteThings => '重复和提醒不会带过来，导入后请重新创建。';

  @override
  String get importReviewTitle => '检查导入内容';

  @override
  String importFromSource(String source) {
    return '来自 $source';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项任务',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '导入 $count 项任务',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return '$newCount 项新增 · $existingCount 项已有';
  }

  @override
  String importShowAll(int count) {
    return '显示全部 $count 项';
  }

  @override
  String get importChooseTitle => '选择要导入的内容';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选全部 $count 项任务',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已排除 $count 项任务',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => '全选';

  @override
  String get importClearAll => '全部取消';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen/$total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '导入 $count/$total 项任务',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => '未选择任何内容';

  @override
  String get importContextsAndTags => '情境和标签';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条说明',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => '提醒已开启';

  @override
  String get notificationStatusOnBody => '提醒会在此设备上通知你。';

  @override
  String get notificationStatusOffTitle => '提醒已关闭';

  @override
  String get notificationStatusOffBody => '提醒已安排，但在你允许通知之前不会提醒你。';

  @override
  String get notificationStatusBlockedTitle => '提醒已被阻止';

  @override
  String get notificationStatusBlockedBody =>
      '系统设置中已关闭 Trayzero 的通知。在那里重新开启之前，提醒不会通知你。';

  @override
  String get notificationActionEnable => '启用通知';

  @override
  String get notificationActionTurnOn => '开启';

  @override
  String get notificationActionOpenSettings => '打开设置';

  @override
  String get notificationPrimerTitle => '开启提醒？';

  @override
  String get notificationPrimerBody =>
      'Trayzero 会在此设备上发送通知，提醒你到期日和每周回顾。不会向服务器发送任何内容，提醒均在本地安排。\n\n接下来，你的设备会请求显示通知的权限。';

  @override
  String get notificationPrimerNotNow => '暂不';

  @override
  String get notificationPrimerContinue => '继续';

  @override
  String get notificationPromptFailed => '无法打开通知权限提示。';

  @override
  String get notificationAlreadyOn => '提醒已经开启。';

  @override
  String get notificationOpenedSettings => '已打开系统设置，请为 Trayzero 开启通知。';

  @override
  String get notificationStayOff => '提醒保持关闭。你可以随时在“更多”→“提醒”中启用。';

  @override
  String get notificationNowOn => '提醒已开启。';

  @override
  String get notificationBlocked => 'Trayzero 的通知已被阻止。';

  @override
  String get exactAlarmSettingsFailed => '无法打开精确闹钟设置。';

  @override
  String get exactAlarmAlreadyOn => '精确提醒时间已经开启。';

  @override
  String get exactAlarmNowOn => '精确提醒时间已开启。';

  @override
  String get exactAlarmStaysOff => '精确提醒时间保持关闭。短时间提醒可能会延迟。';

  @override
  String get attachmentRemoved => '附件已移除。';

  @override
  String get discardCaptureTitle => '放弃此次记录？';

  @override
  String get discardCaptureBody => '你输入的内容将会丢失。';

  @override
  String get keepEditing => '继续编辑';

  @override
  String get discard => '放弃';

  @override
  String get processFiledSnackbar => '已归类。';

  @override
  String get errorLoadTitle => '无法加载';

  @override
  String get errorLoadBody => '你的数据是安全的。请重试。';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 项添加到收集箱',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => '按项目筛选';

  @override
  String get projectStatusActive => '进行中';

  @override
  String get projectStatusOnHold => '暂停';

  @override
  String get projectStatusSomeday => '将来某天';

  @override
  String get projectStatusDone => '已完成';

  @override
  String get projectStatusDropped => '已放弃';

  @override
  String get projectChangeStatus => '更改状态';

  @override
  String get projectShare => '分享副本…';

  @override
  String get projectShareTitle => '分享副本';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个未完成行动',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个分区',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => '包含备注';

  @override
  String get projectShareIncludeCompleted => '包含已完成';

  @override
  String get projectShareCopyNote => '发送的是副本，之后的更改不会同步。';

  @override
  String get projectShareAction => '分享';

  @override
  String get projectShareCopy => '复制文本';

  @override
  String projectShareOpenLink(String link) {
    return '在 Trayzero 中打开：$link';
  }

  @override
  String get projectShareCopied => '已复制，可粘贴到任意消息中。';

  @override
  String get projectShareFailed => '无法打开分享，请改用“复制文本”。';

  @override
  String get importSharedProjectNotice =>
      '这段分享的文本是一个 Trayzero 项目。可以将其作为副本导入，或将文本保留为收件箱中的 1 项。';

  @override
  String get importSharedAddToInbox => '作为 1 项添加到收件箱';

  @override
  String get projectInactiveBanner => '在项目恢复为进行中之前，其行动不会显示在“执行”中。';

  @override
  String get projectMakeActive => '设为进行中';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': '项目已恢复为进行中',
      'onHold': '项目已暂停',
      'someday': '项目已移至“将来某天”',
      'done': '项目已标记为完成',
      'dropped': '项目已放弃',
      'other': '项目状态已更改',
    });
    return '$_temp0';
  }

  @override
  String get projectModePhases => '分阶段';

  @override
  String projectPhaseProgress(int number, int total) {
    return '第 $number 阶段，共 $total 个阶段';
  }

  @override
  String get projectPhasesHint => '完成当前分区后才会开始下一个。未分区的行动保持独立。';

  @override
  String get projectAllAtOnce => '同时进行';

  @override
  String get projectOneAtATime => '逐个进行';

  @override
  String get projectModeParallel => '并行';

  @override
  String get projectModeSequential => '按顺序';

  @override
  String get projectSequentialHint => '“执行”中只显示第一个未完成的步骤。拖动可调整顺序。';

  @override
  String get projectStepNext => '下一步';

  @override
  String get projectStepQueued => '排队中';

  @override
  String get projectStepsSection => '步骤';

  @override
  String projectProgressDone(int done, int total) {
    return '已完成 $done/$total';
  }

  @override
  String projectDueOn(String date) {
    return '截止 $date';
  }

  @override
  String get projectStepWaiting => '等待中';

  @override
  String get projectNextActionPrompt => '下一个具体步骤是什么？';

  @override
  String get projectReferenceNote => '笔记';

  @override
  String get projectAddSection => '添加分区';

  @override
  String get projectSectionNewTitle => '新建分区';

  @override
  String get projectSectionRename => '重命名';

  @override
  String get projectSectionRenameTitle => '重命名分区';

  @override
  String get projectSectionNameHint => '分区名称';

  @override
  String get projectSectionMoveUp => '上移';

  @override
  String get projectSectionMoveDown => '下移';

  @override
  String get projectSectionDelete => '删除分区';

  @override
  String projectSectionDeleted(String name) {
    return '已删除分区“$name”';
  }

  @override
  String projectSectionAddAction(String name) {
    return '添加行动到“$name”';
  }

  @override
  String get projectSectionOptions => '分区选项';

  @override
  String get projectSequentialSectionsHint =>
      '“执行”中显示每个分区第一个未完成的步骤。拖动可调整顺序或分区。';

  @override
  String get itemProjectSection => '分区';

  @override
  String get itemProjectSectionNone => '无分区';

  @override
  String get projectAwaitingTooltip => '等待中——通过等待或已安排的事项推进';

  @override
  String get projectStalledTooltip => '停滞——没有下一步行动、等待或已安排的事项';

  @override
  String get projectStalledBanner => '停滞——尚未设置下一步行动、等待或已安排的事项。添加一个下一步行动来推动它。';

  @override
  String get projectAwaitingBanner =>
      '此项目目前仅靠等待或已安排的事项推进。建议添加一个后续的下一步行动，以免这些事项完成后项目停滞。';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个下一步行动',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个等待中',
    );
    return '$_temp0';
  }

  @override
  String projectsActiveCount(int count) {
    return '$count 个进行中';
  }

  @override
  String get projectsFilterLabel => '筛选项目';

  @override
  String get projectsFilterAll => '全部';

  @override
  String get projectsFilterNoNextAction => '没有下一步行动';

  @override
  String get projectsAllMovingTitle => '每个进行中的项目都在推进';

  @override
  String get projectsAllMovingMessage => '每个项目都有下一步行动，或者正在等待某件事。';

  @override
  String get projectsShowAll => '显示所有项目';

  @override
  String get projectRowNextActionHint => '下一步行动是什么？';

  @override
  String projectAddNextActionFor(String project) {
    return '为“$project”添加下一步行动';
  }

  @override
  String get projectEditorOr => '或者';

  @override
  String get projectPutOnHold => '暂停';

  @override
  String get projectMarkDone => '标记为完成';

  @override
  String get projectNextActionSaveHint => '保存，并转到下一个没有下一步行动的项目';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在等待 $count 项',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => '有一项行动已排入日历';

  @override
  String projectMoreSteps(int count) {
    return '另有 $count 项';
  }

  @override
  String get projectNextActionLater => '下一步行动稍后开始';

  @override
  String engageHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 个下一步行动被筛选条件隐藏',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    return '$count 个被筛选条件隐藏';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已隐藏 $count 个排队中的项目步骤',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return '已完成。下一步：$title';
  }

  @override
  String get filterReset => '重置';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你已有 $count 个项目。',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable => '目前无法购买。';

  @override
  String get purchaseErrProducts => '无法加载商品。请检查网络连接后重试。';

  @override
  String get purchaseErrOption => '该选项目前不可用。';

  @override
  String get purchaseErrNetwork => '网络错误。请检查网络连接后重试。';

  @override
  String get purchaseErrNotAllowed => '此设备不允许购买。';

  @override
  String get purchaseErrPending => '你的购买正在等待批准。';

  @override
  String get purchaseErrAlreadyOwned => '你已拥有此项目——请尝试“恢复购买”。';

  @override
  String get purchaseErrStore => '应用商店出现问题。请稍后再试。';

  @override
  String get purchaseErrUnknown => '购买时出了点问题。请重试。';

  @override
  String get backupErrEmpty => '备份为空，没有可导入的内容。';

  @override
  String get backupErrInvalidJson =>
      '这不是有效的 JSON。请确认所选的是完整且未经编辑的 Trayzero 备份文件。';

  @override
  String get backupErrNotBackup => '此文件不是 Trayzero 备份。';

  @override
  String get backupErrNewerVersion => '此备份由更新版本的应用创建。请更新 Trayzero 后重新导入。';

  @override
  String get backupErrUnrecognized => '此文件看起来不是 Trayzero 备份。';

  @override
  String get backupErrInvalidData => '此备份包含无效数据，无法导入。';

  @override
  String get backupErrReminders => '数据已恢复，但部分提醒未能刷新。请重新导入以刷新它们。';

  @override
  String get backupErrRestoreFailed => '恢复时出了点问题。此次尝试没有更改你现有的数据。';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个事项',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个情境',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个领域',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个附件',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次回顾',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => '从备份文件夹恢复';

  @override
  String get restoreFolderIntro =>
      '选择 Trayzero 保存备份的文件夹，例如由 iCloud Drive、Google Drive 或 Syncthing 管理的文件夹。恢复会把备份合并到这台设备，不会删除已有内容。';

  @override
  String get restoreFolderChoose => '选择备份文件夹';

  @override
  String get restoreFolderChange => '选择其他文件夹';

  @override
  String restoreFolderFrom(String name) {
    return '文件夹：$name';
  }

  @override
  String get restoreFolderEmpty => '此文件夹中没有找到 Trayzero 备份。';

  @override
  String get restoreFolderFailed => '无法打开此文件夹。请确认它仍然可用，或重新选择。';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => '无法读取此文件';

  @override
  String get restoreFolderReading => '正在读取…';

  @override
  String get onboardingRestoreAction => '恢复 Trayzero 备份';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
    );
    return '已有 $_temp0没有新的备份。';
  }

  @override
  String get folderBackupRepairHint => '如果备份已停止工作，请重新选择文件夹。';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
    );
    return '已有 $_temp0没有新的备份 · 点按修复';
  }

  @override
  String get backupPromptTitle => '自动备份你的任务';

  @override
  String get backupPromptBody =>
      '你已经记录了不少内容。在你自己的云盘或同步应用中选一个文件夹，Trayzero 会在那里保留最近 10 份备份。这是备份，不是同步。';

  @override
  String get backupPromptAction => '选择文件夹';

  @override
  String get backupPromptDismiss => '不用了';

  @override
  String backupCardHealthy(String date) {
    return '已于 $date 备份';
  }

  @override
  String get backupCardOffBody => '开启后，每次更改都会将副本保存到文件夹。';

  @override
  String get backupCardTurnOn => '开启';

  @override
  String get backupCardChooseAgain => '重新选择文件夹';

  @override
  String get backupCardTryAgain => '重试';

  @override
  String get backupGroupBackUp => '备份';

  @override
  String get backupGroupRestore => '恢复';

  @override
  String get backupAutoTitle => '自动备份';

  @override
  String get backupAutoSubtitle => '每次更改后';

  @override
  String get backupFolderTitle => '备份文件夹';

  @override
  String get backupDesktopSave => '保存备份…';

  @override
  String get backupDesktopSaveSubtitle => '通过备份文件转移数据';

  @override
  String get backupDesktopOpen => '打开备份…';

  @override
  String get backupDesktopFootnote => '要转移数据，请在一台设备上保存备份，然后在另一台设备上打开。';

  @override
  String get backupDesktopReading => '正在打开备份…';

  @override
  String get backupDesktopSaving => '正在保存备份…';

  @override
  String get backupDesktopSaved => '备份已保存。';

  @override
  String get backupDesktopOpenError => '无法读取备份文件。请确认文件可访问后重试。';

  @override
  String get backupDesktopSaveError => '无法保存备份文件。请重试或选择其他位置。';

  @override
  String get backupDesktopNeverSaved => '从未保存';

  @override
  String get backupDesktopLastSavedToday => '上次保存：今天';

  @override
  String get backupDesktopLastSavedYesterday => '上次保存：昨天';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    return '上次保存：$days 天前';
  }

  @override
  String get backupDesktopPromptTitle => '保存任务备份';

  @override
  String get backupDesktopPromptBody =>
      '你的任务只保存在这台电脑上。请将备份文件保存到安全的位置，例如云端文件夹或外置硬盘。';

  @override
  String get backupDesktopPromptDismiss => '以后再说';

  @override
  String get backupExportTitle => '导出副本';

  @override
  String get backupExportSubtitle => '一次性分享备份文件';

  @override
  String get backupRestoreTitle => '恢复备份';

  @override
  String get backupRestoreRowSubtitle => '从文件夹或文件';

  @override
  String get backupRestoreSheetBody => '选择备份所在位置。在任何内容更改之前，你可以先查看其中的内容。';

  @override
  String get backupRestoreFromFolder => '从备份文件夹';

  @override
  String get backupRestoreFromFolderHint => '推荐 — 选择已保存的备份';

  @override
  String get backupRestoreFromFile => '从文件';

  @override
  String get backupRestoreFromFileHint => 'Trayzero 备份（.json）';

  @override
  String get backupRestorePaste => '粘贴备份文本';

  @override
  String get backupFootnote => '这是备份，不是同步 — 由你的云盘或同步应用在设备间传递该文件夹。';

  @override
  String get backupCardJustNow => '刚刚已备份';

  @override
  String backupCardMinutesAgo(int minutes) {
    return '$minutes 分钟前已备份';
  }

  @override
  String backupCardHoursAgo(int hours) {
    return '$hours 小时前已备份';
  }

  @override
  String get backupCardYesterday => '昨天已备份';

  @override
  String get backupHowItWorks => '工作原理';

  @override
  String get backupHowTitle => '备份如何工作';

  @override
  String get backupHowSaves =>
      '每次更改后，Trayzero 会把数据的 JSON 副本保存到你选择的文件夹，并保留最近的 10 份。';

  @override
  String get backupHowSync =>
      '你的云盘或同步应用（例如 iCloud Drive、Google 云端硬盘或 Syncthing）会把该文件夹带到你的其他设备。Trayzero 本身不会上传或同步任何内容。';

  @override
  String get backupHowMove => '要迁移到另一台设备，请选择“恢复备份”，然后选择“从备份文件夹”。';

  @override
  String get microphoneAccessDenied => '麦克风权限已关闭。请在设置中允许，以录制语音备忘。';

  @override
  String get filterTimeEnergy => '时间和精力';

  @override
  String get clearDate => '清除日期';

  @override
  String get reorderHandle => '拖动以重新排序';

  @override
  String get todayReorderPriorityOff => '已关闭“高优先级在前”，以保留你的排序。';

  @override
  String get calendarConnectionTitle => '日历连接';

  @override
  String get calendarTogether => '让计划汇聚一处。';

  @override
  String get calendarConnectionIntro => '将 Trayzero 中的日程与当天的其他安排一起查看。';

  @override
  String get calendarConnect => '连接日历';

  @override
  String get calendarScope =>
      '仅发布 Trayzero“日历”中已安排日期的事项。普通任务截止日期保留在 Trayzero 中。';

  @override
  String get calendarAutomatic => '自动更新';

  @override
  String get calendarAutomaticHelp => '使用 Trayzero 时及重新打开应用时更新。';

  @override
  String get calendarPaused => '已暂停';

  @override
  String get calendarConnected => '已连接';

  @override
  String get calendarNeedsAttention => '需要处理';

  @override
  String get calendarPauseHelp => '现有日历事件保持不变。更改将等待你恢复更新或选择“立即更新”。';

  @override
  String calendarLinkedCount(int count) {
    return '$count 个已关联事件';
  }

  @override
  String calendarLastUpdated(String when) {
    return '上次更新：$when';
  }

  @override
  String get calendarChangesWaiting => '有更改等待更新';

  @override
  String get calendarUpdateNow => '立即更新';

  @override
  String get calendarManage => '管理连接';

  @override
  String get calendarWorking => '正在更新日历连接…';

  @override
  String get calendarRestoreAccess => '恢复访问权限';

  @override
  String get calendarUpdateFailed => '部分更改未能应用。上方显示上次成功更新的时间。请重试以完成更新。';

  @override
  String get calendarRemovalPending => '等待移除';

  @override
  String calendarRemoveFailed(int count) {
    return '$count 个事件未能移除。自动更新已停止。请重试移除，或断开连接并保留剩余事件。';
  }

  @override
  String get calendarSaveFailed => '未能保存此更改。请检查连接设置后重试。';

  @override
  String get calendarNoWritable => '没有可写入的日历。请在设备的日历设置中添加日历后重试。';

  @override
  String get calendarChangeDestination => '更改目标日历';

  @override
  String get calendarChooseDestination => '选择日历';

  @override
  String get calendarMoveHelp => '已关联事件将移至新日历。其他日历事件保持原位。自动更新将保留当前设置。';

  @override
  String calendarSetupCount(int count) {
    return '将发布 $count 个已安排事项。如有可用的既有事件关联，将予以复用。';
  }

  @override
  String get calendarMoveEvents => '移动已关联事件';

  @override
  String get calendarConnectAndAdd => '连接并添加事件';

  @override
  String get calendarDisconnect => '断开日历连接';

  @override
  String get calendarDisconnectQuestion => '断开日历连接？';

  @override
  String get calendarDisconnectHelp => '选择如何处理已关联的日历事件。Trayzero 事项和其他日历事件将保留。';

  @override
  String get calendarKeepEvents => '在日历中保留事件';

  @override
  String get calendarKeepHelp => '停止更新并保留事件。重新连接时可复用这些关联。';

  @override
  String calendarRemoveEvents(int count) {
    return '移除 $count 个已关联事件';
  }

  @override
  String get calendarRemoveHelp => '仅移除此连接关联的事件。移除失败的事件仍可重试。';

  @override
  String get calendarHowItWorks => '已关联事件如何工作';

  @override
  String get calendarRules =>
      'Trayzero 将已安排的“日历”事项发布到所选设备日历。普通任务截止日期不包括在内。\n\n请在 Trayzero 中编辑标题、备注、时间和重复规则。更新可能覆盖你在日历应用中的编辑。事件目前使用一小时的时长。\n\n完成、移至废纸篓或移出“日历”的事项，其关联事件将在下次更新时移除。重复系列会推进至下一次。\n\n暂停会保留事件及关联。断开连接时可选择保留或移除关联事件。断开连接不会删除 Trayzero 事项。\n\n标记为“到场即可”的事项在结束后会保留其日历事件。';

  @override
  String get calendarBringEvents => '将事件导入 Trayzero';

  @override
  String get calendarImportCopies => '选择事件复制到收集箱或日历。副本不会跟随原始事件的后续更改。原始事件保持不变。';

  @override
  String get calendarChooseEvents => '选择事件';

  @override
  String get calendarImportSource => '选择来源日历';

  @override
  String get calendarImportDestination => '将所选事件添加到';

  @override
  String calendarAddSelected(int count) {
    return '添加 $count 个事件';
  }

  @override
  String get calendarNoImportEvents =>
      '没有可导入的新事件。已添加或已关联到 Trayzero 的事件不会显示。范围为过去 7 天及未来一年。';

  @override
  String get calendarImportFailed => '未能导入日历事件。请检查日历访问权限后重试。';

  @override
  String get calendarDeviceHelp =>
      '使用设备的日历，无需 Trayzero 账号。共享日历中的事件可能对有访问权限的其他人可见。';

  @override
  String planFollowUpOnDate(String date) {
    return '跟进日期：$date';
  }

  @override
  String planScheduledOnDate(String date) {
    return '安排日期：$date';
  }

  @override
  String get rateTrayzero => '为 Trayzero 评分';

  @override
  String get sendFeedback => '发送反馈';

  @override
  String get feedbackEmailSubject => 'Trayzero 反馈';

  @override
  String get referenceBrowse => '查看全部';

  @override
  String referenceBrowseCount(int count) {
    return '查看全部 $count 条参考资料';
  }

  @override
  String get referenceNewSection => '新建分组';

  @override
  String get referenceFile => '选择分组';

  @override
  String get referenceSectionLabel => '分组';

  @override
  String get referenceAll => '全部参考资料';

  @override
  String get referenceUnfiled => '未分组';

  @override
  String get referenceLoadError => '无法加载参考资料。';

  @override
  String backupReferenceSections(int count) {
    return '参考资料分组 ($count)';
  }

  @override
  String get somedayNoSection => '未分组';

  @override
  String get somedayMoveToSection => '移至分组';

  @override
  String get somedayMoveToSectionAction => '移至分组…';

  @override
  String get somedayOpenList => '打开将来 / 也许';

  @override
  String somedaySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个分组',
      one: '$count 个分组',
    );
    return '$_temp0';
  }

  @override
  String somedayRemoveSectionBody(int count) {
    return '将变为未分组的项目：$count 项。';
  }

  @override
  String get somedaySectionLabel => '将来 / 也许分组';

  @override
  String backupSomedaySections(int count) {
    return '将来 / 也许分组 ($count)';
  }

  @override
  String get prioritySection => '优先级';

  @override
  String get actionPriorities => '使用行动优先级';

  @override
  String get actionPrioritiesDescription => '在厘清时设置优先级，并按重要性排列下一步行动。';

  @override
  String get highestPriorityFirst => '高优先级在前';

  @override
  String get usualOrder => '常规顺序';

  @override
  String get priorityLow => '低';

  @override
  String get priorityMedium => '中';

  @override
  String get priorityHigh => '高';

  @override
  String priorityLabel(String level) {
    return '优先级：$level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return '$project的下一步是什么？';
  }

  @override
  String get nextStepPromptMessage => '这是该项目最后一个未完成的步骤。添加下一步行动，让项目继续推进。';

  @override
  String get nextStepPromptCompleteProject => '将项目标记为完成';

  @override
  String get nextStepPromptNotNow => '暂不';

  @override
  String get projectAddReference => '添加参考资料';

  @override
  String projectReferenceCount(int count) {
    return '参考资料（$count）';
  }

  @override
  String projectShowAllReferences(int count) {
    return '显示全部 $count 条参考资料';
  }

  @override
  String get projectShowFewerReferences => '收起部分参考资料';

  @override
  String get projectRemoveReference => '从项目中移除';

  @override
  String get projectReferenceRemoved => '已从项目中移除，仍保留在参考资料中。';

  @override
  String get projectDeleteReference => '删除参考资料';

  @override
  String get projectDeleteReferenceTitle => '删除参考资料？';

  @override
  String get projectDeleteReferenceBody => '这将永久删除参考资料及其所有附件。';

  @override
  String get trayzeroHelp => 'Trayzero 帮助';

  @override
  String get appointmentSwitch => '到场即可';

  @override
  String get appointmentSwitchHelp => '结束后自动完成';

  @override
  String get clarifyAppointmentDoor => '要参加的约会或活动';

  @override
  String get clarifyAppointmentQuestion => '是要参加的约会或活动吗？';

  @override
  String get clarifyAppointment => '约会';

  @override
  String get calendarLengthOther => '其他';

  @override
  String get calendarLengthOtherTitle => '时长（分钟）';

  @override
  String calendarLengthOtherError(int max) {
    return '请输入 1 到 $max 分钟';
  }

  @override
  String get allDaySwitch => '全天';

  @override
  String get allDaySwitchHelp => '安排在某天，而非具体时间';

  @override
  String get unscheduleTooltip => '取消安排';

  @override
  String get unscheduledSnackbar => '已取消安排，移至下一步行动。';

  @override
  String get calendarLengthHint => '也决定持续多久。未设置时为 1 小时。';

  @override
  String get reviewCalendarLookBack => '过去 7 天：有需要跟进的吗？';

  @override
  String get reviewCalendarAhead => '未完成与即将到来';

  @override
  String get shareLinkBroken => '此共享清单链接不完整，或需要更新版本的 Trayzero。';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个已安排或到期的事项',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再显示 $count 项',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => '收起';

  @override
  String get datePickerAddTime => '添加时间';

  @override
  String datePickerNoTimeHelp(String time) {
    return '不设时间则在 $time 提醒';
  }

  @override
  String get datePickerRemoveTime => '移除时间';

  @override
  String get projectSetupFirstActionHint => '添加第一个下一步行动。每个步骤都可以有自己的完成期限。';

  @override
  String get syncTitle => '同步设备';

  @override
  String get syncRowOn => '已开启';

  @override
  String get syncNeedsAttention => '需要处理';

  @override
  String get syncIntro =>
      '让 Trayzero 在手机、平板和电脑上保持一致。更改会通过你选择的文件夹传递（例如由 Syncthing 保持同步的文件夹），并经过加密，只有你的设备能读取。全程不经过 Trayzero 的服务器。';

  @override
  String get syncDeviceNameLabel => '这台设备的名称';

  @override
  String get syncChooseFolder => '选择同步文件夹';

  @override
  String get syncChooseFolderHelp => '首次使用请选择一个空文件夹，或选择你其他设备已在同步的文件夹。';

  @override
  String get syncCreateTitle => '在这里开始同步？';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzero 会把「$folder」设置为同步文件夹，并把这台设备的清单加入其中。在其他设备上选择同一个文件夹，即可添加它们。';
  }

  @override
  String get syncCreateAction => '开始同步';

  @override
  String get syncKeySavePrompt => '同步已开启。请把同步密钥保存在安全的地方：当手边没有其他设备时，可用它让设备加入。';

  @override
  String get syncJoinTitle => '加入你的设备';

  @override
  String get syncJoinWaiting =>
      '在你的另一台设备上打开 Trayzero，进入 更多 → 同步设备。它会询问是否允许这台设备加入。';

  @override
  String get syncJoinCompareCode => '确认你的另一台设备显示的是同一个代码，然后在那台设备上批准。';

  @override
  String get syncJoinDeclined => '你的另一台设备已拒绝。你可以再试一次。';

  @override
  String get syncJoined => '这台设备现在会与你的其他设备同步。';

  @override
  String get syncJoinWithKey => '改用同步密钥';

  @override
  String get syncKeyFieldLabel => '同步密钥';

  @override
  String get syncKeyInvalid => '这不是 Trayzero 同步密钥。请检查是否输入有误。';

  @override
  String get syncKeyWrong => '这个密钥无法打开此文件夹中的同步。';

  @override
  String get syncJoinAction => '加入';

  @override
  String get syncNewerFormat => '另一台设备使用的 Trayzero 版本更新。请先更新这台设备上的 Trayzero。';

  @override
  String get syncSyncing => '正在同步…';

  @override
  String syncLastSynced(String time) {
    return '上次同步：$time';
  }

  @override
  String get syncNotYet => '尚未同步';

  @override
  String get syncSyncedJustNow => '刚刚已同步';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return '$minutes 分钟前已同步';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    return '$hours 小时前已同步';
  }

  @override
  String get syncSidebarNeedsAttention => '同步需要处理';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '“$device”上次同步：$date';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 台设备已有一段时间未同步',
      one: '$count 台设备已有一段时间未同步',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return '可能缺少“$device”自 $date以来的更改。';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '可能缺少 $count 台设备的近期更改。',
      one: '可能缺少 $count 台设备的近期更改。',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => '立即同步';

  @override
  String get syncFolderLabel => '文件夹';

  @override
  String get syncChooseFolderAgain => '重新选择文件夹';

  @override
  String get syncDevices => '设备';

  @override
  String get syncThisDevice => '这台设备';

  @override
  String syncLastSeen(String time) {
    return '上次在线：$time';
  }

  @override
  String syncRequestTitle(String name) {
    return '「$name」请求加入';
  }

  @override
  String get syncRequestReview => '查看';

  @override
  String syncApproveTitle(String name) {
    return '允许「$name」加入？';
  }

  @override
  String syncApproveWaiting(String name) {
    return '正在等待「$name」显示代码…';
  }

  @override
  String syncApproveCompare(String name) {
    return '仅当「$name」显示的是同一个代码时才批准。';
  }

  @override
  String get syncApprove => '批准';

  @override
  String get syncDecline => '拒绝';

  @override
  String get syncApproveElsewhere => '你的另一台设备已经做出回应。';

  @override
  String syncApproveWithdrawn(String name) {
    return '「$name」已不再请求加入。';
  }

  @override
  String syncApproved(String name) {
    return '「$name」现在可以同步了。';
  }

  @override
  String get syncShowKey => '显示同步密钥';

  @override
  String get syncKeyExplain =>
      '有了这个密钥，即使手边没有其他设备，也能让设备加入。请妥善保密：任何拿到密钥和文件夹的人都能读取你的清单。';

  @override
  String get syncCopyKey => '复制密钥';

  @override
  String get syncKeyCopied => '已复制同步密钥';

  @override
  String get syncLeave => '在这台设备上停止同步';

  @override
  String get syncLeaveBody => '你的清单会保留在这台设备上，其他设备会继续同步，不再包含这台设备。想再次同步，请重新加入。';

  @override
  String get syncLeaveAction => '停止同步';

  @override
  String get syncReidentified => '这台设备是从副本恢复的，因此现在会作为一台新设备进行同步。';

  @override
  String get syncIssueLocation => 'Trayzero 无法访问同步文件夹。它可能已被移动，或访问权限已被移除。';

  @override
  String get syncIssueMissingKey => '这台设备已没有同步密钥，例如恢复之后。请在此停止同步，然后重新加入。';

  @override
  String get syncIssueDifferentSpace => '该文件夹现在包含另一个同步。请重新选择你的同步文件夹。';

  @override
  String get syncIssueDamaged => '同步文件夹中有一个文件暂时无法读取。如果文件夹仍在复制，稍后会自行恢复。';

  @override
  String get syncIssueFailed => '上次同步未完成。Trayzero 会再试一次。';

  @override
  String get syncActionFailed => '操作没有成功。请再试一次。';

  @override
  String get syncWrongFolder => '该文件夹包含另一个同步。';

  @override
  String get syncDeviceNameAndroid => 'Android 手机';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'Windows 电脑';

  @override
  String get syncDeviceNameLinux => 'Linux 电脑';

  @override
  String get syncRenameTitle => '重命名此设备';

  @override
  String get syncKeyQrHint => '正在加入的设备可以扫描此二维码，而不必输入密钥。';

  @override
  String get syncKeyQrLabel => '同步密钥的二维码';

  @override
  String get syncScanKey => '扫描二维码';

  @override
  String get syncScanTitle => '扫描同步密钥';

  @override
  String get syncScanHint => '将相机对准已在同步的设备上“显示同步密钥”所显示的二维码。';

  @override
  String get syncScanNotKey => '该二维码不是 Trayzero 同步密钥。';

  @override
  String get syncScanDenied => 'Trayzero 需要相机权限才能扫描二维码。请在设备设置中允许，或改为输入密钥。';

  @override
  String get syncScanUnavailable => '相机不可用。请改为输入密钥。';

  @override
  String get syncScanType => '改为输入密钥';

  @override
  String get syncJoinHasData => '此设备已有自己的列表。加入你的其他设备时，应如何处理它们？';

  @override
  String get syncJoinMerge => '合并';

  @override
  String get syncJoinMergeHelp =>
      '将这里的内容添加到其他设备的列表中。如果其他设备已有相同的项目，则保留它们的版本。在各设备上分别创建的项目仍保持独立。会先保存一份备份。';

  @override
  String get syncJoinReplace => '替换此设备的数据';

  @override
  String get syncJoinReplaceHelp => '删除此设备上的内容，改用其他设备的列表。会先保存一份备份。';

  @override
  String get syncReplaceTitle => '替换此设备的数据？';

  @override
  String get syncReplaceBody =>
      '此设备上 Trayzero 中的所有内容（事项、项目、情境、标签和附件）都将被删除，并替换为其他设备的列表。此设备上的设置、提醒偏好和日历选择会保留。';

  @override
  String syncReplaceBackupFolder(String folder) {
    return '删除任何内容之前，Trayzero 会先把此设备的备份保存到你的备份文件夹“$folder”。';
  }

  @override
  String get syncReplaceBackupShare =>
      '删除任何内容之前，Trayzero 会打开分享面板，让你把此设备的备份保存到安全的地方。若未保存就关闭，则不会有任何改动。';

  @override
  String get syncReplaceBackupFile =>
      '删除任何内容之前，Trayzero 会询问把此设备的备份保存在哪里。若取消，则不会有任何改动。';

  @override
  String get syncReplaceAction => '备份并替换';

  @override
  String syncReplacedInFolder(String folder) {
    return '此设备现在拥有你其他设备的列表。之前的数据已备份在你的备份文件夹“$folder”中。可在“更多”→“备份与恢复”中找回。';
  }

  @override
  String get syncReplacedSaved =>
      '此设备现在拥有你其他设备的列表。请保管好刚保存的备份：可在“更多”→“备份与恢复”中找回之前的数据。';

  @override
  String get syncReplaceNothing =>
      '你的其他设备尚未同步任何列表，因此没有可用来替换此设备数据的内容。请先让其中一台同步，或选择“合并”。';

  @override
  String get syncReplaceNotReady => '你的其他设备仍在准备数据。没有任何改动。请几分钟后再试。';

  @override
  String get syncReplaceNoBackup => '备份未保存，因此没有任何改动。';

  @override
  String get syncReplaceSavedTitle => '备份已保存吗？';

  @override
  String get syncReplaceSavedBody =>
      '分享面板无法确认文件是否已保存。替换会删除此设备上的数据，请仅在你已保存备份并能再次打开它时继续。';

  @override
  String get syncReplaceSavedNo => '未保存';

  @override
  String get syncReplaceSavedYes => '是，已保存';

  @override
  String get syncReplaceChanged => '备份之后此设备上有内容被编辑，因此没有任何改动。请重试以创建新的备份。';

  @override
  String syncSafetyBackupFolder(String folder) {
    return '备份会保存到你的备份文件夹“$folder”。';
  }

  @override
  String get syncSafetyBackupShare =>
      'Trayzero 会打开分享面板，让你把备份保存到安全的地方。若未保存就关闭，则不会有任何改动。';

  @override
  String get syncSafetyBackupStillGood => '刚才保存的备份仍是最新的，无需再次备份。';

  @override
  String get syncSafetyBackupFile => 'Trayzero 会询问把备份保存在哪里。若取消，则不会有任何改动。';

  @override
  String get syncSafetyBackupSavedBody =>
      '分享面板无法确认文件是否已保存。请仅在你已保存备份并能再次打开它时继续。';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '此设备上的 $count 个项目已添加到你其他设备的列表中。',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '这里有 $count 个项目与其他设备上的不同，现在使用其他设备的版本。',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return '加入前的备份在你的备份文件夹“$folder”中。可在“更多”→“备份与恢复”中找回。';
  }

  @override
  String get syncMergeBackupSaved => '请保管好加入前保存的备份：可在“更多”→“备份与恢复”中找回。';

  @override
  String get syncRestoreAllDevices =>
      '同步已开启，因此此次恢复会作用于你所有已同步的设备：备份中每个项目的版本会替换它们上面的版本。会先保存此设备的备份。';

  @override
  String get syncSetupIntro => '在不同设备上同步你的 Trayzero 清单。请选择设备的连接方式。';

  @override
  String get syncSharedFolder => '共享文件夹';

  @override
  String get syncLanTitle => '本地 Wi-Fi';

  @override
  String get syncBluetoothFallback => '蓝牙备用连接';

  @override
  String get syncBluetoothHostHelp => '当附近设备无法通过 Wi-Fi 连接这台 Mac 时使用蓝牙。';

  @override
  String get syncBluetoothHostFailed => '请打开蓝牙，并在 Mac 的系统设置中允许 Trayzero，然后重试。';

  @override
  String get syncBluetoothPermissionHelp =>
      '允许 Trayzero 使用蓝牙以与 Mac 同步，或将两台设备连接到同一 Wi-Fi。';

  @override
  String get syncBluetoothOffHelp => '请在两台设备上打开蓝牙，或将它们重新连接到同一 Wi-Fi。';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero 无法验证这台 Mac 的身份。请确认你连接的是已配对的 Mac。';

  @override
  String get syncBluetoothQrHelp => 'Wi-Fi 不可用。请让移动设备靠近这台 Mac 并打开蓝牙。';

  @override
  String get syncBluetoothRunning => '正在通过蓝牙同步';

  @override
  String get syncBluetoothSynced => '已通过蓝牙同步';

  @override
  String get syncLanHost => '在这台 Mac 上开启同步';

  @override
  String get syncLanHostHelp => '配对连接到同一 Wi-Fi 的 移动设备。';

  @override
  String get syncLanScan => '扫描配对二维码';

  @override
  String get syncLanScanHint => '连接到同一 Wi-Fi 后，扫描 Trayzero 在 Mac 上显示的配对码。';

  @override
  String get syncLanScanInvalid => '这不是 Trayzero 的 Wi-Fi 配对二维码。';

  @override
  String get syncLanCameraDenied => '请在 系统设置中允许 Trayzero 使用相机来扫描配对码。';

  @override
  String get syncLanCameraUnavailable => 'Trayzero 无法打开相机。请关闭其他正在使用相机的应用后重试。';

  @override
  String get syncLanPairDevice => '配对 移动设备';

  @override
  String get syncLanQrHint =>
      '用 Android 相机或微信扫描。也可以在 Trayzero 中打开「同步设备」，然后点击「连接到 Mac」。';

  @override
  String get syncLanQrLegacy => '显示适用于旧版 Trayzero 的二维码';

  @override
  String get syncLanQrLegacyHint =>
      '在移动设备上 版 Trayzero 中打开「同步设备」，点击「连接到 Mac」来扫描此二维码。';

  @override
  String get syncLanQrLabel => 'Trayzero Wi-Fi 配对二维码';

  @override
  String get syncLanNewCode => '生成新码';

  @override
  String get syncLanJoinTitle => '加入 Mac 的同步空间？';

  @override
  String get syncLanJoinFailed =>
      '无法连接到 Mac。请在 Mac 上保持 Trayzero 打开，确认两台设备都连接到同一 Wi-Fi，然后用新的配对码重试。';

  @override
  String get syncLanHostStatus => '设备同步时，请让这台 Mac 保持唤醒，并保持 Trayzero 打开。';

  @override
  String get syncLanHostUnavailable =>
      '无法在这台 Mac 上启动 Wi-Fi 同步。请检查网络连接，并在“系统设置”中允许 Trayzero 访问本地网络。';

  @override
  String get syncLanAccessRevoked =>
      '这台 Android 设备已失去访问权限。请先在此设备上停止同步，然后扫描 Mac 上的新配对码。';

  @override
  String get syncLanRetryWifi => '重试 Wi-Fi 连接';

  @override
  String get syncLanReconnect => '扫描二维码重新连接';

  @override
  String get syncLanReconnectFailed =>
      '无法重新连接。请使用最初配对的 Mac 上的新配对码，并确认两台设备都连接到同一 Wi-Fi。';

  @override
  String get syncLanNoPeers => '尚未配对 移动设备';

  @override
  String syncLanRemove(String device) {
    return '移除“$device”';
  }

  @override
  String get syncLanRemoveHelp => '这台设备将无法继续使用此 Mac 的 Wi-Fi 同步。设备上的现有清单会保留。';

  @override
  String get syncLanStopHostingHelp => '移动设备将停止与这台 Mac 同步。每台设备上的现有清单都会保留。';

  @override
  String get syncLanDevicesHeading => '与你的移动设备同步';

  @override
  String get syncLanMacHeading => '与你的 Mac 同步';

  @override
  String get syncLanConnectMac => '连接到 Mac';

  @override
  String get syncLanRequirements =>
      '让 Mac 保持唤醒并打开 Trayzero。使用同一 Wi-Fi，或打开蓝牙并待在附近。';

  @override
  String get syncLanLinuxRequirements =>
      '让这台电脑保持唤醒并打开 Trayzero。使用同一 Wi-Fi 或本地网络。如果开启了防火墙，请允许 TCP 端口 43871。';

  @override
  String get syncLanLinuxHostStatus => '设备同步时，请让这台电脑保持唤醒，并保持 Trayzero 打开。';

  @override
  String get syncLanLinuxHostUnavailable => '无法在这台电脑上启动 Wi-Fi 同步。请检查网络连接，然后重试。';

  @override
  String get syncLanLinuxRemoveHelp => '这台设备将无法继续使用此电脑的 Wi-Fi 同步。设备上的现有清单会保留。';

  @override
  String get syncLanPhoneSetupHint =>
      '在 Mac 上打开 Trayzero → 设置 → 数据 → 同步设备，然后选择“配对 移动设备”或“添加设备”。';

  @override
  String get syncLanScanMac => '扫描 Mac 上的二维码';

  @override
  String get syncLanScanWithDevice => '用移动设备扫描';

  @override
  String get syncLanConnecting => '正在连接 Mac…';

  @override
  String get syncLanFirstSync => '正在首次同步';

  @override
  String get syncLanFirstSyncHelp => '移动设备和 Mac 交换清单期间，请保持 Trayzero 打开。';

  @override
  String get syncLanMergeHelp =>
      '保留两台设备上的清单并一起同步。如果两台设备有相同的事项，则保留另一台设备的版本。分别创建的事项仍各自保留。会先保存此设备的备份。';

  @override
  String get syncMergeKeepsAwayChanges => '此设备停止同步后在这里所做的更改，如果较新则会保留。';

  @override
  String get syncLanPairAndSync => '配对并同步';

  @override
  String get syncLanPairIssue => '无法连接到 Mac';

  @override
  String get syncLanScanAgain => '扫描新码';

  @override
  String get syncLanOpenSettings => '打开应用设置';

  @override
  String get syncLanCodeExpired => '配对码已过期';

  @override
  String get syncLanCodeExpiredHelp => '请在 Mac 上刷新配对码，然后在这里扫描新码。';

  @override
  String get syncLanHostExpiredHelp => '刷新配对码，给移动设备发送新的邀请。';

  @override
  String syncLanCodeCountdown(String time) {
    return '配对码将在 $time 后过期';
  }

  @override
  String syncLanPeerPaired(String device) {
    return '已配对“$device”';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '“$device”已完成首次同步';
  }

  @override
  String get syncLanPairMoreHelp => '你可以关闭此窗口，或添加另一台设备。';

  @override
  String get syncProgressConnected => '已连接';

  @override
  String get syncProgressSending => '正在发送你的清单';

  @override
  String get syncProgressReceiving => '正在接收更改';

  @override
  String get syncProgressFiles => '附件';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个更新',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      '已有一段时间没有收到另一台设备的消息。请确认那台设备上 Trayzero 仍然打开且屏幕亮着。';

  @override
  String syncProgressTook(String duration) {
    return '用时 $duration';
  }

  @override
  String get syncProgressDoneTitle => '你的清单已同步';

  @override
  String get syncLanAddDevice => '添加设备';

  @override
  String get syncLanReady => '可以同步';

  @override
  String syncLanWaitingForMac(String device) {
    return '正在等待“$device”';
  }

  @override
  String syncLanSyncedWith(String device) {
    return '已与“$device”同步清单';
  }

  @override
  String get syncLanWaitingHelp =>
      '让 Mac 保持唤醒并打开 Trayzero。连接到同一 Wi-Fi，或打开蓝牙让两台设备靠近。';

  @override
  String syncLanAccessTitle(String device) {
    return '允许访问以与“$device”同步';
  }

  @override
  String get syncLanAccessTitleAny => '允许访问以进行同步';

  @override
  String syncLanAccessHelp(String device) {
    return 'Android 需要你的同意，Trayzero 才能通过 Wi-Fi 连接“$device”。';
  }

  @override
  String get syncLanAccessHostHelp => 'Android 需要你的同意，其他设备才能通过 Wi-Fi 连接这台设备。';

  @override
  String get syncLanAccessBlockedHelp => '请在设置中为 Trayzero 打开“附近的设备”。';

  @override
  String get syncLanAllowAccess => '允许访问';

  @override
  String get syncLanAccessHintMac =>
      'Android 会询问附近设备的权限。Trayzero 用它通过 Wi-Fi 连接你的 Mac。';

  @override
  String get syncLanAccessHintDevice =>
      'Android 会询问附近设备的权限。Trayzero 用它通过 Wi-Fi 连接另一台设备。';

  @override
  String get syncLanNeedsAccess => '需要访问权限';

  @override
  String get syncLanNoWifiTitle => '连接 Wi-Fi 以进行同步';

  @override
  String syncLanNoWifiHelp(String device) {
    return '请使用与“$device”相同的 Wi-Fi。连接后会自动开始同步。';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      '连接 Wi-Fi，或打开这台设备的热点，再让其他设备连接它。之后会自动开始同步。';

  @override
  String get syncLanNoWifiHostStartHelp => '连接 Wi-Fi，或打开这台设备的热点，再让另一台设备连接它。';

  @override
  String get syncLanNoWifiPairHelp => '请使用与显示配对码的设备相同的 Wi-Fi。';

  @override
  String get syncLanOpenWifiSettings => '打开 Wi-Fi 设置';

  @override
  String syncLanNotFound(String device) {
    return '找不到“$device”';
  }

  @override
  String get syncLanNotFoundHelp =>
      '请在该设备上打开 Trayzero，并确认它连接的是同一 Wi-Fi。只要 Trayzero 开着，这台设备就会继续查找。';

  @override
  String syncLanLookingFor(String device) {
    return '正在查找“$device”…';
  }

  @override
  String get syncLanTryAgain => '重试';

  @override
  String get syncLanBluetoothAllowHelp => '你也可以允许使用蓝牙，在没有 Wi-Fi 时同步。';

  @override
  String get syncLanBluetoothOffHelp => '你也可以在两台设备上打开蓝牙，在没有 Wi-Fi 时同步。';

  @override
  String get syncLanOpenBluetoothSettings => '打开蓝牙设置';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': '这台手机已断开连接',
      'other': '这台设备已断开连接',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': '你的清单仍在这台手机上。',
      'other': '你的清单仍在这台设备上。',
    });
    return '它已在“$device”上被移除。$_temp0';
  }

  @override
  String get syncLanWrongCodeTitle => '这是另一台设备的码';

  @override
  String syncLanWrongCodeHelp(String device) {
    return '请扫描“$device”上显示的码。';
  }

  @override
  String get syncLanScanSameAgain => '重新扫描';

  @override
  String get syncLanChangesSaved => '你的更改已保存在这台设备上。';

  @override
  String get syncLanDisconnected => '已与 Mac 断开连接';

  @override
  String get syncLanPairAgain => '重新配对';

  @override
  String get syncLanPairAgainHelp => '你的清单会留在这台设备上。打开设置页面，扫描 Mac 上的新码。';

  @override
  String get syncLanReturnToSetup => '打开设置页面';

  @override
  String syncLanManagePeer(String device) {
    return '管理“$device”';
  }

  @override
  String get syncLanNoPeerReport => '尚未收到同步确认';

  @override
  String get syncSetUp => '设置';

  @override
  String get assistantsTitle => 'AI 助手';

  @override
  String get assistantsRowOn => '开';

  @override
  String get assistantsIntro =>
      '让这台电脑上的 Claude Code、Codex、Claude Desktop 等 AI 应用读取你的列表、收集到收件箱，并在你允许时更改条目。';

  @override
  String get assistantsSwitch => '使用 AI 助手';

  @override
  String get assistantsCardLocalTitle => '在这台电脑上运行';

  @override
  String get assistantsCardLocalBody =>
      '助手在这里连接 Trayzero，而不是连接服务器。无需 Trayzero 账户，不会向 Trayzero 发送任何内容。';

  @override
  String get assistantsCardProviderTitle => '助手的提供方会看到它读取的内容';

  @override
  String get assistantsCardProviderBody =>
      '助手读取的任务会发送到它的 AI 服务，例如 Anthropic 或 OpenAI。';

  @override
  String get assistantsCardApproveTitle => '每个应用都由你批准';

  @override
  String get assistantsCardApproveBody => '每个应用只请求一次，并获得自己的访问级别。随时可以断开。';

  @override
  String get assistantsCanDoHeading => '助手可以做什么';

  @override
  String get assistantsCanRead => '读取';

  @override
  String get assistantsCanReadBody => '收件箱、下一步行动、今天、项目、等待中、将来、搜索和回顾摘要。';

  @override
  String get assistantsCanCapture => '收集';

  @override
  String get assistantsCanCaptureBody => '只把条目加入收件箱，不放到其他地方。仍由你自己厘清。';

  @override
  String get assistantsNever => '助手从不删除任何内容，也看不到你的备份或同步密钥。';

  @override
  String get assistantsUnavailable => '此版本的 Trayzero 无法开启 AI 助手。';

  @override
  String get assistantsReasonNotOfficial =>
      '此 Trayzero 不是官方版本。请安装官方版本以使用 AI 助手。';

  @override
  String get assistantsReasonIncomplete =>
      'Trayzero 缺少部分文件。请重新安装 Trayzero 以使用 AI 助手。';

  @override
  String get assistantsReasonMoveApp =>
      '请把 Trayzero 移到“应用程序”文件夹并重新打开，以使用 AI 助手。';

  @override
  String get assistantsReasonPathTooLong => '个人文件夹的路径太长，无法建立 AI 助手使用的本地连接。';

  @override
  String get assistantsReasonPackage =>
      '以 Flatpak、Snap 或 AppImage 方式安装的 Trayzero 无法被其他应用连接。请安装 .deb 软件包以使用 AI 助手。';

  @override
  String get assistantsNotOnThisDesktop => '这台电脑暂不支持 AI 助手。';

  @override
  String get assistantsStartFailed => 'Trayzero 无法开始等待助手连接。请关闭 AI 助手后再重新开启。';

  @override
  String get assistantsConnectHeading => '连接应用';

  @override
  String get assistantsConnectIntro => '选择你使用的应用。它首次连接时会向 Trayzero 请求访问权限。';

  @override
  String get assistantsOtherApp => '其他应用';

  @override
  String get assistantsStepRunInTerminal => '在终端中运行';

  @override
  String get assistantsStepAddConfig => '把这段添加到应用的 MCP 设置';

  @override
  String get assistantsHintClaudeCode => '--scope user 会让 Trayzero 在所有项目中可用。';

  @override
  String get assistantsHintCodex =>
      '适用于 Codex CLI、Codex IDE 扩展和 ChatGPT 桌面应用，它们共用这些设置。';

  @override
  String get assistantsHintClaudeDesktop =>
      '在 Claude Desktop 中打开 设置、开发者、编辑配置，把这段添加到 claude_desktop_config.json，然后重启 Claude Desktop。';

  @override
  String get assistantsHintCursor => '把这段添加到 ~/.cursor/mcp.json。';

  @override
  String get assistantsHintOther =>
      '任何能运行本地 MCP 服务器的应用。网页版和手机版的 ChatGPT 和 Claude 不支持。';

  @override
  String get assistantsCopy => '复制';

  @override
  String get assistantsCopied => '已复制';

  @override
  String get assistantsStepAsk => '问它点什么';

  @override
  String get assistantsStepAskBody =>
      '例如：“我的 Trayzero 收件箱里有什么？”或“把‘续办护照’加入我的收件箱。”';

  @override
  String get assistantsStepApprove => '在这里批准';

  @override
  String get assistantsStepApproveBody => 'Trayzero 会显示是哪个应用在请求，并让你选择它的访问级别。';

  @override
  String get assistantsNoHelper => '此版本中没有 trayzero-mcp 辅助程序，所以暂时没有可复制的内容。';

  @override
  String assistantsSetupAdd(String app) {
    return '把 Trayzero 添加到 $app';
  }

  @override
  String get assistantsInstallClaudeDesktop => '安装到 Claude Desktop';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      '选择设置文件的保存位置。随后 Claude Desktop 会打开它并询问是否安装。';

  @override
  String get assistantsAddToCursor => '添加到 Cursor';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor 会打开并请你确认。新版 Cursor 已改名为 Grok Build。';

  @override
  String assistantsSetupFinish(String app) {
    return '正在打开 $app。在那里确认即可完成。';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return '在这台电脑上找不到 $app。请安装后重试，或手动设置。';
  }

  @override
  String get assistantsSetupNotSaved => '无法保存设置文件。请换一个文件夹，或手动设置。';

  @override
  String get assistantsSetupNotOpened =>
      '设置文件已保存，但 Claude Desktop 无法打开它。请把文件拖到 Claude Desktop 设置中的“扩展”页面，或手动设置。';

  @override
  String get assistantsSetupByHand => '手动设置';

  @override
  String get assistantsSetupMoved => '如果把 Trayzero 移到其他文件夹，请重新设置你的应用。';

  @override
  String get assistantsSetupHelp => '设置帮助与故障排除';

  @override
  String get assistantsConnectedHeading => '已连接的应用';

  @override
  String get assistantsNoApps => '还没有应用。你允许后，应用会显示在这里。';

  @override
  String get assistantsAccessRead => '仅读取';

  @override
  String get assistantsAccessReadBody => '查看并搜索你的列表。';

  @override
  String get assistantsAccessCapture => '读取并收集';

  @override
  String get assistantsAccessCaptureBody => '还可以把条目加入收件箱。推荐。';

  @override
  String get assistantsConnectedNow => '当前已连接';

  @override
  String assistantsLastUsed(String when) {
    return '上次使用：$when';
  }

  @override
  String get assistantsNeverUsed => '尚未使用';

  @override
  String get assistantsDisconnect => '断开';

  @override
  String assistantsDisconnected(String app) {
    return '$app 已断开。下次连接时会再次请求。';
  }

  @override
  String assistantsAccessFor(String app) {
    return '$app 的访问权限';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app 想要使用 Trayzero';
  }

  @override
  String assistantsApproveFrom(String path) {
    return '启动自 $path';
  }

  @override
  String get assistantsApproveQuestion => '允许它做什么？';

  @override
  String get assistantsApproveWarning => '只允许你刚刚设置的应用。意外的请求可能来自这台电脑上的其他程序。';

  @override
  String get assistantsAllow => '允许';

  @override
  String get assistantsDontAllow => '不允许';

  @override
  String get assistantsPhoneHeadline => '在 Claude 或 Codex 里使用你的清单';

  @override
  String get assistantsPhoneLead =>
      '问问手头有什么事，或在聊天中记下任务。AI 应用连接电脑上的 Trayzero，它们添加的内容会同步到这部手机。';

  @override
  String get assistantsPhoneStepsHeading => '三步完成设置';

  @override
  String get assistantsPhoneStepInstall => '在电脑上安装 Trayzero';

  @override
  String get assistantsPhoneStepInstallBody => '支持 Mac 和 Linux（免费预览版）。';

  @override
  String get assistantsPhoneStepTurnOn => '在电脑上打开 AI 助手';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      '打开设置，再进入 AI 助手。Trayzero 会显示你所用应用的设置步骤。';

  @override
  String get assistantsPhoneStepSync => '与这部手机同步';

  @override
  String get assistantsPhoneStepSyncBody => '这样助手添加的内容会到达这里。';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return '正在与 $device 同步';
  }

  @override
  String get assistantsPhoneSyncOn => '设备同步已开启';

  @override
  String get assistantsPhoneSetUpSync => '设置同步';

  @override
  String get assistantsPhoneSendLink => '把设置链接发到我的电脑';

  @override
  String assistantsPhoneShareText(String url) {
    return '为 Trayzero 设置 AI 助手：$url';
  }

  @override
  String get assistantsPhoneShareSubject => 'Trayzero AI 助手设置';

  @override
  String get assistantsPhoneOpenGuide => '打开设置指南';

  @override
  String get assistantsPhoneShareFailed => '无法分享链接。请打开指南。';

  @override
  String get assistantsPhoneLabel => '助手添加的条目会显示它的名字，直到你厘清它们。';

  @override
  String addedByLabel(String app) {
    return '由 $app 添加';
  }

  @override
  String get assistantsAccessChange => '读取并更改';

  @override
  String get assistantsAccessChangeBody => '还可以更改条目和添加项目。每项更改都先由你审核。';

  @override
  String get assistantsCanChange => '更改';

  @override
  String get assistantsCanChangeBody =>
      '经你允许后，完成、移动、编辑条目和设置日期，以及添加项目。每项更改都先由你审核，除非你关闭此功能。';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app 想做 $count 项更改',
      one: '$app 想做 $count 项更改',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app 的说明';
  }

  @override
  String get assistantsReviewHint => '在你应用之前，什么都不会改变。2 分钟内没有答复，更改会被拒绝。';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '应用 $count 项更改',
      one: '应用 $count 项更改',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => '全部拒绝';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field：从$from改为$to';
  }

  @override
  String get assistantsReviewShowAll => '显示全部';

  @override
  String get assistantsReviewShowLess => '收起';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已应用 $count 项更改。',
      one: '已应用 $count 项更改。',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项更改无法应用。',
      one: '$count 项更改无法应用。',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项更改予以保留，因为你之后又编辑过。',
      one: '$count 项更改予以保留，因为你之后又编辑过。',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · $apps 正在使用';
  }

  @override
  String get assistantsMenuOpen => '打开 Trayzero';

  @override
  String get assistantsMenuQuit => '退出 Trayzero';

  @override
  String get quickCaptureSettingsGroup => '随处收集';

  @override
  String get showInMenuBar => '在菜单栏中显示';

  @override
  String get showInMenuBarDescription => '从菜单栏图标收集。关闭窗口后，Trayzero 仍在菜单栏中运行。';

  @override
  String get captureShortcut => '收集快捷键';

  @override
  String captureShortcutDescription(String shortcut) {
    return '按 $shortcut 可在任意应用中打开收集框';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut 已被其他应用占用。请选择其他快捷键。';
  }

  @override
  String get changeCaptureShortcut => '更改快捷键…';

  @override
  String get recordShortcutTitle => '新的收集快捷键';

  @override
  String get recordShortcutBody => '请按下包含 ⌘、⌥ 或 ⌃ 的新快捷键。按 Esc 取消。';

  @override
  String get useDefaultShortcut => '使用默认值';

  @override
  String get quickCaptureAdded => '已添加到收件箱';

  @override
  String get openTrayzero => '打开 Trayzero';

  @override
  String get quitTrayzero => '退出 Trayzero';

  @override
  String get batchSetContext => '设置情境…';

  @override
  String get batchMoveToSomeday => '移至将来 / 也许';

  @override
  String get batchMoveToNextActions => '移至下一步行动';

  @override
  String get batchClearSelection => '清除选择';

  @override
  String get batchDeleteConfirmBody => '它们会移到回收站，之后可立即撤销。';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 项移出项目。',
      one: '已将 $count 项移出项目。',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已为 $count 项设置情境。',
      one: '已为 $count 项设置情境。',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已延迟 $count 项。',
      one: '已延迟 $count 项。',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 项移至$date。',
      one: '已将 $count 项移至$date。',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 项移至$date。时间保持不变。',
      one: '已将 $count 项移至$date。时间保持不变。',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '所选 $count 项的操作',
      one: '所选 $count 项的操作',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => '检查更新…';

  @override
  String get menuFile => '文件';

  @override
  String get menuEdit => '编辑';

  @override
  String get menuView => '显示';

  @override
  String get menuGo => '前往';

  @override
  String get menuWindow => '窗口';

  @override
  String get menuHelp => '帮助';

  @override
  String get menuSpeech => '语音';

  @override
  String get menuCloseWindow => '关闭窗口';

  @override
  String get menuRedo => '重做';

  @override
  String get menuCut => '剪切';

  @override
  String get menuCopy => '拷贝';

  @override
  String get menuPaste => '粘贴';

  @override
  String get menuSelectAll => '全选';

  @override
  String get syncLanNearby => '与附近设备同步';

  @override
  String get syncLanNearbyHelp =>
      '连接同一 Wi-Fi 下的手机或 Mac。同步期间请在两台设备上保持 Trayzero 打开。';

  @override
  String get syncLanShowQr => '显示二维码';

  @override
  String get syncLanShowQrHelp => '从你将保持打开以便同步的那台手机开始。';

  @override
  String get syncLanScanQr => '扫描二维码';

  @override
  String get syncLanUseSharedFolder => '使用共享文件夹';

  @override
  String get syncLanNearbyScanHint => '将相机对准另一台设备上 Trayzero 显示的配对码。';

  @override
  String get syncLanNearbyConnecting => '正在连接另一台设备…';

  @override
  String get syncLanSavingBackup => '正在先保存备份…';

  @override
  String get syncLanNearbyConnectHelp => '请在显示配对码的设备上保持 Trayzero 打开。';

  @override
  String get syncLanNearbyFirstSyncHelp => '两台设备交换清单期间，请在两台设备上保持 Trayzero 打开。';

  @override
  String get syncLanNearbyExpiredHelp => '在显示配对码的设备上刷新配对码，然后扫描新码。';

  @override
  String get syncLanNearbyJoinFailed =>
      '请在显示配对码的设备上保持 Trayzero 打开，并确认两台设备连接的是同一 Wi-Fi。如有提示，请允许访问本地网络，然后用新码重试。';

  @override
  String get syncLanNearbyPairIssue => '无法连接到另一台设备';

  @override
  String get syncLanPhoneQrHint =>
      '在另一台手机上打开 Trayzero → 同步设备，然后轻点“扫描二维码”。设备需要同步时，请在这里保持 Trayzero 打开。';

  @override
  String get syncLanMacQrHint =>
      '在另一台设备上打开 Trayzero → 同步设备，然后轻点“扫描二维码”或“连接到 Mac”。在 Android 上也可以用相机扫描。';

  @override
  String get syncLanPhoneHostUnavailable =>
      '无法在这台手机上启动 Wi-Fi 同步。请连接 Wi-Fi，并在应用设置中允许 Trayzero 使用本地网络。';

  @override
  String get syncLanPhoneHostStatus => '设备需要同步时，请在这台手机上保持 Trayzero 打开。';

  @override
  String get syncLanOtherPhone => '显示配对码的手机';

  @override
  String get syncLanPhoneRemoveHelp => '这台设备将不再通过这台手机同步。它会保留已有的清单。';

  @override
  String get syncLanNearbyPairAgainHelp => '你的清单会留在这台设备上。打开设置页面，扫描你要同步的设备上的新码。';

  @override
  String get syncLanNearbyStopHostingHelp => '其他设备将不再通过这台设备同步。每台设备都会保留自己的清单。';

  @override
  String get syncLanNearbyReconnectFailed =>
      '请使用最初配对的设备上的新配对码，并确认两台设备连接的是同一 Wi-Fi。';

  @override
  String get assistantsLimitsHeading => '对所有应用的限制';

  @override
  String get assistantsHiddenAreas => '隐藏的领域';

  @override
  String get assistantsHiddenAreasNone => '无。AI 应用可以看到所有领域。';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return '对 AI 应用隐藏：$areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => '你还没有领域。';

  @override
  String get assistantsHiddenAreasBody =>
      '在此勾选的领域，其中的条目、项目、备注和参考资料，AI 应用都看不到。没有领域的条目和项目仍然可见。';

  @override
  String assistantsHiddenAreaLost(String area) {
    return '隐藏的领域“$area”已被删除或替换，其中的内容现在可能没有领域。为保持私密，凡是自身没有领域的内容，AI 应用都看不到。';
  }

  @override
  String get assistantsHiddenAreaLostShow => '显示没有领域的内容';

  @override
  String get assistantsHiddenAreaDelete =>
      '此领域对 AI 应用隐藏。删除后，凡是自身没有领域的内容它们都看不到，直到你在“AI 助手”中更改。';

  @override
  String get assistantsAskFirst => '更改前询问';

  @override
  String get assistantsAskFirstOn => '更改生效前先由你审核。';

  @override
  String assistantsAskFirstSome(String apps) {
    return '更改生效前先由你审核，$apps 除外。';
  }

  @override
  String get assistantsAskFirstOff => '更改会立即生效。你可以在“最近活动”中撤销。';

  @override
  String get assistantsAskFirstNoApps => '更改生效前先由你审核。目前没有已连接的应用可以更改条目。';

  @override
  String assistantsAskFirstApp(String app) {
    return '$app 更改前询问';
  }

  @override
  String get assistantsAskOffTitle => '不询问就更改？';

  @override
  String assistantsAskOffTitleApp(String app) {
    return '允许 $app 不询问就更改？';
  }

  @override
  String get assistantsAskOffBody =>
      '条目会立即更改，项目会立即添加，你事先看不到。如果助手弄错，或听从了所读文本中隐藏的指令，你事后才会发现。一切都会列在“最近活动”中，30 天内可以撤销。AI 应用仍然不能删除任何内容，之后连接的应用会先询问。';

  @override
  String get assistantsAskOffConfirm => '不询问';

  @override
  String assistantsDontAskAgain(String app) {
    return '不再询问 $app';
  }

  @override
  String get assistantsDontAskAgainBody =>
      '从现在起，它的更改会立即生效，你事先看不到。你可以在“最近活动”中撤销，并在“AI 助手”中重新开启询问。';

  @override
  String get assistantsIncludeNotes => '包含备注';

  @override
  String get assistantsIncludeNotesOn => 'AI 应用可以读取和搜索备注、项目成果和附件名称。';

  @override
  String get assistantsIncludeNotesOff =>
      'AI 应用会得到标题、日期、情境和项目，但得不到备注、项目成果或附件名称。';

  @override
  String assistantsApproveHidden(String areas) {
    return '它看不到这些隐藏的领域：$areas。';
  }

  @override
  String get assistantsApproveNoneHidden => '没有隐藏的领域。你可以在设置的“AI 助手”中隐藏。';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app 做了 $count 项更改。',
      one: '$app 做了 $count 项更改。',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => '最近活动';

  @override
  String get assistantsActivityBody => 'AI 应用读取和更改的内容。仅在这台电脑上保留 30 天。';

  @override
  String get assistantsActivityEmpty => '暂无内容。';

  @override
  String get assistantsActivityAll => '显示全部活动';

  @override
  String get assistantsActivityClear => '清除活动';

  @override
  String get assistantsActivityClearTitle => '清除活动？';

  @override
  String get assistantsActivityClearBody =>
      '这会清空列表。你的条目保持不变，AI 应用所做的更改将无法再从这里撤销。';

  @override
  String assistantsActivityRead(String list) {
    return '读取：$list';
  }

  @override
  String get assistantsActivityReviewSummary => '回顾摘要';

  @override
  String assistantsActivitySearch(String query) {
    return '搜索了“$query”';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次搜索',
      one: '$count 次搜索',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个条目',
      one: '$count 个条目',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目',
      one: '$count 个项目',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return '收集了“$title”';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '收集了 $count 个条目',
      one: '收集了 $count 个条目',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return '更改了“$title”';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '做了 $count 项更改',
      one: '做了 $count 项更改',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return '添加了项目“$title”';
  }

  @override
  String assistantsActivityWanted(String title) {
    return '想更改“$title”';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '想做 $count 项更改',
      one: '想做 $count 项更改',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return '想添加项目“$title”';
  }

  @override
  String get assistantsActivityDeclined => '你已拒绝';

  @override
  String get assistantsActivityTimedOut => '未及时答复，未作更改';

  @override
  String get assistantsActivityWithdrawn => '在你答复前已撤回，未作更改';

  @override
  String get assistantsActivityNotApplied => '无法应用';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return '已应用 $applied/$total';
  }

  @override
  String get assistantsActivityUndone => '已撤销';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已部分撤销：$count 项保留，之后又编辑过',
      one: '已部分撤销：$count 项保留，之后又编辑过',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
      one: '$count 次',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return '撤销：$what';
  }

  @override
  String get assistantsActivityCantUndo => '这已无法撤销。';

  @override
  String get projectsFindHint => '查找项目';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个下一步',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => '最近使用';

  @override
  String projectPickerCreateNamed(String name) {
    return '创建项目“$name”';
  }

  @override
  String get projectPickerNotActive => '非进行中';

  @override
  String get projectPickerNotActiveHint => '将项目设为进行中后，才能把条目移入其中。';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另外 $count 项，$start–$end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项 · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => '在日历中打开';

  @override
  String dayLineNotDone(String time) {
    return '$time · 未完成';
  }

  @override
  String get doDueGroupTitle => '到期';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项逾期',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '逾期 $count 天',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return '$date起未完成';
  }

  @override
  String get dueSinceYesterday => '自昨天起';

  @override
  String dueSinceTime(String time) {
    return '自 $time 起';
  }

  @override
  String get doPinnedNow => '进行中';

  @override
  String doPinnedNowUntil(String time) {
    return '进行中，至 $time';
  }

  @override
  String doPinnedNextIn(String duration) {
    return '$duration后';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个行动',
      zero: '没有行动',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个到期',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => '自动检查更新';

  @override
  String get updatesAutomaticSubtitle =>
      'Trayzero 每天向 trayzero.app 查询一次最新版本，不会发送任何关于你或你的列表的信息。';

  @override
  String get updatesCheckNow => '检查更新';

  @override
  String get updatesChecking => '正在检查…';

  @override
  String get updatesUpToDate => '已是最新版本';

  @override
  String get updatesCheckFailed => '无法检查更新，请稍后再试。';

  @override
  String updateAvailableTitle(String version) {
    return 'Trayzero $version 现已推出';
  }

  @override
  String get updateAvailableBody => '下载新版本，然后打开它进行安装。';

  @override
  String get updateCriticalBody => '此更新修复了一个重要问题，请尽快安装。';

  @override
  String get updateDownload => '下载';

  @override
  String get updateSkipVersion => '跳过此版本';

  @override
  String get updateLater => '稍后';

  @override
  String get updateReleaseNotes => '发行说明';

  @override
  String get filterContextAll => '全部';

  @override
  String get filterClearContext => '清除情境筛选';

  @override
  String get filterArea => '领域';

  @override
  String get filterAreaAll => '全部';

  @override
  String filterShownOfTotal(int shown, int total) {
    return '显示 $total 项中的 $shown 项';
  }

  @override
  String get filterAddedBy => '添加者';

  @override
  String filterAddedByValue(String who) {
    return '添加者：$who';
  }

  @override
  String get filterAddedByAnyone => '所有人';

  @override
  String get filterAddedByMe => '我';

  @override
  String get filterAddedByAssistants => '助手';

  @override
  String get filterShowAll => '显示全部';

  @override
  String get filterNothingAddedByYou => '这里没有你添加的内容';

  @override
  String get inboxSelectThese => '选择这些';

  @override
  String engageUpcomingStarts(String date) {
    return '$date 开始';
  }

  @override
  String get itemRowNoEstimate => '未估计时间';

  @override
  String get projectsSortTooltip => '排序项目';

  @override
  String projectsSortButton(String order) {
    return '排序：$order';
  }

  @override
  String get projectsSortName => '名称';

  @override
  String get projectsSortRecent => '最近更改';

  @override
  String get checklistTitle => '检查清单';

  @override
  String checklistProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get checklistAdd => '添加检查清单';

  @override
  String get checklistAddItem => '添加条目';

  @override
  String get checklistNewItem => '新条目';

  @override
  String get checklistRemoveItem => '移除条目';

  @override
  String get checklistItemRemoved => '条目已移除。';

  @override
  String get checklistUntickAll => '全部取消勾选';

  @override
  String get checklistDelete => '删除检查清单';

  @override
  String get checklistDeleted => '检查清单已删除。';

  @override
  String get checklistTurnIntoProject => '转为项目';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已转为包含 $count 个行动的项目。',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将 $count 行转为检查清单',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone => '已从备注移到检查清单。';

  @override
  String get checklistAllTicked => '已全部勾选。';

  @override
  String get checklistShow => '显示检查清单';

  @override
  String get checklistHide => '隐藏检查清单';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get assistantsPlanPhase => '目前階段';

  @override
  String get assistantsPlanLeaving => '移出下一步行動';

  @override
  String get assistantsPlanEntering => '加入下一步行動';

  @override
  String get assistantsPlanEnd => '末尾';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get add => '新增';

  @override
  String get ok => '確定';

  @override
  String get next => '下一步';

  @override
  String get back => '返回';

  @override
  String get skip => '跳過';

  @override
  String get done => '完成';

  @override
  String get undo => '復原';

  @override
  String get retry => '重試';

  @override
  String get settings => '設定';

  @override
  String get enable => '啟用';

  @override
  String get none => '無';

  @override
  String get notSet => '未設定';

  @override
  String get search => '搜尋';

  @override
  String get select => '選擇';

  @override
  String get selectItemsHint => '點一下要變更的項目';

  @override
  String get selectAll => '全選';

  @override
  String get selectNone => '取消全選';

  @override
  String get inbox => '收件匣';

  @override
  String get projects => '專案';

  @override
  String get review => '回顧';

  @override
  String get more => '更多';

  @override
  String get navInbox => '收件匣';

  @override
  String get navDo => '執行';

  @override
  String get navProjects => '專案';

  @override
  String get navReview => '回顧';

  @override
  String get navMore => '更多';

  @override
  String get capture => '收集';

  @override
  String get clarify => '釐清';

  @override
  String get organize => '整理';

  @override
  String get reflect => '回顧';

  @override
  String get engage => '執行';

  @override
  String get nextAction => '下一步行動';

  @override
  String get waitingFor => '等待中';

  @override
  String get someday => '將來';

  @override
  String get somedayMaybe => '將來 / 也許';

  @override
  String get reference => '參考資料';

  @override
  String get calendar => '行事曆';

  @override
  String get project => '專案';

  @override
  String get completed => '已完成';

  @override
  String get scheduled => '已排程';

  @override
  String get needsClarifying => '待釐清';

  @override
  String get howGtdWorks => 'GTD 如何運作';

  @override
  String get whatIsGtd => '什麼是 GTD？';

  @override
  String get onboardingPage1Title => '把它從腦袋裡清出來';

  @override
  String get onboardingPage1Body =>
      '任何讓你分心的事情——一件任務、一個點子、一份擔憂——都先放進收件匣。目的是騰空腦袋，不是急著整理。';

  @override
  String get onboardingPage2Title => '一次釐清一件事';

  @override
  String get onboardingPage2Body =>
      '處理流程會帶你按 GTD 決策樹逐項釐清：可執行嗎？兩分鐘內能搞定？要委派？是專案？還是下一步行動？';

  @override
  String get onboardingPage3Title => '有時間就去執行';

  @override
  String get onboardingPage3Body => '「執行」標籤會按情境、精力和可用時間篩選下一步行動，讓你隨時知道現在可以做什麼。';

  @override
  String get onboardingPage4Title => '回顧讓系統值得信賴';

  @override
  String get onboardingPage4Body => '每週回顧讓系統保持誠實。每週一次，過一遍所有清單，清空收件匣，預覽未來。';

  @override
  String get onboardingSeedTitle => '準備就緒';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return '預設情境（@phone、@computer、@errands、@home、@office、@anywhere、@waiting）已經為你預先設定好。可以在「$more → $contexts」裡新增或修改。';
  }

  @override
  String get onboardingSeedSampleLabel => '新增範例專案';

  @override
  String get onboardingSeedSampleSubtitle => '新增一個入門專案和幾個事項，讓 App 不至於一片空白。';

  @override
  String get projectSectionActive => '進行中';

  @override
  String get projectSectionUnfiled => '未歸類';

  @override
  String get projectSectionOnHold => '擱置';

  @override
  String get projectSectionDropped => '已放棄';

  @override
  String get sampleProjectTitle => '充分運用 GTD';

  @override
  String get sampleProjectOutcome => '每天把收件匣處理到零，並在每週五進行每週回顧。';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return '在「$more」中閱讀「$guide」';
  }

  @override
  String get sampleItemEmptyEmail => '把我的郵件收件匣清空到這裡';

  @override
  String get sampleItemScheduleReview => '安排每週五重複的每週回顧';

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
  String get onboardingFinish => '開始吧';

  @override
  String get inboxEmptyTitle => '收件匣清零';

  @override
  String get inboxEmptyMessage => '沒有需要釐清的事項。點「收集」把腦子裡的事情全倒出來——稍後再處理。';

  @override
  String get inboxEmptyMessageDesktop => '沒有需要釐清的事項。按一下「收集」把腦子裡的事情全倒出來——稍後再處理。';

  @override
  String get inboxEmptyAction => '去收集一些';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項待釐清',
      one: '$count 項待釐清',
      zero: '沒有待釐清的事項',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => '編輯全部詳情';

  @override
  String get processInbox => '處理收件匣';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '刪除 $count 項？',
      one: '刪除 $count 項？',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody => '這會永久刪除事項及其附件，無法撤銷。';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已刪除 $count 項。',
      one: '已刪除 $count 項。',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已完成 $count 項。',
      one: '已完成 $count 項。',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已歸入專案 $count 項。',
      one: '已歸入專案 $count 項。',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 項關聯到專案，仍留在收件匣待釐清。',
      one: '已將 $count 項關聯到專案，仍留在收件匣待釐清。',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 項移至$destination。',
      one: '已將 $count 項移至$destination。',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return '已選 $count 項';
  }

  @override
  String captureShowProjects(int count) {
    return '查看全部 $count 個專案';
  }

  @override
  String get captureTitle => '清空大腦';

  @override
  String get captureHint => '你在想什麼？';

  @override
  String get captureToInbox => '收集到收件匣';

  @override
  String get captureNotesHint => '備註（選填）';

  @override
  String get captureEmptyError => '請輸入要收集的內容';

  @override
  String get captureSubmit => '加入收件匣';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '將 $count 項加入收件匣',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項，每行一項',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => '保留為一項';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '依逗號拆成 $count 項？',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => '拆分';

  @override
  String get captureNotesEachItem => '備註會新增到每一項';

  @override
  String get dictate => '語音輸入';

  @override
  String get stopDictation => '停止語音輸入';

  @override
  String get dictationUnavailable => '語音輸入暫不可用。你仍然可以輸入要收集的內容。';

  @override
  String get processTitle => '處理收件匣';

  @override
  String get processCompleteTitle => '收件匣清零！';

  @override
  String get processCompleteNoItems => '沒有需要釐清的事項。';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return '你歸檔了 $filed 項，2 分鐘內順手做掉 $doneNow 項，扔掉 $trashed 項。做得漂亮。';
  }

  @override
  String processStepCounter(int step, int total) {
    return '第 $step 步 / 共 $total 步';
  }

  @override
  String processItemsRemaining(int count) {
    return '剩 $count 項';
  }

  @override
  String get previousStepTooltip => '上一步';

  @override
  String get skipItemTooltip => '跳過';

  @override
  String get actionableQuestion => '需要採取行動嗎？';

  @override
  String get actionableYes => '需要——有事要做';

  @override
  String get thirdTab => '第三個分頁';

  @override
  String get referenceInReview => '可從「回顧」開啟參考資料。';

  @override
  String get projectsInMore => '可從「更多」開啟專案。';

  @override
  String get referenceRename => '重新命名分組';

  @override
  String get referenceRemove => '移除分組';

  @override
  String referenceRemoveTitle(String name) {
    return '移除「$name」？';
  }

  @override
  String referenceRemoveBody(int count) {
    return '將回到未分組的參考資料：$count 筆。';
  }

  @override
  String get referenceNameTaken => '已有同名分組。';

  @override
  String get referenceFindSection => '尋找分組';

  @override
  String get referenceSearchHint => '搜尋分組、項目和備註';

  @override
  String referenceCreateNamed(String name) {
    return '建立「$name」';
  }

  @override
  String get referenceNewSectionAction => '新增分組…';

  @override
  String get actionableReference => '不需要——留作參考';

  @override
  String get actionableSomeday => '不需要——將來 / 也許';

  @override
  String get actionableTrash => '丟棄';

  @override
  String get twoMinQuestion => '可以在 2 分鐘內完成嗎？';

  @override
  String get twoMinYes => '能——我現在就做';

  @override
  String get delegateQuestion => '可以讓別人去做嗎？';

  @override
  String get waitingOnPromptTitle => '在等誰？';

  @override
  String get waitingOnPromptHint => '人名或系統';

  @override
  String get recurrencePrompt => '重複？';

  @override
  String get recurrenceOff => '不重複';

  @override
  String get capturedLabel => '已收集';

  @override
  String get processEditCaptured => '編輯標題和備註';

  @override
  String get clarifyNotActionable => '無需行動';

  @override
  String get clarifyActionableLadder => '需要行動：第一個回答「是」的問題';

  @override
  String get clarifyMultiStepQuestion => '需要多個步驟嗎？';

  @override
  String get clarifyDayQuestion => '需要在特定日期做嗎？';

  @override
  String get clarifyDoItNow => '現在就做';

  @override
  String get clarifyKeepAsReference => '留作參考';

  @override
  String get clarifyFileWaiting => '移到等待中';

  @override
  String clarifyCapturedOn(String date) {
    return '收集於 $date';
  }

  @override
  String get clarifyMoveHint => '跳到其他事項';

  @override
  String get listKeysMoveHint => '移動';

  @override
  String get showKeyHints => '顯示按鍵提示';

  @override
  String get hideKeyHints => '隱藏按鍵提示';

  @override
  String get keySpace => '空白鍵';

  @override
  String get engageTitle => '現在去做';

  @override
  String engageUpcomingCount(int count) {
    return '$count 個待開始的行動';
  }

  @override
  String engageNextAvailable(String date) {
    return '下一個行動可於$date開始。';
  }

  @override
  String get engageViewUpcoming => '查看待開始的行動';

  @override
  String get engageUpcomingTitle => '待開始的行動';

  @override
  String get engageEmptyTitle => '還沒有下一步行動';

  @override
  String get engageEmptyMessage => '先收集一些事項或處理收件匣，下一步行動清單就會建立起來。';

  @override
  String get engageInlineEmpty => '暫無下一步行動 — 先收集一些事項或處理收件匣。';

  @override
  String get engageOpenInbox => '打開收件匣';

  @override
  String get engageNoMatchTitle => '沒有符合的項目';

  @override
  String get hardLandscape => '行事曆';

  @override
  String get hardLandscapeSubtitle => '今日到期及逾期';

  @override
  String get filterAllContexts => '全部情境';

  @override
  String get filterNoContext => '無情境';

  @override
  String get filterAnyTime => '任意時長';

  @override
  String get filterUnder5m => '< 5 分鐘';

  @override
  String get filterUnder15m => '< 15 分鐘';

  @override
  String get filterUnder30m => '< 30 分鐘';

  @override
  String get filterUnder1h => '< 1 小時';

  @override
  String get filterAnyEnergy => '任意精力';

  @override
  String get filterTime => '時間';

  @override
  String get filterTimeAny => '不限';

  @override
  String get filterEnergyAny => '不限';

  @override
  String get dayLineLabel => '今日行事曆';

  @override
  String dayLineFitButton(String duration, String title) {
    return '距離$title還有$duration。顯示時間內可完成的事項';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '距離$title還有$duration';
  }

  @override
  String dayLineFitActive(String duration) {
    return '顯示 $duration 內可完成的事項';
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
  String get projectsTitle => '專案';

  @override
  String get newProject => '新增專案';

  @override
  String get organizeLooseActionsTooltip => '整理散落的行動';

  @override
  String get projectsEmptyTitle => '還沒有專案';

  @override
  String get projectsEmptyMessage =>
      '專案是任何需要多步驟才能達成的成果。建立專案把相關的下一步行動歸到一起，朝著明確的結果穩步推進。';

  @override
  String get projectMissingNextAction => '未定義下一步行動';

  @override
  String get organizeActionsTitle => '整理行動';

  @override
  String get organizeEmptyTitle => '沒有散落的行動';

  @override
  String get organizeEmptyMessage => '每個下一步行動都已歸屬到專案。新的未歸屬行動會出現在這裡等待整理。';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '將 $count 項歸入專案',
      one: '將 $count 項歸入專案',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => '新增下一步行動';

  @override
  String get addNextActionHint => '例如：把時程表郵件寄給小李';

  @override
  String projectActionAdded(String title) {
    return '已新增：$title';
  }

  @override
  String get addExistingActions => '加入已有的行動';

  @override
  String get noUnassignedActionsMessage => '沒有可加入的未歸屬行動。';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新增 $count 項',
      one: '新增 $count 項',
    );
    return '$_temp0';
  }

  @override
  String get editProject => '編輯專案';

  @override
  String get projectName => '專案名稱';

  @override
  String get projectNameHint => '例如：上線新官網';

  @override
  String get projectNameRequired => '請輸入專案名稱';

  @override
  String get areaOfFocusOptional => '職責範圍（選填）';

  @override
  String get projectDefaultContext => '新行動的預設情境';

  @override
  String get unfiledOption => '— 未歸類 —';

  @override
  String get dueDate => '截止日期';

  @override
  String get deleteProjectConfirmTitle => '刪除專案？';

  @override
  String get deleteProjectWarning => '歸屬到此專案的事項會變成游離狀態，但不會被刪除。';

  @override
  String get addActionFab => '新增行動';

  @override
  String get projectOutcomeHint => '「完成」是什麼樣子？';

  @override
  String get outcomeSection => '成果';

  @override
  String get nextActionsSection => '下一步行動';

  @override
  String get noNextActionsMessage => '還沒有下一步行動。';

  @override
  String get statusTooltip => '狀態';

  @override
  String get reviewTitle => '回顧';

  @override
  String get weeklyReviewCardTitle => '每週回顧';

  @override
  String get weeklyReviewCardSubtitle => '過一遍收件匣、清單和專案。讓系統始終值得信賴的儀式。';

  @override
  String get calendarEmpty => '沒有與特定日期掛鉤的事項。';

  @override
  String get waitingForEmpty => '沒有委派出去的事項。';

  @override
  String get somedayEmpty => '沒有「將來 / 也許」的事項。';

  @override
  String get referenceEmpty => '尚無參考資料';

  @override
  String get referenceEmptyMessage => '將收件匣中的項目釐清為參考資料，即可存放在這裡，也可放入分區。';

  @override
  String get completedThisWeek => '本週已完成';

  @override
  String get completedThisWeekEmpty => '本週還沒有完成任何事項。';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項',
      one: '$count 項',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => '需要重新決定';

  @override
  String get calendarTodayAndUpcoming => '今天及之後';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項已逾期',
      one: '$count 項已逾期',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => '騰空腦袋';

  @override
  String get reviewStep1Body => '把所有讓你分心的事情都收集到收件匣裡，系統才值得信賴。';

  @override
  String get reviewStep2Title => '把收件匣處理到零';

  @override
  String get reviewStep2Body => '按決策樹釐清每一條收集到的事項，直到收件匣清空。';

  @override
  String get reviewStep3Title => '回顧下一步行動清單';

  @override
  String get reviewStep3Body => '把每條行動都過一遍。做完了？標記完成。過時了？修改或刪除。仍是下一步？保留。';

  @override
  String get reviewStep4Title => '回顧等待清單';

  @override
  String get reviewStep4Body => '對方有回應了嗎？要不要催一下？更新或移除。';

  @override
  String get reviewStep5Title => '回顧每一個專案';

  @override
  String get reviewStep5Body =>
      '回顧每個專案的預期成果。為停滯的專案新增下一步行動、暫停專案，或標記為完成。等待中的事項和已安排的工作也算作進展。';

  @override
  String get reviewStep6Title => '回顧與展望';

  @override
  String get reviewStep6Body => '上週的行事曆事項有需要跟進的嗎？接下來兩週有什麼現在可以提前準備的嗎？';

  @override
  String get reviewStep7Title => '回顧「將來 / 也許」';

  @override
  String get reviewStep7Body => '裡面有哪些值得現在投入？把它們升級成專案或下一步行動。';

  @override
  String reviewStepCounter(int step, int total) {
    return '第 $step 步 / 共 $total 步';
  }

  @override
  String reviewNextStep(String step) {
    return '下一步：$step';
  }

  @override
  String get finishReview => '完成回顧';

  @override
  String get reviewCompleteSnackbar => '每週回顧已完成';

  @override
  String get searchHint => '搜尋事項、備註';

  @override
  String get commandPaletteTitle => '搜尋與指令';

  @override
  String get commandPaletteHint => '搜尋事項，或輸入指令';

  @override
  String get commandPaletteGoTo => '前往';

  @override
  String get commandPaletteActions => '動作';

  @override
  String get commandPaletteItems => '事項';

  @override
  String get commandPaletteShowAllInSearch => '在搜尋中查看全部';

  @override
  String get commandPaletteStartReview => '開始每週回顧';

  @override
  String get commandPaletteSelectedItem => '所選事項';

  @override
  String get commandPaletteSetDueDate => '設定截止日期';

  @override
  String get searchMinChars => '至少輸入兩個字元';

  @override
  String get clearFilters => '清除篩選';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String searchNoResults(String query) {
    return '沒有符合「$query」的結果';
  }

  @override
  String get searchNoMatchTitle => '沒有符合的項目';

  @override
  String get searchNoMatchMessage => '目前篩選條件下沒有結果。試著放寬篩選或清除篩選。';

  @override
  String get filterAllProjects => '全部專案';

  @override
  String get filterCompleted => '已完成';

  @override
  String get statusInbox => '收件匣';

  @override
  String get statusNext => '下一步';

  @override
  String get statusWaiting => '等待中';

  @override
  String get statusSomeday => '將來';

  @override
  String get statusReference => '參考資料';

  @override
  String get appearanceSection => '外觀';

  @override
  String get themeLabel => '主題';

  @override
  String get themeFollowSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get hapticFeedback => '觸覺回饋';

  @override
  String get homeScreenWidgetsSection => '主畫面小工具';

  @override
  String get widgetAuto => '自動';

  @override
  String get widgetBackground => '背景';

  @override
  String get widgetOpacity => '背景不透明度';

  @override
  String get widgetForeground => '文字和圖示';

  @override
  String get widgetTransparent => '透明';

  @override
  String get widgetSolid => '不透明';

  @override
  String get widgetResetColors => '重設顏色';

  @override
  String get widgetContrastOverride => '不透明度達到 75% 時，文字和圖示會自動調整顏色，與背景形成對比。';

  @override
  String get widgetContrastHint => '請依照桌布選擇對比鮮明的淺色或深色文字。';

  @override
  String get widgetClockLabel => '顯示時間和日期';

  @override
  String get widgetTextLabel => '小工具文字';

  @override
  String get widgetTextStandard => '標準';

  @override
  String get widgetTextCompact => '緊湊';

  @override
  String get widgetTextDescription => '緊湊模式可顯示更多工作。小工具仍會依照手機的文字大小。';

  @override
  String get languageLabel => '語言';

  @override
  String get languageFollowSystem => '跟隨系統';

  @override
  String get firstWeekdayLabel => '每週的第一天';

  @override
  String get firstWeekdaySystem => '自動';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day（依裝置地區）';
  }

  @override
  String get contextsLabel => '情境';

  @override
  String get areasOfFocusLabel => '職責範圍';

  @override
  String get sidebarActiveProjects => '進行中的專案';

  @override
  String get widenSidebar => '加寬側邊欄';

  @override
  String get narrowSidebar => '縮窄側邊欄';

  @override
  String get sidebarWidth => '側邊欄寬度';

  @override
  String get calendarSyncLabel => '行事曆同步';

  @override
  String get remindersSection => '提醒';

  @override
  String get weeklyReviewNudge => '每週回顧提醒';

  @override
  String get weeklyReviewNudgeDescription => '每週五下午 4 點輕輕提醒一下。';

  @override
  String get remindBeforeDue => '在到期前提醒我';

  @override
  String get remindBeforeDueOff => '關閉 · 僅在到期時提醒';

  @override
  String get deferSurfaceLabel => '未設時間的事項提醒時間';

  @override
  String get deferSurfaceDescription => '適用於開始日期、截止日期和全天事項';

  @override
  String get checkingNotificationStatus => '正在檢查通知狀態…';

  @override
  String exportBackupError(String error) {
    return '匯出失敗：$error';
  }

  @override
  String get weeklyBackupReminder => '每週備份提醒';

  @override
  String get weeklyBackupReminderDescription => '每週日早上提醒我匯出並儲存備份。';

  @override
  String notificationDueTitle(String title) {
    return '截止：$title';
  }

  @override
  String notificationSoonTitle(String title) {
    return '即將截止：$title';
  }

  @override
  String notificationReadyTitle(String title) {
    return '可以開始：$title';
  }

  @override
  String get notificationReadyBody => '延遲的事項現在可以處理了。';

  @override
  String get notificationWeeklyReviewTitle => '每週回顧時間到了';

  @override
  String get notificationWeeklyReviewBody => '過一遍收件匣、清單和專案，讓你的系統保持可靠。';

  @override
  String get notificationBackupTitle => '備份你的 Trayzero 資料';

  @override
  String notificationBackupBody(String more, String backup) {
    return '打開$more → $backup，把副本儲存到這台裝置以外的地方。';
  }

  @override
  String get notificationActionSnooze => '1 天後提醒';

  @override
  String get notificationActionSnooze10Minutes => '10 分鐘後提醒';

  @override
  String get notificationActionSnooze1Hour => '1 小時後提醒';

  @override
  String get notificationActionSnoozeTomorrow => '明天提醒';

  @override
  String get notificationActionDoneShort => '完成';

  @override
  String get notificationActionSnooze10MinutesShort => '10 分鐘後';

  @override
  String get notificationActionSnooze1HourShort => '1 小時後';

  @override
  String get notificationActionSnoozeTomorrowShort => '明天';

  @override
  String get snoozeRemindsAgain => '再次提醒';

  @override
  String get snoozeCancel => '取消再次提醒';

  @override
  String get notificationActionDone => '標記為完成';

  @override
  String get notificationActionMoveToNextActions => '移到下一步行動';

  @override
  String get notificationActionStartReview => '開始回顧';

  @override
  String get notificationActionBackUpNow => '立即備份';

  @override
  String get notificationChannelName => '提醒';

  @override
  String get notificationChannelDescription => 'Trayzero 的任務和回顧提醒';

  @override
  String get importConfirmTitle => '匯入這份備份？';

  @override
  String importConfirmBody(String sections) {
    return '這將新增或更新 $sections。\n\n相同 id 的現有條目會被備份中的版本覆蓋，無法撤銷。';
  }

  @override
  String get importButton => '匯入';

  @override
  String get importFromPasteTitle => '貼上備份 JSON';

  @override
  String get importFromPasteDescription => '也可以直接貼上備份文字。';

  @override
  String get pasteBackupHint => '貼上備份 JSON…';

  @override
  String get crashReports => '傳送當機報告';

  @override
  String get crashReportsDescription =>
      '透過 Sentry 傳送匿名的當機與錯誤報告。不收集任何個人資料。預設關閉。';

  @override
  String get crashReportsEnabled => '當機報告將在下次啟動時傳送';

  @override
  String get crashReportsDisabled => '已關閉當機報告';

  @override
  String get showOnboardingAgain => '重新查看引導';

  @override
  String get versionLabel => '版本';

  @override
  String get settingsFooter =>
      '本地優先。你的資料儲存在這台裝置上。靈感來自 David Allen 的《搞定》（GTD）方法論。';

  @override
  String get editTitle => '編輯';

  @override
  String get saveError => '無法儲存變更，請重試。';

  @override
  String get savedIndicator => '已儲存';

  @override
  String get inspectorSaving => '正在儲存…';

  @override
  String get inspectorNotSaved => '未儲存';

  @override
  String get titleLabel => '標題';

  @override
  String get titleRequired => '請輸入標題';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return '標題不能為空。離開後將保留「$title」。';
  }

  @override
  String get notesLabel => '備註';

  @override
  String get statusSection => '狀態';

  @override
  String get contextSection => '情境';

  @override
  String get energySection => '精力';

  @override
  String get timeEstimateSection => '預估耗時';

  @override
  String get waitingOnSection => '等待對象';

  @override
  String get waitingOnHint => '你在等誰或等什麼？';

  @override
  String get projectSection => '專案';

  @override
  String get datesSection => '日期';

  @override
  String get dueLabel => '截止';

  @override
  String get dueByLabel => '完成期限';

  @override
  String dueByDate(String date) {
    return '須在 $date 前完成';
  }

  @override
  String get deadlineBeforeStart => '截止日期不能早於開始日期。';

  @override
  String get deferUntilLabel => '延遲到';

  @override
  String get repeatSection => '重複';

  @override
  String get recurrenceNeedsDeferHint => '在上方新增「延遲到」日期才能啟用重複——重複機制是把這個日期往後順延。';

  @override
  String get recurrenceNeedsDueDateHint =>
      '在上方新增截止或延遲日期才能啟用重複——重複機制是把這個日期往後順延。';

  @override
  String get recurrenceExplanation => '完成這一項後，下一個實例會按順延後的日期出現。';

  @override
  String get recurrenceNoDateNextActionError =>
      '這一項設定了重複，但沒有「延遲到」日期，完成後不會產生下一次。請在上方新增延遲日期，或把重複設為關閉。';

  @override
  String get recurrenceNoDateError =>
      '這一項設定了重複，但沒有截止或延遲日期，完成後不會產生下一次。請在上方新增日期，或把重複設為關閉。';

  @override
  String get attachmentsSection => '附件';

  @override
  String get markComplete => '標記完成';

  @override
  String get inspectorMove => '移動…';

  @override
  String get moreDetails => '更多詳細資料';

  @override
  String get reopen => '重新打開';

  @override
  String get deleteItemConfirmTitle => '刪除該事項？';

  @override
  String get deleteItemConfirmBody => '此操作無法撤銷。';

  @override
  String get completeError => '無法完成此事項。';

  @override
  String get reopenError => '無法重新打開此事項。';

  @override
  String get remindersBlockedWarning => '系統設定中已封鎖通知——這條不會提醒你。';

  @override
  String get remindersOffWarning => '提醒已關閉——這條不會提醒你。';

  @override
  String get preciseReminderOffWarning => '精確提醒時間已關閉——短時提醒可能延遲。';

  @override
  String get allowExactAlarms => '允許精確鬧鐘';

  @override
  String get noContextsAvailable => '還沒有情境——可以在「設定」裡新增。';

  @override
  String get noActiveProjects => '還沒有進行中的專案。';

  @override
  String get attachmentPhoto => '照片';

  @override
  String get attachmentCamera => '相機';

  @override
  String get attachmentVoiceMemo => '語音備忘';

  @override
  String get attachmentStop => '停止';

  @override
  String get remove => '移除';

  @override
  String get imageViewerClose => '關閉';

  @override
  String imageViewerCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String attachmentPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張相片',
    );
    return '$_temp0';
  }

  @override
  String attachmentAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 則語音備忘',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => '關注領域';

  @override
  String get useProjectArea => '使用專案的領域';

  @override
  String projectAreaName(String name) {
    return '$name（繼承自專案）';
  }

  @override
  String get filterNoArea => '無領域';

  @override
  String get filterAllAreas => '所有領域';

  @override
  String get areasUsage => '在任務和專案詳細資料中設定領域。在下一步行動中使用領域篩選器切換。';

  @override
  String get areasTitle => '職責範圍';

  @override
  String get newArea => '新增範圍';

  @override
  String get renameArea => '重新命名範圍';

  @override
  String get areasEmptyMessage => '建立家庭、學習或個人等領域，將任務和專案分組。';

  @override
  String get areaNameHint => '例如：健康、事業、家庭';

  @override
  String deleteAreaConfirmTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String get deleteAreaWarning => '任務和專案會保留，與此領域的關聯將被清除。';

  @override
  String get contextsTitle => '情境';

  @override
  String get newContext => '新增情境';

  @override
  String get editContext => '編輯情境';

  @override
  String get contextsEmptyMessage =>
      '還沒有情境。情境用來標記行動要在哪裡或借助什麼完成（@phone、@home、@errands）。';

  @override
  String get nameLabel => '名稱';

  @override
  String get iconLabel => '圖示';

  @override
  String get colorLabel => '顏色';

  @override
  String deleteContextConfirmTitle(String name) {
    return '刪除 $name？';
  }

  @override
  String get deleteContextWarning => '使用此情境的事項會失去該情境。';

  @override
  String get contextNameTaken => '已有同名情境。';

  @override
  String get calendarSyncTitle => '行事曆同步';

  @override
  String get calendarSyncIntro =>
      '把帶截止日期的事項同步到系統行事曆，並把標記「#gtd」的行事曆事件拉回 Trayzero 收件匣。';

  @override
  String get enableCalendarSync => '啟用行事曆同步';

  @override
  String get targetCalendar => '目標行事曆';

  @override
  String get calendarAccessDenied => '已拒絕存取行事曆。請授予權限才能選擇目標行事曆。';

  @override
  String get grantCalendarAccess => '授予行事曆存取權限';

  @override
  String get noCalendarsAvailable =>
      '暫時沒有可用的行事曆。如果你剛剛授權，請稍候再重試。也請確認系統「行事曆 / 帳戶」設定中你的帳戶已啟用同步。';

  @override
  String get mirrorOutAction => '把事項同步 → 行事曆';

  @override
  String get importInAction => '匯入 #gtd 事件 → 收件匣';

  @override
  String mirrorOutSuccess(int written) {
    return '已同步 $written 項到行事曆';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return '已同步 $written 項到行事曆，清理了 $removed 筆過期資料';
  }

  @override
  String importInSuccess(int count) {
    return '已匯入 $count 筆行事曆事件';
  }

  @override
  String get mirroringProgress => '正在同步…';

  @override
  String get importingProgress => '正在匯入…';

  @override
  String get calendarSyncTip =>
      '小提示：在行事曆事件標題的任意位置輸入「#gtd」，下次同步時它就會出現在你的 Trayzero 收件匣裡。';

  @override
  String get gtdDiagramTitle => 'GTD 如何運作';

  @override
  String get gtdDiagramSubtitle => '用五步把所有未了之事從腦袋裡搬到一個值得信賴的系統裡。點擊高亮的清單可以直接跳轉。';

  @override
  String get gtdDiagramSubtitleDesktop =>
      '用五步把所有未了之事從腦袋裡搬到一個值得信賴的系統裡。按一下高亮的清單可以直接跳轉。';

  @override
  String get gtdAttribution => '方法源自 David Allen · gettingthingsdone.com';

  @override
  String get youAreHere => '你在這裡';

  @override
  String get gtdStage1Body => '把所有讓你分心的事情——任務、點子、擔憂——都扔進收件匣。先不篩選，也不整理。';

  @override
  String get captureHomeScreenTitle => '從主畫面收集';

  @override
  String get captureAndroidWidgetHelp =>
      '加入收件匣小工具，即可記下想法並返回主畫面。若要顯示項目標題，請在小工具列表中選擇「收件匣列表」。';

  @override
  String get captureWidgetManual => '長按主畫面，選擇「小工具」→「Trayzero」→「Trayzero 收件匣」。';

  @override
  String get captureAddWidget => '加入收件匣小工具';

  @override
  String get captureIosWidgetHelp =>
      '長按主畫面，點一下「編輯」→「加入小工具」，搜尋「Trayzero」並選擇收件匣小工具。若要顯示項目標題，請在小工具列表中選擇「收件匣列表」。';

  @override
  String get capturePinShortcutHelp =>
      '若要一鍵使用，請建立包含 Trayzero「加入收件匣」動作的捷徑。將「文字」設為「每次詢問」，再從捷徑選單選擇「加入主畫面」。';

  @override
  String get captureShortcutsHelp =>
      '在「捷徑」中找到 Trayzero，執行「加入收件匣」，無須開啟 Trayzero 即可記錄文字。';

  @override
  String get captureOpenShortcuts => '開啟捷徑';

  @override
  String get gtdStage2Body => '一次拿一件，決定它是什麼。處理流程會帶你走完這棵決策樹：';

  @override
  String get gtdStage3Body => '結果會落到正確的清單上，從此不再裝在腦袋裡。';

  @override
  String get gtdStage3Footnote => '等待 / 行事曆 / 將來 / 參考資料都在「回顧」下。';

  @override
  String get gtdStage4Body => '定期回顧你的清單——尤其是每週回顧——讓系統始終值得信賴。';

  @override
  String get gtdStage5Body => '放心去做——按情境、時間、精力和優先順序挑選行動，心無旁騖。';

  @override
  String get decisionNotActionableQ => '不可執行？';

  @override
  String get decisionNotActionableA => '丟棄、將來 / 也許，或參考資料';

  @override
  String get decisionTwoMinQ => '2 分鐘內能搞定？';

  @override
  String get decisionTwoMinA => '現在就做';

  @override
  String get decisionDelegateQ => '該讓別人做？';

  @override
  String get decisionDelegateA => '委派 → 等待中';

  @override
  String get decisionMultiStepQ => '需要多個步驟？';

  @override
  String get decisionMultiStepA => '變成一個專案';

  @override
  String get decisionOtherwiseQ => '其他情況';

  @override
  String get decisionOtherwiseA => '定義最具體的下一步行動';

  @override
  String get supportTitle => '支持 Trayzero';

  @override
  String get supportIntro =>
      'Trayzero 完全免費，所有功能都已解鎖。如果它幫到了你，你可以略表心意——這有助於讓應用程式保持獨立、無廣告。';

  @override
  String get supportUnavailable => '支持選項暫時無法使用。';

  @override
  String get supportTipHeader => '打賞一下';

  @override
  String get supportTipSmall => '小額打賞';

  @override
  String get supportTipLarge => '大額打賞';

  @override
  String get supportSupporterYearly => '支持者 — 按年';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / 年 · 最划算 · 支持開發';
  }

  @override
  String get supportSupporterMonthly => '支持者 — 按月';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / 月 · 隨時取消';
  }

  @override
  String supportOpeningStore(String store) {
    return '正在開啟$store…';
  }

  @override
  String get supportRestoring => '正在回復購買…';

  @override
  String get supportRestore => '恢復購買';

  @override
  String get supportRestoreSubtitle => '已經是支持者了？在此裝置上恢復。';

  @override
  String get supportAutoRenewNote => '訂閱會自動續期，直到你在「設定」中取消。';

  @override
  String get legalPrivacyPolicy => '隱私政策';

  @override
  String get legalTermsOfUse => '使用條款';

  @override
  String get supportThanksTip => '非常感謝！💙';

  @override
  String get supportThanksSupporter => '你現在是支持者了——謝謝你！💙';

  @override
  String get supportRestored => '購買已恢復。歡迎回來！💙';

  @override
  String get supportRestoreNone => '找不到以往的購買紀錄。';

  @override
  String get supportBadgeYearly => '支持者 · 按年';

  @override
  String get supportBadgeMonthly => '支持者 · 按月';

  @override
  String get supportBadgeGeneric => '支持者';

  @override
  String get supportBadgeSubtitle => '感謝你讓 Trayzero 保持獨立。';

  @override
  String get calendarLookupFailed => '無法載入裝置行事曆。請在系統行事曆應用程式中檢查帳戶同步，然後返回重試。';

  @override
  String get calendarPermissionHelp => '如果沒有出現權限提示，請在應用程式設定中允許存取行事曆，然後返回此處。';

  @override
  String get calendarOpenSettings => '開啟應用程式設定';

  @override
  String get calendarSettingsFailed =>
      '無法開啟應用程式設定。請在裝置設定中找到 Trayzero 並允許存取行事曆。';

  @override
  String get calendarSelectionUnavailable => '先前選擇的行事曆已無法使用。請選擇其他行事曆。';

  @override
  String get dockIconAmber => '琥珀色';

  @override
  String get dockIconSystem => '系統';

  @override
  String get dockIcon => 'Dock 圖示';

  @override
  String get dockIconDescription =>
      '選擇 Trayzero 執行時在 Dock 中顯示的圖示。更新後，這台 Mac 會保留你的選擇。';

  @override
  String get finderIcon => '在 Finder 和搜尋中也使用此圖示';

  @override
  String get finderIconInstructions =>
      '拷貝圖示並打開 Finder。選取 Trayzero 後按 ⌘I，點一下左上角的小圖示，再按 ⌘V。更新後可能需要重複此操作。';

  @override
  String get finderIconCopyFailed => '無法拷貝圖示。請再試一次。';

  @override
  String get copyIconAndOpenFinder => '拷貝圖示並打開 Finder';

  @override
  String get appIcon => '應用程式圖示';

  @override
  String get appIconAndroidDescription =>
      '主畫面圖示可獨立於應用程式顏色選擇。啟動器可能需要片刻才能更新，也可能套用自己的色調。';

  @override
  String get appIconDescription =>
      '圖示可獨立於應用程式顏色選擇。裝置可能套用自己的色調。iOS 會在圖示變更時顯示確認提示。';

  @override
  String get appIconChangeFailed => '無法變更應用程式圖示。請在 Trayzero 開啟時重試。';

  @override
  String get textSizeLabel => '文字大小';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return '在這部電腦上放大或縮小文字和圖示。也可以按 $bigger 和 $smaller。';
  }

  @override
  String get textSizeBigger => '放大文字';

  @override
  String get textSizeSmaller => '縮小文字';

  @override
  String get textSizeDefault => '預設文字大小';

  @override
  String get textSizeReset => '重設';

  @override
  String get textSizeSearchTerms => '縮放, zoom, 字型, 字級';

  @override
  String get appColor => '應用程式顏色';

  @override
  String get appColorDescription => '適用於淺色和深色模式。GTD 清單顏色的含義保持不變。';

  @override
  String get paletteAmber => 'Trayzero 琥珀色 — 預設';

  @override
  String get paletteBlue => '藍色';

  @override
  String get paletteCyan => '青藍色';

  @override
  String get paletteTeal => '青色';

  @override
  String get paletteGreen => '綠色';

  @override
  String get paletteViolet => '紫色';

  @override
  String get paletteRose => '玫瑰色';

  @override
  String get appIconNotificationNote =>
      'Android 通知在排程提醒時使用所選應用程式圖示的顏色。現有通知會在重新排程時更新。部分裝置可能顯示原始應用程式圖示。';

  @override
  String get appearanceSaveFailed => '無法儲存外觀設定，已還原之前的設定。';

  @override
  String mirrorOutPendingCleanup(int count) {
    return '還有 $count 個行事曆事件需要清理。請再次同步以重試。';
  }

  @override
  String get weeklyReviewResume => '繼續每週回顧';

  @override
  String get weeklyReviewStartOver => '重新開始';

  @override
  String get weeklyReviewStartOverTitle => '要重新開始每週回顧嗎？';

  @override
  String get weeklyReviewStartOverBody =>
      '這次回顧的進度將被清除，並從第一步重新開始。你對事項和專案所做的變更會保留。';

  @override
  String get weeklyReviewProgressSaved => '離開頁面後，回顧進度仍會保留。';

  @override
  String get weeklyReviewSaveError => '無法儲存回顧進度，請重試。';

  @override
  String get weeklyReviewActionError => '無法儲存此項變更，請重試。';

  @override
  String get weeklyReviewListEmpty => '這裡沒有需要回顧的事項。';

  @override
  String get weeklyReviewProjectAwaiting => '等待中或已安排的事項正在推動此專案。';

  @override
  String get weeklyReviewProjectMoving => '已確定下一步行動';

  @override
  String get weeklyReviewOpenProject => '開啟專案';

  @override
  String get processTwoMinNo => '否 — 繼續釐清';

  @override
  String get twoMinRule => '兩分鐘法則：如果完成比記錄更省時，就馬上做。';

  @override
  String get delegateYes => '是 — 委派給他人並等待回覆';

  @override
  String get delegateNo => '否 — 由我來做';

  @override
  String get singleStepQuestion => '這是一個具體的單步行動嗎？';

  @override
  String get singleStepYes => '是 — 一個下一步行動';

  @override
  String get singleStepProject => '否 — 這是一個專案';

  @override
  String get processCreateAndSetUpProject => '建立並設定專案';

  @override
  String get processCreateProjectAndContinue => '建立並繼續';

  @override
  String get processBackToInbox => '返回收件匣處理';

  @override
  String get projectOriginalCapture => '原始記錄';

  @override
  String get projectRule => '專案是需要多個行動步驟、並能在一年內完成的成果。';

  @override
  String get deferQuestion => '什麼時候可以做？';

  @override
  String get deferAsap => '現在可做';

  @override
  String get deferCalendar => '在特定日期或時間';

  @override
  String get deferChooseDate => '延後到指定日期';

  @override
  String get processDetailsTitle => '新增詳細資料';

  @override
  String get processFileNextAction => '儲存為下一步行動';

  @override
  String get processFileCalendar => '儲存到行事曆';

  @override
  String minutesShort(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String minutesCompact(int minutes) {
    return '$minutes分鐘';
  }

  @override
  String deferredUntilSummary(String date) {
    return '延後到 $date';
  }

  @override
  String get recurrenceDaily => '每天';

  @override
  String get recurrenceWeekly => '每週';

  @override
  String get recurrenceMonthly => '每月';

  @override
  String get recurrenceYearly => '每年';

  @override
  String get createProject => '建立';

  @override
  String get projectPickerTitle => '移入專案';

  @override
  String get projectMoved => '已移入專案。';

  @override
  String get projectDetached => '已從專案移除。';

  @override
  String get noProject => '無專案';

  @override
  String repeatNumberRangeError(int minimum) {
    return '請輸入 $minimum 到 999 之間的數字。';
  }

  @override
  String get decreaseRepeatInterval => '縮短重複間隔';

  @override
  String get increaseRepeatInterval => '延長重複間隔';

  @override
  String get decreaseRepeatCount => '減少重複次數';

  @override
  String get increaseRepeatCount => '增加重複次數';

  @override
  String get repeatOn => '重複星期';

  @override
  String get repeatMonthlyOn => '重複日期';

  @override
  String get repeatDayOfMonth => '按日期';

  @override
  String repeatOnDayNumber(int day) {
    return '$day 日';
  }

  @override
  String get repeatLastDay => '最後一天';

  @override
  String repeatDatesPreview(String dates) {
    return '日期：$dates';
  }

  @override
  String get repeatDayOfWeek => '按星期';

  @override
  String get repeatFirst => '第一個';

  @override
  String get repeatSecond => '第二個';

  @override
  String get repeatThird => '第三個';

  @override
  String get repeatFourth => '第四個';

  @override
  String get repeatFifth => '第五個';

  @override
  String get repeatLast => '最後一個';

  @override
  String get repeatEnds => '結束條件';

  @override
  String get repeatNever => '永不結束';

  @override
  String get repeatOnDate => '指定日期';

  @override
  String get repeatAfterCount => '指定次數';

  @override
  String get weekdayListSeparator => '、';

  @override
  String get dueToday => '今天到期';

  @override
  String get reschedule => '重新安排';

  @override
  String get complete => '完成';

  @override
  String get drop => '放棄';

  @override
  String get trash => '垃圾桶';

  @override
  String itemEnergyLabel(String energy) {
    return '精力：$energy';
  }

  @override
  String waitingOnPerson(String person) {
    return '等待 $person';
  }

  @override
  String dueOverdueDays(int days) {
    return '已逾期 · $days 天';
  }

  @override
  String dueTodayAt(String time) {
    return '今天到期，$time';
  }

  @override
  String get itemRowToday => '今天';

  @override
  String get itemRowTomorrow => '明天';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day，全天';
  }

  @override
  String get itemRowOpenProject => '開啟專案';

  @override
  String selectItem(String title) {
    return '選取 $title';
  }

  @override
  String markItemDone(String title) {
    return '將 $title 標記為完成';
  }

  @override
  String repeatLastOnDate(String date) {
    return '最後一次：$date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    return '重複 $count 次後結束';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · 截至 $date';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    return '$pattern · 共 $count 次';
  }

  @override
  String recurrenceOnWeekdays(String cadence, String weekdays) {
    return '$cadence的$weekdays';
  }

  @override
  String recurrenceOnNthWeekday(
    String cadence,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'first': '第一個',
      'second': '第二個',
      'third': '第三個',
      'fourth': '第四個',
      'fifth': '第五個',
      'other': '最後一個',
    });
    return '$cadence的$_temp0$weekday';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadence的最後一天';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 天',
      one: '每天',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 週',
      one: '每週',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 個月',
      one: '每月',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 年',
      one: '每年',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => '新增並繼續';

  @override
  String captureAddedCount(int count) {
    return '已新增 $count 項到收件匣';
  }

  @override
  String get folderBackupChoose => '選擇備份資料夾';

  @override
  String get folderBackupSaving => '正在備份…';

  @override
  String get folderBackupOff => '自動備份已關閉。';

  @override
  String get folderBackupNever => '尚無成功的備份。';

  @override
  String folderBackupLastSuccess(String date) {
    return '上次備份：$date';
  }

  @override
  String get folderBackupFailed => '備份失敗。請檢查資料夾存取權限及可用空間，然後重試。';

  @override
  String get folderBackupHistoryWarning => '備份已儲存，但無法刪除較舊的備份。';

  @override
  String get folderBackupNow => '立即備份';

  @override
  String get doViewToday => '今天';

  @override
  String get doViewNextActions => '下一步行動';

  @override
  String get todayPlanCardTitle => '規劃今天';

  @override
  String get todayPlanCardBody => '選出今天要專注的事情，大約只需兩分鐘。';

  @override
  String get todayPlanAction => '規劃今天';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 項之前的事項需要決定',
    );
    return '$_temp0';
  }

  @override
  String get todayFocusHeader => '專注';

  @override
  String todayDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天已完成 $count 項',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return '預計約 $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項未估時',
    );
    return '$_temp0';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours 小時';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours 小時 $minutes 分鐘';
  }

  @override
  String durationHoursCompact(int hours) {
    return '$hours小時';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '$hours小時$minutes分鐘';
  }

  @override
  String durationHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours 小時',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes 分鐘',
    );
    return '$_temp0';
  }

  @override
  String get todayEmptyTitle => '還沒有專注事項';

  @override
  String get todayEmptyMessage => '為下一步行動加星號，承諾今天完成，或者規劃今天。';

  @override
  String get focusAddTooltip => '加入今天';

  @override
  String get focusRemoveTooltip => '從今天移除';

  @override
  String focusAddItem(String title) {
    return '將「$title」加入今天';
  }

  @override
  String focusRemoveItem(String title) {
    return '將「$title」從今天移除';
  }

  @override
  String get focusError => '無法更新今天，請重試。';

  @override
  String get planTodayIntro => '為今天要做的事加星號。保持簡短，其他事項仍留在你的清單中。';

  @override
  String get planSectionCarryOver => '之前的';

  @override
  String get planCarryOverHint => '開始今天後，未保留的事項會回到各自的清單。';

  @override
  String get planKeepAll => '全部保留';

  @override
  String get planSectionCalendar => '行事曆';

  @override
  String get planOnToday => '已在今日';

  @override
  String get planSectionWaiting => '需要跟進的等待事項';

  @override
  String get planSectionAvailable => '今天起可做';

  @override
  String get planEmpty => '暫時沒有可規劃的事項。處理收件匣以建立下一步行動。';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天專注 $count 項',
      zero: '還沒有專注事項',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => '開始今天';

  @override
  String get planDoneSnackbar => '今天已規劃好';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已規劃 · $count 項已回到清單',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError => '無法儲存計畫，請重試。';

  @override
  String get captureTipDates => '提示：可加入 @情境、#專案、+標籤，或英文日期如「tomorrow」。';

  @override
  String get captureTipSigils => '提示：可加入 @情境、#專案 或 +標籤。';

  @override
  String startsOnDate(String date) {
    return '開始於 $date';
  }

  @override
  String dueOnDate(String date) {
    return '截止 $date';
  }

  @override
  String captureChipProject(String name) {
    return '專案：$name';
  }

  @override
  String get captureKeepAsText => '保留為文字';

  @override
  String get captureRecognized => '辨識出的詳情';

  @override
  String deferUseStartDate(String date) {
    return '於 $date 開始';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return '$days 天以上無進展';
  }

  @override
  String get weeklyReviewMarkReviewed => '標記為已回顧';

  @override
  String get weeklyReviewReviewed => '已回顧';

  @override
  String weeklyReviewLastReviewed(String date) {
    return '上次回顧 $date';
  }

  @override
  String get weeklyReviewNeverReviewed => '尚未回顧';

  @override
  String get weeklyReviewLastFinishedToday => '上次完成：今天';

  @override
  String get weeklyReviewLastFinishedYesterday => '上次完成：昨天';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    return '上次完成：$days 天前';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return '已回顧 $done/$total';
  }

  @override
  String get importFromApp => '從其他 App 匯入';

  @override
  String get importSourcePlainText => '純文字 / TaskPaper';

  @override
  String get importHintTodoist => '專案選單 › 匯出為範本 › CSV，或在 設定 › 備份 中下載 ZIP。';

  @override
  String get importHintTickTick =>
      '在 TickTick 網站上：設定 › 帳號 › 備份與匯入 › 產生備份（CSV）。';

  @override
  String get importHintNirvana => '在 Nirvana 網頁版中將資料匯出為 CSV 或 JSON。';

  @override
  String get importHintOmniFocus => '選取專案，然後 編輯 › 拷貝為 TaskPaper。貼到這裡或存成檔案。';

  @override
  String get importHintPlainText =>
      'Things：拷貝待辦事項並貼到這裡，每行一個任務。僅支援基本文字匯入，不支援 Things 資料庫匯出檔案。';

  @override
  String get importChooseFile => '選擇檔案';

  @override
  String get importPasteText => '貼上文字';

  @override
  String get importPasteTitle => '貼上任務';

  @override
  String get importPasteHint => '每行一個任務。在以「:」結尾的行下縮排即可組成專案。';

  @override
  String get importPasteContinue => '預覽';

  @override
  String get importPreviewNothingYet => '目前尚未新增任何內容。';

  @override
  String get importPreviewProjects => '專案';

  @override
  String get importProjectNew => '新建';

  @override
  String get importProjectExisting => '加入既有專案';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個行動',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return '新建：$names';
  }

  @override
  String importContextsExisting(String names) {
    return '已有：$names';
  }

  @override
  String get importGoodToKnow => '須知';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '略過 $count 個已完成或已放棄的任務',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個有截止日期的行動放入行事曆',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個無法辨識的日期保留在備註中',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 條重複規則保留在備註中',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個子任務變為獨立行動',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個任務在備註中記下所屬分組',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個任務的優先順序、旗標或負責人不會匯入',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '略過 $count 列無標題的記錄',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個專案混用了循序和平行分區，現在所有分區都依序進行',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已新增 $count 個任務',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => '上次匯入';

  @override
  String get importUndoConfirmTitle => '復原這次匯入？';

  @override
  String get importUndoHint => '復原匯入會移除匯入後未變更的任務。你變更過的任務會保留。';

  @override
  String importUndoKept(int count) {
    return '已保留你變更過的 $count 個任務。';
  }

  @override
  String get importDoneBody => '改變主意了？復原只會移除這次匯入新增的內容，不影響其他。';

  @override
  String get importPrioritiesTurnedOn =>
      '已開啟行動優先順序，以便顯示匯入的優先順序。可在「更多」›「工作流程」中關閉。';

  @override
  String get importUndo => '復原匯入';

  @override
  String get importFinish => '完成';

  @override
  String get importUndoneTitle => '已復原匯入';

  @override
  String get importUndoneBody => '這次匯入新增的所有內容都已移除。';

  @override
  String get importRemindersBlockedBody => '開啟通知即可收到已匯入任務的提醒。';

  @override
  String get importRemindersFailed => '部分提醒暫時無法設定，將在下次開啟 App 時設定。';

  @override
  String importErrorUnrecognized(String source) {
    return '這看起來不是 $source 的匯出檔案。請檢查步驟後重試。';
  }

  @override
  String get importErrorNoTasks => '沒有可匯入的未完成任務。';

  @override
  String get importErrorUnreadable => '無法讀取此檔案。請選擇文字、CSV 或 ZIP 匯出檔案。';

  @override
  String get importErrorInvalidJson => '此 Mindwtr 檔案已損毀或不完整。請重新匯出備份後再試。';

  @override
  String get importErrorEncrypted =>
      '此 Mindwtr 檔案已加密，Trayzero 無法讀取。請在 Mindwtr 中使用設定 → 資料 → 匯出備份 (JSON)，而不是同步檔案。';

  @override
  String get importErrorWrite => '匯入失敗，未新增任何內容。';

  @override
  String get importErrorUndo => '無法復原匯入，請重試。';

  @override
  String get tagsAndPeopleLabel => '標籤和人員';

  @override
  String get tagsEmptyMessage =>
      '標籤可跨清單標記事項。把標籤設為人員，就能為對方保留一份要討論事項的議程。提示：記錄時輸入 +標籤。';

  @override
  String get newTag => '新增標籤';

  @override
  String get editTag => '編輯標籤';

  @override
  String get tagPersonSwitch => '人員';

  @override
  String get tagPersonSwitchHint => '保留一份要討論事項的議程';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個未完成事項',
      zero: '沒有未完成事項',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個未完成事項使用它。事項會保留，只移除標籤。',
      zero: '沒有未完成事項使用它。',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => '合併標籤？';

  @override
  String tagMergeBody(String source, String target) {
    return '「$target」已存在。要將「$source」合併進去嗎？';
  }

  @override
  String get tagMergeAction => '合併';

  @override
  String get addTag => '新增標籤';

  @override
  String get tagPickerHint => '搜尋或建立標籤';

  @override
  String tagCreate(String name) {
    return '建立「$name」';
  }

  @override
  String tagCreatePerson(String name) {
    return '建立人員「$name」';
  }

  @override
  String get tagsSection => '標籤';

  @override
  String tagChipSemantics(String name) {
    return '標籤：$name';
  }

  @override
  String personChipSemantics(String name) {
    return '人員：$name';
  }

  @override
  String removeTagTooltip(String name) {
    return '移除 $name';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另外 $count 個標籤',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => '標籤';

  @override
  String get filterAnyTag => '任意標籤';

  @override
  String get agendasTitle => '議程';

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
    return '新增要與 $name 討論的事';
  }

  @override
  String get agendaAddTooltip => '加入議程';

  @override
  String agendaEmpty(String name) {
    return '暫時沒有要與 $name 討論的事。';
  }

  @override
  String get agendaNotFound => '此人員已不存在。';

  @override
  String captureChipNewTag(String name) {
    return '新標籤：$name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › 選取 Tasks › 匯出 JSON。解壓縮下載檔案並選擇 Tasks.json。清單名稱保留在備註中，已完成任務進入「已完成」。';

  @override
  String get importDuplicateWarning =>
      '此裝置之前已匯入過完全相同的資料。再次匯入會新增重複任務。如果不需要另一份副本，請取消。';

  @override
  String get importHintThings =>
      '選擇 main.sqlite 或 Things 3 匯出資料庫資料夾的 ZIP。iPhone/iPad：設定 › 一般 › 診斷 › 輸入代碼 › 491348 › 傳送 Things 資料庫。儲存至「檔案」，解開 .aar，再將資料庫資料夾壓縮為 ZIP。Mac：拷貝前結束 Things。匯入後需重新設定重複規則與提醒。';

  @override
  String importWarnDetailsInNotes(int count) {
    return '$count 個任務的額外資訊保留在備註中';
  }

  @override
  String get importWarnThingsRecurrence =>
      '不匯入 Things 重複規則。將略過重複範本；請為匯入的任務重新設定重複規則。';

  @override
  String importWarnSourceReminders(int count) {
    return '$count 個來源提醒設定未匯入';
  }

  @override
  String get importAppleHint => '選擇此裝置上的提醒事項列表。僅匯入未完成的提醒事項。';

  @override
  String get importAppleChooseLists => '選擇列表';

  @override
  String get importAppleReloadLists => '重新載入列表';

  @override
  String get importAppleNoLists => '此裝置上沒有可用的提醒事項列表。';

  @override
  String get importAppleDenied =>
      '提醒事項存取權限已關閉。請在 iOS 設定中允許 Trayzero 存取提醒事項，然後重試。';

  @override
  String get importAppleUnavailable => '無法讀取 Apple 提醒事項，請重試。';

  @override
  String get importAppleListsChanged => '所選列表已無法使用。請重新載入列表並再次選擇。';

  @override
  String get importAppleLimits =>
      '原有 Apple 提醒事項保持不變。Apple 標籤、旗標、附件、子任務結構、優先順序及原有提醒通知不會複製。再次匯入可能產生重複任務。';

  @override
  String get importHintMicrosoftTodo => '登入以複製清單和未完成的任務。匯入前可先預覽；重複匯入可能產生重複任務。';

  @override
  String get importMicrosoftUnavailable => '此版本暫不支援從 Microsoft To Do 匯入。';

  @override
  String get importMicrosoftSignInError => 'Microsoft 登入失敗或已過期，請重新登入。';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft 未允許存取你的任務。請檢查帳戶權限或聯絡所屬組織。';

  @override
  String get importMicrosoftNetworkError =>
      '無法讀取全部 Microsoft 任務，未匯入任何內容。請檢查網路連線後重試。';

  @override
  String importWarnSourceDetails(int count) {
    return '$count 個任務包含不會匯入的附件、提醒設定或狀態。';
  }

  @override
  String get moreGroupOrganize => '整理';

  @override
  String get moreGroupPreferences => '偏好設定';

  @override
  String get skipDelegationTitle => '釐清時跳過委派';

  @override
  String get skipDelegationDescription => '在兩分鐘規則之後，直接詢問是否只需一步行動。';

  @override
  String get todaySettingTitle => '今天和每日規劃';

  @override
  String get todaySettingDescription =>
      '在「執行」中加入「今天」檢視：為要專注的項目加星號，並在每天早上規劃。可選——不用它，GTD 也照樣可行。';

  @override
  String get moreGroupData => '資料';

  @override
  String get moreGroupWorkflow => '工作流程';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已開啟 $count 項',
      zero: '全部關閉',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => '開';

  @override
  String get moreOff => '關';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => '提醒已被封鎖';

  @override
  String get moreRemindersBlockedBody => '通知已關閉，提醒無法通知你。';

  @override
  String get moreBackupFailedTitle => '備份失敗';

  @override
  String get moreBackupFailedBody => '自動備份無法儲存。請檢查資料夾和可用空間。';

  @override
  String get moreFix => '修復';

  @override
  String get moreBackupRestore => '備份與還原';

  @override
  String get moreBackupSubtitleOff => '自動備份已關閉';

  @override
  String get moreBackupSubtitleFailed => '備份失敗';

  @override
  String get moreImportSources => 'Todoist、TickTick、OmniFocus 等';

  @override
  String get moreSupportTrailing => '選用';

  @override
  String get moreSupportTrailingSupporter => '支持者';

  @override
  String get moreAboutPrivacy => '關於與隱私';

  @override
  String get moreHowGtdWorks => 'GTD 如何運作';

  @override
  String get moreNudgesGroup => '提醒推播';

  @override
  String get moreTimingGroup => '時間';

  @override
  String get moreLeadOff => '關';

  @override
  String get moreLead10 => '提前 10 分鐘';

  @override
  String get moreLead30 => '提前 30 分鐘';

  @override
  String get moreLead60 => '提前 1 小時';

  @override
  String get moreLead1440 => '提前 1 天';

  @override
  String moreLeadOther(int minutes) {
    return '提前 $minutes 分鐘';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆',
    );
    return '已還原 $_temp0記錄。';
  }

  @override
  String get moreBackupEmpty => '此備份中沒有可還原的項目。';

  @override
  String get moreCouldntOpenLink => '無法開啟連結';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version（建置 $build）';
  }

  @override
  String get supportBestValue => '最划算';

  @override
  String get importListIntro => '選擇你現在使用的任務 App。新增任何內容之前，你都會先看到預覽。';

  @override
  String get importGroupDirect => '直接連線';

  @override
  String get importGroupFile => '從匯出檔案';

  @override
  String get importGroupOther => '其他';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'CSV 範本或備份 ZIP';

  @override
  String get importSubThings => '資料庫 ZIP 或 main.sqlite';

  @override
  String get importSubTickTick => '備份 CSV';

  @override
  String importMindwtrRepeatedRows(int count) {
    return '將略過檔案中的 $count 個重複列。';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return '已匯入 $count 項。這些任務將略過。';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    return '將匯入 $total 個任務中的 $imported 個';
  }

  @override
  String importArchivedTask(String title) {
    return '「$title」已封存，將略過。';
  }

  @override
  String importArchivedTasks(int count) {
    return '將略過 $count 個已封存的任務';
  }

  @override
  String importCancelledTask(String title) {
    return '「$title」已取消，將略過。';
  }

  @override
  String importCancelledTasks(int count) {
    return '將略過 $count 個已取消的任務';
  }

  @override
  String importOneTimeTask(String title) {
    return '「$title」將以單次任務匯入。';
  }

  @override
  String importOneTimeTasks(int count) {
    return '$count 個任務將以單次任務匯入';
  }

  @override
  String get importStepMindwtr =>
      '在 Mindwtr 中開啟設定 → 資料 → 匯出備份 (JSON)。也可以使用 CSV 匯出。';

  @override
  String get importNoteMindwtr => '第一個情境將設為任務情境，其餘情境將儲存為標籤。';

  @override
  String get importSubNirvana => 'CSV 或 JSON 匯出';

  @override
  String get importSubOmniFocus => 'TaskPaper 檔案或貼上';

  @override
  String get importSubPlainText => '貼上清單，每行一個任務';

  @override
  String get importSubApple => '選擇此裝置上的清單';

  @override
  String get importSubMicrosoft => '清單和未完成任務';

  @override
  String get importChipOnDevice => '本機';

  @override
  String get importChipSignIn => '登入';

  @override
  String get importBackupFooter => '要還原 Trayzero 備份？';

  @override
  String get importBackupFooterLink => '備份與還原';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => '複製代碼';

  @override
  String get importCodeCopied => '已複製代碼';

  @override
  String get importConnect => '連線';

  @override
  String get importStepGoogleTasks1 => '開啟 Google Takeout，只選擇 Tasks。';

  @override
  String get importStepGoogleTasks2 => '匯出後，等 Google 寄來電子郵件再下載 ZIP。';

  @override
  String get importStepGoogleTasks3 => '在下方選擇 ZIP，不需解壓縮。';

  @override
  String get importOpenTakeout => '開啟 Google Takeout';

  @override
  String importOpenLinkFailed(String host) {
    return '無法開啟頁面。請在瀏覽器中前往 $host。';
  }

  @override
  String get importSubSplendo => '透過 Google Tasks';

  @override
  String get importStepSplendo1 => '在 SplenDO 中開啟與 Google Tasks 的同步，並等待完成。';

  @override
  String get importNoteSplendo =>
      '時間和重複設定可能不會帶過來，請在匯入後檢查這些任務。清單會保留在備註中；已完成的任務會進入「完成」。';

  @override
  String get importNoteGoogleTasks => '清單會保留在備註中；已完成的任務會進入「完成」。';

  @override
  String get importStepTodoist1 => '開啟專案選單，選擇「匯出為範本」(CSV)。';

  @override
  String get importStepTodoist2 => '或在「設定 › 備份」中儲存備份 ZIP。';

  @override
  String get importStepTodoist3 => '在下方選擇該檔案。';

  @override
  String get importStepTickTick1 => '在 TickTick 網站上開啟「設定 › 帳號」。';

  @override
  String get importStepTickTick2 => '開啟「備份與匯入」，點選「產生備份」(CSV)。';

  @override
  String get importStepTickTick3 => '在下方選擇該 CSV。';

  @override
  String get importStepNirvana1 => '在 Nirvana 網頁版中將資料匯出為 CSV 或 JSON。';

  @override
  String get importStepNirvana2 => '在下方選擇該檔案。';

  @override
  String get importStepOmniFocus1 => '在 OmniFocus 中選擇你的專案。';

  @override
  String get importStepOmniFocus2 => '選擇「編輯 › 拷貝為 TaskPaper」。';

  @override
  String get importStepOmniFocus3 => '在下方貼上文字，或將其儲存為檔案後選擇。';

  @override
  String get importStepPlainText1 => '從任意 App 複製任務，每行一個。';

  @override
  String get importStepPlainText2 => '點選下方的「貼上文字」並貼上。';

  @override
  String get importStepPlainText2Desktop => '按一下下方的「貼上文字」並貼上。';

  @override
  String get importNotePlainText => '僅支援基本文字匯入，不支援其他 App 的資料庫匯出。';

  @override
  String get importStepApple1 => '點選下方的「選擇清單」。';

  @override
  String get importStepApple2 => '出現提示時，允許取用「提醒事項」。';

  @override
  String get importStepApple3 => '勾選要匯入的清單。';

  @override
  String get importNoteApple => '僅匯入未完成的提醒事項。你的 Apple 提醒事項保持不變。';

  @override
  String get importStepMicrosoft1 => '點選「連線」並登入 Microsoft。';

  @override
  String get importStepMicrosoft2 => 'Trayzero 會複製你的清單和未完成任務。';

  @override
  String get importStepMicrosoft3 => '匯入前先檢視預覽。';

  @override
  String get importNoteMicrosoft => '再次匯入可能會產生重複項目。';

  @override
  String get importStepThingsIos1 => '在 Things 中開啟「設定 › 一般 › 診斷 › 輸入代碼」，然後輸入：';

  @override
  String get importStepThingsIos2 => '點選「傳送 Things 資料庫」並儲存到「檔案」。';

  @override
  String get importStepThingsIos3 => '在「檔案」中解壓縮 .aar，然後將資料庫資料夾壓縮為 ZIP。';

  @override
  String get importStepThingsIos4 => '在下方選擇該 ZIP。';

  @override
  String get importStepThingsMac1 => '在 Mac 上結束 Things。';

  @override
  String get importStepThingsMac2 =>
      '從 Things 資料夾複製 Things Database.thingsdatabase，並將副本壓縮為 ZIP。';

  @override
  String get importStepThingsMac3 => '將 ZIP（或其中的 main.sqlite）傳到此裝置，並在下方選擇。';

  @override
  String get importNoteThings => '重複和提醒不會帶過來，匯入後請重新建立。';

  @override
  String get importReviewTitle => '檢查匯入內容';

  @override
  String importFromSource(String source) {
    return '來自 $source';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項任務',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '匯入 $count 項任務',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return '$newCount 項新增 · $existingCount 項已有';
  }

  @override
  String importShowAll(int count) {
    return '顯示全部 $count 項';
  }

  @override
  String get importChooseTitle => '選擇要匯入的內容';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已選全部 $count 項任務',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已排除 $count 項任務',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => '全選';

  @override
  String get importClearAll => '全部取消';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen/$total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '匯入 $count/$total 項任務',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => '未選擇任何內容';

  @override
  String get importContextsAndTags => '情境與標籤';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 則說明',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => '提醒已開啟';

  @override
  String get notificationStatusOnBody => '提醒會在此裝置上通知你。';

  @override
  String get notificationStatusOffTitle => '提醒已關閉';

  @override
  String get notificationStatusOffBody => '提醒已排程，但在你允許通知之前不會提醒你。';

  @override
  String get notificationStatusBlockedTitle => '提醒已被封鎖';

  @override
  String get notificationStatusBlockedBody =>
      '系統設定中已關閉 Trayzero 的通知。在那裡重新開啟之前，提醒不會通知你。';

  @override
  String get notificationActionEnable => '啟用通知';

  @override
  String get notificationActionTurnOn => '開啟';

  @override
  String get notificationActionOpenSettings => '開啟設定';

  @override
  String get notificationPrimerTitle => '開啟提醒？';

  @override
  String get notificationPrimerBody =>
      'Trayzero 會在此裝置上發送通知，提醒你到期日和每週回顧。不會向伺服器傳送任何內容，提醒皆在本機排程。\n\n接下來，你的裝置會請求顯示通知的權限。';

  @override
  String get notificationPrimerNotNow => '暫不';

  @override
  String get notificationPrimerContinue => '繼續';

  @override
  String get notificationPromptFailed => '無法開啟通知權限提示。';

  @override
  String get notificationAlreadyOn => '提醒已經開啟。';

  @override
  String get notificationOpenedSettings => '已開啟系統設定，請為 Trayzero 開啟通知。';

  @override
  String get notificationStayOff => '提醒保持關閉。你可以隨時在「更多」→「提醒」中啟用。';

  @override
  String get notificationNowOn => '提醒已開啟。';

  @override
  String get notificationBlocked => 'Trayzero 的通知已被封鎖。';

  @override
  String get exactAlarmSettingsFailed => '無法開啟精確鬧鐘設定。';

  @override
  String get exactAlarmAlreadyOn => '精確提醒時間已經開啟。';

  @override
  String get exactAlarmNowOn => '精確提醒時間已開啟。';

  @override
  String get exactAlarmStaysOff => '精確提醒時間保持關閉。短時間提醒可能會延遲。';

  @override
  String get attachmentRemoved => '附件已移除。';

  @override
  String get discardCaptureTitle => '捨棄這次擷取？';

  @override
  String get discardCaptureBody => '你輸入的內容將會遺失。';

  @override
  String get keepEditing => '繼續編輯';

  @override
  String get discard => '捨棄';

  @override
  String get processFiledSnackbar => '已歸類。';

  @override
  String get errorLoadTitle => '無法載入';

  @override
  String get errorLoadBody => '你的資料是安全的。請重試。';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 項加入收件匣',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => '依專案篩選';

  @override
  String get projectStatusActive => '進行中';

  @override
  String get projectStatusOnHold => '暫停';

  @override
  String get projectStatusSomeday => '將來某天';

  @override
  String get projectStatusDone => '已完成';

  @override
  String get projectStatusDropped => '已放棄';

  @override
  String get projectChangeStatus => '變更狀態';

  @override
  String get projectShare => '分享副本…';

  @override
  String get projectShareTitle => '分享副本';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個未完成行動',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個分區',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => '包含備註';

  @override
  String get projectShareIncludeCompleted => '包含已完成';

  @override
  String get projectShareCopyNote => '傳送的是副本，之後的變更不會同步。';

  @override
  String get projectShareAction => '分享';

  @override
  String get projectShareCopy => '複製文字';

  @override
  String projectShareOpenLink(String link) {
    return '在 Trayzero 中開啟：$link';
  }

  @override
  String get projectShareCopied => '已複製，可貼到任何訊息中。';

  @override
  String get projectShareFailed => '無法開啟分享，請改用「複製文字」。';

  @override
  String get importSharedProjectNotice =>
      '這段分享的文字是一個 Trayzero 專案。可以將其作為副本匯入，或將文字保留為收件匣中的 1 項。';

  @override
  String get importSharedAddToInbox => '作為 1 項加入收件匣';

  @override
  String get projectInactiveBanner => '在專案恢復為進行中之前，其行動不會顯示在「執行」中。';

  @override
  String get projectMakeActive => '設為進行中';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': '專案已恢復為進行中',
      'onHold': '專案已暫停',
      'someday': '專案已移至「將來某天」',
      'done': '專案已標示為完成',
      'dropped': '專案已放棄',
      'other': '專案狀態已變更',
    });
    return '$_temp0';
  }

  @override
  String get projectModePhases => '分階段';

  @override
  String projectPhaseProgress(int number, int total) {
    return '第 $number 階段，共 $total 個階段';
  }

  @override
  String get projectPhasesHint => '完成目前分區後才會開始下一個。未分區的行動保持獨立。';

  @override
  String get projectAllAtOnce => '同時進行';

  @override
  String get projectOneAtATime => '逐一進行';

  @override
  String get projectModeParallel => '並行';

  @override
  String get projectModeSequential => '按順序';

  @override
  String get projectSequentialHint => '「執行」中只顯示第一個未完成的步驟。拖曳可調整順序。';

  @override
  String get projectStepNext => '下一步';

  @override
  String get projectStepQueued => '排隊中';

  @override
  String get projectStepsSection => '步驟';

  @override
  String projectProgressDone(int done, int total) {
    return '已完成 $done／$total';
  }

  @override
  String projectDueOn(String date) {
    return '截止 $date';
  }

  @override
  String get projectStepWaiting => '等待中';

  @override
  String get projectNextActionPrompt => '下一個具體步驟是什麼？';

  @override
  String get projectReferenceNote => '筆記';

  @override
  String get projectAddSection => '新增分區';

  @override
  String get projectSectionNewTitle => '新增分區';

  @override
  String get projectSectionRename => '重新命名';

  @override
  String get projectSectionRenameTitle => '重新命名分區';

  @override
  String get projectSectionNameHint => '分區名稱';

  @override
  String get projectSectionMoveUp => '上移';

  @override
  String get projectSectionMoveDown => '下移';

  @override
  String get projectSectionDelete => '刪除分區';

  @override
  String projectSectionDeleted(String name) {
    return '已刪除分區「$name」';
  }

  @override
  String projectSectionAddAction(String name) {
    return '新增行動到「$name」';
  }

  @override
  String get projectSectionOptions => '分區選項';

  @override
  String get projectSequentialSectionsHint =>
      '「執行」中顯示每個分區第一個未完成的步驟。拖曳可調整順序或分區。';

  @override
  String get itemProjectSection => '分區';

  @override
  String get itemProjectSectionNone => '無分區';

  @override
  String get projectAwaitingTooltip => '等待中——透過等待或已安排的事項推進';

  @override
  String get projectStalledTooltip => '停滯——沒有下一步行動、等待或已安排的事項';

  @override
  String get projectStalledBanner => '停滯——尚未設定下一步行動、等待或已安排的事項。新增一個下一步行動來推動它。';

  @override
  String get projectAwaitingBanner =>
      '此專案目前僅靠等待或已安排的事項推進。建議新增一個後續的下一步行動，以免這些事項完成後專案停滯。';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個下一步行動',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個等待中',
    );
    return '$_temp0';
  }

  @override
  String projectsActiveCount(int count) {
    return '$count 個進行中';
  }

  @override
  String get projectsFilterLabel => '篩選專案';

  @override
  String get projectsFilterAll => '全部';

  @override
  String get projectsFilterNoNextAction => '沒有下一步行動';

  @override
  String get projectsAllMovingTitle => '每個進行中的專案都在推進';

  @override
  String get projectsAllMovingMessage => '每個專案都有下一步行動，或正在等待某件事。';

  @override
  String get projectsShowAll => '顯示所有專案';

  @override
  String get projectRowNextActionHint => '下一步行動是什麼？';

  @override
  String projectAddNextActionFor(String project) {
    return '為「$project」新增下一步行動';
  }

  @override
  String get projectEditorOr => '或者';

  @override
  String get projectPutOnHold => '暫停';

  @override
  String get projectMarkDone => '標示為完成';

  @override
  String get projectNextActionSaveHint => '儲存，並前往下一個沒有下一步行動的專案';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在等待 $count 項',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => '有一項行動已排入行事曆';

  @override
  String projectMoreSteps(int count) {
    return '另有 $count 項';
  }

  @override
  String get projectNextActionLater => '下一步行動稍後開始';

  @override
  String engageHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 個下一步行動被篩選條件隱藏',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    return '$count 個被篩選條件隱藏';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已隱藏 $count 個排隊中的專案步驟',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return '已完成。下一步：$title';
  }

  @override
  String get filterReset => '重設';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你已有 $count 個專案。',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable => '目前無法購買。';

  @override
  String get purchaseErrProducts => '無法載入商品。請檢查網路連線後重試。';

  @override
  String get purchaseErrOption => '該選項目前無法使用。';

  @override
  String get purchaseErrNetwork => '網路錯誤。請檢查網路連線後重試。';

  @override
  String get purchaseErrNotAllowed => '此裝置不允許購買。';

  @override
  String get purchaseErrPending => '你的購買正在等待核准。';

  @override
  String get purchaseErrAlreadyOwned => '你已擁有此項目——請嘗試「恢復購買」。';

  @override
  String get purchaseErrStore => '應用程式商店發生問題。請稍後再試。';

  @override
  String get purchaseErrUnknown => '購買時發生問題。請重試。';

  @override
  String get backupErrEmpty => '備份是空的，沒有可匯入的內容。';

  @override
  String get backupErrInvalidJson =>
      '這不是有效的 JSON。請確認所選的是完整且未經編輯的 Trayzero 備份檔案。';

  @override
  String get backupErrNotBackup => '此檔案不是 Trayzero 備份。';

  @override
  String get backupErrNewerVersion => '此備份由較新版本的應用程式建立。請更新 Trayzero 後重新匯入。';

  @override
  String get backupErrUnrecognized => '此檔案看起來不是 Trayzero 備份。';

  @override
  String get backupErrInvalidData => '此備份包含無效資料，無法匯入。';

  @override
  String get backupErrReminders => '資料已還原，但部分提醒未能更新。請重新匯入以更新它們。';

  @override
  String get backupErrRestoreFailed => '還原時發生問題。此次嘗試沒有變更你現有的資料。';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個事項',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個專案',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個情境',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個領域',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個附件',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次回顧',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => '從備份資料夾還原';

  @override
  String get restoreFolderIntro =>
      '選擇 Trayzero 儲存備份的資料夾，例如由 iCloud Drive、Google Drive 或 Syncthing 管理的資料夾。還原會把備份合併到這部裝置，不會刪除既有內容。';

  @override
  String get restoreFolderChoose => '選擇備份資料夾';

  @override
  String get restoreFolderChange => '選擇其他資料夾';

  @override
  String restoreFolderFrom(String name) {
    return '資料夾：$name';
  }

  @override
  String get restoreFolderEmpty => '此資料夾中找不到 Trayzero 備份。';

  @override
  String get restoreFolderFailed => '無法開啟此資料夾。請確認它仍可使用，或重新選擇。';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => '無法讀取此檔案';

  @override
  String get restoreFolderReading => '讀取中…';

  @override
  String get onboardingRestoreAction => '還原 Trayzero 備份';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
    );
    return '已有 $_temp0沒有新的備份。';
  }

  @override
  String get folderBackupRepairHint => '如果備份已停止運作，請重新選擇資料夾。';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
    );
    return '已有 $_temp0沒有新的備份 · 點一下修復';
  }

  @override
  String get backupPromptTitle => '自動備份你的任務';

  @override
  String get backupPromptBody =>
      '你已經記錄了不少內容。在你自己的雲端硬碟或同步 App 中選一個資料夾，Trayzero 會在那裡保留最近 10 份備份。這是備份，不是同步。';

  @override
  String get backupPromptAction => '選擇資料夾';

  @override
  String get backupPromptDismiss => '不用了';

  @override
  String backupCardHealthy(String date) {
    return '已於 $date 備份';
  }

  @override
  String get backupCardOffBody => '開啟後，每次變更都會將副本儲存到資料夾。';

  @override
  String get backupCardTurnOn => '開啟';

  @override
  String get backupCardChooseAgain => '重新選擇資料夾';

  @override
  String get backupCardTryAgain => '重試';

  @override
  String get backupGroupBackUp => '備份';

  @override
  String get backupGroupRestore => '還原';

  @override
  String get backupAutoTitle => '自動備份';

  @override
  String get backupAutoSubtitle => '每次變更後';

  @override
  String get backupFolderTitle => '備份資料夾';

  @override
  String get backupDesktopSave => '儲存備份…';

  @override
  String get backupDesktopSaveSubtitle => '透過備份檔案移轉資料';

  @override
  String get backupDesktopOpen => '開啟備份…';

  @override
  String get backupDesktopFootnote => '如要移轉資料，請在一部裝置上儲存備份，再到另一部裝置開啟。';

  @override
  String get backupDesktopReading => '正在開啟備份…';

  @override
  String get backupDesktopSaving => '正在儲存備份…';

  @override
  String get backupDesktopSaved => '備份已儲存。';

  @override
  String get backupDesktopOpenError => '無法讀取備份檔案。請確認能存取檔案後再試一次。';

  @override
  String get backupDesktopSaveError => '無法儲存備份檔案。請再試一次或選擇其他位置。';

  @override
  String get backupDesktopNeverSaved => '從未儲存';

  @override
  String get backupDesktopLastSavedToday => '上次儲存：今天';

  @override
  String get backupDesktopLastSavedYesterday => '上次儲存：昨天';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    return '上次儲存：$days 天前';
  }

  @override
  String get backupDesktopPromptTitle => '儲存任務備份';

  @override
  String get backupDesktopPromptBody =>
      '你的任務只儲存在這台電腦上。請將備份檔案儲存到安全的位置，例如雲端資料夾或外接硬碟。';

  @override
  String get backupDesktopPromptDismiss => '稍後再說';

  @override
  String get backupExportTitle => '匯出副本';

  @override
  String get backupExportSubtitle => '一次性分享備份檔案';

  @override
  String get backupRestoreTitle => '還原備份';

  @override
  String get backupRestoreRowSubtitle => '從資料夾或檔案';

  @override
  String get backupRestoreSheetBody => '選擇備份所在位置。在任何內容變更之前，你可以先查看其中的內容。';

  @override
  String get backupRestoreFromFolder => '從備份資料夾';

  @override
  String get backupRestoreFromFolderHint => '建議 — 選擇已儲存的備份';

  @override
  String get backupRestoreFromFile => '從檔案';

  @override
  String get backupRestoreFromFileHint => 'Trayzero 備份（.json）';

  @override
  String get backupRestorePaste => '貼上備份文字';

  @override
  String get backupFootnote => '這是備份，不是同步 — 由你的雲端或同步 App 在裝置間傳遞該資料夾。';

  @override
  String get backupCardJustNow => '剛剛已備份';

  @override
  String backupCardMinutesAgo(int minutes) {
    return '$minutes 分鐘前已備份';
  }

  @override
  String backupCardHoursAgo(int hours) {
    return '$hours 小時前已備份';
  }

  @override
  String get backupCardYesterday => '昨天已備份';

  @override
  String get backupHowItWorks => '運作方式';

  @override
  String get backupHowTitle => '備份如何運作';

  @override
  String get backupHowSaves =>
      '每次變更後，Trayzero 會把資料的 JSON 副本儲存到你選擇的資料夾，並保留最近的 10 份。';

  @override
  String get backupHowSync =>
      '你的雲端或同步應用程式（例如 iCloud Drive、Google 雲端硬碟或 Syncthing）會把該資料夾帶到你的其他裝置。Trayzero 本身不會上傳或同步任何內容。';

  @override
  String get backupHowMove => '若要移轉到另一台裝置，請選擇「還原備份」，然後選擇「從備份資料夾」。';

  @override
  String get microphoneAccessDenied => '麥克風權限已關閉。請在設定中允許，以錄製語音備忘。';

  @override
  String get filterTimeEnergy => '時間與精力';

  @override
  String get clearDate => '清除日期';

  @override
  String get reorderHandle => '拖曳以重新排序';

  @override
  String get todayReorderPriorityOff => '已關閉「高優先順序在前」，以保留你的排序。';

  @override
  String get calendarConnectionTitle => '行事曆連線';

  @override
  String get calendarTogether => '讓計畫匯聚一處。';

  @override
  String get calendarConnectionIntro => '將 Trayzero 中的行程與當天的其他安排一起查看。';

  @override
  String get calendarConnect => '連接行事曆';

  @override
  String get calendarScope =>
      '僅發佈 Trayzero「行事曆」中已安排日期的事項。一般任務截止日期保留在 Trayzero 中。';

  @override
  String get calendarAutomatic => '自動更新';

  @override
  String get calendarAutomaticHelp => '使用 Trayzero 時及重新開啟應用程式時更新。';

  @override
  String get calendarPaused => '已暫停';

  @override
  String get calendarConnected => '已連線';

  @override
  String get calendarNeedsAttention => '需要處理';

  @override
  String get calendarPauseHelp => '現有行事曆事件保持不變。變更將等待你恢復更新或選擇「立即更新」。';

  @override
  String calendarLinkedCount(int count) {
    return '$count 個已連結事件';
  }

  @override
  String calendarLastUpdated(String when) {
    return '上次更新：$when';
  }

  @override
  String get calendarChangesWaiting => '有變更等待更新';

  @override
  String get calendarUpdateNow => '立即更新';

  @override
  String get calendarManage => '管理連線';

  @override
  String get calendarWorking => '正在更新行事曆連線…';

  @override
  String get calendarRestoreAccess => '恢復存取權限';

  @override
  String get calendarUpdateFailed => '部分變更未能套用。上方顯示上次成功更新的時間。請重試以完成更新。';

  @override
  String get calendarRemovalPending => '等待移除';

  @override
  String calendarRemoveFailed(int count) {
    return '$count 個事件未能移除。自動更新已停止。請重試移除，或中斷連線並保留剩餘事件。';
  }

  @override
  String get calendarSaveFailed => '無法儲存此變更。請檢查連線設定後重試。';

  @override
  String get calendarNoWritable => '沒有可寫入的行事曆。請在裝置的行事曆設定中新增行事曆後重試。';

  @override
  String get calendarChangeDestination => '變更目標行事曆';

  @override
  String get calendarChooseDestination => '選擇行事曆';

  @override
  String get calendarMoveHelp => '已連結事件將移至新行事曆。其他行事曆事件保持原位。自動更新將保留目前設定。';

  @override
  String calendarSetupCount(int count) {
    return '將發佈 $count 個已安排事項。如有可用的既有事件連結，將予以重用。';
  }

  @override
  String get calendarMoveEvents => '移動已連結事件';

  @override
  String get calendarConnectAndAdd => '連接並新增事件';

  @override
  String get calendarDisconnect => '中斷行事曆連線';

  @override
  String get calendarDisconnectQuestion => '中斷行事曆連線？';

  @override
  String get calendarDisconnectHelp =>
      '選擇如何處理已連結的行事曆事件。Trayzero 事項和其他行事曆事件將保留。';

  @override
  String get calendarKeepEvents => '在行事曆中保留事件';

  @override
  String get calendarKeepHelp => '停止更新並保留事件。重新連線時可重用這些連結。';

  @override
  String calendarRemoveEvents(int count) {
    return '移除 $count 個已連結事件';
  }

  @override
  String get calendarRemoveHelp => '僅移除此連線連結的事件。移除失敗的事件仍可重試。';

  @override
  String get calendarHowItWorks => '已連結事件如何運作';

  @override
  String get calendarRules =>
      'Trayzero 將已安排的「行事曆」事項發佈到所選裝置行事曆。一般任務截止日期不包括在內。\n\n請在 Trayzero 中編輯標題、備註、時間和重複規則。更新可能覆寫你在行事曆應用程式中的編輯。事件目前使用一小時的長度。\n\n完成、移至垃圾桶或移出「行事曆」的事項，其連結事件將在下次更新時移除。重複系列會推進至下一次。\n\n暫停會保留事件及連結。中斷連線時可選擇保留或移除連結事件。中斷連線不會刪除 Trayzero 事項。\n\n標記為「到場即可」的事項在結束後會保留其行事曆事件。';

  @override
  String get calendarBringEvents => '將事件匯入 Trayzero';

  @override
  String get calendarImportCopies => '選擇事件複製到收件匣或行事曆。副本不會跟隨原始事件的後續變更。原始事件保持不變。';

  @override
  String get calendarChooseEvents => '選擇事件';

  @override
  String get calendarImportSource => '選擇來源行事曆';

  @override
  String get calendarImportDestination => '將所選事件新增至';

  @override
  String calendarAddSelected(int count) {
    return '新增 $count 個事件';
  }

  @override
  String get calendarNoImportEvents =>
      '沒有可匯入的新事件。已新增或已連結至 Trayzero 的事件不會顯示。範圍為過去 7 天及未來一年。';

  @override
  String get calendarImportFailed => '無法匯入行事曆事件。請檢查行事曆存取權限後重試。';

  @override
  String get calendarDeviceHelp =>
      '使用裝置的行事曆，無需 Trayzero 帳號。共享行事曆中的事件可能對有存取權限的其他人可見。';

  @override
  String planFollowUpOnDate(String date) {
    return '跟進日期：$date';
  }

  @override
  String planScheduledOnDate(String date) {
    return '安排日期：$date';
  }

  @override
  String get rateTrayzero => '為 Trayzero 評分';

  @override
  String get sendFeedback => '傳送意見';

  @override
  String get feedbackEmailSubject => 'Trayzero 意見';

  @override
  String get referenceBrowse => '檢視全部';

  @override
  String referenceBrowseCount(int count) {
    return '檢視全部 $count 筆參考資料';
  }

  @override
  String get referenceNewSection => '新增分組';

  @override
  String get referenceFile => '選擇分組';

  @override
  String get referenceSectionLabel => '分組';

  @override
  String get referenceAll => '所有參考資料';

  @override
  String get referenceUnfiled => '未分組';

  @override
  String get referenceLoadError => '無法載入參考資料。';

  @override
  String backupReferenceSections(int count) {
    return '參考資料分組 ($count)';
  }

  @override
  String get somedayNoSection => '未分組';

  @override
  String get somedayMoveToSection => '移至分組';

  @override
  String get somedayMoveToSectionAction => '移至分組…';

  @override
  String get somedayOpenList => '開啟將來 / 也許';

  @override
  String somedaySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個分組',
      one: '$count 個分組',
    );
    return '$_temp0';
  }

  @override
  String somedayRemoveSectionBody(int count) {
    return '將變為未分組的項目：$count 項。';
  }

  @override
  String get somedaySectionLabel => '將來 / 也許分組';

  @override
  String backupSomedaySections(int count) {
    return '將來 / 也許分組 ($count)';
  }

  @override
  String get prioritySection => '優先順序';

  @override
  String get actionPriorities => '使用行動優先順序';

  @override
  String get actionPrioritiesDescription => '在釐清時設定優先順序，並依重要性排列下一步行動。';

  @override
  String get highestPriorityFirst => '高優先順序在前';

  @override
  String get usualOrder => '一般順序';

  @override
  String get priorityLow => '低';

  @override
  String get priorityMedium => '中';

  @override
  String get priorityHigh => '高';

  @override
  String priorityLabel(String level) {
    return '優先順序：$level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return '$project的下一步是什麼？';
  }

  @override
  String get nextStepPromptMessage => '這是此專案最後一個未完成的步驟。新增下一步行動，讓專案持續推進。';

  @override
  String get nextStepPromptCompleteProject => '將專案標記為完成';

  @override
  String get nextStepPromptNotNow => '暫不';

  @override
  String get projectAddReference => '新增參考資料';

  @override
  String projectReferenceCount(int count) {
    return '參考資料（$count）';
  }

  @override
  String projectShowAllReferences(int count) {
    return '顯示全部 $count 則參考資料';
  }

  @override
  String get projectShowFewerReferences => '收合部分參考資料';

  @override
  String get projectRemoveReference => '從專案中移除';

  @override
  String get projectReferenceRemoved => '已從專案中移除，仍保留在參考資料中。';

  @override
  String get projectDeleteReference => '刪除參考資料';

  @override
  String get projectDeleteReferenceTitle => '刪除參考資料？';

  @override
  String get projectDeleteReferenceBody => '這將永久刪除參考資料及其所有附件。';

  @override
  String get trayzeroHelp => 'Trayzero 說明';

  @override
  String get appointmentSwitch => '到場即可';

  @override
  String get appointmentSwitchHelp => '結束後自動完成';

  @override
  String get clarifyAppointmentDoor => '要參加的約會或活動';

  @override
  String get clarifyAppointmentQuestion => '是要參加的約會或活動嗎？';

  @override
  String get clarifyAppointment => '約會';

  @override
  String get calendarLengthOther => '其他';

  @override
  String get calendarLengthOtherTitle => '時長（分鐘）';

  @override
  String calendarLengthOtherError(int max) {
    return '請輸入 1 到 $max 分鐘';
  }

  @override
  String get allDaySwitch => '全天';

  @override
  String get allDaySwitchHelp => '安排在某天，而非具體時間';

  @override
  String get unscheduleTooltip => '取消安排';

  @override
  String get unscheduledSnackbar => '已取消安排，移至下一步行動。';

  @override
  String get calendarLengthHint => '也決定持續多久。未設定時為 1 小時。';

  @override
  String get reviewCalendarLookBack => '過去 7 天：有需要跟進的嗎？';

  @override
  String get reviewCalendarAhead => '未完成與即將到來';

  @override
  String get shareLinkBroken => '此共享清單連結不完整，或需要更新版本的 Trayzero。';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個已安排或到期的事項',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再顯示 $count 項',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => '收合';

  @override
  String get datePickerAddTime => '新增時間';

  @override
  String datePickerNoTimeHelp(String time) {
    return '不設時間則在 $time 提醒';
  }

  @override
  String get datePickerRemoveTime => '移除時間';

  @override
  String get projectSetupFirstActionHint => '新增第一個下一步行動。每個步驟都可以有自己的完成期限。';

  @override
  String get syncTitle => '同步裝置';

  @override
  String get syncRowOn => '已開啟';

  @override
  String get syncNeedsAttention => '需要處理';

  @override
  String get syncIntro =>
      '讓 Trayzero 在手機、平板和電腦上保持一致。變更會透過你選擇的資料夾傳遞（例如由 Syncthing 保持同步的資料夾），並經過加密，只有你的裝置能讀取。全程不經過 Trayzero 的伺服器。';

  @override
  String get syncDeviceNameLabel => '這台裝置的名稱';

  @override
  String get syncChooseFolder => '選擇同步資料夾';

  @override
  String get syncChooseFolderHelp => '首次使用請選擇一個空資料夾，或選擇你其他裝置已在同步的資料夾。';

  @override
  String get syncCreateTitle => '要在這裡開始同步嗎？';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzero 會把「$folder」設定為同步資料夾，並把這台裝置的清單加入其中。在其他裝置上選擇同一個資料夾，即可新增它們。';
  }

  @override
  String get syncCreateAction => '開始同步';

  @override
  String get syncKeySavePrompt => '同步已開啟。請把同步金鑰存放在安全的地方：當手邊沒有其他裝置時，可用它讓裝置加入。';

  @override
  String get syncJoinTitle => '加入你的裝置';

  @override
  String get syncJoinWaiting =>
      '在你的另一台裝置上開啟 Trayzero，前往 更多 → 同步裝置。它會詢問是否允許這台裝置加入。';

  @override
  String get syncJoinCompareCode => '確認你的另一台裝置顯示的是同一組代碼，然後在那台裝置上核准。';

  @override
  String get syncJoinDeclined => '你的另一台裝置已拒絕。你可以再試一次。';

  @override
  String get syncJoined => '這台裝置現在會與你的其他裝置同步。';

  @override
  String get syncJoinWithKey => '改用同步金鑰';

  @override
  String get syncKeyFieldLabel => '同步金鑰';

  @override
  String get syncKeyInvalid => '這不是 Trayzero 同步金鑰。請檢查是否輸入有誤。';

  @override
  String get syncKeyWrong => '這把金鑰無法開啟此資料夾中的同步。';

  @override
  String get syncJoinAction => '加入';

  @override
  String get syncNewerFormat => '另一台裝置使用的 Trayzero 版本較新。請先更新這台裝置上的 Trayzero。';

  @override
  String get syncSyncing => '同步中…';

  @override
  String syncLastSynced(String time) {
    return '上次同步：$time';
  }

  @override
  String get syncNotYet => '尚未同步';

  @override
  String get syncSyncedJustNow => '剛剛已同步';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return '$minutes 分鐘前已同步';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    return '$hours 小時前已同步';
  }

  @override
  String get syncSidebarNeedsAttention => '同步需要處理';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '「$device」上次同步：$date';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 台裝置已有一段時間未同步',
      one: '$count 台裝置已有一段時間未同步',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return '可能缺少「$device」自 $date以來的變更。';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '可能缺少 $count 台裝置的近期變更。',
      one: '可能缺少 $count 台裝置的近期變更。',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => '立即同步';

  @override
  String get syncFolderLabel => '資料夾';

  @override
  String get syncChooseFolderAgain => '重新選擇資料夾';

  @override
  String get syncDevices => '裝置';

  @override
  String get syncThisDevice => '這台裝置';

  @override
  String syncLastSeen(String time) {
    return '上次上線：$time';
  }

  @override
  String syncRequestTitle(String name) {
    return '「$name」要求加入';
  }

  @override
  String get syncRequestReview => '檢視';

  @override
  String syncApproveTitle(String name) {
    return '允許「$name」加入嗎？';
  }

  @override
  String syncApproveWaiting(String name) {
    return '正在等待「$name」顯示代碼…';
  }

  @override
  String syncApproveCompare(String name) {
    return '僅在「$name」顯示的是同一組代碼時才核准。';
  }

  @override
  String get syncApprove => '核准';

  @override
  String get syncDecline => '拒絕';

  @override
  String get syncApproveElsewhere => '你的另一台裝置已經回應。';

  @override
  String syncApproveWithdrawn(String name) {
    return '「$name」已不再要求加入。';
  }

  @override
  String syncApproved(String name) {
    return '「$name」現在可以同步了。';
  }

  @override
  String get syncShowKey => '顯示同步金鑰';

  @override
  String get syncKeyExplain =>
      '有了這把金鑰，即使手邊沒有其他裝置，也能讓裝置加入。請妥善保密：任何取得金鑰和資料夾的人都能讀取你的清單。';

  @override
  String get syncCopyKey => '複製金鑰';

  @override
  String get syncKeyCopied => '已複製同步金鑰';

  @override
  String get syncLeave => '在這台裝置上停止同步';

  @override
  String get syncLeaveBody => '你的清單會保留在這台裝置上，其他裝置會繼續同步，不再包含這台裝置。想再次同步，請重新加入。';

  @override
  String get syncLeaveAction => '停止同步';

  @override
  String get syncReidentified => '這台裝置是從副本還原的，因此現在會以新裝置的身分進行同步。';

  @override
  String get syncIssueLocation => 'Trayzero 無法存取同步資料夾。它可能已被移動，或存取權限已被移除。';

  @override
  String get syncIssueMissingKey => '這台裝置已沒有同步金鑰，例如還原之後。請在此停止同步，然後重新加入。';

  @override
  String get syncIssueDifferentSpace => '該資料夾現在包含另一個同步。請重新選擇你的同步資料夾。';

  @override
  String get syncIssueDamaged => '同步資料夾中有一個檔案暫時無法讀取。如果資料夾仍在複製，稍後會自行恢復。';

  @override
  String get syncIssueFailed => '上次同步未完成。Trayzero 會再試一次。';

  @override
  String get syncActionFailed => '操作沒有成功。請再試一次。';

  @override
  String get syncWrongFolder => '該資料夾包含另一個同步。';

  @override
  String get syncDeviceNameAndroid => 'Android 手機';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'Windows 電腦';

  @override
  String get syncDeviceNameLinux => 'Linux 電腦';

  @override
  String get syncRenameTitle => '重新命名此裝置';

  @override
  String get syncKeyQrHint => '正在加入的裝置可以掃描此 QR 碼，而不必輸入金鑰。';

  @override
  String get syncKeyQrLabel => '同步金鑰的 QR 碼';

  @override
  String get syncScanKey => '掃描 QR 碼';

  @override
  String get syncScanTitle => '掃描同步金鑰';

  @override
  String get syncScanHint => '請將相機對準已在同步的裝置上「顯示同步金鑰」所顯示的 QR 碼。';

  @override
  String get syncScanNotKey => '該 QR 碼不是 Trayzero 同步金鑰。';

  @override
  String get syncScanDenied => 'Trayzero 需要相機權限才能掃描 QR 碼。請在裝置設定中允許，或改為輸入金鑰。';

  @override
  String get syncScanUnavailable => '相機無法使用。請改為輸入金鑰。';

  @override
  String get syncScanType => '改為輸入金鑰';

  @override
  String get syncJoinHasData => '此裝置已有自己的清單。加入你的其他裝置時，應如何處理它們？';

  @override
  String get syncJoinMerge => '合併';

  @override
  String get syncJoinMergeHelp =>
      '將這裡的內容加入其他裝置的清單。如果其他裝置已有相同的項目，則保留它們的版本。在各裝置上分別建立的項目仍保持獨立。會先儲存一份備份。';

  @override
  String get syncJoinReplace => '取代此裝置的資料';

  @override
  String get syncJoinReplaceHelp => '刪除此裝置上的內容，改用其他裝置的清單。會先儲存一份備份。';

  @override
  String get syncReplaceTitle => '取代此裝置的資料？';

  @override
  String get syncReplaceBody =>
      '此裝置上 Trayzero 中的所有內容（事項、專案、情境、標籤和附件）都將被刪除，並由其他裝置的清單取代。此裝置上的設定、提醒偏好和日曆選擇會保留。';

  @override
  String syncReplaceBackupFolder(String folder) {
    return '刪除任何內容之前，Trayzero 會先把此裝置的備份儲存到你的備份資料夾「$folder」。';
  }

  @override
  String get syncReplaceBackupShare =>
      '刪除任何內容之前，Trayzero 會開啟分享面板，讓你把此裝置的備份儲存到安全的地方。若未儲存就關閉，則不會有任何變更。';

  @override
  String get syncReplaceBackupFile =>
      '刪除任何內容之前，Trayzero 會詢問要把此裝置的備份儲存在哪裡。若取消，則不會有任何變更。';

  @override
  String get syncReplaceAction => '備份並取代';

  @override
  String syncReplacedInFolder(String folder) {
    return '此裝置現在擁有你其他裝置的清單。先前的資料已備份在你的備份資料夾「$folder」中。可在「更多」→「備份與還原」中找回。';
  }

  @override
  String get syncReplacedSaved =>
      '此裝置現在擁有你其他裝置的清單。請妥善保管剛儲存的備份：可在「更多」→「備份與還原」中找回先前的資料。';

  @override
  String get syncReplaceNothing =>
      '你的其他裝置尚未同步任何清單，因此沒有可用來取代此裝置資料的內容。請先讓其中一台同步，或選擇「合併」。';

  @override
  String get syncReplaceNotReady => '你的其他裝置仍在準備資料。沒有任何變更。請幾分鐘後再試。';

  @override
  String get syncReplaceNoBackup => '備份未儲存，因此沒有任何變更。';

  @override
  String get syncReplaceSavedTitle => '備份已儲存嗎？';

  @override
  String get syncReplaceSavedBody =>
      '分享面板無法確認檔案是否已儲存。取代會刪除此裝置上的資料，請僅在你已儲存備份並能再次開啟時繼續。';

  @override
  String get syncReplaceSavedNo => '未儲存';

  @override
  String get syncReplaceSavedYes => '是，已儲存';

  @override
  String get syncReplaceChanged => '備份之後此裝置上有內容被編輯，因此沒有任何變更。請重試以建立新的備份。';

  @override
  String syncSafetyBackupFolder(String folder) {
    return '備份會儲存到你的備份資料夾「$folder」。';
  }

  @override
  String get syncSafetyBackupShare =>
      'Trayzero 會開啟分享面板，讓你把備份儲存到安全的地方。若未儲存就關閉，則不會有任何變更。';

  @override
  String get syncSafetyBackupStillGood => '剛才儲存的備份仍是最新的，無需再次備份。';

  @override
  String get syncSafetyBackupFile => 'Trayzero 會詢問要把備份儲存在哪裡。若取消，則不會有任何變更。';

  @override
  String get syncSafetyBackupSavedBody => '分享面板無法確認檔案是否已儲存。請僅在你已儲存備份並能再次開啟時繼續。';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '此裝置上的 $count 個項目已加入你其他裝置的清單。',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '這裡有 $count 個項目與其他裝置上的不同，現在使用其他裝置的版本。',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return '加入前的備份在你的備份資料夾「$folder」中。可在「更多」→「備份與還原」中找回。';
  }

  @override
  String get syncMergeBackupSaved => '請妥善保管加入前儲存的備份：可在「更多」→「備份與還原」中找回。';

  @override
  String get syncRestoreAllDevices =>
      '同步已開啟，因此這次還原會套用到你所有已同步的裝置：備份中每個項目的版本會取代它們上面的版本。會先儲存此裝置的備份。';

  @override
  String get syncSetupIntro => '在不同裝置上同步你的 Trayzero 清單。請選擇裝置的連線方式。';

  @override
  String get syncSharedFolder => '共享資料夾';

  @override
  String get syncLanTitle => '本地 Wi-Fi';

  @override
  String get syncBluetoothFallback => '藍牙備用連線';

  @override
  String get syncBluetoothHostHelp => '當附近裝置無法透過 Wi-Fi 連線到這台 Mac 時使用藍牙。';

  @override
  String get syncBluetoothHostFailed =>
      '請開啟藍牙，並在 Mac 的系統設定中允許 Trayzero，然後再試一次。';

  @override
  String get syncBluetoothPermissionHelp =>
      '允許 Trayzero 使用藍牙以與 Mac 同步，或將兩台裝置連上同一個 Wi-Fi。';

  @override
  String get syncBluetoothOffHelp => '請在兩台裝置上開啟藍牙，或將它們重新連上同一個 Wi-Fi。';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero 無法驗證這台 Mac 的身分。請確認你連線的是已配對的 Mac。';

  @override
  String get syncBluetoothQrHelp => '無法使用 Wi-Fi。請讓行動裝置靠近這台 Mac 並開啟藍牙。';

  @override
  String get syncBluetoothRunning => '正在透過藍牙同步';

  @override
  String get syncBluetoothSynced => '已透過藍牙同步';

  @override
  String get syncLanHost => '在這台 Mac 上啟用同步';

  @override
  String get syncLanHostHelp => '配對連線至相同 Wi-Fi 的 行動裝置。';

  @override
  String get syncLanScan => '掃描配對 QR 碼';

  @override
  String get syncLanScanHint => '連上相同 Wi-Fi 後，掃描 Trayzero 在 Mac 上顯示的配對碼。';

  @override
  String get syncLanScanInvalid => '這不是 Trayzero 的 Wi-Fi 配對 QR 碼。';

  @override
  String get syncLanCameraDenied => '請在 系統設定中允許 Trayzero 使用相機，以便掃描配對碼。';

  @override
  String get syncLanCameraUnavailable =>
      'Trayzero 無法開啟相機。請關閉其他正在使用相機的 App，然後再試一次。';

  @override
  String get syncLanPairDevice => '配對 行動裝置';

  @override
  String get syncLanQrHint =>
      '使用 Android 相機或 WeChat 掃描。也可以在 Trayzero 中開啟「同步裝置」，然後點選「連線到 Mac」。';

  @override
  String get syncLanQrLegacy => '顯示適用於舊版 Trayzero 的 QR 碼';

  @override
  String get syncLanQrLegacyHint =>
      '在行動裝置上 版 Trayzero 中開啟「同步裝置」，點選「連線到 Mac」來掃描此 QR 碼。';

  @override
  String get syncLanQrLabel => 'Trayzero Wi-Fi 配對 QR 碼';

  @override
  String get syncLanNewCode => '產生新碼';

  @override
  String get syncLanJoinTitle => '加入 Mac 的同步空間？';

  @override
  String get syncLanJoinFailed =>
      '無法連線至 Mac。請在 Mac 上保持 Trayzero 開啟，確認兩台裝置連上相同的 Wi-Fi，再用新的配對碼重試。';

  @override
  String get syncLanHostStatus => '裝置同步時，請讓這台 Mac 保持喚醒，並保持 Trayzero 開啟。';

  @override
  String get syncLanHostUnavailable =>
      '無法在這台 Mac 上啟動 Wi-Fi 同步。請檢查網路連線，並在「系統設定」中允許 Trayzero 存取區域網路。';

  @override
  String get syncLanAccessRevoked =>
      '這台 Android 裝置已失去存取權。請先在這台裝置上停止同步，再掃描 Mac 上的新配對碼。';

  @override
  String get syncLanRetryWifi => '重試 Wi-Fi 連線';

  @override
  String get syncLanReconnect => '掃描 QR 碼重新連線';

  @override
  String get syncLanReconnectFailed =>
      '無法重新連線。請使用最初配對的 Mac 上的新配對碼，並確認兩台裝置都連上相同的 Wi-Fi。';

  @override
  String get syncLanNoPeers => '尚未配對 行動裝置';

  @override
  String syncLanRemove(String device) {
    return '移除「$device」';
  }

  @override
  String get syncLanRemoveHelp => '這台裝置將無法再使用此 Mac 的 Wi-Fi 同步。原有的清單會保留。';

  @override
  String get syncLanStopHostingHelp => '行動裝置將停止與這台 Mac 同步。每台裝置上的清單都會保留。';

  @override
  String get syncLanDevicesHeading => '與你的行動裝置同步';

  @override
  String get syncLanMacHeading => '與你的 Mac 同步';

  @override
  String get syncLanConnectMac => '連線到 Mac';

  @override
  String get syncLanRequirements =>
      '讓 Mac 保持喚醒並開啟 Trayzero。使用同一個 Wi-Fi，或開啟藍牙並待在附近。';

  @override
  String get syncLanLinuxRequirements =>
      '讓這台電腦保持喚醒並開啟 Trayzero。使用同一個 Wi-Fi 或區域網路。如果已開啟防火牆，請允許 TCP 連接埠 43871。';

  @override
  String get syncLanLinuxHostStatus => '裝置同步時，請讓這台電腦保持喚醒，並保持 Trayzero 開啟。';

  @override
  String get syncLanLinuxHostUnavailable =>
      '無法在這台電腦上啟動 Wi-Fi 同步。請檢查網路連線，然後再試一次。';

  @override
  String get syncLanLinuxRemoveHelp => '這台裝置將無法再使用此電腦的 Wi-Fi 同步。原有的清單會保留。';

  @override
  String get syncLanPhoneSetupHint =>
      '在 Mac 上開啟 Trayzero → 設定 → 資料 → 同步裝置，然後選擇「配對 行動裝置」或「新增裝置」。';

  @override
  String get syncLanScanMac => '掃描 Mac 上的 QR 碼';

  @override
  String get syncLanScanWithDevice => '用行動裝置掃描';

  @override
  String get syncLanConnecting => '正在連線到 Mac…';

  @override
  String get syncLanFirstSync => '正在首次同步';

  @override
  String get syncLanFirstSyncHelp => '行動裝置和 Mac 交換清單期間，請保持 Trayzero 開啟。';

  @override
  String get syncLanMergeHelp =>
      '保留兩台裝置上的清單並一起同步。如果兩台裝置有相同的事項，則保留另一台裝置的版本。分別建立的事項仍會各自保留。會先儲存此裝置的備份。';

  @override
  String get syncMergeKeepsAwayChanges => '此裝置停止同步後在這裡所做的變更，如果較新則會保留。';

  @override
  String get syncLanPairAndSync => '配對並同步';

  @override
  String get syncLanPairIssue => '無法連線到 Mac';

  @override
  String get syncLanScanAgain => '掃描新碼';

  @override
  String get syncLanOpenSettings => '開啟 App 設定';

  @override
  String get syncLanCodeExpired => '配對碼已過期';

  @override
  String get syncLanCodeExpiredHelp => '請在 Mac 上重新產生配對碼，然後在這裡掃描新碼。';

  @override
  String get syncLanHostExpiredHelp => '重新產生配對碼，給行動裝置新的邀請。';

  @override
  String syncLanCodeCountdown(String time) {
    return '配對碼將在 $time 後過期';
  }

  @override
  String syncLanPeerPaired(String device) {
    return '已配對「$device」';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '「$device」已完成首次同步';
  }

  @override
  String get syncLanPairMoreHelp => '你可以關閉這個視窗，或新增另一台裝置。';

  @override
  String get syncProgressConnected => '已連線';

  @override
  String get syncProgressSending => '正在傳送你的清單';

  @override
  String get syncProgressReceiving => '正在接收變更';

  @override
  String get syncProgressFiles => '附件';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個更新',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      '已有一段時間沒收到另一台裝置的回應。請確認那台裝置上的 Trayzero 仍開著，而且螢幕亮著。';

  @override
  String syncProgressTook(String duration) {
    return '耗時 $duration';
  }

  @override
  String get syncProgressDoneTitle => '你的清單已同步';

  @override
  String get syncLanAddDevice => '新增裝置';

  @override
  String get syncLanReady => '可以同步';

  @override
  String syncLanWaitingForMac(String device) {
    return '正在等待「$device」';
  }

  @override
  String syncLanSyncedWith(String device) {
    return '已與「$device」同步清單';
  }

  @override
  String get syncLanWaitingHelp =>
      '讓 Mac 保持喚醒並開啟 Trayzero。連上同一個 Wi-Fi，或開啟藍牙讓兩台裝置靠近。';

  @override
  String syncLanAccessTitle(String device) {
    return '允許存取以與「$device」同步';
  }

  @override
  String get syncLanAccessTitleAny => '允許存取以進行同步';

  @override
  String syncLanAccessHelp(String device) {
    return 'Android 需要你的同意，Trayzero 才能透過 Wi-Fi 連線至「$device」。';
  }

  @override
  String get syncLanAccessHostHelp => 'Android 需要你的同意，其他裝置才能透過 Wi-Fi 連線至這台裝置。';

  @override
  String get syncLanAccessBlockedHelp => '請在設定中為 Trayzero 開啟「鄰近裝置」。';

  @override
  String get syncLanAllowAccess => '允許存取';

  @override
  String get syncLanAccessHintMac =>
      'Android 會詢問鄰近裝置的權限。Trayzero 用它透過 Wi-Fi 連線至你的 Mac。';

  @override
  String get syncLanAccessHintDevice =>
      'Android 會詢問鄰近裝置的權限。Trayzero 用它透過 Wi-Fi 連線至另一台裝置。';

  @override
  String get syncLanNeedsAccess => '需要存取權限';

  @override
  String get syncLanNoWifiTitle => '連上 Wi-Fi 以進行同步';

  @override
  String syncLanNoWifiHelp(String device) {
    return '請使用與「$device」相同的 Wi-Fi。連線後會自動開始同步。';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      '連上 Wi-Fi，或開啟這台裝置的熱點，再讓其他裝置連上它。之後會自動開始同步。';

  @override
  String get syncLanNoWifiHostStartHelp => '連上 Wi-Fi，或開啟這台裝置的熱點，再讓另一台裝置連上它。';

  @override
  String get syncLanNoWifiPairHelp => '請使用與顯示配對碼的裝置相同的 Wi-Fi。';

  @override
  String get syncLanOpenWifiSettings => '開啟 Wi-Fi 設定';

  @override
  String syncLanNotFound(String device) {
    return '找不到「$device」';
  }

  @override
  String get syncLanNotFoundHelp =>
      '請在該裝置上開啟 Trayzero，並確認它連上同一個 Wi-Fi。只要 Trayzero 開著，這台裝置就會繼續尋找。';

  @override
  String syncLanLookingFor(String device) {
    return '正在尋找「$device」…';
  }

  @override
  String get syncLanTryAgain => '重試';

  @override
  String get syncLanBluetoothAllowHelp => '你也可以允許使用藍牙，在沒有 Wi-Fi 時同步。';

  @override
  String get syncLanBluetoothOffHelp => '你也可以在兩台裝置上開啟藍牙，在沒有 Wi-Fi 時同步。';

  @override
  String get syncLanOpenBluetoothSettings => '開啟藍牙設定';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': '這支手機已中斷連線',
      'other': '這台裝置已中斷連線',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': '你的清單仍在這支手機上。',
      'other': '你的清單仍在這台裝置上。',
    });
    return '它已在「$device」上被移除。$_temp0';
  }

  @override
  String get syncLanWrongCodeTitle => '這是另一台裝置的碼';

  @override
  String syncLanWrongCodeHelp(String device) {
    return '請掃描「$device」上顯示的碼。';
  }

  @override
  String get syncLanScanSameAgain => '重新掃描';

  @override
  String get syncLanChangesSaved => '你的變更已儲存在這台裝置上。';

  @override
  String get syncLanDisconnected => '已與 Mac 中斷連線';

  @override
  String get syncLanPairAgain => '重新配對';

  @override
  String get syncLanPairAgainHelp => '你的清單會留在這台裝置上。開啟設定畫面，掃描 Mac 上的新碼。';

  @override
  String get syncLanReturnToSetup => '開啟設定畫面';

  @override
  String syncLanManagePeer(String device) {
    return '管理「$device」';
  }

  @override
  String get syncLanNoPeerReport => '尚未收到同步確認';

  @override
  String get syncSetUp => '設定';

  @override
  String get assistantsTitle => 'AI 助理';

  @override
  String get assistantsRowOn => '開';

  @override
  String get assistantsIntro =>
      '讓這台電腦上的 Claude Code、Codex、Claude Desktop 等 AI 應用程式讀取你的清單、收集到收件匣，並在你允許時變更項目。';

  @override
  String get assistantsSwitch => '使用 AI 助理';

  @override
  String get assistantsCardLocalTitle => '在這台電腦上執行';

  @override
  String get assistantsCardLocalBody =>
      '助理在這裡連線 Trayzero，而不是連線伺服器。不需要 Trayzero 帳號，不會傳送任何內容給 Trayzero。';

  @override
  String get assistantsCardProviderTitle => '助理的供應商會看到它讀取的內容';

  @override
  String get assistantsCardProviderBody =>
      '助理讀取的任務會傳送到它的 AI 服務，例如 Anthropic 或 OpenAI。';

  @override
  String get assistantsCardApproveTitle => '每個應用程式都由你核准';

  @override
  String get assistantsCardApproveBody => '每個應用程式只要求一次，並取得自己的存取層級。隨時可以中斷連線。';

  @override
  String get assistantsCanDoHeading => '助理可以做什麼';

  @override
  String get assistantsCanRead => '讀取';

  @override
  String get assistantsCanReadBody => '收件匣、下一步行動、今天、專案、等待中、將來、搜尋和回顧摘要。';

  @override
  String get assistantsCanCapture => '收集';

  @override
  String get assistantsCanCaptureBody => '只把項目加入收件匣，不放到其他地方。仍由你自己釐清。';

  @override
  String get assistantsNever => '助理絕不刪除任何內容，也看不到你的備份或同步金鑰。';

  @override
  String get assistantsUnavailable => '這個版本的 Trayzero 無法開啟 AI 助理。';

  @override
  String get assistantsReasonNotOfficial =>
      '這份 Trayzero 不是官方版本。請安裝官方版本以使用 AI 助理。';

  @override
  String get assistantsReasonIncomplete =>
      'Trayzero 缺少部分檔案。請重新安裝 Trayzero 以使用 AI 助理。';

  @override
  String get assistantsReasonMoveApp =>
      '請把 Trayzero 移到「應用程式」檔案夾並重新打開，以使用 AI 助理。';

  @override
  String get assistantsReasonPathTooLong => '個人檔案夾的路徑太長，無法建立 AI 助理使用的本機連線。';

  @override
  String get assistantsReasonPackage =>
      '以 Flatpak、Snap 或 AppImage 安裝的 Trayzero 無法讓其他應用程式連線。請安裝 .deb 套件以使用 AI 助理。';

  @override
  String get assistantsNotOnThisDesktop => '這台電腦目前還不支援 AI 助理。';

  @override
  String get assistantsStartFailed => 'Trayzero 無法開始等待助理連線。請關閉 AI 助理後再重新開啟。';

  @override
  String get assistantsConnectHeading => '連接應用程式';

  @override
  String get assistantsConnectIntro => '選擇你使用的應用程式。它第一次連線時會向 Trayzero 要求存取權。';

  @override
  String get assistantsOtherApp => '其他應用程式';

  @override
  String get assistantsStepRunInTerminal => '在終端機中執行';

  @override
  String get assistantsStepAddConfig => '把這段加入應用程式的 MCP 設定';

  @override
  String get assistantsHintClaudeCode => '--scope user 會讓 Trayzero 在所有專案中可用。';

  @override
  String get assistantsHintCodex =>
      '適用於 Codex CLI、Codex IDE 擴充功能和 ChatGPT 桌面應用程式，它們共用這些設定。';

  @override
  String get assistantsHintClaudeDesktop =>
      '在 Claude Desktop 中開啟 設定、開發者、編輯設定，把這段加入 claude_desktop_config.json，然後重新啟動 Claude Desktop。';

  @override
  String get assistantsHintCursor => '把這段加入 ~/.cursor/mcp.json。';

  @override
  String get assistantsHintOther =>
      '任何能執行本機 MCP 伺服器的應用程式。網頁版和手機版的 ChatGPT 和 Claude 不支援。';

  @override
  String get assistantsCopy => '複製';

  @override
  String get assistantsCopied => '已複製';

  @override
  String get assistantsStepAsk => '問它一些事';

  @override
  String get assistantsStepAskBody =>
      '例如：「我的 Trayzero 收件匣裡有什麼？」或「把『換發護照』加入我的收件匣。」';

  @override
  String get assistantsStepApprove => '在這裡核准';

  @override
  String get assistantsStepApproveBody => 'Trayzero 會顯示是哪個應用程式在要求，並讓你選擇它的存取層級。';

  @override
  String get assistantsNoHelper => '這個版本沒有 trayzero-mcp 輔助程式，所以暫時沒有可複製的內容。';

  @override
  String assistantsSetupAdd(String app) {
    return '把 Trayzero 加入 $app';
  }

  @override
  String get assistantsInstallClaudeDesktop => '安裝到 Claude Desktop';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      '選擇設定檔的儲存位置。接著 Claude Desktop 會開啟它並詢問是否安裝。';

  @override
  String get assistantsAddToCursor => '加入 Cursor';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor 會開啟並請你確認。新版 Cursor 已改名為 Grok Build。';

  @override
  String assistantsSetupFinish(String app) {
    return '正在開啟 $app。在那裡確認即可完成。';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return '在這台電腦上找不到 $app。請安裝後再試一次，或手動設定。';
  }

  @override
  String get assistantsSetupNotSaved => '無法儲存設定檔。請換一個檔案夾，或手動設定。';

  @override
  String get assistantsSetupNotOpened =>
      '設定檔已儲存，但 Claude Desktop 無法開啟它。請把檔案拖到 Claude Desktop 設定中的「擴充功能」頁面，或手動設定。';

  @override
  String get assistantsSetupByHand => '手動設定';

  @override
  String get assistantsSetupMoved => '如果把 Trayzero 移到其他檔案夾，請重新設定你的應用程式。';

  @override
  String get assistantsSetupHelp => '設定說明與疑難排解';

  @override
  String get assistantsConnectedHeading => '已連接的應用程式';

  @override
  String get assistantsNoApps => '還沒有應用程式。你允許後，應用程式會顯示在這裡。';

  @override
  String get assistantsAccessRead => '僅讀取';

  @override
  String get assistantsAccessReadBody => '查看並搜尋你的清單。';

  @override
  String get assistantsAccessCapture => '讀取並收集';

  @override
  String get assistantsAccessCaptureBody => '也可以把項目加入收件匣。建議使用。';

  @override
  String get assistantsConnectedNow => '目前已連線';

  @override
  String assistantsLastUsed(String when) {
    return '上次使用：$when';
  }

  @override
  String get assistantsNeverUsed => '尚未使用';

  @override
  String get assistantsDisconnect => '中斷連線';

  @override
  String assistantsDisconnected(String app) {
    return '$app 已中斷連線。下次連線時會再次要求。';
  }

  @override
  String assistantsAccessFor(String app) {
    return '$app 的存取權';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app 想要使用 Trayzero';
  }

  @override
  String assistantsApproveFrom(String path) {
    return '啟動自 $path';
  }

  @override
  String get assistantsApproveQuestion => '允許它做什麼？';

  @override
  String get assistantsApproveWarning => '只允許你剛剛設定的應用程式。意外的要求可能來自這台電腦上的其他程式。';

  @override
  String get assistantsAllow => '允許';

  @override
  String get assistantsDontAllow => '不允許';

  @override
  String get assistantsPhoneHeadline => '在 Claude 或 Codex 中使用你的清單';

  @override
  String get assistantsPhoneLead =>
      '問問手邊有哪些事，或在聊天中記下任務。AI 應用程式會連接電腦上的 Trayzero，它們加入的內容會同步到這支手機。';

  @override
  String get assistantsPhoneStepsHeading => '三個步驟完成設定';

  @override
  String get assistantsPhoneStepInstall => '在電腦上安裝 Trayzero';

  @override
  String get assistantsPhoneStepInstallBody => '支援 Mac 和 Linux（免費預覽版）。';

  @override
  String get assistantsPhoneStepTurnOn => '在電腦上開啟 AI 助理';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      '開啟設定，再進入 AI 助理。Trayzero 會顯示你所用應用程式的設定步驟。';

  @override
  String get assistantsPhoneStepSync => '與這支手機同步';

  @override
  String get assistantsPhoneStepSyncBody => '這樣助理加入的內容會送到這裡。';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return '正在與 $device 同步';
  }

  @override
  String get assistantsPhoneSyncOn => '裝置同步已開啟';

  @override
  String get assistantsPhoneSetUpSync => '設定同步';

  @override
  String get assistantsPhoneSendLink => '把設定連結傳到我的電腦';

  @override
  String assistantsPhoneShareText(String url) {
    return '為 Trayzero 設定 AI 助理：$url';
  }

  @override
  String get assistantsPhoneShareSubject => 'Trayzero AI 助理設定';

  @override
  String get assistantsPhoneOpenGuide => '開啟設定指南';

  @override
  String get assistantsPhoneShareFailed => '無法分享連結。請開啟指南。';

  @override
  String get assistantsPhoneLabel => '助理加入的項目會顯示它的名稱，直到你釐清它們。';

  @override
  String addedByLabel(String app) {
    return '由 $app 加入';
  }

  @override
  String get assistantsAccessChange => '讀取並變更';

  @override
  String get assistantsAccessChangeBody => '也可以變更項目和新增專案。每項變更都先由你審核。';

  @override
  String get assistantsCanChange => '變更';

  @override
  String get assistantsCanChangeBody =>
      '經你允許後，完成、移動、編輯項目和設定日期，以及新增專案。每項變更都先由你審核，除非你關閉此功能。';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app 想做 $count 項變更',
      one: '$app 想做 $count 項變更',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app 的說明';
  }

  @override
  String get assistantsReviewHint => '在你套用之前，什麼都不會改變。2 分鐘內沒有回覆，變更會被拒絕。';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '套用 $count 項變更',
      one: '套用 $count 項變更',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => '全部拒絕';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field：從$from改為$to';
  }

  @override
  String get assistantsReviewShowAll => '顯示全部';

  @override
  String get assistantsReviewShowLess => '收合';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已套用 $count 項變更。',
      one: '已套用 $count 項變更。',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項變更無法套用。',
      one: '$count 項變更無法套用。',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項變更予以保留，因為你之後又編輯過。',
      one: '$count 項變更予以保留，因為你之後又編輯過。',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · $apps 正在使用';
  }

  @override
  String get assistantsMenuOpen => '開啟 Trayzero';

  @override
  String get assistantsMenuQuit => '結束 Trayzero';

  @override
  String get quickCaptureSettingsGroup => '隨處收集';

  @override
  String get showInMenuBar => '在選單列中顯示';

  @override
  String get showInMenuBarDescription => '從選單列圖像收集。關閉視窗後，Trayzero 仍會在選單列中執行。';

  @override
  String get captureShortcut => '收集快速鍵';

  @override
  String captureShortcutDescription(String shortcut) {
    return '按 $shortcut 即可在任何 App 中開啟收集框';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut 已被其他 App 使用。請選擇其他快速鍵。';
  }

  @override
  String get changeCaptureShortcut => '更改快速鍵…';

  @override
  String get recordShortcutTitle => '新的收集快速鍵';

  @override
  String get recordShortcutBody => '請按下包含 ⌘、⌥ 或 ⌃ 的新快速鍵。按 Esc 取消。';

  @override
  String get useDefaultShortcut => '使用預設值';

  @override
  String get quickCaptureAdded => '已加入收件匣';

  @override
  String get openTrayzero => '打開 Trayzero';

  @override
  String get quitTrayzero => '結束 Trayzero';

  @override
  String get batchSetContext => '設定情境…';

  @override
  String get batchMoveToSomeday => '移至將來 / 也許';

  @override
  String get batchMoveToNextActions => '移至下一步行動';

  @override
  String get batchClearSelection => '清除選取';

  @override
  String get batchDeleteConfirmBody => '它們會移到垃圾桶，之後可立即復原。';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 項移出專案。',
      one: '已將 $count 項移出專案。',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已為 $count 項設定情境。',
      one: '已為 $count 項設定情境。',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已延遲 $count 項。',
      one: '已延遲 $count 項。',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 項移至$date。',
      one: '已將 $count 項移至$date。',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 項移至$date。時間維持不變。',
      one: '已將 $count 項移至$date。時間維持不變。',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '所選 $count 項的動作',
      one: '所選 $count 項的動作',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => '檢查更新項目…';

  @override
  String get menuFile => '檔案';

  @override
  String get menuEdit => '編輯';

  @override
  String get menuView => '顯示方式';

  @override
  String get menuGo => '前往';

  @override
  String get menuWindow => '視窗';

  @override
  String get menuHelp => '輔助說明';

  @override
  String get menuSpeech => '語音';

  @override
  String get menuCloseWindow => '關閉視窗';

  @override
  String get menuRedo => '重做';

  @override
  String get menuCut => '剪下';

  @override
  String get menuCopy => '拷貝';

  @override
  String get menuPaste => '貼上';

  @override
  String get menuSelectAll => '全選';

  @override
  String get syncLanNearby => '與附近裝置同步';

  @override
  String get syncLanNearbyHelp =>
      '連接同一個 Wi-Fi 上的手機或 Mac。同步期間請在兩台裝置上保持 Trayzero 開啟。';

  @override
  String get syncLanShowQr => '顯示 QR 碼';

  @override
  String get syncLanShowQrHelp => '從你會保持開啟以便同步的那支手機開始。';

  @override
  String get syncLanScanQr => '掃描 QR 碼';

  @override
  String get syncLanUseSharedFolder => '使用共享資料夾';

  @override
  String get syncLanNearbyScanHint => '將相機對準另一台裝置上 Trayzero 顯示的配對碼。';

  @override
  String get syncLanNearbyConnecting => '正在連線到另一台裝置…';

  @override
  String get syncLanSavingBackup => '正在先儲存備份…';

  @override
  String get syncLanNearbyConnectHelp => '請在顯示配對碼的裝置上保持 Trayzero 開啟。';

  @override
  String get syncLanNearbyFirstSyncHelp => '兩台裝置交換清單期間，請在兩台裝置上保持 Trayzero 開啟。';

  @override
  String get syncLanNearbyExpiredHelp => '在顯示配對碼的裝置上重新產生配對碼，然後掃描新碼。';

  @override
  String get syncLanNearbyJoinFailed =>
      '請在顯示配對碼的裝置上保持 Trayzero 開啟，並確認兩台裝置連上同一個 Wi-Fi。如有提示，請允許存取區域網路，然後用新碼再試一次。';

  @override
  String get syncLanNearbyPairIssue => '無法連線到另一台裝置';

  @override
  String get syncLanPhoneQrHint =>
      '在另一支手機上開啟 Trayzero → 同步裝置，然後點一下「掃描 QR 碼」。裝置需要同步時，請在這裡保持 Trayzero 開啟。';

  @override
  String get syncLanMacQrHint =>
      '在另一台裝置上開啟 Trayzero → 同步裝置，然後點一下「掃描 QR 碼」或「連線到 Mac」。在 Android 上也可以用相機掃描。';

  @override
  String get syncLanPhoneHostUnavailable =>
      '無法在這支手機上啟動 Wi-Fi 同步。請連上 Wi-Fi，並在 App 設定中允許 Trayzero 使用區域網路。';

  @override
  String get syncLanPhoneHostStatus => '裝置需要同步時，請在這支手機上保持 Trayzero 開啟。';

  @override
  String get syncLanOtherPhone => '顯示配對碼的手機';

  @override
  String get syncLanPhoneRemoveHelp => '這台裝置將不再透過這支手機同步。它會保留現有的清單。';

  @override
  String get syncLanNearbyPairAgainHelp => '你的清單會留在這台裝置上。開啟設定畫面，掃描你要同步的裝置上的新碼。';

  @override
  String get syncLanNearbyStopHostingHelp => '其他裝置將不再透過這台裝置同步。每台裝置都會保留自己的清單。';

  @override
  String get syncLanNearbyReconnectFailed =>
      '請使用最初配對的裝置上的新配對碼，並確認兩台裝置連上同一個 Wi-Fi。';

  @override
  String get assistantsLimitsHeading => '對所有應用程式的限制';

  @override
  String get assistantsHiddenAreas => '隱藏的領域';

  @override
  String get assistantsHiddenAreasNone => '無。AI 應用程式可以看到所有領域。';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return '對 AI 應用程式隱藏：$areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => '你還沒有領域。';

  @override
  String get assistantsHiddenAreasBody =>
      '在此勾選的領域，其中的項目、專案、備註和參考資料，AI 應用程式都看不到。沒有領域的項目和專案仍然可見。';

  @override
  String assistantsHiddenAreaLost(String area) {
    return '隱藏的領域「$area」已被刪除或取代，其中的內容現在可能沒有領域。為保持私密，凡是本身沒有領域的內容，AI 應用程式都看不到。';
  }

  @override
  String get assistantsHiddenAreaLostShow => '顯示沒有領域的內容';

  @override
  String get assistantsHiddenAreaDelete =>
      '此領域對 AI 應用程式隱藏。刪除後，凡是本身沒有領域的內容它們都看不到，直到你在「AI 助理」中變更。';

  @override
  String get assistantsAskFirst => '變更前詢問';

  @override
  String get assistantsAskFirstOn => '變更生效前先由你審核。';

  @override
  String assistantsAskFirstSome(String apps) {
    return '變更生效前先由你審核，$apps 除外。';
  }

  @override
  String get assistantsAskFirstOff => '變更會立即生效。你可以在「最近活動」中復原。';

  @override
  String get assistantsAskFirstNoApps => '變更生效前先由你審核。目前沒有已連接的應用程式可以變更項目。';

  @override
  String assistantsAskFirstApp(String app) {
    return '$app 變更前詢問';
  }

  @override
  String get assistantsAskOffTitle => '不詢問就變更？';

  @override
  String assistantsAskOffTitleApp(String app) {
    return '允許 $app 不詢問就變更？';
  }

  @override
  String get assistantsAskOffBody =>
      '項目會立即變更，專案會立即新增，你事先看不到。如果助理弄錯，或聽從了所讀文字中隱藏的指示，你事後才會發現。一切都會列在「最近活動」中，30 天內可以復原。AI 應用程式仍然不能刪除任何內容，之後連接的應用程式會先詢問。';

  @override
  String get assistantsAskOffConfirm => '不詢問';

  @override
  String assistantsDontAskAgain(String app) {
    return '不再詢問 $app';
  }

  @override
  String get assistantsDontAskAgainBody =>
      '從現在起，它的變更會立即生效，你事先看不到。你可以在「最近活動」中復原，並在「AI 助理」中重新開啟詢問。';

  @override
  String get assistantsIncludeNotes => '包含備註';

  @override
  String get assistantsIncludeNotesOn => 'AI 應用程式可以讀取和搜尋備註、專案成果和附件名稱。';

  @override
  String get assistantsIncludeNotesOff =>
      'AI 應用程式會得到標題、日期、情境和專案，但得不到備註、專案成果或附件名稱。';

  @override
  String assistantsApproveHidden(String areas) {
    return '它看不到這些隱藏的領域：$areas。';
  }

  @override
  String get assistantsApproveNoneHidden => '沒有隱藏的領域。你可以在設定的「AI 助理」中隱藏。';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app 做了 $count 項變更。',
      one: '$app 做了 $count 項變更。',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => '最近活動';

  @override
  String get assistantsActivityBody => 'AI 應用程式讀取和變更的內容。僅在這台電腦上保留 30 天。';

  @override
  String get assistantsActivityEmpty => '尚無內容。';

  @override
  String get assistantsActivityAll => '顯示全部活動';

  @override
  String get assistantsActivityClear => '清除活動';

  @override
  String get assistantsActivityClearTitle => '清除活動？';

  @override
  String get assistantsActivityClearBody =>
      '這會清空清單。你的項目保持不變，AI 應用程式所做的變更將無法再從這裡復原。';

  @override
  String assistantsActivityRead(String list) {
    return '讀取：$list';
  }

  @override
  String get assistantsActivityReviewSummary => '回顧摘要';

  @override
  String assistantsActivitySearch(String query) {
    return '搜尋了「$query」';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次搜尋',
      one: '$count 次搜尋',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目',
      one: '$count 個項目',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個專案',
      one: '$count 個專案',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return '收集了「$title」';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '收集了 $count 個項目',
      one: '收集了 $count 個項目',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return '變更了「$title」';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '做了 $count 項變更',
      one: '做了 $count 項變更',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return '新增了專案「$title」';
  }

  @override
  String assistantsActivityWanted(String title) {
    return '想變更「$title」';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '想做 $count 項變更',
      one: '想做 $count 項變更',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return '想新增專案「$title」';
  }

  @override
  String get assistantsActivityDeclined => '你已拒絕';

  @override
  String get assistantsActivityTimedOut => '未及時回覆，未作變更';

  @override
  String get assistantsActivityWithdrawn => '在你回覆前已撤回，未作變更';

  @override
  String get assistantsActivityNotApplied => '無法套用';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return '已套用 $applied/$total';
  }

  @override
  String get assistantsActivityUndone => '已復原';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已部分復原：$count 項保留，之後又編輯過',
      one: '已部分復原：$count 項保留，之後又編輯過',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
      one: '$count 次',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return '復原：$what';
  }

  @override
  String get assistantsActivityCantUndo => '這已無法復原。';

  @override
  String get projectsFindHint => '尋找專案';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個下一步',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => '最近使用';

  @override
  String projectPickerCreateNamed(String name) {
    return '建立專案「$name」';
  }

  @override
  String get projectPickerNotActive => '非進行中';

  @override
  String get projectPickerNotActiveHint => '將專案設為進行中後，才能把項目移入其中。';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另外 $count 項，$start–$end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項 · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => '在行事曆中開啟';

  @override
  String dayLineNotDone(String time) {
    return '$time · 未完成';
  }

  @override
  String get doDueGroupTitle => '到期';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項逾期',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '逾期 $count 天',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return '$date起未完成';
  }

  @override
  String get dueSinceYesterday => '自昨天起';

  @override
  String dueSinceTime(String time) {
    return '自 $time 起';
  }

  @override
  String get doPinnedNow => '進行中';

  @override
  String doPinnedNowUntil(String time) {
    return '進行中，至 $time';
  }

  @override
  String doPinnedNextIn(String duration) {
    return '$duration後';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個行動',
      zero: '沒有行動',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個到期',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => '自動檢查更新';

  @override
  String get updatesAutomaticSubtitle =>
      'Trayzero 每天向 trayzero.app 查詢一次最新版本，不會傳送任何關於你或你的清單的資訊。';

  @override
  String get updatesCheckNow => '檢查更新';

  @override
  String get updatesChecking => '正在檢查…';

  @override
  String get updatesUpToDate => '已是最新版本';

  @override
  String get updatesCheckFailed => '無法檢查更新，請稍後再試。';

  @override
  String updateAvailableTitle(String version) {
    return 'Trayzero $version 現已推出';
  }

  @override
  String get updateAvailableBody => '下載新版本，然後開啟它進行安裝。';

  @override
  String get updateCriticalBody => '此更新修正了一個重要問題，請盡快安裝。';

  @override
  String get updateDownload => '下載';

  @override
  String get updateSkipVersion => '略過此版本';

  @override
  String get updateLater => '稍後';

  @override
  String get updateReleaseNotes => '版本說明';

  @override
  String get filterContextAll => '全部';

  @override
  String get filterClearContext => '清除情境篩選';

  @override
  String get filterArea => '領域';

  @override
  String get filterAreaAll => '全部';

  @override
  String filterShownOfTotal(int shown, int total) {
    return '顯示 $total 項中的 $shown 項';
  }

  @override
  String get filterAddedBy => '加入者';

  @override
  String filterAddedByValue(String who) {
    return '加入者：$who';
  }

  @override
  String get filterAddedByAnyone => '所有人';

  @override
  String get filterAddedByMe => '我';

  @override
  String get filterAddedByAssistants => '助理';

  @override
  String get filterShowAll => '顯示全部';

  @override
  String get filterNothingAddedByYou => '這裡沒有你加入的內容';

  @override
  String get inboxSelectThese => '選取這些';

  @override
  String engageUpcomingStarts(String date) {
    return '$date 開始';
  }

  @override
  String get itemRowNoEstimate => '未估計時間';

  @override
  String get projectsSortTooltip => '排序專案';

  @override
  String projectsSortButton(String order) {
    return '排序：$order';
  }

  @override
  String get projectsSortName => '名稱';

  @override
  String get projectsSortRecent => '最近變更';

  @override
  String get checklistTitle => '檢查清單';

  @override
  String checklistProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get checklistAdd => '加入檢查清單';

  @override
  String get checklistAddItem => '加入條目';

  @override
  String get checklistNewItem => '新條目';

  @override
  String get checklistRemoveItem => '移除條目';

  @override
  String get checklistItemRemoved => '條目已移除。';

  @override
  String get checklistUntickAll => '全部取消勾選';

  @override
  String get checklistDelete => '刪除檢查清單';

  @override
  String get checklistDeleted => '檢查清單已刪除。';

  @override
  String get checklistTurnIntoProject => '轉為專案';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已轉為包含 $count 個行動的專案。',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '將 $count 行轉為檢查清單',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone => '已從備註移到檢查清單。';

  @override
  String get checklistAllTicked => '已全部勾選。';

  @override
  String get checklistShow => '顯示檢查清單';

  @override
  String get checklistHide => '隱藏檢查清單';
}
