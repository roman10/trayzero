// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get assistantsPlanPhase => '진행 중인 단계';

  @override
  String get assistantsPlanLeaving => '다음 행동에서 제외';

  @override
  String get assistantsPlanEntering => '다음 행동에 추가';

  @override
  String get assistantsPlanEnd => '맨 끝';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => '취소';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get add => '추가';

  @override
  String get ok => '확인';

  @override
  String get next => '다음';

  @override
  String get back => '뒤로';

  @override
  String get skip => '건너뛰기';

  @override
  String get done => '완료';

  @override
  String get undo => '실행 취소';

  @override
  String get retry => '다시 시도';

  @override
  String get settings => '설정';

  @override
  String get enable => '사용';

  @override
  String get none => '없음';

  @override
  String get notSet => '설정 안 됨';

  @override
  String get search => '검색';

  @override
  String get select => '선택';

  @override
  String get selectItemsHint => '변경할 항목을 탭하세요';

  @override
  String get selectAll => '전체 선택';

  @override
  String get selectNone => '선택 해제';

  @override
  String get inbox => '인박스';

  @override
  String get projects => '프로젝트';

  @override
  String get review => '검토';

  @override
  String get more => '더보기';

  @override
  String get navInbox => '인박스';

  @override
  String get navDo => '실행';

  @override
  String get navProjects => '프로젝트';

  @override
  String get navReview => '검토';

  @override
  String get navMore => '더보기';

  @override
  String get capture => '수집';

  @override
  String get clarify => '처리';

  @override
  String get organize => '정리';

  @override
  String get reflect => '검토';

  @override
  String get engage => '실행';

  @override
  String get nextAction => '다음 행동';

  @override
  String get waitingFor => '대기 중';

  @override
  String get someday => '언젠가';

  @override
  String get somedayMaybe => '언젠가 / 어쩌면';

  @override
  String get reference => '참고 자료';

  @override
  String get calendar => '캘린더';

  @override
  String get project => '프로젝트';

  @override
  String get completed => '완료됨';

  @override
  String get scheduled => '예정';

  @override
  String get needsClarifying => '처리 필요';

  @override
  String get howGtdWorks => 'GTD 작동 방식';

  @override
  String get whatIsGtd => 'GTD란?';

  @override
  String get onboardingPage1Title => '머릿속에서 꺼내세요';

  @override
  String get onboardingPage1Body =>
      '신경 쓰이는 모든 것 — 할 일, 아이디어, 걱정 — 을 인박스에 넣으세요. 일단은 머리를 비우는 게 목적이에요. 정리는 나중에 해도 돼요.';

  @override
  String get onboardingPage2Title => '하나씩 처리해 보세요';

  @override
  String get onboardingPage2Body =>
      '처리 흐름이 수집된 항목을 하나씩 GTD 결정 트리로 안내해요. 실행할 수 있는 일인가? 2분 안에 끝나는가? 위임할 일인가? 프로젝트인가? 다음 행동은 무엇인가?';

  @override
  String get onboardingPage3Title => '시간이 날 때 실행하세요';

  @override
  String get onboardingPage3Body =>
      '실행 탭은 컨텍스트, 에너지, 가용 시간에 따라 다음 행동을 걸러내요. 지금 무엇을 할 수 있는지 한눈에 보여요.';

  @override
  String get onboardingPage4Title => '검토로 신뢰를 유지하세요';

  @override
  String get onboardingPage4Body =>
      '주간 검토가 시스템을 정직하게 유지해요. 일주일에 한 번, 모든 목록을 훑고 인박스를 비우고 앞을 내다보세요.';

  @override
  String get onboardingSeedTitle => '준비 완료';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return '기본 컨텍스트(@phone, @computer, @errands, @home, @office, @anywhere, @waiting)가 미리 들어 있어요. $more → $contexts에서 추가하거나 수정할 수 있어요.';
  }

  @override
  String get onboardingSeedSampleLabel => '샘플 프로젝트 만들기';

  @override
  String get onboardingSeedSampleSubtitle =>
      '시작용 프로젝트와 몇 가지 항목을 추가해 앱이 비어 보이지 않게 해요.';

  @override
  String get projectSectionActive => '진행 중';

  @override
  String get projectSectionUnfiled => '미분류';

  @override
  String get projectSectionOnHold => '보류';

  @override
  String get projectSectionDropped => '중단';

  @override
  String get sampleProjectTitle => 'GTD를 최대한 활용하기';

  @override
  String get sampleProjectOutcome => '매일 인박스를 0으로 비우고 매주 금요일에 주간 검토를 진행하기.';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return '$more에서 ‘$guide’ 읽기';
  }

  @override
  String get sampleItemEmptyEmail => '이메일 받은편지함을 여기로 비우기';

  @override
  String get sampleItemScheduleReview => '매주 금요일 주간 검토를 반복 일정으로 등록하기';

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
  String get onboardingFinish => '시작하기';

  @override
  String get inboxEmptyTitle => '인박스 제로';

  @override
  String get inboxEmptyMessage =>
      '처리할 항목이 없어요. 수집을 눌러 신경 쓰이는 것을 머릿속에서 쏟아내 보세요 — 나중에 처리하면 돼요.';

  @override
  String get inboxEmptyMessageDesktop =>
      '처리할 항목이 없어요. 수집을 클릭해 신경 쓰이는 것을 머릿속에서 쏟아내 보세요 — 나중에 처리하면 돼요.';

  @override
  String get inboxEmptyAction => '지금 수집하기';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '처리할 항목 $count개',
      zero: '처리할 항목 없음',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => '모든 세부 정보 편집';

  @override
  String get processInbox => '인박스 처리';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개를 삭제할까요?',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody => '항목과 첨부 파일이 영구적으로 삭제돼요. 되돌릴 수 없어요.';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 삭제했어요.',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 완료했어요.',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 프로젝트에 정리했어요.',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 프로젝트에 연결했어요. 처리할 때까지 인박스에 남아 있어요.',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 $destination(으)로 옮겼어요.',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return '$count개 선택됨';
  }

  @override
  String captureShowProjects(int count) {
    return '프로젝트 $count개 모두 보기';
  }

  @override
  String get captureTitle => '머릿속 비우기';

  @override
  String get captureHint => '무엇이 떠오르나요?';

  @override
  String get captureToInbox => '인박스에 수집';

  @override
  String get captureNotesHint => '메모 (선택)';

  @override
  String get captureEmptyError => '수집할 내용을 입력하세요';

  @override
  String get captureSubmit => '인박스에 추가';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '인박스에 $count개 추가',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목, 한 줄에 하나씩',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => '하나로 유지';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '쉼표로 $count개로 나눌까요?',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => '나누기';

  @override
  String get captureNotesEachItem => '메모는 각 항목에 추가됩니다';

  @override
  String get dictate => '받아쓰기';

  @override
  String get stopDictation => '받아쓰기 중지';

  @override
  String get dictationUnavailable => '음성 입력을 사용할 수 없습니다. 내용을 직접 입력할 수 있습니다.';

  @override
  String get processTitle => '인박스 처리';

  @override
  String get processCompleteTitle => '인박스 제로!';

  @override
  String get processCompleteNoItems => '처리할 항목이 없어요.';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return '$filed개 정리, 2분 안에 $doneNow개 해치움, $trashed개 휴지통으로. 수고하셨어요.';
  }

  @override
  String processStepCounter(int step, int total) {
    return '$total단계 중 $step단계';
  }

  @override
  String processItemsRemaining(int count) {
    return '$count개 남음';
  }

  @override
  String get previousStepTooltip => '이전 단계';

  @override
  String get skipItemTooltip => '건너뛰기';

  @override
  String get actionableQuestion => '실행이 필요한 일인가요?';

  @override
  String get actionableYes => '네 — 실행이 필요함';

  @override
  String get thirdTab => '세 번째 탭';

  @override
  String get referenceInReview => '검토에서 참고 자료를 열 수 있어요.';

  @override
  String get projectsInMore => '더보기에서 프로젝트를 열 수 있어요.';

  @override
  String get referenceRename => '섹션 이름 변경';

  @override
  String get referenceRemove => '섹션 삭제';

  @override
  String referenceRemoveTitle(String name) {
    return '“$name” 섹션을 삭제할까요?';
  }

  @override
  String referenceRemoveBody(int count) {
    return '미분류로 돌아가는 참고 자료: $count개.';
  }

  @override
  String get referenceNameTaken => '같은 이름의 섹션이 이미 있습니다.';

  @override
  String get referenceFindSection => '섹션 찾기';

  @override
  String get referenceSearchHint => '섹션, 항목, 메모 검색';

  @override
  String referenceCreateNamed(String name) {
    return '“$name” 만들기';
  }

  @override
  String get referenceNewSectionAction => '새 섹션…';

  @override
  String get actionableReference => '아니요 — 참고 자료로 보관';

  @override
  String get actionableSomeday => '아니요 — 언젠가 / 어쩌면';

  @override
  String get actionableTrash => '삭제';

  @override
  String get twoMinQuestion => '2분 안에 끝낼 수 있나요?';

  @override
  String get twoMinYes => '네 — 지금 바로 할게요';

  @override
  String get delegateQuestion => '다른 사람이 할 수 있나요?';

  @override
  String get waitingOnPromptTitle => '누구를 기다리고 있나요?';

  @override
  String get waitingOnPromptHint => '이름 또는 시스템';

  @override
  String get recurrencePrompt => '반복할까요?';

  @override
  String get recurrenceOff => '반복 안 함';

  @override
  String get capturedLabel => '수집됨';

  @override
  String get processEditCaptured => '제목과 메모 편집';

  @override
  String get clarifyNotActionable => '실행이 필요 없음';

  @override
  String get clarifyActionableLadder => '실행 필요: 처음으로 \'예\'라고 답하는 질문';

  @override
  String get clarifyMultiStepQuestion => '여러 단계가 필요한가요?';

  @override
  String get clarifyDayQuestion => '특정한 날에 해야 하나요?';

  @override
  String get clarifyDoItNow => '지금 바로 하기';

  @override
  String get clarifyKeepAsReference => '참고 자료로 보관';

  @override
  String get clarifyFileWaiting => '대기 중으로 이동';

  @override
  String clarifyCapturedOn(String date) {
    return '수집: $date';
  }

  @override
  String get clarifyMoveHint => '다른 항목으로 이동';

  @override
  String get listKeysMoveHint => '이동';

  @override
  String get showKeyHints => '키 힌트 보기';

  @override
  String get hideKeyHints => '키 힌트 숨기기';

  @override
  String get keySpace => '스페이스';

  @override
  String get engageTitle => '지금 실행';

  @override
  String engageUpcomingCount(int count) {
    return '예정된 행동 $count개';
  }

  @override
  String engageNextAvailable(String date) {
    return '다음 행동 시작일은 $date입니다.';
  }

  @override
  String get engageViewUpcoming => '예정된 행동 보기';

  @override
  String get engageUpcomingTitle => '예정된 행동';

  @override
  String get engageEmptyTitle => '아직 다음 행동이 없어요';

  @override
  String get engageEmptyMessage => '수집하거나 인박스를 처리해서 다음 행동 목록을 만들어 보세요.';

  @override
  String get engageInlineEmpty => '다음 행동이 아직 없어요 — 무언가를 수집하거나 인박스를 처리해 보세요.';

  @override
  String get engageOpenInbox => '인박스 열기';

  @override
  String get engageNoMatchTitle => '일치하는 항목이 없어요';

  @override
  String get hardLandscape => '캘린더';

  @override
  String get hardLandscapeSubtitle => '오늘 마감 및 기한 초과';

  @override
  String get filterAllContexts => '모든 컨텍스트';

  @override
  String get filterNoContext => '컨텍스트 없음';

  @override
  String get filterAnyTime => '시간 무관';

  @override
  String get filterUnder5m => '5분 이내';

  @override
  String get filterUnder15m => '15분 이내';

  @override
  String get filterUnder30m => '30분 이내';

  @override
  String get filterUnder1h => '1시간 이내';

  @override
  String get filterAnyEnergy => '에너지 무관';

  @override
  String get filterTime => '시간';

  @override
  String get filterTimeAny => '전체';

  @override
  String get filterEnergyAny => '전체';

  @override
  String get dayLineLabel => '오늘의 일정';

  @override
  String dayLineFitButton(String duration, String title) {
    return '$title까지 $duration. 맞는 작업 보기';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '$title까지 $duration';
  }

  @override
  String dayLineFitActive(String duration) {
    return '$duration 안에 끝나는 작업 표시 중';
  }

  @override
  String dayLineNow(String time) {
    return '지금, $time';
  }

  @override
  String get energyLow => '낮음';

  @override
  String get energyMedium => '보통';

  @override
  String get energyHigh => '높음';

  @override
  String get projectsTitle => '프로젝트';

  @override
  String get newProject => '새 프로젝트';

  @override
  String get organizeLooseActionsTooltip => '미배정 행동 정리';

  @override
  String get projectsEmptyTitle => '아직 프로젝트가 없어요';

  @override
  String get projectsEmptyMessage =>
      '프로젝트는 한 번에 끝나지 않는 모든 결과물이에요. 프로젝트를 만들어 관련된 다음 행동을 묶고 목표를 향한 흐름을 유지해 보세요.';

  @override
  String get projectMissingNextAction => '다음 행동이 지정되지 않음';

  @override
  String get organizeActionsTitle => '행동 정리';

  @override
  String get organizeEmptyTitle => '미배정 항목 없음';

  @override
  String get organizeEmptyMessage =>
      '모든 다음 행동이 이미 프로젝트에 속해 있어요. 새로 들어오는 미배정 행동은 여기에 나타나 정리할 수 있어요.';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개를 프로젝트에 배정',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => '다음 행동 추가';

  @override
  String get addNextActionHint => '예: 사라에게 일정 이메일 보내기';

  @override
  String projectActionAdded(String title) {
    return '추가됨: $title';
  }

  @override
  String get addExistingActions => '기존 행동 가져오기';

  @override
  String get noUnassignedActionsMessage => '가져올 미배정 다음 행동이 없어요.';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 추가',
    );
    return '$_temp0';
  }

  @override
  String get editProject => '프로젝트 편집';

  @override
  String get projectName => '프로젝트 이름';

  @override
  String get projectNameHint => '예: 새 웹사이트 런칭하기';

  @override
  String get projectNameRequired => '프로젝트 이름을 입력하세요';

  @override
  String get areaOfFocusOptional => '책임 영역 (선택)';

  @override
  String get projectDefaultContext => '새 행동의 기본 컨텍스트';

  @override
  String get unfiledOption => '— 미분류 —';

  @override
  String get dueDate => '마감일';

  @override
  String get deleteProjectConfirmTitle => '프로젝트를 삭제할까요?';

  @override
  String get deleteProjectWarning => '여기에 속한 항목은 미분류 상태가 되지만 삭제되지는 않아요.';

  @override
  String get addActionFab => '행동 추가';

  @override
  String get projectOutcomeHint => '\"완료\"는 어떤 모습인가요?';

  @override
  String get outcomeSection => '결과';

  @override
  String get nextActionsSection => '다음 행동';

  @override
  String get noNextActionsMessage => '아직 다음 행동이 없어요.';

  @override
  String get statusTooltip => '상태';

  @override
  String get reviewTitle => '검토';

  @override
  String get weeklyReviewCardTitle => '주간 검토';

  @override
  String get weeklyReviewCardSubtitle =>
      '인박스, 목록, 프로젝트를 차례로 점검하세요. 시스템을 믿을 수 있게 유지하는 의식이에요.';

  @override
  String get calendarEmpty => '특정 날짜에 묶인 항목이 없어요.';

  @override
  String get waitingForEmpty => '위임한 항목이 없어요.';

  @override
  String get somedayEmpty => '언젠가 / 어쩌면 항목이 없어요.';

  @override
  String get referenceEmpty => '아직 참고 자료가 없어요';

  @override
  String get referenceEmptyMessage =>
      '받은 편지함 항목을 참고 자료로 처리하면 여기에 보관돼요. 원하면 섹션에 넣을 수도 있어요.';

  @override
  String get completedThisWeek => '이번 주 완료';

  @override
  String get completedThisWeekEmpty => '이번 주에 완료한 항목이 아직 없어요.';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => '재결정 필요';

  @override
  String get calendarTodayAndUpcoming => '오늘 및 예정';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기한 초과 $count개',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => '머리를 비우세요';

  @override
  String get reviewStep1Body => '신경 쓰이는 모든 것을 인박스에 수집해야 시스템을 신뢰할 수 있어요.';

  @override
  String get reviewStep2Title => '인박스를 0으로';

  @override
  String get reviewStep2Body => '결정 트리를 따라 수집된 모든 항목을 처리해서 인박스를 비우세요.';

  @override
  String get reviewStep3Title => '다음 행동 점검';

  @override
  String get reviewStep3Body =>
      '모든 행동을 훑어보세요. 끝났나요? 완료 표시. 오래됐나요? 수정하거나 삭제. 여전히 다음인가요? 그대로 두세요.';

  @override
  String get reviewStep4Title => '대기 중 목록 점검';

  @override
  String get reviewStep4Body => '누군가에게서 답이 왔나요? 후속 조치가 필요한가요? 업데이트하거나 제거하세요.';

  @override
  String get reviewStep5Title => '모든 프로젝트 점검';

  @override
  String get reviewStep5Body =>
      '각 프로젝트의 결과를 검토하세요. 멈춰 있는 프로젝트에 다음 행동을 추가하거나 보류 또는 완료로 표시하세요. 대기 중이거나 예정된 작업도 진행으로 간주합니다.';

  @override
  String get reviewStep6Title => '돌아보고 내다보기';

  @override
  String get reviewStep6Body =>
      '지난주 캘린더에서 후속 조치할 일이 있나요? 앞으로 2주 동안 지금 미리 준비할 수 있는 일이 있나요?';

  @override
  String get reviewStep7Title => '언젠가 / 어쩌면 점검';

  @override
  String get reviewStep7Body => '지금 시작해 볼 만한 게 있나요? 프로젝트나 다음 행동으로 옮겨 보세요.';

  @override
  String reviewStepCounter(int step, int total) {
    return '$total단계 중 $step단계';
  }

  @override
  String reviewNextStep(String step) {
    return '다음: $step';
  }

  @override
  String get finishReview => '검토 마치기';

  @override
  String get reviewCompleteSnackbar => '주간 검토 완료';

  @override
  String get searchHint => '항목, 메모 검색';

  @override
  String get commandPaletteTitle => '검색 및 명령';

  @override
  String get commandPaletteHint => '항목을 검색하거나 명령을 입력하세요';

  @override
  String get commandPaletteGoTo => '이동';

  @override
  String get commandPaletteActions => '동작';

  @override
  String get commandPaletteItems => '항목';

  @override
  String get commandPaletteShowAllInSearch => '검색에서 모두 보기';

  @override
  String get commandPaletteStartReview => '주간 검토 시작';

  @override
  String get commandPaletteSelectedItem => '선택한 항목';

  @override
  String get commandPaletteSetDueDate => '마감일 설정';

  @override
  String get searchMinChars => '두 글자 이상 입력하세요';

  @override
  String get clearFilters => '필터 지우기';

  @override
  String get clearSearch => '검색 지우기';

  @override
  String searchNoResults(String query) {
    return '\"$query\"에 대한 결과가 없어요';
  }

  @override
  String get searchNoMatchTitle => '일치하는 항목이 없어요';

  @override
  String get searchNoMatchMessage =>
      '현재 필터와 일치하는 결과가 없어요. 조건을 넓히거나 필터를 지워 보세요.';

  @override
  String get filterAllProjects => '모든 프로젝트';

  @override
  String get filterCompleted => '완료됨';

  @override
  String get statusInbox => '인박스';

  @override
  String get statusNext => '다음';

  @override
  String get statusWaiting => '대기 중';

  @override
  String get statusSomeday => '언젠가';

  @override
  String get statusReference => '참고';

  @override
  String get appearanceSection => '화면';

  @override
  String get themeLabel => '테마';

  @override
  String get themeFollowSystem => '시스템 설정';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get hapticFeedback => '햅틱 피드백';

  @override
  String get homeScreenWidgetsSection => '홈 화면 위젯';

  @override
  String get widgetAuto => '자동';

  @override
  String get widgetBackground => '배경';

  @override
  String get widgetOpacity => '배경 불투명도';

  @override
  String get widgetForeground => '텍스트 및 아이콘';

  @override
  String get widgetTransparent => '투명';

  @override
  String get widgetSolid => '불투명';

  @override
  String get widgetResetColors => '색상 재설정';

  @override
  String get widgetContrastOverride =>
      '불투명도가 75% 이상이면 배경과 대비되도록 텍스트와 아이콘 색상이 자동으로 조정됩니다.';

  @override
  String get widgetContrastHint => '배경화면과 대비되는 밝거나 어두운 텍스트를 선택하세요.';

  @override
  String get widgetClockLabel => '시간 및 날짜 표시';

  @override
  String get widgetTextLabel => '위젯 글자';

  @override
  String get widgetTextStandard => '표준';

  @override
  String get widgetTextCompact => '작게';

  @override
  String get widgetTextDescription =>
      '작게를 선택하면 더 많은 작업이 표시돼요. 위젯은 계속 휴대전화의 글자 크기를 따릅니다.';

  @override
  String get languageLabel => '언어';

  @override
  String get languageFollowSystem => '시스템 기본값';

  @override
  String get firstWeekdayLabel => '한 주의 시작 요일';

  @override
  String get firstWeekdaySystem => '자동';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day(기기 지역 기준)';
  }

  @override
  String get contextsLabel => '컨텍스트';

  @override
  String get areasOfFocusLabel => '책임 영역';

  @override
  String get sidebarActiveProjects => '진행 중인 프로젝트';

  @override
  String get widenSidebar => '사이드바 넓히기';

  @override
  String get narrowSidebar => '사이드바 좁히기';

  @override
  String get sidebarWidth => '사이드바 너비';

  @override
  String get calendarSyncLabel => '캘린더 동기화';

  @override
  String get remindersSection => '알림';

  @override
  String get weeklyReviewNudge => '주간 검토 알림';

  @override
  String get weeklyReviewNudgeDescription => '매주 금요일 오후 4시에 부드럽게 알려드려요.';

  @override
  String get remindBeforeDue => '마감 전 미리 알림';

  @override
  String get remindBeforeDueOff => '끄기 · 마감 시각에만 알림';

  @override
  String get deferSurfaceLabel => '시간이 없는 항목 알림 시각';

  @override
  String get deferSurfaceDescription => '시작일, 마감일, 종일 항목에 적용돼요';

  @override
  String get checkingNotificationStatus => '알림 상태 확인 중…';

  @override
  String exportBackupError(String error) {
    return '내보낼 수 없어요: $error';
  }

  @override
  String get weeklyBackupReminder => '주간 백업 알림';

  @override
  String get weeklyBackupReminderDescription => '매주 일요일 아침에 내보내서 저장하라고 알려드려요.';

  @override
  String notificationDueTitle(String title) {
    return '마감: $title';
  }

  @override
  String notificationSoonTitle(String title) {
    return '곧 마감: $title';
  }

  @override
  String notificationReadyTitle(String title) {
    return '시작 가능: $title';
  }

  @override
  String get notificationReadyBody => '보류된 항목을 이제 진행할 수 있어요.';

  @override
  String get notificationWeeklyReviewTitle => '주간 검토 시간이에요';

  @override
  String get notificationWeeklyReviewBody =>
      '인박스, 목록, 프로젝트를 훑어보고 시스템을 믿을 수 있게 유지하세요.';

  @override
  String get notificationBackupTitle => 'Trayzero 데이터를 백업하세요';

  @override
  String notificationBackupBody(String more, String backup) {
    return '$more → $backup에서 이 기기 밖에 사본을 저장하세요.';
  }

  @override
  String get notificationActionSnooze => '1일 후 다시 알림';

  @override
  String get notificationActionSnooze10Minutes => '10분 후 다시 알림';

  @override
  String get notificationActionSnooze1Hour => '1시간 후 다시 알림';

  @override
  String get notificationActionSnoozeTomorrow => '내일 다시 알림';

  @override
  String get notificationActionDoneShort => '완료';

  @override
  String get notificationActionSnooze1HourShort => '1시간 후';

  @override
  String get notificationActionSnoozeTomorrowShort => '내일';

  @override
  String get snoozeRemindsAgain => '다시 알림';

  @override
  String get snoozeCancel => '다시 알림 취소';

  @override
  String get notificationActionDone => '완료로 표시';

  @override
  String get notificationActionMoveToNextActions => '다음 행동으로 이동';

  @override
  String get notificationActionStartReview => '검토 시작';

  @override
  String get notificationActionBackUpNow => '지금 백업';

  @override
  String get notificationChannelName => '알림';

  @override
  String get notificationChannelDescription => '할 일과 검토를 위한 Trayzero 알림';

  @override
  String get importConfirmTitle => '이 백업을 가져올까요?';

  @override
  String importConfirmBody(String sections) {
    return '$sections을(를) 추가하거나 업데이트해요.\n\n같은 id의 기존 항목은 백업 버전으로 덮어쓰여요. 되돌릴 수 없어요.';
  }

  @override
  String get importButton => '가져오기';

  @override
  String get importFromPasteTitle => '백업 JSON 붙여넣기';

  @override
  String get importFromPasteDescription => '백업 텍스트를 대신 붙여넣어요.';

  @override
  String get pasteBackupHint => '백업 JSON 붙여넣기…';

  @override
  String get crashReports => '충돌 보고서 보내기';

  @override
  String get crashReportsDescription =>
      'Sentry를 통해 익명 충돌 및 오류 보고서를 보내요. 개인 정보는 수집하지 않아요. 기본값은 꺼짐이에요.';

  @override
  String get crashReportsEnabled => '다음 실행 시 충돌 보고서가 전송돼요';

  @override
  String get crashReportsDisabled => '충돌 보고서가 꺼졌어요';

  @override
  String get showOnboardingAgain => '온보딩 다시 보기';

  @override
  String get versionLabel => '버전';

  @override
  String get settingsFooter =>
      '로컬 우선. 데이터는 이 기기에 저장돼요. David Allen의 Getting Things Done 방법론에서 영감을 받았어요.';

  @override
  String get editTitle => '편집';

  @override
  String get saveError => '변경 사항을 저장하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get itemDeletedWhileEditing => '이 항목이 삭제되어 최근 변경 사항을 저장하지 못했습니다.';

  @override
  String get savedIndicator => '저장됨';

  @override
  String get inspectorSaving => '저장 중…';

  @override
  String get inspectorNotSaved => '저장되지 않음';

  @override
  String get titleLabel => '제목';

  @override
  String get titleRequired => '제목을 입력하세요';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return '제목은 필수입니다. 이대로 나가면 “$title”(으)로 유지됩니다.';
  }

  @override
  String get notesLabel => '메모';

  @override
  String get statusSection => '상태';

  @override
  String get contextSection => '컨텍스트';

  @override
  String get energySection => '에너지';

  @override
  String get timeEstimateSection => '예상 시간';

  @override
  String get waitingOnSection => '기다리는 대상';

  @override
  String get waitingOnHint => '누구를 또는 무엇을 기다리고 있나요?';

  @override
  String get projectSection => '프로젝트';

  @override
  String get datesSection => '날짜';

  @override
  String get dueLabel => '마감';

  @override
  String get dueByLabel => '마감';

  @override
  String dueByDate(String date) {
    return '$date까지';
  }

  @override
  String get deadlineBeforeStart => '마감일은 시작일과 같거나 이후여야 합니다.';

  @override
  String get deferUntilLabel => '보류 기간';

  @override
  String get repeatSection => '반복';

  @override
  String get recurrenceNeedsDeferHint =>
      '위에 보류 날짜를 추가해야 반복을 사용할 수 있어요 — 반복은 그 날짜를 앞으로 옮기는 방식으로 동작해요.';

  @override
  String get recurrenceNeedsDueDateHint =>
      '위에 마감일 또는 보류 날짜를 추가해야 반복을 사용할 수 있어요 — 반복은 그 날짜를 앞으로 옮기는 방식으로 동작해요.';

  @override
  String get recurrenceExplanation => '이 항목을 완료하면 다음 항목이 날짜가 옮겨진 채로 나타나요.';

  @override
  String get recurrenceNoDateNextActionError =>
      '반복으로 설정됐지만 보류 날짜가 없어요. 완료해도 다음 항목이 만들어지지 않아요. 위에 보류 날짜를 추가하거나 반복을 꺼주세요.';

  @override
  String get recurrenceNoDateError =>
      '반복으로 설정됐지만 마감일 또는 보류 날짜가 없어요. 완료해도 다음 항목이 만들어지지 않아요. 위에 날짜를 추가하거나 반복을 꺼주세요.';

  @override
  String get attachmentsSection => '첨부';

  @override
  String get markComplete => '완료 표시';

  @override
  String get inspectorMove => '이동…';

  @override
  String get moreDetails => '추가 세부정보';

  @override
  String get reopen => '다시 열기';

  @override
  String get deleteItemConfirmTitle => '항목을 삭제할까요?';

  @override
  String get deleteItemConfirmBody => '되돌릴 수 없어요.';

  @override
  String get completeError => '이 항목을 완료할 수 없어요.';

  @override
  String get reopenError => '이 항목을 다시 열 수 없어요.';

  @override
  String get remindersBlockedWarning => '시스템 설정에서 알림이 차단돼 있어요 — 알림이 오지 않아요.';

  @override
  String get remindersOffWarning => '알림이 꺼져 있어요 — 알림이 오지 않아요.';

  @override
  String get preciseReminderOffWarning =>
      '정확한 알림 시각이 꺼져 있어요 — 짧은 알림은 지연될 수 있어요.';

  @override
  String get allowExactAlarms => '정확한 알람 허용';

  @override
  String get noContextsAvailable => '아직 컨텍스트가 없어요 — 설정에서 추가해 보세요.';

  @override
  String get noActiveProjects => '진행 중인 프로젝트가 없어요.';

  @override
  String get attachmentPhoto => '사진';

  @override
  String get attachmentCamera => '카메라';

  @override
  String get attachmentVoiceMemo => '음성 메모';

  @override
  String get attachmentStop => '정지';

  @override
  String get remove => '제거';

  @override
  String get imageViewerClose => '닫기';

  @override
  String imageViewerCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String attachmentPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '사진 $count장',
    );
    return '$_temp0';
  }

  @override
  String attachmentAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '음성 메모 $count개',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => '관심 영역';

  @override
  String get useProjectArea => '프로젝트 영역 사용';

  @override
  String projectAreaName(String name) {
    return '$name (프로젝트에서 상속)';
  }

  @override
  String get filterNoArea => '영역 없음';

  @override
  String get filterAllAreas => '모든 영역';

  @override
  String get areasUsage =>
      '작업 및 프로젝트 상세 화면에서 영역을 지정하세요. 다음 행동에서는 영역 필터로 전환할 수 있습니다.';

  @override
  String get areasTitle => '책임 영역';

  @override
  String get newArea => '새 영역';

  @override
  String get renameArea => '영역 이름 변경';

  @override
  String get areasEmptyMessage => '집, 학교, 개인 등의 영역을 만들어 작업과 프로젝트를 묶으세요.';

  @override
  String get areaNameHint => '예: 건강, 커리어, 가족';

  @override
  String deleteAreaConfirmTitle(String name) {
    return '\"$name\"을(를) 삭제할까요?';
  }

  @override
  String get deleteAreaWarning => '작업과 프로젝트는 유지되며 이 영역에 대한 연결이 해제됩니다.';

  @override
  String get contextsTitle => '컨텍스트';

  @override
  String get newContext => '새 컨텍스트';

  @override
  String get editContext => '컨텍스트 편집';

  @override
  String get contextsEmptyMessage =>
      '아직 컨텍스트가 없어요. 컨텍스트는 행동에 어디서 또는 무엇으로 할 수 있는지 태그를 붙여요 (@phone, @home, @errands).';

  @override
  String get nameLabel => '이름';

  @override
  String get iconLabel => '아이콘';

  @override
  String get colorLabel => '색상';

  @override
  String deleteContextConfirmTitle(String name) {
    return '$name을(를) 삭제할까요?';
  }

  @override
  String get deleteContextWarning => '이 컨텍스트를 사용하는 항목은 컨텍스트를 잃게 돼요.';

  @override
  String get contextNameTaken => '같은 이름의 컨텍스트가 이미 있습니다.';

  @override
  String get calendarSyncTitle => '캘린더 동기화';

  @override
  String get calendarSyncIntro =>
      '마감일이 있는 항목을 시스템 캘린더에 반영하고, \"#gtd\" 태그가 붙은 이벤트를 Trayzero 인박스로 가져와요.';

  @override
  String get enableCalendarSync => '캘린더 동기화 켜기';

  @override
  String get targetCalendar => '대상 캘린더';

  @override
  String get calendarAccessDenied =>
      '캘린더 접근 권한이 거부됐어요. 권한을 허용해야 대상 캘린더를 선택할 수 있어요.';

  @override
  String get grantCalendarAccess => '캘린더 접근 허용';

  @override
  String get noCalendarsAvailable =>
      '사용 가능한 캘린더가 없어요. 방금 권한을 허용했다면 잠시 후 다시 시도해 보세요. 시스템 캘린더/계정 설정에서 캘린더 동기화가 켜져 있는지도 확인해 주세요.';

  @override
  String get mirrorOutAction => '항목 → 캘린더로 내보내기';

  @override
  String get importInAction => '#gtd 이벤트 → 인박스로 가져오기';

  @override
  String mirrorOutSuccess(int written) {
    return '$written개 항목을 내보냈어요';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return '$written개 항목을 내보내고 오래된 $removed개를 정리했어요';
  }

  @override
  String importInSuccess(int count) {
    return '캘린더 이벤트 $count개를 가져왔어요';
  }

  @override
  String get mirroringProgress => '내보내는 중…';

  @override
  String get importingProgress => '가져오는 중…';

  @override
  String get calendarSyncTip =>
      '팁: 캘린더 이벤트 제목 어디든 \"#gtd\"를 넣으면 다음 동기화 때 Trayzero 인박스에 나타나요.';

  @override
  String get gtdDiagramTitle => 'GTD 작동 방식';

  @override
  String get gtdDiagramSubtitle =>
      '열려 있는 모든 고리를 머릿속에서 꺼내 신뢰할 수 있는 시스템으로 옮기는 다섯 단계예요. 강조된 목록을 누르면 그곳으로 바로 이동해요.';

  @override
  String get gtdDiagramSubtitleDesktop =>
      '열려 있는 모든 고리를 머릿속에서 꺼내 신뢰할 수 있는 시스템으로 옮기는 다섯 단계예요. 강조된 목록을 클릭하면 그곳으로 바로 이동해요.';

  @override
  String get gtdAttribution => 'David Allen의 방법론 · gettingthingsdone.com';

  @override
  String get youAreHere => '현재 위치';

  @override
  String get gtdStage1Body =>
      '신경 쓰이는 것은 무엇이든 인박스에 던져 넣으세요 — 할 일, 아이디어, 걱정. 거르지도, 정리하지도 마세요.';

  @override
  String get captureHomeScreenTitle => '홈 화면에서 수집';

  @override
  String get captureAndroidWidgetHelp =>
      '받은함 위젯을 추가하면 생각을 수집하고 홈 화면으로 돌아갈 수 있어요. 항목 제목도 보려면 위젯 목록에서 받은함 목록을 선택하세요.';

  @override
  String get captureWidgetManual =>
      '홈 화면을 길게 누른 후 위젯 → Trayzero → Trayzero 받은함를 선택하세요.';

  @override
  String get captureAddWidget => '받은함 위젯 추가';

  @override
  String get captureIosWidgetHelp =>
      '홈 화면을 길게 누르고 편집 → 위젯 추가를 누른 뒤 Trayzero를 검색해 받은함 위젯을 선택하세요. 항목 제목도 보려면 위젯 목록에서 받은함 목록을 선택하세요.';

  @override
  String get capturePinShortcutHelp =>
      '한 번에 열려면 Trayzero의 ‘받은함에 추가’ 동작으로 단축어를 만드세요. 텍스트를 ‘매번 묻기’로 설정하고 단축어 메뉴에서 ‘홈 화면에 추가’를 선택하세요.';

  @override
  String get captureShortcutsHelp =>
      '단축어에서 Trayzero를 찾아 ‘받은함에 추가’를 실행하면 Trayzero를 열지 않고 텍스트를 수집할 수 있어요.';

  @override
  String get captureOpenShortcuts => '단축어 열기';

  @override
  String get gtdStage2Body =>
      '한 번에 하나씩 꺼내서 그게 무엇인지 결정하세요. 처리 흐름이 각 항목을 이 결정 트리로 안내해요:';

  @override
  String get gtdStage3Body => '결과가 알맞은 목록에 자리 잡으면 더 이상 머릿속에 남는 게 없어요.';

  @override
  String get gtdStage3Footnote => '대기 / 캘린더 / 언젠가 / 참고 자료는 검토 아래에 있어요.';

  @override
  String get gtdStage4Body =>
      '목록을 꾸준히 검토하세요 — 특히 주간 검토 — 그래야 시스템을 계속 믿을 수 있어요.';

  @override
  String get gtdStage5Body =>
      '그냥 해내세요 — 컨텍스트, 시간, 에너지, 우선순위에 따라 맑은 정신으로 행동을 골라 실행해요.';

  @override
  String get decisionNotActionableQ => '실행할 수 없는 일?';

  @override
  String get decisionNotActionableA => '휴지통, 언젠가/어쩌면, 또는 참고 자료';

  @override
  String get decisionTwoMinQ => '2분 안에 끝나는 일?';

  @override
  String get decisionTwoMinA => '지금 바로 실행';

  @override
  String get decisionDelegateQ => '다른 사람이 해야 할 일?';

  @override
  String get decisionDelegateA => '위임 → 대기 중';

  @override
  String get decisionMultiStepQ => '여러 단계가 필요한 일?';

  @override
  String get decisionMultiStepA => '프로젝트로 만들기';

  @override
  String get decisionOtherwiseQ => '그 외';

  @override
  String get decisionOtherwiseA => '바로 다음 행동을 정의';

  @override
  String get supportTitle => 'Trayzero 응원하기';

  @override
  String get supportIntro =>
      'Trayzero는 모든 기능이 열린 무료 앱입니다. 도움이 되었다면 보탬을 줄 수 있어요. 앱을 독립적이고 광고 없는 상태로 유지하는 데 도움이 됩니다.';

  @override
  String get supportUnavailable => '지금은 후원 옵션을 사용할 수 없습니다.';

  @override
  String get supportTipHeader => '팁 남기기';

  @override
  String get supportTipSmall => '작은 팁';

  @override
  String get supportTipLarge => '큰 팁';

  @override
  String get supportSupporterYearly => '후원자 — 연간';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / 년 · 가장 합리적 · 개발 후원';
  }

  @override
  String get supportSupporterMonthly => '후원자 — 월간';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / 월 · 언제든 해지 가능';
  }

  @override
  String supportOpeningStore(String store) {
    return '$store 여는 중…';
  }

  @override
  String get supportRestoring => '구매 복원 중…';

  @override
  String get supportRestore => '구매 복원';

  @override
  String get supportRestoreSubtitle => '이미 후원자이신가요? 이 기기에서 복원하세요.';

  @override
  String get supportAutoRenewNote => '구독은 설정에서 취소하기 전까지 자동으로 갱신됩니다.';

  @override
  String get legalPrivacyPolicy => '개인정보 처리방침';

  @override
  String get legalTermsOfUse => '이용약관';

  @override
  String get supportThanksTip => '정말 감사합니다! 💙';

  @override
  String get supportThanksSupporter => '이제 후원자가 되셨어요 — 감사합니다! 💙';

  @override
  String get supportRestored => '구매가 복원되었습니다. 다시 오신 걸 환영해요! 💙';

  @override
  String get supportRestoreNone => '이전 구매 내역을 찾을 수 없습니다.';

  @override
  String get supportBadgeYearly => '후원자 · 연간';

  @override
  String get supportBadgeMonthly => '후원자 · 월간';

  @override
  String get supportBadgeGeneric => '후원자';

  @override
  String get supportBadgeSubtitle => 'Trayzero를 독립적으로 유지해 주셔서 감사합니다.';

  @override
  String get calendarLookupFailed =>
      '기기의 캘린더를 불러올 수 없습니다. 캘린더 앱에서 계정 동기화를 확인한 후 다시 시도하세요.';

  @override
  String get calendarPermissionHelp =>
      '권한 요청이 표시되지 않으면 앱 설정에서 캘린더 접근을 허용한 후 돌아오세요.';

  @override
  String get calendarOpenSettings => '앱 설정 열기';

  @override
  String get calendarSettingsFailed =>
      '앱 설정을 열 수 없습니다. 기기 설정에서 Trayzero의 캘린더 접근을 허용하세요.';

  @override
  String get calendarSelectionUnavailable =>
      '이전에 선택한 캘린더를 사용할 수 없습니다. 다른 캘린더를 선택하세요.';

  @override
  String get dockIconAmber => '앰버';

  @override
  String get dockIconSystem => '시스템';

  @override
  String get dockIcon => 'Dock 아이콘';

  @override
  String get dockIconDescription =>
      'Trayzero 실행 중 Dock에 표시할 아이콘을 선택하세요. 업데이트 후에도 이 Mac에 설정이 유지됩니다.';

  @override
  String get finderIcon => 'Finder와 검색에서도 이 아이콘 사용';

  @override
  String get finderIconInstructions =>
      '아이콘을 복사하고 Finder를 여세요. Trayzero가 선택된 상태에서 ⌘I를 누르고 왼쪽 위의 작은 아이콘을 클릭한 다음 ⌘V를 누르세요. 업데이트 후 다시 설정해야 할 수 있습니다.';

  @override
  String get finderIconCopyFailed => '아이콘을 복사할 수 없습니다. 다시 시도하세요.';

  @override
  String get copyIconAndOpenFinder => '아이콘 복사 및 Finder 열기';

  @override
  String get appIcon => '앱 아이콘';

  @override
  String get appIconAndroidDescription =>
      '앱 색상과 별도로 홈 화면 아이콘을 선택하세요. 런처 업데이트에 시간이 걸리거나 기기의 색조가 적용될 수 있습니다.';

  @override
  String get appIconDescription =>
      '앱 색상과 별도로 아이콘을 선택하세요. 기기에서 자체 색조를 적용할 수 있습니다. iOS는 아이콘 변경 시 확인 알림을 표시합니다.';

  @override
  String get appIconChangeFailed =>
      '앱 아이콘을 변경하지 못했습니다. Trayzero가 열린 상태에서 다시 시도하세요.';

  @override
  String get textSizeLabel => '글자 크기';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return '이 컴퓨터에서 글자와 아이콘을 키우거나 줄입니다. $bigger 및 $smaller 키로도 바꿀 수 있습니다.';
  }

  @override
  String get textSizeBigger => '글자 크게';

  @override
  String get textSizeSmaller => '글자 작게';

  @override
  String get textSizeDefault => '기본 글자 크기';

  @override
  String get textSizeReset => '재설정';

  @override
  String get textSizeSearchTerms => '확대, 축소, 줌, zoom, 글꼴, 텍스트';

  @override
  String get appColor => '앱 색상';

  @override
  String get appColorDescription =>
      '라이트 모드와 다크 모드에서 사용할 수 있습니다. GTD 목록 색상의 의미는 유지됩니다.';

  @override
  String get paletteAmber => 'Trayzero 앰버 — 기본';

  @override
  String get paletteBlue => '파랑';

  @override
  String get paletteCyan => '시안';

  @override
  String get paletteTeal => '청록';

  @override
  String get paletteGreen => '초록';

  @override
  String get paletteViolet => '보라';

  @override
  String get paletteRose => '로즈';

  @override
  String get appIconNotificationNote =>
      'Android 알림은 예약 시 선택한 앱 아이콘 색상을 사용합니다. 기존 알림은 다시 예약될 때 업데이트됩니다. 일부 기기에서는 기본 앱 아이콘이 표시될 수 있습니다.';

  @override
  String get appearanceSaveFailed => '화면 설정을 저장하지 못했습니다. 이전 설정으로 복원했습니다.';

  @override
  String mirrorOutPendingCleanup(int count) {
    return '캘린더 일정 $count개를 아직 삭제하지 못했습니다. 다시 동기화해 주세요.';
  }

  @override
  String get weeklyReviewResume => '주간 검토 이어하기';

  @override
  String get weeklyReviewStartOver => '처음부터 다시 하기';

  @override
  String get weeklyReviewStartOverTitle => '주간 검토를 처음부터 다시 할까요?';

  @override
  String get weeklyReviewStartOverBody =>
      '이 검토의 진행 위치가 지워지고 첫 단계부터 다시 시작합니다. 항목과 프로젝트에 이미 적용한 변경 사항은 그대로 유지됩니다.';

  @override
  String get weeklyReviewProgressSaved => '화면을 나가도 진행 상황이 저장됩니다.';

  @override
  String get weeklyReviewSaveError => '진행 상황을 저장하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get weeklyReviewActionError => '변경 사항을 저장하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get weeklyReviewListEmpty => '검토할 항목이 없습니다.';

  @override
  String get weeklyReviewProjectAwaiting => '대기 중이거나 예정된 작업이 프로젝트를 진행하고 있습니다.';

  @override
  String get weeklyReviewProjectMoving => '다음 행동 설정됨';

  @override
  String get weeklyReviewOpenProject => '프로젝트 열기';

  @override
  String get processTwoMinNo => '아니요 — 계속 정리하기';

  @override
  String get twoMinRule => '2분 규칙: 기록하는 것보다 실행하는 데 시간이 덜 걸리면 바로 하세요.';

  @override
  String get delegateYes => '예 — 위임하고 답변 기다리기';

  @override
  String get delegateNo => '아니요 — 제가 할 일입니다';

  @override
  String get singleStepQuestion => '하나의 구체적인 행동인가요?';

  @override
  String get singleStepYes => '예 — 하나의 다음 행동';

  @override
  String get singleStepProject => '아니요 — 프로젝트입니다';

  @override
  String get processCreateAndSetUpProject => '프로젝트 만들고 설정하기';

  @override
  String get processCreateProjectAndContinue => '만들고 계속하기';

  @override
  String get processBackToInbox => '받은 편지함 처리로 돌아가기';

  @override
  String get projectOriginalCapture => '원래 캡처';

  @override
  String get projectRule => '프로젝트는 둘 이상의 행동이 필요하고 1년 안에 달성할 수 있는 결과입니다.';

  @override
  String get deferQuestion => '언제 할 수 있나요?';

  @override
  String get deferAsap => '지금 할 수 있음';

  @override
  String get deferCalendar => '특정한 날이나 시간에';

  @override
  String get deferChooseDate => '지정한 날짜까지 미루기';

  @override
  String get processDetailsTitle => '세부 정보 추가';

  @override
  String get processFileNextAction => '다음 행동으로 저장';

  @override
  String get processFileCalendar => '캘린더에 저장';

  @override
  String minutesShort(int minutes) {
    return '$minutes분';
  }

  @override
  String minutesCompact(int minutes) {
    return '$minutes분';
  }

  @override
  String deferredUntilSummary(String date) {
    return '$date까지 미룸';
  }

  @override
  String get recurrenceDaily => '매일';

  @override
  String get recurrenceWeekly => '매주';

  @override
  String get recurrenceMonthly => '매월';

  @override
  String get recurrenceYearly => '매년';

  @override
  String get createProject => '만들기';

  @override
  String get projectPickerTitle => '프로젝트로 이동';

  @override
  String get projectMoved => '프로젝트로 이동했습니다.';

  @override
  String get projectDetached => '프로젝트에서 제외했습니다.';

  @override
  String get noProject => '프로젝트 없음';

  @override
  String repeatNumberRangeError(int minimum) {
    return '$minimum에서 999 사이의 숫자를 입력하세요.';
  }

  @override
  String get decreaseRepeatInterval => '반복 간격 줄이기';

  @override
  String get increaseRepeatInterval => '반복 간격 늘리기';

  @override
  String get decreaseRepeatCount => '반복 횟수 줄이기';

  @override
  String get increaseRepeatCount => '반복 횟수 늘리기';

  @override
  String get repeatOn => '반복할 요일';

  @override
  String get repeatMonthlyOn => '반복일';

  @override
  String get repeatDayOfMonth => '날짜 기준';

  @override
  String repeatOnDayNumber(int day) {
    return '$day일';
  }

  @override
  String get repeatLastDay => '마지막 날';

  @override
  String repeatDatesPreview(String dates) {
    return '날짜: $dates';
  }

  @override
  String get repeatDayOfWeek => '요일 기준';

  @override
  String get repeatFirst => '첫째';

  @override
  String get repeatSecond => '둘째';

  @override
  String get repeatThird => '셋째';

  @override
  String get repeatFourth => '넷째';

  @override
  String get repeatFifth => '다섯째';

  @override
  String get repeatLast => '마지막';

  @override
  String get repeatEnds => '종료 조건';

  @override
  String get repeatNever => '종료 없음';

  @override
  String get repeatOnDate => '날짜 지정';

  @override
  String get repeatAfterCount => '횟수 지정';

  @override
  String get weekdayListSeparator => ', ';

  @override
  String get dueToday => '오늘 마감';

  @override
  String get reschedule => '일정 변경';

  @override
  String get complete => '완료';

  @override
  String get drop => '그만두기';

  @override
  String get trash => '휴지통';

  @override
  String itemEnergyLabel(String energy) {
    return '에너지: $energy';
  }

  @override
  String waitingOnPerson(String person) {
    return '$person 응답 대기';
  }

  @override
  String dueOverdueDays(int days) {
    return '기한 초과 · $days일';
  }

  @override
  String dueTodayAt(String time) {
    return '오늘 마감, $time';
  }

  @override
  String get itemRowToday => '오늘';

  @override
  String get itemRowTomorrow => '내일';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day, 종일';
  }

  @override
  String get itemRowOpenProject => '프로젝트 열기';

  @override
  String selectItem(String title) {
    return '$title 선택';
  }

  @override
  String markItemDone(String title) {
    return '$title 완료로 표시';
  }

  @override
  String repeatLastOnDate(String date) {
    return '마지막 날짜: $date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    return '$count회 후 종료';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · $date까지';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    return '$pattern · $count회';
  }

  @override
  String recurrenceOnWeekdays(String cadence, String weekdays) {
    return '$cadence $weekdays';
  }

  @override
  String recurrenceOnNthWeekday(
    String cadence,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'first': '첫째',
      'second': '둘째',
      'third': '셋째',
      'fourth': '넷째',
      'fifth': '다섯째',
      'other': '마지막',
    });
    return '$cadence $_temp0 $weekday';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadence 마지막 날';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일마다',
      one: '매일',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주마다',
      one: '매주',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월마다',
      one: '매월',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count년마다',
      one: '매년',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => '추가하고 계속';

  @override
  String captureAddedCount(int count) {
    return '인박스에 $count개 추가됨';
  }

  @override
  String get folderBackupChoose => '백업 폴더 선택';

  @override
  String get folderBackupSaving => '백업 중…';

  @override
  String get folderBackupOff => '자동 백업이 꺼져 있습니다.';

  @override
  String get folderBackupNever => '아직 완료된 백업이 없습니다.';

  @override
  String folderBackupLastSuccess(String date) {
    return '마지막 백업: $date';
  }

  @override
  String get folderBackupFailed =>
      '백업에 실패했습니다. 폴더 접근 권한과 여유 공간을 확인한 후 다시 시도하세요.';

  @override
  String get folderBackupHistoryWarning => '백업은 저장했지만 이전 백업을 삭제하지 못했습니다.';

  @override
  String get folderBackupNow => '지금 백업';

  @override
  String get doViewToday => '오늘';

  @override
  String get doViewNextActions => '다음 행동';

  @override
  String get todayPlanCardTitle => '하루 계획하기';

  @override
  String get todayPlanCardBody => '오늘 집중할 일을 고르세요. 2분 정도 걸립니다.';

  @override
  String get todayPlanAction => '오늘 계획';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이전 항목 $count개에 결정이 필요합니다',
    );
    return '$_temp0';
  }

  @override
  String get todayFocusHeader => '집중';

  @override
  String todayDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 $count개 완료',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return '예상 약 $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '예상 시간 없음 $count개',
    );
    return '$_temp0';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours시간';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String durationHoursCompact(int hours) {
    return '$hours시간';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String durationHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours시간',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes분',
    );
    return '$_temp0';
  }

  @override
  String get todayEmptyTitle => '아직 집중할 항목이 없습니다';

  @override
  String get todayEmptyMessage => '다음 행동에 별표를 눌러 오늘 할 일로 정하거나 하루를 계획하세요.';

  @override
  String get focusAddTooltip => '오늘에 추가';

  @override
  String get focusRemoveTooltip => '오늘에서 제거';

  @override
  String focusAddItem(String title) {
    return '$title을(를) 오늘에 추가';
  }

  @override
  String focusRemoveItem(String title) {
    return '$title을(를) 오늘에서 제거';
  }

  @override
  String get focusError => '오늘을 업데이트하지 못했습니다. 다시 시도하세요.';

  @override
  String get planTodayIntro => '오늘 할 일에 별표를 누르세요. 짧게 유지하세요. 나머지는 목록에 그대로 남습니다.';

  @override
  String get planSectionCarryOver => '이전 항목';

  @override
  String get planCarryOverHint => '유지하지 않은 항목은 하루를 시작하면 원래 목록으로 돌아갑니다.';

  @override
  String get planKeepAll => '모두 유지';

  @override
  String get planSectionCalendar => '캘린더';

  @override
  String get planOnToday => '오늘에 표시';

  @override
  String get planSectionWaiting => '대기 항목 후속 조치';

  @override
  String get planSectionAvailable => '오늘부터 가능';

  @override
  String get planEmpty => '아직 계획할 항목이 없습니다. 수신함을 처리해 다음 행동을 만드세요.';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 집중할 항목 $count개',
      zero: '아직 집중할 항목이 없습니다',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => '하루 시작';

  @override
  String get planDoneSnackbar => '오늘 계획 완료';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '계획 완료 · $count개 항목을 목록으로 되돌림',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError => '계획을 저장하지 못했습니다. 다시 시도하세요.';

  @override
  String get captureTipDates =>
      '팁: @컨텍스트, #프로젝트, +태그 또는 “tomorrow” 같은 영어 날짜를 추가하세요.';

  @override
  String get captureTipSigils => '팁: @컨텍스트, #프로젝트 또는 +태그를 추가하세요.';

  @override
  String startsOnDate(String date) {
    return '시작 $date';
  }

  @override
  String dueOnDate(String date) {
    return '마감 $date';
  }

  @override
  String captureChipProject(String name) {
    return '프로젝트: $name';
  }

  @override
  String get captureKeepAsText => '텍스트로 유지';

  @override
  String get captureRecognized => '인식된 세부 정보';

  @override
  String deferUseStartDate(String date) {
    return '$date에 시작';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return '$days일 이상 활동 없음';
  }

  @override
  String get weeklyReviewMarkReviewed => '검토 완료로 표시';

  @override
  String get weeklyReviewReviewed => '검토 완료';

  @override
  String weeklyReviewLastReviewed(String date) {
    return '마지막 검토 $date';
  }

  @override
  String get weeklyReviewNeverReviewed => '아직 검토 안 함';

  @override
  String get weeklyReviewLastFinishedToday => '마지막 완료: 오늘';

  @override
  String get weeklyReviewLastFinishedYesterday => '마지막 완료: 어제';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    return '마지막 완료: $days일 전';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return '$total개 중 $done개 검토';
  }

  @override
  String get importFromApp => '다른 앱에서 가져오기';

  @override
  String get importSourcePlainText => '일반 텍스트 / TaskPaper';

  @override
  String get importHintTodoist =>
      '프로젝트 메뉴 › 템플릿으로 내보내기 › CSV, 또는 설정 › 백업의 ZIP.';

  @override
  String get importHintTickTick =>
      'TickTick 웹사이트: 설정 › 계정 › 백업 및 가져오기 › 백업 생성(CSV).';

  @override
  String get importHintNirvana => 'Nirvana 웹 앱에서 데이터를 CSV 또는 JSON으로 내보내세요.';

  @override
  String get importHintOmniFocus =>
      '프로젝트를 선택한 뒤 편집 › TaskPaper로 복사. 여기에 붙여넣거나 파일로 저장하세요.';

  @override
  String get importHintPlainText =>
      'Things: 할 일을 복사하고 한 줄에 하나씩 붙여넣으세요. 기본 텍스트만 지원하며 Things 데이터베이스 내보내기 파일은 지원하지 않습니다.';

  @override
  String get importChooseFile => '파일 선택';

  @override
  String get importPasteText => '텍스트 붙여넣기';

  @override
  String get importPasteTitle => '작업 붙여넣기';

  @override
  String get importPasteHint => '한 줄에 작업 하나. “:”로 끝나는 줄 아래에 들여쓰면 프로젝트가 됩니다.';

  @override
  String get importPasteContinue => '미리보기';

  @override
  String get importPreviewNothingYet => '아직 아무것도 추가되지 않았습니다.';

  @override
  String get importPreviewProjects => '프로젝트';

  @override
  String get importProjectNew => '새로 만듦';

  @override
  String get importProjectExisting => '기존에 추가';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '액션 $count개',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return '새로 만듦: $names';
  }

  @override
  String importContextsExisting(String names) {
    return '이미 있음: $names';
  }

  @override
  String get importGoodToKnow => '참고';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '완료되거나 취소된 작업 $count개 건너뜀',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '마감일이 있는 액션 $count개는 캘린더로',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '읽을 수 없는 날짜 $count개는 메모에 보관',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '반복 규칙 $count개는 메모에 보관',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '하위 작업 $count개는 개별 액션으로',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작업 $count개는 섹션 이름을 메모에 기록',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작업 $count개의 우선순위, 플래그, 담당자는 가져오지 않음',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '제목 없는 행 $count개 건너뜀',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '프로젝트 $count개에 순차 섹션과 병렬 섹션이 섞여 있어 모든 섹션을 순서대로 진행하도록 바꾸었습니다',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작업 $count개 추가됨',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => '최근 가져오기';

  @override
  String get importUndoConfirmTitle => '이 가져오기를 취소할까요?';

  @override
  String get importUndoHint =>
      '가져오기를 취소하면 가져온 뒤 변경하지 않은 작업이 삭제됩니다. 수정한 작업은 유지됩니다.';

  @override
  String importUndoKept(int count) {
    return '수정한 작업 $count개를 유지했습니다.';
  }

  @override
  String get importDoneBody => '마음이 바뀌었나요? 실행 취소는 이번 가져오기로 추가된 것만 정확히 제거합니다.';

  @override
  String get importPrioritiesTurnedOn =>
      '가져온 우선순위가 보이도록 작업 우선순위를 켰습니다. 더보기 › 워크플로에서 끌 수 있습니다.';

  @override
  String get importUndo => '가져오기 취소';

  @override
  String get importFinish => '완료';

  @override
  String get importUndoneTitle => '가져오기를 취소함';

  @override
  String get importUndoneBody => '이번 가져오기로 추가된 모든 항목을 제거했습니다.';

  @override
  String get importRemindersBlockedBody => '가져온 작업의 미리 알림을 받으려면 알림을 켜세요.';

  @override
  String get importRemindersFailed => '일부 알림을 아직 예약하지 못했습니다. 다음에 앱을 열 때 설정됩니다.';

  @override
  String importErrorUnrecognized(String source) {
    return '$source 내보내기 파일이 아닌 것 같습니다. 단계를 확인하고 다시 시도하세요.';
  }

  @override
  String get importErrorNoTasks => '가져올 미완료 작업이 없습니다.';

  @override
  String get importErrorUnreadable =>
      '이 파일을 읽을 수 없습니다. 텍스트, CSV 또는 ZIP 내보내기를 선택하세요.';

  @override
  String get importErrorInvalidJson =>
      '이 Mindwtr 파일이 손상되었거나 불완전합니다. 백업을 다시 내보낸 뒤 다시 시도하세요.';

  @override
  String get importErrorEncrypted =>
      '이 Mindwtr 파일은 암호화되어 있어 Trayzero에서 읽을 수 없습니다. 동기화 파일 대신 Mindwtr에서 설정 → 데이터 → 백업 내보내기(JSON)를 사용하세요.';

  @override
  String get importErrorWrite => '가져오기에 실패했습니다. 아무것도 추가되지 않았습니다.';

  @override
  String get importErrorUndo => '가져오기를 취소하지 못했습니다. 다시 시도하세요.';

  @override
  String get tagsAndPeopleLabel => '태그와 사람';

  @override
  String get tagsEmptyMessage =>
      '태그는 목록과 상관없이 항목에 붙일 수 있어요. 태그를 사람으로 지정하면 그 사람과 논의할 안건을 관리할 수 있어요. 팁: 기록할 때 +태그를 입력하세요.';

  @override
  String get newTag => '새 태그';

  @override
  String get editTag => '태그 편집';

  @override
  String get tagPersonSwitch => '사람';

  @override
  String get tagPersonSwitchHint => '논의할 안건 목록을 관리해요';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '열린 항목 $count개',
      zero: '열린 항목 없음',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return '“$name”을(를) 삭제할까요?';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '열린 항목 $count개가 사용 중이에요. 항목은 그대로 두고 태그만 제거해요.',
      zero: '이 태그를 쓰는 열린 항목이 없어요.',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => '태그를 병합할까요?';

  @override
  String tagMergeBody(String source, String target) {
    return '“$target” 태그가 이미 있어요. “$source”을(를) 병합할까요?';
  }

  @override
  String get tagMergeAction => '병합';

  @override
  String get addTag => '태그 추가';

  @override
  String get tagPickerHint => '태그 검색 또는 만들기';

  @override
  String tagCreate(String name) {
    return '“$name” 만들기';
  }

  @override
  String tagCreatePerson(String name) {
    return '사람 “$name” 만들기';
  }

  @override
  String get tagsSection => '태그';

  @override
  String tagChipSemantics(String name) {
    return '태그: $name';
  }

  @override
  String personChipSemantics(String name) {
    return '사람: $name';
  }

  @override
  String removeTagTooltip(String name) {
    return '$name 제거';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '태그 $count개 더',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => '태그';

  @override
  String get filterAnyTag => '모든 태그';

  @override
  String get agendasTitle => '안건';

  @override
  String agendasPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명',
    );
    return '$_temp0';
  }

  @override
  String agendaAddHint(String name) {
    return '$name님과 논의할 내용 추가';
  }

  @override
  String get agendaAddTooltip => '안건에 추가';

  @override
  String agendaEmpty(String name) {
    return '아직 $name님과 논의할 내용이 없어요.';
  }

  @override
  String get agendaNotFound => '이 사람은 더 이상 없어요.';

  @override
  String captureChipNewTag(String name) {
    return '새 태그: $name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › Tasks 선택 › JSON 내보내기. 다운로드 파일의 압축을 풀고 Tasks.json을 선택하세요. 목록 이름은 메모에 저장되며 완료된 작업은 완료로 이동합니다.';

  @override
  String get importDuplicateWarning =>
      '이 데이터는 이 기기에서 이미 가져왔습니다. 다시 가져오면 작업이 중복됩니다. 다른 사본이 필요하지 않으면 취소하세요.';

  @override
  String get importHintThings =>
      'main.sqlite 또는 Things 3에서 내보낸 데이터베이스 폴더의 ZIP을 선택하세요. iPhone/iPad: 설정 › 일반 › 진단 › 코드 입력 › 491348 › 데이터베이스 보내기. 파일 앱에 저장하고 .aar 압축을 푼 뒤 폴더를 ZIP으로 압축하세요. Mac에서는 복사 전에 Things를 종료하세요. 반복과 알림은 다시 설정하세요.';

  @override
  String importWarnDetailsInNotes(int count) {
    return '작업 $count개의 추가 정보를 메모에 보관합니다';
  }

  @override
  String get importWarnThingsRecurrence =>
      'Things 반복 설정은 가져오지 않습니다. 템플릿은 건너뛰며 가져온 작업의 반복은 다시 설정해야 합니다.';

  @override
  String importWarnSourceReminders(int count) {
    return '원본 알림 설정 $count개는 가져오지 않습니다';
  }

  @override
  String get importAppleHint => '이 기기의 미리 알림 목록을 선택하세요. 미완료 미리 알림만 가져옵니다.';

  @override
  String get importAppleChooseLists => '목록 선택';

  @override
  String get importAppleReloadLists => '목록 새로고침';

  @override
  String get importAppleNoLists => '이 기기에 사용 가능한 미리 알림 목록이 없습니다.';

  @override
  String get importAppleDenied =>
      '미리 알림 접근이 꺼져 있습니다. iOS 설정에서 Trayzero의 접근을 허용한 후 다시 시도하세요.';

  @override
  String get importAppleUnavailable => 'Apple 미리 알림을 읽을 수 없습니다. 다시 시도하세요.';

  @override
  String get importAppleListsChanged =>
      '선택한 목록을 더 이상 사용할 수 없습니다. 목록을 새로고침하고 다시 선택하세요.';

  @override
  String get importAppleLimits =>
      '원래 Apple 미리 알림은 변경되지 않습니다. Apple 태그, 깃발, 첨부 파일, 하위 작업 구조, 우선순위 및 원래 알림은 복사되지 않습니다. 다시 가져오면 작업이 중복될 수 있습니다.';

  @override
  String get importHintMicrosoftTodo =>
      '로그인하여 목록과 미완료 할 일을 복사하세요. 가져오기 전에 확인하세요. 다시 가져오면 중복될 수 있습니다.';

  @override
  String get importMicrosoftUnavailable =>
      '이 빌드에서는 Microsoft To Do 가져오기를 사용할 수 없습니다.';

  @override
  String get importMicrosoftSignInError =>
      'Microsoft 로그인에 실패했거나 만료되었습니다. 다시 로그인하세요.';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft에서 할 일에 대한 접근을 허용하지 않았습니다. 권한을 확인하거나 소속 조직에 문의하세요.';

  @override
  String get importMicrosoftNetworkError =>
      'Microsoft의 모든 할 일을 읽을 수 없습니다. 아무것도 가져오지 않았습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String importWarnSourceDetails(int count) {
    return '$count개 할 일의 첨부 파일, 알림 설정 또는 상태는 가져오지 않습니다.';
  }

  @override
  String get moreGroupOrganize => '정리';

  @override
  String get moreGroupPreferences => '환경설정';

  @override
  String get skipDelegationTitle => '명확화에서 위임 단계 건너뛰기';

  @override
  String get skipDelegationDescription =>
      '2분 규칙 다음에 바로 한 가지 행동으로 끝낼 수 있는지 확인합니다.';

  @override
  String get todaySettingTitle => '오늘 및 하루 계획';

  @override
  String get todaySettingDescription =>
      '실행에 오늘 보기를 추가합니다. 집중할 항목에 별표를 하고 매일 아침 계획하세요. 선택 사항이며, GTD는 이 기능 없이도 작동합니다.';

  @override
  String get moreGroupData => '데이터';

  @override
  String get moreGroupWorkflow => '워크플로';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 켜짐',
      zero: '모두 꺼짐',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => '켜짐';

  @override
  String get moreOff => '꺼짐';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => '미리 알림이 차단되었습니다';

  @override
  String get moreRemindersBlockedBody => '알림이 꺼져 있어 미리 알림으로 알려 드릴 수 없습니다.';

  @override
  String get moreBackupFailedTitle => '백업 실패';

  @override
  String get moreBackupFailedBody => '자동 백업을 저장하지 못했습니다. 폴더와 여유 공간을 확인하세요.';

  @override
  String get moreFix => '해결';

  @override
  String get moreBackupRestore => '백업 및 복원';

  @override
  String get moreBackupSubtitleOff => '자동 백업이 꺼져 있습니다';

  @override
  String get moreBackupSubtitleFailed => '백업 실패';

  @override
  String get moreImportSources => 'Todoist, TickTick, OmniFocus 등';

  @override
  String get moreSupportTrailing => '선택 사항';

  @override
  String get moreSupportTrailingSupporter => '후원자';

  @override
  String get moreAboutPrivacy => '정보 및 개인정보';

  @override
  String get moreHowGtdWorks => 'GTD 작동 방식';

  @override
  String get moreNudgesGroup => '알림 설정';

  @override
  String get moreTimingGroup => '시간';

  @override
  String get moreLeadOff => '꺼짐';

  @override
  String get moreLead10 => '10분 전';

  @override
  String get moreLead30 => '30분 전';

  @override
  String get moreLead60 => '1시간 전';

  @override
  String get moreLead1440 => '1일 전';

  @override
  String moreLeadOther(int minutes) {
    return '$minutes분 전';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0를 복원했습니다.';
  }

  @override
  String get moreBackupEmpty => '이 백업에는 복원할 항목이 없습니다.';

  @override
  String get moreCouldntOpenLink => '링크를 열 수 없습니다';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version (빌드 $build)';
  }

  @override
  String get supportBestValue => '최고 가성비';

  @override
  String get importListIntro => '지금 할 일이 있는 곳을 선택하세요. 추가하기 전에 미리 볼 수 있어요.';

  @override
  String get importGroupDirect => '직접 연결';

  @override
  String get importGroupFile => '내보내기 파일에서';

  @override
  String get importGroupOther => '기타';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'CSV 템플릿 또는 백업 ZIP';

  @override
  String get importSubThings => '데이터베이스 ZIP 또는 main.sqlite';

  @override
  String get importSubTickTick => '백업 CSV';

  @override
  String importMindwtrRepeatedRows(int count) {
    return '파일에서 건너뛸 중복 행: $count개.';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return '이미 가져온 작업: $count개. 이 작업들은 건너뜁니다.';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    return '작업 $total개 중 $imported개를 가져옵니다';
  }

  @override
  String importArchivedTask(String title) {
    return '‘$title’ 작업은 보관되어 있어 건너뜁니다.';
  }

  @override
  String importArchivedTasks(int count) {
    return '보관된 작업 $count개를 건너뜁니다';
  }

  @override
  String importCancelledTask(String title) {
    return '‘$title’ 작업은 취소되어 건너뜁니다.';
  }

  @override
  String importCancelledTasks(int count) {
    return '취소된 작업 $count개를 건너뜁니다';
  }

  @override
  String importOneTimeTask(String title) {
    return '‘$title’ 작업은 반복 없이 가져옵니다.';
  }

  @override
  String importOneTimeTasks(int count) {
    return '작업 $count개를 반복 없이 가져옵니다';
  }

  @override
  String get importStepMindwtr =>
      'Mindwtr에서 설정 → 데이터 → 백업 내보내기(JSON)를 선택하세요. CSV 내보내기도 사용할 수 있습니다.';

  @override
  String get importNoteMindwtr => '첫 번째 컨텍스트는 작업에 지정되고 나머지는 태그로 저장됩니다.';

  @override
  String get importSubNirvana => 'CSV 또는 JSON 내보내기';

  @override
  String get importSubOmniFocus => 'TaskPaper 파일 또는 붙여넣기';

  @override
  String get importSubPlainText => '목록을 붙여넣기 (한 줄에 할 일 하나)';

  @override
  String get importSubApple => '이 기기의 목록 선택';

  @override
  String get importSubMicrosoft => '목록과 미완료 할 일';

  @override
  String get importChipOnDevice => '기기 내';

  @override
  String get importChipSignIn => '로그인';

  @override
  String get importBackupFooter => 'Trayzero 백업을 복원하시나요?';

  @override
  String get importBackupFooterLink => '백업 및 복원';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => '코드 복사';

  @override
  String get importCodeCopied => '코드를 복사했어요';

  @override
  String get importConnect => '연결';

  @override
  String get importStepGoogleTasks1 => 'Google Takeout을 열고 Tasks만 선택하세요.';

  @override
  String get importStepGoogleTasks2 => '내보낸 뒤 Google에서 이메일이 오면 ZIP을 다운로드하세요.';

  @override
  String get importStepGoogleTasks3 => '아래에서 ZIP을 선택하세요. 압축을 풀 필요가 없어요.';

  @override
  String get importOpenTakeout => 'Google Takeout 열기';

  @override
  String importOpenLinkFailed(String host) {
    return '페이지를 열 수 없어요. 브라우저에서 $host(으)로 이동하세요.';
  }

  @override
  String get importSubSplendo => 'Google Tasks를 통해';

  @override
  String get importStepSplendo1 =>
      'SplenDO에서 Google Tasks 동기화를 켜고 끝날 때까지 기다리세요.';

  @override
  String get importNoteSplendo =>
      '시간과 반복은 옮겨지지 않을 수 있어요. 가져온 뒤 확인하세요. 목록은 메모에 남고, 완료된 할 일은 완료로 이동해요.';

  @override
  String get importNoteGoogleTasks => '목록은 메모에 남고, 완료된 할 일은 완료로 이동해요.';

  @override
  String get importStepTodoist1 => '프로젝트 메뉴를 열고 템플릿으로 내보내기(CSV)를 선택하세요.';

  @override
  String get importStepTodoist2 => '또는 설정 › 백업에서 백업 ZIP을 저장하세요.';

  @override
  String get importStepTodoist3 => '아래에서 파일을 선택하세요.';

  @override
  String get importStepTickTick1 => 'TickTick 웹사이트에서 설정 › 계정을 여세요.';

  @override
  String get importStepTickTick2 => '백업 및 가져오기를 열고 백업 생성(CSV)을 누르세요.';

  @override
  String get importStepTickTick3 => '아래에서 CSV를 선택하세요.';

  @override
  String get importStepNirvana1 => 'Nirvana 웹 앱에서 데이터를 CSV 또는 JSON으로 내보내세요.';

  @override
  String get importStepNirvana2 => '아래에서 파일을 선택하세요.';

  @override
  String get importStepOmniFocus1 => 'OmniFocus에서 프로젝트를 선택하세요.';

  @override
  String get importStepOmniFocus2 => '편집 › TaskPaper로 복사를 선택하세요.';

  @override
  String get importStepOmniFocus3 => '아래에 붙여넣거나, 파일로 저장해 선택하세요.';

  @override
  String get importStepPlainText1 => '아무 앱에서나 할 일을 복사하세요. 한 줄에 하나씩이에요.';

  @override
  String get importStepPlainText2 => '아래의 텍스트 붙여넣기를 누르고 붙여넣으세요.';

  @override
  String get importStepPlainText2Desktop => '아래의 텍스트 붙여넣기를 클릭하고 붙여넣으세요.';

  @override
  String get importNotePlainText =>
      '기본 텍스트 가져오기만 지원해요. 다른 앱의 데이터베이스 내보내기는 지원하지 않아요.';

  @override
  String get importStepApple1 => '아래의 목록 선택을 누르세요.';

  @override
  String get importStepApple2 => '요청이 오면 미리 알림 접근을 허용하세요.';

  @override
  String get importStepApple3 => '가져올 목록을 선택하세요.';

  @override
  String get importNoteApple => '미완료 미리 알림만 가져와요. Apple 미리 알림은 그대로 유지돼요.';

  @override
  String get importStepMicrosoft1 => '연결을 누르고 Microsoft에 로그인하세요.';

  @override
  String get importStepMicrosoft2 => 'Trayzero가 목록과 미완료 할 일을 복사해요.';

  @override
  String get importStepMicrosoft3 => '가져오기 전에 미리 보기를 확인하세요.';

  @override
  String get importNoteMicrosoft => '다시 가져오면 중복이 생길 수 있어요.';

  @override
  String get importStepThingsIos1 =>
      'Things에서 설정 › 일반 › 진단 › 코드 입력을 열고 다음을 입력하세요:';

  @override
  String get importStepThingsIos2 => 'Things 데이터베이스 보내기를 누르고 파일에 저장하세요.';

  @override
  String get importStepThingsIos3 => '파일에서 .aar를 풀고, 데이터베이스 폴더를 ZIP으로 압축하세요.';

  @override
  String get importStepThingsIos4 => '아래에서 그 ZIP을 선택하세요.';

  @override
  String get importStepThingsMac1 => 'Mac에서 Things를 종료하세요.';

  @override
  String get importStepThingsMac2 =>
      'Things 폴더에서 Things Database.thingsdatabase를 복사한 뒤, 복사본을 ZIP으로 압축하세요.';

  @override
  String get importStepThingsMac3 =>
      'ZIP(또는 main.sqlite)을 이 기기로 옮긴 뒤 아래에서 선택하세요.';

  @override
  String get importNoteThings => '반복과 알림은 가져오지 않아요. 가져온 뒤 다시 만들어 주세요.';

  @override
  String get importReviewTitle => '가져오기 검토';

  @override
  String importFromSource(String source) {
    return '$source에서';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '할 일 $count개',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '할 일 $count개 가져오기',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return '신규 $newCount개 · 기존 $existingCount개';
  }

  @override
  String importShowAll(int count) {
    return '$count개 모두 보기';
  }

  @override
  String get importChooseTitle => '가져올 항목 선택';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 모두 선택됨',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 제외됨',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => '모두 선택';

  @override
  String get importClearAll => '모두 해제';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen/$total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total개 중 $count개 가져오기',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => '선택한 항목 없음';

  @override
  String get importContextsAndTags => '컨텍스트 및 태그';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '참고 $count개',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => '알림 켜짐';

  @override
  String get notificationStatusOnBody => '이 기기에서 미리 알림이 울립니다.';

  @override
  String get notificationStatusOffTitle => '알림 꺼짐';

  @override
  String get notificationStatusOffBody =>
      '미리 알림은 예약되어 있지만 알림을 허용하기 전까지는 울리지 않습니다.';

  @override
  String get notificationStatusBlockedTitle => '알림 차단됨';

  @override
  String get notificationStatusBlockedBody =>
      '시스템 설정에서 Trayzero의 알림이 꺼져 있습니다. 그곳에서 다시 켜기 전까지 미리 알림이 울리지 않습니다.';

  @override
  String get notificationActionEnable => '알림 켜기';

  @override
  String get notificationActionTurnOn => '켜기';

  @override
  String get notificationActionOpenSettings => '설정 열기';

  @override
  String get notificationPrimerTitle => '미리 알림을 켤까요?';

  @override
  String get notificationPrimerBody =>
      'Trayzero는 이 기기에 알림을 표시해 마감일과 주간 검토를 알려 드립니다. 서버로는 아무것도 전송되지 않으며, 미리 알림은 기기 내에서 예약됩니다.\n\n이제 기기에서 알림 표시 권한을 요청합니다.';

  @override
  String get notificationPrimerNotNow => '나중에';

  @override
  String get notificationPrimerContinue => '계속';

  @override
  String get notificationPromptFailed => '알림 권한 요청을 열 수 없습니다.';

  @override
  String get notificationAlreadyOn => '미리 알림이 이미 켜져 있습니다.';

  @override
  String get notificationOpenedSettings =>
      '시스템 설정을 열었습니다. Trayzero의 알림을 켜 주세요.';

  @override
  String get notificationStayOff =>
      '미리 알림이 꺼진 상태로 유지됩니다. 더보기 → 미리 알림에서 언제든 켤 수 있습니다.';

  @override
  String get notificationNowOn => '미리 알림이 켜졌습니다.';

  @override
  String get notificationBlocked => 'Trayzero의 알림이 차단되어 있습니다.';

  @override
  String get exactAlarmSettingsFailed => '정확한 알람 설정을 열 수 없습니다.';

  @override
  String get exactAlarmAlreadyOn => '정확한 미리 알림 시간이 이미 켜져 있습니다.';

  @override
  String get exactAlarmNowOn => '정확한 미리 알림 시간이 켜졌습니다.';

  @override
  String get exactAlarmStaysOff =>
      '정확한 미리 알림 시간이 꺼진 상태로 유지됩니다. 짧은 간격의 미리 알림은 지연될 수 있습니다.';

  @override
  String get attachmentRemoved => '첨부 파일을 삭제했습니다.';

  @override
  String get discardCaptureTitle => '이 캡처를 취소할까요?';

  @override
  String get discardCaptureBody => '입력한 내용이 사라집니다.';

  @override
  String get keepEditing => '계속 편집';

  @override
  String get discard => '취소';

  @override
  String get processFiledSnackbar => '정리했습니다.';

  @override
  String get errorLoadTitle => '불러오지 못했어요';

  @override
  String get errorLoadBody => '데이터는 안전해요. 다시 시도해 주세요.';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '받은 편지함에 $count개 항목을 추가했어요',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => '프로젝트로 필터링';

  @override
  String get projectStatusActive => '진행 중';

  @override
  String get projectStatusOnHold => '보류 중';

  @override
  String get projectStatusSomeday => '언젠가';

  @override
  String get projectStatusDone => '완료';

  @override
  String get projectStatusDropped => '중단';

  @override
  String get projectChangeStatus => '상태 변경';

  @override
  String get projectShare => '사본 공유…';

  @override
  String get projectShareTitle => '사본 공유';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '열린 액션 $count개',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '섹션 $count개',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => '메모 포함';

  @override
  String get projectShareIncludeCompleted => '완료된 항목 포함';

  @override
  String get projectShareCopyNote => '사본을 보내요. 이후 변경 사항은 동기화되지 않아요.';

  @override
  String get projectShareAction => '공유';

  @override
  String get projectShareCopy => '텍스트 복사';

  @override
  String projectShareOpenLink(String link) {
    return 'Trayzero에서 열기: $link';
  }

  @override
  String get projectShareCopied => '복사했어요. 아무 메시지에나 붙여 넣으세요.';

  @override
  String get projectShareFailed => '공유를 열 수 없어요. 대신 텍스트 복사를 사용하세요.';

  @override
  String get importSharedProjectNotice =>
      '공유된 텍스트는 Trayzero 프로젝트예요. 사본으로 가져오거나 텍스트를 인박스 항목 1개로 남길 수 있어요.';

  @override
  String get importSharedAddToInbox => '인박스 항목 1개로 추가';

  @override
  String get projectInactiveBanner =>
      '프로젝트가 다시 진행 중이 될 때까지 이 프로젝트의 행동은 ‘실행’에 표시되지 않아요.';

  @override
  String get projectMakeActive => '진행 중으로 변경';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': '프로젝트가 다시 진행 중이에요',
      'onHold': '프로젝트를 보류했어요',
      'someday': '프로젝트를 ‘언젠가’로 옮겼어요',
      'done': '프로젝트를 완료로 표시했어요',
      'dropped': '프로젝트를 중단했어요',
      'other': '프로젝트 상태를 변경했어요',
    });
    return '$_temp0';
  }

  @override
  String get projectModePhases => '단계';

  @override
  String projectPhaseProgress(int number, int total) {
    return '$number/$total단계';
  }

  @override
  String get projectPhasesHint =>
      '섹션을 완료하면 다음 섹션이 시작됩니다. 섹션에 속하지 않은 행동은 독립적입니다.';

  @override
  String get projectAllAtOnce => '모두 동시에';

  @override
  String get projectOneAtATime => '하나씩';

  @override
  String get projectModeParallel => '병렬';

  @override
  String get projectModeSequential => '순차';

  @override
  String get projectSequentialHint =>
      '‘실행’에는 첫 번째 미완료 단계만 표시돼요. 드래그해 순서를 바꿀 수 있어요.';

  @override
  String get projectStepNext => '다음';

  @override
  String get projectStepQueued => '대기 중';

  @override
  String get projectStepsSection => '단계';

  @override
  String projectProgressDone(int done, int total) {
    return '$total개 중 $done개 완료';
  }

  @override
  String projectDueOn(String date) {
    return '마감 $date';
  }

  @override
  String get projectStepWaiting => '대기 중';

  @override
  String get projectNextActionPrompt => '바로 다음에 할 구체적인 행동은 무엇인가요?';

  @override
  String get projectReferenceNote => '메모';

  @override
  String get projectAddSection => '섹션 추가';

  @override
  String get projectSectionNewTitle => '새 섹션';

  @override
  String get projectSectionRename => '이름 변경';

  @override
  String get projectSectionRenameTitle => '섹션 이름 변경';

  @override
  String get projectSectionNameHint => '섹션 이름';

  @override
  String get projectSectionMoveUp => '위로 이동';

  @override
  String get projectSectionMoveDown => '아래로 이동';

  @override
  String get projectSectionDelete => '섹션 삭제';

  @override
  String projectSectionDeleted(String name) {
    return '“$name” 섹션을 삭제했어요';
  }

  @override
  String projectSectionAddAction(String name) {
    return '“$name”에 행동 추가';
  }

  @override
  String get projectSectionOptions => '섹션 옵션';

  @override
  String get projectSequentialSectionsHint =>
      '‘실행’에는 섹션마다 첫 번째 미완료 단계가 표시돼요. 드래그해 순서나 섹션을 바꿀 수 있어요.';

  @override
  String get itemProjectSection => '섹션';

  @override
  String get itemProjectSectionNone => '섹션 없음';

  @override
  String get projectAwaitingTooltip => '대기 중 — 대기 또는 예정 항목으로 진행 중';

  @override
  String get projectStalledTooltip => '정체됨 — 다음 행동, 대기, 예정 항목이 없음';

  @override
  String get projectStalledBanner =>
      '정체됨 — 다음 행동, 대기, 예정 항목이 없어요. 다음 행동을 추가해 진행시켜 보세요.';

  @override
  String get projectAwaitingBanner =>
      '이 프로젝트는 대기 또는 예정 항목으로만 진행되고 있어요. 그 항목이 끝나도 멈추지 않도록 후속 다음 행동을 추가해 보세요.';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '다음 행동 $count개',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '대기 $count개',
    );
    return '$_temp0';
  }

  @override
  String projectsActiveCount(int count) {
    return '진행 중 $count개';
  }

  @override
  String get projectsFilterLabel => '프로젝트 필터';

  @override
  String get projectsFilterAll => '전체';

  @override
  String get projectsFilterNoNextAction => '다음 행동 없음';

  @override
  String get projectsAllMovingTitle => '진행 중인 프로젝트가 모두 움직이고 있어요';

  @override
  String get projectsAllMovingMessage => '모든 프로젝트에 다음 행동이 있거나 무언가를 기다리고 있어요.';

  @override
  String get projectsShowAll => '모든 프로젝트 보기';

  @override
  String get projectRowNextActionHint => '다음 행동은 무엇인가요?';

  @override
  String projectAddNextActionFor(String project) {
    return '‘$project’에 다음 행동 추가';
  }

  @override
  String get projectEditorOr => '또는';

  @override
  String get projectPutOnHold => '보류하기';

  @override
  String get projectMarkDone => '완료로 표시';

  @override
  String get projectNextActionSaveHint => '저장하고 다음 행동이 없는 다음 프로젝트로 이동';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 대기 중',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => '캘린더에 예정된 행동이 있어요';

  @override
  String projectMoreSteps(int count) {
    return '외 $count개';
  }

  @override
  String get projectNextActionLater => '다음 행동은 나중에 시작됩니다';

  @override
  String engageHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '필터 때문에 다음 행동 $count개가 숨겨져 있어요',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    return '필터로 $count개 숨김';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '대기 중인 프로젝트 단계 $count개 숨김',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return '완료했어요. 다음: $title';
  }

  @override
  String get filterReset => '초기화';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이미 프로젝트가 $count개 있어요.',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable => '지금은 구매할 수 없어요.';

  @override
  String get purchaseErrProducts => '상품을 불러오지 못했어요. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get purchaseErrOption => '지금은 이 옵션을 선택할 수 없어요.';

  @override
  String get purchaseErrNetwork => '네트워크 오류예요. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get purchaseErrNotAllowed => '이 기기에서는 구매가 허용되지 않아요.';

  @override
  String get purchaseErrPending => '구매가 승인 대기 중이에요.';

  @override
  String get purchaseErrAlreadyOwned => '이미 보유 중이에요. 구매 복원을 시도해 보세요.';

  @override
  String get purchaseErrStore => '스토어에 문제가 있어요. 나중에 다시 시도해 주세요.';

  @override
  String get purchaseErrUnknown => '구매 중 문제가 발생했어요. 다시 시도해 주세요.';

  @override
  String get backupErrEmpty => '백업이 비어 있어서 가져올 내용이 없어요.';

  @override
  String get backupErrInvalidJson =>
      '올바른 JSON이 아니에요. 완전하고 수정되지 않은 Trayzero 백업 파일을 선택했는지 확인해 주세요.';

  @override
  String get backupErrNotBackup => '이 파일은 Trayzero 백업이 아니에요.';

  @override
  String get backupErrNewerVersion =>
      '이 백업은 더 최신 버전의 앱에서 만들어졌어요. Trayzero를 업데이트한 뒤 다시 가져와 주세요.';

  @override
  String get backupErrUnrecognized => '이 파일은 Trayzero 백업이 아닌 것 같아요.';

  @override
  String get backupErrInvalidData => '이 백업에 올바르지 않은 데이터가 있어 가져올 수 없어요.';

  @override
  String get backupErrReminders =>
      '데이터는 복원되었지만 일부 알림을 새로 고치지 못했어요. 가져오기를 다시 실행해 새로 고쳐 주세요.';

  @override
  String get backupErrRestoreFailed =>
      '복원 중 문제가 발생했어요. 이번 시도로 기존 데이터는 변경되지 않았어요.';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '프로젝트 $count개',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '컨텍스트 $count개',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '영역 $count개',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '첨부 파일 $count개',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '검토 $count개',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => '백업 폴더에서 복원';

  @override
  String get restoreFolderIntro =>
      'Trayzero가 백업을 저장하는 폴더(예: iCloud Drive, Google Drive, Syncthing으로 관리되는 폴더)를 선택하세요. 복원하면 백업이 이 기기의 데이터와 병합되며, 이미 있는 데이터는 삭제되지 않습니다.';

  @override
  String get restoreFolderChoose => '백업 폴더 선택';

  @override
  String get restoreFolderChange => '다른 폴더 선택';

  @override
  String restoreFolderFrom(String name) {
    return '폴더: $name';
  }

  @override
  String get restoreFolderEmpty => '이 폴더에서 Trayzero 백업을 찾을 수 없습니다.';

  @override
  String get restoreFolderFailed =>
      '이 폴더를 열 수 없습니다. 아직 사용할 수 있는지 확인하거나 다시 선택하세요.';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => '이 파일을 읽을 수 없습니다';

  @override
  String get restoreFolderReading => '읽는 중…';

  @override
  String get onboardingRestoreAction => 'Trayzero 백업 복원';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0째 새 백업이 없습니다.';
  }

  @override
  String get folderBackupRepairHint => '백업이 작동하지 않으면 폴더를 다시 선택하세요.';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0째 새 백업이 없습니다 · 탭하여 복구';
  }

  @override
  String get backupPromptTitle => '작업을 자동으로 백업하세요';

  @override
  String get backupPromptBody =>
      '이미 많은 내용을 기록하셨네요. 사용 중인 클라우드나 동기화 앱의 폴더를 선택하면 Trayzero가 최근 백업 10개를 그곳에 보관합니다. 동기화가 아닌 백업입니다.';

  @override
  String get backupPromptAction => '폴더 선택';

  @override
  String get backupPromptDismiss => '괜찮습니다';

  @override
  String backupCardHealthy(String date) {
    return '$date에 백업됨';
  }

  @override
  String get backupCardOffBody => '켜면 변경할 때마다 폴더에 사본을 저장해요.';

  @override
  String get backupCardTurnOn => '켜기';

  @override
  String get backupCardChooseAgain => '폴더 다시 선택';

  @override
  String get backupCardTryAgain => '다시 시도';

  @override
  String get backupGroupBackUp => '백업';

  @override
  String get backupGroupRestore => '복원';

  @override
  String get backupAutoTitle => '자동으로 백업';

  @override
  String get backupAutoSubtitle => '변경할 때마다';

  @override
  String get backupFolderTitle => '백업 폴더';

  @override
  String get backupDesktopSave => '백업 저장…';

  @override
  String get backupDesktopSaveSubtitle => '백업 파일로 데이터 옮기기';

  @override
  String get backupDesktopOpen => '백업 열기…';

  @override
  String get backupDesktopFootnote => '데이터를 옮기려면 한 기기에서 백업을 저장하고 다른 기기에서 여세요.';

  @override
  String get backupDesktopReading => '백업을 여는 중…';

  @override
  String get backupDesktopSaving => '백업을 저장하는 중…';

  @override
  String get backupDesktopSaved => '백업이 저장되었습니다.';

  @override
  String get backupDesktopOpenError =>
      '백업 파일을 읽을 수 없습니다. 파일에 액세스할 수 있는지 확인하고 다시 시도하세요.';

  @override
  String get backupDesktopSaveError =>
      '백업 파일을 저장할 수 없습니다. 다시 시도하거나 다른 위치를 선택하세요.';

  @override
  String get backupDesktopNeverSaved => '저장한 적 없음';

  @override
  String get backupDesktopLastSavedToday => '마지막 저장: 오늘';

  @override
  String get backupDesktopLastSavedYesterday => '마지막 저장: 어제';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    return '마지막 저장: $days일 전';
  }

  @override
  String get backupDesktopPromptTitle => '작업 백업 저장하기';

  @override
  String get backupDesktopPromptBody =>
      '작업은 이 컴퓨터에만 저장되어 있습니다. 클라우드 폴더나 외장 드라이브 같은 안전한 곳에 백업 파일을 저장하세요.';

  @override
  String get backupDesktopPromptDismiss => '나중에';

  @override
  String get backupExportTitle => '사본 내보내기';

  @override
  String get backupExportSubtitle => '백업 파일을 한 번 공유';

  @override
  String get backupRestoreTitle => '백업 복원';

  @override
  String get backupRestoreRowSubtitle => '폴더 또는 파일에서';

  @override
  String get backupRestoreSheetBody =>
      '백업이 있는 곳을 선택하세요. 변경되기 전에 내용을 먼저 확인할 수 있어요.';

  @override
  String get backupRestoreFromFolder => '백업 폴더에서';

  @override
  String get backupRestoreFromFolderHint => '추천 — 저장된 백업 선택';

  @override
  String get backupRestoreFromFile => '파일에서';

  @override
  String get backupRestoreFromFileHint => 'Trayzero 백업(.json)';

  @override
  String get backupRestorePaste => '백업 텍스트 붙여넣기';

  @override
  String get backupFootnote =>
      '동기화가 아닌 백업입니다. 기기 간 폴더 전달은 사용 중인 클라우드나 동기화 앱이 맡아요.';

  @override
  String get backupCardJustNow => '방금 백업됨';

  @override
  String backupCardMinutesAgo(int minutes) {
    return '$minutes분 전에 백업됨';
  }

  @override
  String backupCardHoursAgo(int hours) {
    return '$hours시간 전에 백업됨';
  }

  @override
  String get backupCardYesterday => '어제 백업됨';

  @override
  String get backupHowItWorks => '작동 방식';

  @override
  String get backupHowTitle => '백업 작동 방식';

  @override
  String get backupHowSaves =>
      '변경할 때마다 Trayzero가 선택한 폴더에 데이터의 JSON 사본을 저장하고 최근 10개를 보관합니다.';

  @override
  String get backupHowSync =>
      'iCloud Drive, Google 드라이브, Syncthing 같은 클라우드나 동기화 앱이 그 폴더를 다른 기기로 옮깁니다. Trayzero 자체는 아무것도 업로드하거나 동기화하지 않습니다.';

  @override
  String get backupHowMove => '다른 기기로 옮기려면 ‘백업 복원’을 선택한 다음 ‘백업 폴더에서’를 선택하세요.';

  @override
  String get microphoneAccessDenied =>
      '마이크 접근이 꺼져 있습니다. 음성 메모를 녹음하려면 설정에서 허용하세요.';

  @override
  String get filterTimeEnergy => '시간 및 에너지';

  @override
  String get clearDate => '날짜 지우기';

  @override
  String get reorderHandle => '끌어서 순서 변경';

  @override
  String get todayReorderPriorityOff => '순서를 유지하도록 ‘높은 우선순위부터’를 껐습니다.';

  @override
  String get calendarConnectionTitle => '캘린더 연결';

  @override
  String get calendarTogether => '계획을 한곳에.';

  @override
  String get calendarConnectionIntro => 'Trayzero의 일정을 하루의 다른 일정과 함께 확인하세요.';

  @override
  String get calendarConnect => '캘린더 연결하기';

  @override
  String get calendarScope =>
      'Trayzero 캘린더에서 날짜가 지정된 항목만 게시합니다. 일반 작업 마감일은 Trayzero에 남습니다.';

  @override
  String get calendarAutomatic => '자동 업데이트';

  @override
  String get calendarAutomaticHelp => 'Trayzero를 사용하는 동안과 다시 열 때 업데이트합니다.';

  @override
  String get calendarPaused => '일시 중지됨';

  @override
  String get calendarConnected => '연결됨';

  @override
  String get calendarNeedsAttention => '확인 필요';

  @override
  String get calendarPauseHelp =>
      '기존 캘린더 일정은 유지됩니다. 업데이트를 재개하거나 지금 업데이트를 선택할 때까지 변경 사항이 대기합니다.';

  @override
  String calendarLinkedCount(int count) {
    return '연결된 일정 $count개';
  }

  @override
  String calendarLastUpdated(String when) {
    return '마지막 업데이트: $when';
  }

  @override
  String get calendarChangesWaiting => '업데이트 대기 중인 변경 사항';

  @override
  String get calendarUpdateNow => '지금 업데이트';

  @override
  String get calendarManage => '연결 관리';

  @override
  String get calendarWorking => '캘린더 연결 업데이트 중…';

  @override
  String get calendarRestoreAccess => '접근 권한 복원';

  @override
  String get calendarUpdateFailed =>
      '일부 변경 사항을 적용하지 못했습니다. 위에 마지막 성공한 업데이트가 표시됩니다. 다시 시도해 주세요.';

  @override
  String get calendarRemovalPending => '삭제 대기 중';

  @override
  String calendarRemoveFailed(int count) {
    return '일정 $count개를 삭제하지 못했습니다. 자동 업데이트가 중지되었습니다. 삭제를 다시 시도하거나 남은 일정을 유지하고 연결을 해제하세요.';
  }

  @override
  String get calendarSaveFailed => '변경 사항을 저장하지 못했습니다. 연결 설정을 확인하고 다시 시도하세요.';

  @override
  String get calendarNoWritable =>
      '쓰기가 가능한 캘린더가 없습니다. 기기의 캘린더 설정에서 캘린더를 추가한 후 다시 시도하세요.';

  @override
  String get calendarChangeDestination => '대상 변경';

  @override
  String get calendarChooseDestination => '캘린더 선택';

  @override
  String get calendarMoveHelp =>
      '연결된 일정이 새 캘린더로 이동합니다. 다른 일정은 그대로 유지됩니다. 자동 업데이트의 현재 설정이 유지됩니다.';

  @override
  String calendarSetupCount(int count) {
    return '날짜가 지정된 항목 $count개를 게시합니다. 기존 연결이 있으면 재사용합니다.';
  }

  @override
  String get calendarMoveEvents => '연결된 일정 이동';

  @override
  String get calendarConnectAndAdd => '연결하고 일정 추가';

  @override
  String get calendarDisconnect => '캘린더 연결 해제';

  @override
  String get calendarDisconnectQuestion => '캘린더 연결을 해제할까요?';

  @override
  String get calendarDisconnectHelp =>
      '연결된 캘린더 일정을 어떻게 처리할지 선택하세요. Trayzero 항목과 다른 일정은 유지됩니다.';

  @override
  String get calendarKeepEvents => '내 캘린더에 일정 유지';

  @override
  String get calendarKeepHelp =>
      '업데이트를 중지하고 일정을 유지합니다. 다시 연결하면 기존 연결을 재사용할 수 있습니다.';

  @override
  String calendarRemoveEvents(int count) {
    return '연결된 일정 $count개 삭제';
  }

  @override
  String get calendarRemoveHelp =>
      '이 연결에 속한 일정만 삭제합니다. 삭제에 실패한 일정은 다시 시도할 수 있습니다.';

  @override
  String get calendarHowItWorks => '연결된 일정의 작동 방식';

  @override
  String get calendarRules =>
      'Trayzero는 날짜가 지정된 캘린더 항목을 선택한 기기 캘린더에 게시합니다. 일반 작업 마감일은 제외됩니다.\n\n제목, 메모, 시간, 반복은 Trayzero에서 편집하세요. 업데이트 시 캘린더 앱의 수정 내용이 덮어써질 수 있습니다. 일정 길이는 현재 1시간입니다.\n\n항목을 완료하거나 휴지통 또는 캘린더 밖으로 이동하면 다음 업데이트에서 연결된 일정이 삭제됩니다. 반복 일정은 다음 회차로 진행됩니다.\n\n일시 중지하면 일정과 연결이 유지됩니다. 연결 해제 시 연결된 일정을 유지하거나 삭제할 수 있습니다. 연결 해제로 Trayzero 항목이 삭제되지는 않습니다.\n\n‘참석만 하면 됨’으로 표시한 항목은 끝난 뒤에도 일정이 남습니다.';

  @override
  String get calendarBringEvents => 'Trayzero로 일정 가져오기';

  @override
  String get calendarImportCopies =>
      '수집함이나 캘린더에 복사할 일정을 선택하세요. 복사본에는 원본의 이후 변경 사항이 반영되지 않습니다. 원본은 변경되지 않습니다.';

  @override
  String get calendarChooseEvents => '일정 선택';

  @override
  String get calendarImportSource => '원본 캘린더 선택';

  @override
  String get calendarImportDestination => '선택한 일정을 추가할 위치';

  @override
  String calendarAddSelected(int count) {
    return '일정 $count개 추가';
  }

  @override
  String get calendarNoImportEvents =>
      '가져올 새 일정이 없습니다. 이미 추가했거나 Trayzero에 연결된 일정은 제외됩니다. 범위는 지난 7일과 향후 1년입니다.';

  @override
  String get calendarImportFailed =>
      '일정을 가져오지 못했습니다. 캘린더 접근 권한을 확인하고 다시 시도하세요.';

  @override
  String get calendarDeviceHelp =>
      '기기의 캘린더를 사용합니다. Trayzero 계정이 필요하지 않습니다. 공유 캘린더의 일정은 접근 권한이 있는 다른 사람에게 보일 수 있습니다.';

  @override
  String planFollowUpOnDate(String date) {
    return '후속 확인: $date';
  }

  @override
  String planScheduledOnDate(String date) {
    return '예정: $date';
  }

  @override
  String get rateTrayzero => 'Trayzero 평가하기';

  @override
  String get sendFeedback => '의견 보내기';

  @override
  String get feedbackEmailSubject => 'Trayzero 의견';

  @override
  String get referenceBrowse => '전체 보기';

  @override
  String referenceBrowseCount(int count) {
    return '참고 자료 $count개 모두 보기';
  }

  @override
  String get referenceNewSection => '새 섹션';

  @override
  String get referenceFile => '섹션 선택';

  @override
  String get referenceSectionLabel => '섹션';

  @override
  String get referenceAll => '모든 참고 자료';

  @override
  String get referenceUnfiled => '미분류';

  @override
  String get referenceLoadError => '참고 자료를 불러오지 못했습니다.';

  @override
  String backupReferenceSections(int count) {
    return '참고 자료 섹션 ($count)';
  }

  @override
  String get somedayNoSection => '섹션 없음';

  @override
  String get somedayMoveToSection => '섹션으로 옮기기';

  @override
  String get somedayMoveToSectionAction => '섹션으로 옮기기…';

  @override
  String get somedayOpenList => '‘언젠가 / 어쩌면’ 열기';

  @override
  String somedaySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '섹션 $count개',
    );
    return '$_temp0';
  }

  @override
  String somedayRemoveSectionBody(int count) {
    return '섹션 없음으로 돌아가는 항목: $count개.';
  }

  @override
  String get somedaySectionLabel => '‘언젠가’ 섹션';

  @override
  String backupSomedaySections(int count) {
    return '‘언젠가 / 어쩌면’ 섹션 ($count)';
  }

  @override
  String get prioritySection => '우선순위';

  @override
  String get actionPriorities => '행동 우선순위 사용';

  @override
  String get actionPrioritiesDescription =>
      '명료화할 때 우선순위를 지정하고 다음 행동을 중요도순으로 정렬합니다.';

  @override
  String get highestPriorityFirst => '높은 우선순위부터';

  @override
  String get usualOrder => '기본 순서';

  @override
  String get priorityLow => '낮음';

  @override
  String get priorityMedium => '중간';

  @override
  String get priorityHigh => '높음';

  @override
  String priorityLabel(String level) {
    return '우선순위: $level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return '$project의 다음 단계는?';
  }

  @override
  String get nextStepPromptMessage =>
      '이 프로젝트의 마지막 남은 단계였어요. 다음 행동을 추가해 계속 진행하세요.';

  @override
  String get nextStepPromptCompleteProject => '프로젝트 완료로 표시';

  @override
  String get nextStepPromptNotNow => '나중에';

  @override
  String get projectAddReference => '참고 자료 추가';

  @override
  String projectReferenceCount(int count) {
    return '참고 자료($count개)';
  }

  @override
  String projectShowAllReferences(int count) {
    return '참고 자료 $count개 모두 보기';
  }

  @override
  String get projectShowFewerReferences => '참고 자료 접기';

  @override
  String get projectRemoveReference => '프로젝트에서 제거';

  @override
  String get projectReferenceRemoved => '프로젝트에서 제거했습니다. 참고 자료에는 남아 있습니다.';

  @override
  String get projectDeleteReference => '참고 자료 삭제';

  @override
  String get projectDeleteReferenceTitle => '참고 자료를 삭제할까요?';

  @override
  String get projectDeleteReferenceBody => '참고 자료와 모든 첨부 파일이 영구적으로 삭제됩니다.';

  @override
  String get trayzeroHelp => 'Trayzero 도움말';

  @override
  String get appointmentSwitch => '참석만 하면 됨';

  @override
  String get appointmentSwitchHelp => '끝나면 자동으로 완료';

  @override
  String get clarifyAppointmentDoor => '참석할 약속이나 행사';

  @override
  String get clarifyAppointmentQuestion => '참석할 약속이나 행사인가요?';

  @override
  String get clarifyAppointment => '약속';

  @override
  String get calendarLengthOther => '기타';

  @override
  String get calendarLengthOtherTitle => '길이(분)';

  @override
  String calendarLengthOtherError(int max) {
    return '1~$max분 사이로 입력하세요';
  }

  @override
  String get allDaySwitch => '종일';

  @override
  String get allDaySwitchHelp => '시간이 아닌 날짜로 예정';

  @override
  String get unscheduleTooltip => '일정 해제';

  @override
  String get unscheduledSnackbar => '일정을 해제했습니다. 다음 행동으로 옮겼습니다.';

  @override
  String get calendarLengthHint => '소요 시간으로도 쓰입니다. 미설정 시 1시간.';

  @override
  String get reviewCalendarLookBack => '지난 7일: 후속 조치할 일이 있나요?';

  @override
  String get reviewCalendarAhead => '미완료 및 예정';

  @override
  String get shareLinkBroken => '이 공유 목록 링크가 불완전하거나 최신 버전의 Trayzero가 필요합니다.';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '예정 또는 마감 $count개',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 더 보기',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => '간략히 보기';

  @override
  String get datePickerAddTime => '시간 추가';

  @override
  String datePickerNoTimeHelp(String time) {
    return '시간을 정하지 않으면 $time에 알려드려요';
  }

  @override
  String get datePickerRemoveTime => '시간 제거';

  @override
  String get projectSetupFirstActionHint =>
      '첫 번째 다음 행동을 추가하세요. 단계마다 마감을 따로 정할 수 있어요.';

  @override
  String get syncTitle => '기기 동기화';

  @override
  String get syncRowOn => '켜짐';

  @override
  String get syncNeedsAttention => '확인 필요';

  @override
  String get syncIntro =>
      '휴대폰, 태블릿, 컴퓨터에서 Trayzero를 똑같이 유지해요. 변경 내용은 Syncthing이 동기화하는 폴더처럼 직접 고른 폴더를 통해 전달되고, 내 기기만 읽을 수 있게 암호화돼요. Trayzero 서버는 전혀 거치지 않아요.';

  @override
  String get syncDeviceNameLabel => '이 기기의 이름';

  @override
  String get syncChooseFolder => '동기화 폴더 선택';

  @override
  String get syncChooseFolderHelp =>
      '처음이라면 빈 폴더를 고르고, 다른 기기가 이미 동기화 중이라면 그 폴더를 고르세요.';

  @override
  String get syncCreateTitle => '여기서 동기화를 시작할까요?';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzero가 \"$folder\" 폴더를 동기화용으로 설정하고 이 기기의 목록을 추가해요. 다른 기기에서도 같은 폴더를 선택하면 추가돼요.';
  }

  @override
  String get syncCreateAction => '동기화 시작';

  @override
  String get syncKeySavePrompt =>
      '동기화가 켜졌어요. 동기화 키를 안전한 곳에 보관하세요. 다른 기기가 곁에 없을 때도 이 키로 기기를 참여시킬 수 있어요.';

  @override
  String get syncJoinTitle => '기기 연결하기';

  @override
  String get syncJoinWaiting =>
      '다른 기기에서 Trayzero를 열고 더보기 → 기기 동기화로 이동하세요. 이 기기를 들여보낼지 묻는 화면이 나와요.';

  @override
  String get syncJoinCompareCode => '다른 기기에 같은 코드가 표시되는지 확인하고 그 기기에서 승인하세요.';

  @override
  String get syncJoinDeclined => '다른 기기에서 거절했어요. 다시 시도할 수 있어요.';

  @override
  String get syncJoined => '이 기기가 이제 다른 기기와 동기화돼요.';

  @override
  String get syncJoinWithKey => '대신 동기화 키 사용';

  @override
  String get syncKeyFieldLabel => '동기화 키';

  @override
  String get syncKeyInvalid => 'Trayzero 동기화 키가 아니에요. 오타가 없는지 확인하세요.';

  @override
  String get syncKeyWrong => '이 키로는 이 폴더의 동기화를 열 수 없어요.';

  @override
  String get syncJoinAction => '참여';

  @override
  String get syncNewerFormat =>
      '다른 기기가 더 최신 Trayzero를 사용하고 있어요. 먼저 이 기기의 Trayzero를 업데이트하세요.';

  @override
  String get syncSyncing => '동기화 중…';

  @override
  String syncLastSynced(String time) {
    return '마지막 동기화: $time';
  }

  @override
  String get syncNotYet => '아직 동기화하지 않았어요';

  @override
  String get syncSyncedJustNow => '방금 동기화됨';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return '$minutes분 전에 동기화됨';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    return '$hours시간 전에 동기화됨';
  }

  @override
  String get syncSidebarNeedsAttention => '동기화 확인 필요';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '$device 마지막 동기화: $date';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기기 $count대가 한동안 동기화되지 않았어요',
      one: '기기 $count대가 한동안 동기화되지 않았어요',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return '$date 이후 $device에서 변경한 내용이 빠져 있을 수 있어요.';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기기 $count대에서 최근 변경한 내용이 빠져 있을 수 있어요.',
      one: '기기 $count대에서 최근 변경한 내용이 빠져 있을 수 있어요.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => '지금 동기화';

  @override
  String get syncFolderLabel => '폴더';

  @override
  String get syncChooseFolderAgain => '폴더 다시 선택';

  @override
  String get syncDevices => '기기';

  @override
  String get syncThisDevice => '이 기기';

  @override
  String syncLastSeen(String time) {
    return '마지막 접속: $time';
  }

  @override
  String syncRequestTitle(String name) {
    return '\"$name\" 기기가 참여를 요청해요';
  }

  @override
  String get syncRequestReview => '검토';

  @override
  String syncApproveTitle(String name) {
    return '\"$name\" 기기를 들여보낼까요?';
  }

  @override
  String syncApproveWaiting(String name) {
    return '\"$name\" 기기가 코드를 표시하기를 기다리는 중…';
  }

  @override
  String syncApproveCompare(String name) {
    return '\"$name\" 기기에 같은 코드가 표시될 때만 승인하세요.';
  }

  @override
  String get syncApprove => '승인';

  @override
  String get syncDecline => '거절';

  @override
  String get syncApproveElsewhere => '다른 기기에서 이미 응답했어요.';

  @override
  String syncApproveWithdrawn(String name) {
    return '\"$name\" 기기가 요청을 취소했어요.';
  }

  @override
  String syncApproved(String name) {
    return '\"$name\" 기기가 이제 동기화할 수 있어요.';
  }

  @override
  String get syncShowKey => '동기화 키 보기';

  @override
  String get syncKeyExplain =>
      '이 키가 있으면 다른 기기가 곁에 없어도 기기를 참여시킬 수 있어요. 비공개로 보관하세요. 키와 폴더를 모두 가진 사람은 내 목록을 읽을 수 있어요.';

  @override
  String get syncCopyKey => '키 복사';

  @override
  String get syncKeyCopied => '동기화 키를 복사했어요';

  @override
  String get syncLeave => '이 기기에서 동기화 중단';

  @override
  String get syncLeaveBody =>
      '목록은 이 기기에 그대로 남고, 다른 기기는 이 기기 없이 계속 동기화해요. 다시 동기화하려면 다시 참여하세요.';

  @override
  String get syncLeaveAction => '동기화 중단';

  @override
  String get syncReidentified => '이 기기가 사본에서 복원되어 이제 새 기기로 동기화돼요.';

  @override
  String get syncIssueLocation =>
      'Trayzero가 동기화 폴더에 접근할 수 없어요. 폴더가 이동했거나 접근 권한이 사라졌을 수 있어요.';

  @override
  String get syncIssueMissingKey =>
      '이 기기에 동기화 키가 없어요. 복원 후에 이럴 수 있어요. 여기서 동기화를 중단한 뒤 다시 참여하세요.';

  @override
  String get syncIssueDifferentSpace => '폴더에 다른 동기화가 들어 있어요. 동기화 폴더를 다시 선택하세요.';

  @override
  String get syncIssueDamaged =>
      '동기화 폴더의 파일을 아직 읽을 수 없어요. 폴더가 아직 복사 중이라면 저절로 해결돼요.';

  @override
  String get syncIssueFailed => '마지막 동기화가 끝나지 않았어요. Trayzero가 다시 시도할게요.';

  @override
  String get syncActionFailed => '잘 되지 않았어요. 다시 시도하세요.';

  @override
  String get syncWrongFolder => '그 폴더에는 다른 동기화가 들어 있어요.';

  @override
  String get syncDeviceNameAndroid => 'Android 휴대폰';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'Windows PC';

  @override
  String get syncDeviceNameLinux => 'Linux 컴퓨터';

  @override
  String get syncRenameTitle => '이 기기 이름 바꾸기';

  @override
  String get syncKeyQrHint => '참여하는 기기는 키를 입력하는 대신 이 코드를 스캔할 수 있습니다.';

  @override
  String get syncKeyQrLabel => '동기화 키의 QR 코드';

  @override
  String get syncScanKey => 'QR 코드 스캔';

  @override
  String get syncScanTitle => '동기화 키 스캔';

  @override
  String get syncScanHint => '이미 동기화 중인 기기의 ‘동기화 키 보기’에 표시된 QR 코드에 카메라를 향하세요.';

  @override
  String get syncScanNotKey => '이 QR 코드는 Trayzero 동기화 키가 아닙니다.';

  @override
  String get syncScanDenied =>
      '코드를 스캔하려면 Trayzero가 카메라에 접근해야 합니다. 기기 설정에서 허용하거나 키를 직접 입력하세요.';

  @override
  String get syncScanUnavailable => '카메라를 사용할 수 없습니다. 키를 직접 입력하세요.';

  @override
  String get syncScanType => '키 직접 입력';

  @override
  String get syncJoinHasData =>
      '이 기기에는 이미 자체 목록이 있습니다. 다른 기기에 참여할 때 이 목록을 어떻게 할까요?';

  @override
  String get syncJoinMerge => '병합';

  @override
  String get syncJoinMergeHelp =>
      '여기 있는 것을 다른 기기의 목록에 더합니다. 같은 항목이 이미 있으면 다른 기기의 내용이 유지됩니다. 기기마다 따로 만든 항목은 따로 남습니다. 먼저 백업이 저장됩니다.';

  @override
  String get syncJoinReplace => '이 기기의 데이터 바꾸기';

  @override
  String get syncJoinReplaceHelp =>
      '이 기기에 있는 것을 삭제하고 대신 다른 기기의 목록을 사용합니다. 먼저 백업이 저장됩니다.';

  @override
  String get syncReplaceTitle => '이 기기의 데이터를 바꿀까요?';

  @override
  String get syncReplaceBody =>
      '이 기기의 Trayzero에 있는 모든 것(항목, 프로젝트, 컨텍스트, 태그, 첨부 파일)이 삭제되고 다른 기기의 목록으로 바뀝니다. 이 기기의 설정, 알림 설정, 캘린더 선택은 그대로 유지됩니다.';

  @override
  String syncReplaceBackupFolder(String folder) {
    return '무엇이든 삭제하기 전에 Trayzero가 이 기기의 백업을 백업 폴더 “$folder”에 저장합니다.';
  }

  @override
  String get syncReplaceBackupShare =>
      '무엇이든 삭제하기 전에 Trayzero가 공유 시트를 엽니다. 이 기기의 백업을 안전한 곳에 저장하세요. 저장하지 않고 닫으면 아무것도 바뀌지 않습니다.';

  @override
  String get syncReplaceBackupFile =>
      '무엇이든 삭제하기 전에 Trayzero가 이 기기의 백업을 어디에 저장할지 묻습니다. 취소하면 아무것도 바뀌지 않습니다.';

  @override
  String get syncReplaceAction => '백업하고 바꾸기';

  @override
  String syncReplacedInFolder(String folder) {
    return '이제 이 기기에 다른 기기의 목록이 들어 있습니다. 이전 데이터는 백업 폴더 “$folder”에 백업되어 있습니다. 더보기 → 백업 및 복원에서 되돌릴 수 있습니다.';
  }

  @override
  String get syncReplacedSaved =>
      '이제 이 기기에 다른 기기의 목록이 들어 있습니다. 방금 저장한 백업을 보관하세요. 더보기 → 백업 및 복원에서 이전 데이터를 되돌릴 수 있습니다.';

  @override
  String get syncReplaceNothing =>
      '다른 기기가 아직 목록을 동기화하지 않아서 이 기기의 데이터를 대체할 것이 없습니다. 먼저 다른 기기에서 동기화하거나 ‘병합’을 선택하세요.';

  @override
  String get syncReplaceNotReady =>
      '다른 기기가 아직 데이터를 준비하는 중입니다. 아무것도 바뀌지 않았습니다. 몇 분 후에 다시 시도하세요.';

  @override
  String get syncReplaceNoBackup => '백업이 저장되지 않아 아무것도 바뀌지 않았습니다.';

  @override
  String get syncReplaceSavedTitle => '백업을 저장했나요?';

  @override
  String get syncReplaceSavedBody =>
      '공유 시트는 파일이 저장되었는지 알 수 없습니다. 바꾸면 이 기기의 데이터가 삭제되므로, 백업을 저장했고 다시 열 수 있을 때만 계속하세요.';

  @override
  String get syncReplaceSavedNo => '저장하지 않음';

  @override
  String get syncReplaceSavedYes => '예, 저장했습니다';

  @override
  String get syncReplaceChanged =>
      '백업을 만든 뒤 이 기기에서 편집된 내용이 있어 아무것도 바꾸지 않았습니다. 다시 시도해 새 백업을 만드세요.';

  @override
  String syncSafetyBackupFolder(String folder) {
    return '백업은 백업 폴더 “$folder”에 저장됩니다.';
  }

  @override
  String get syncSafetyBackupShare =>
      'Trayzero가 공유 시트를 엽니다. 백업을 안전한 곳에 저장하세요. 저장하지 않고 닫으면 아무것도 바뀌지 않습니다.';

  @override
  String get syncSafetyBackupStillGood =>
      '방금 저장한 백업이 아직 최신 상태이므로 다시 저장하지 않아도 됩니다.';

  @override
  String get syncSafetyBackupFile =>
      'Trayzero가 백업을 어디에 저장할지 묻습니다. 취소하면 아무것도 바뀌지 않습니다.';

  @override
  String get syncSafetyBackupSavedBody =>
      '공유 시트는 파일이 저장되었는지 알 수 없습니다. 백업을 저장했고 다시 열 수 있을 때만 계속하세요.';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이 기기의 항목 $count개가 다른 기기의 목록에 추가되었습니다.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '여기 있는 항목 $count개가 다른 기기와 달라서 이제 다른 기기의 내용을 사용합니다.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return '참여하기 전의 백업이 백업 폴더 “$folder”에 있습니다. 더보기 → 백업 및 복원에서 되돌릴 수 있습니다.';
  }

  @override
  String get syncMergeBackupSaved =>
      '참여하기 전에 저장한 백업을 보관하세요. 더보기 → 백업 및 복원에서 되돌릴 수 있습니다.';

  @override
  String get syncRestoreAllDevices =>
      '동기화가 켜져 있어 이 복원은 동기화된 모든 기기에 적용됩니다. 백업에 있는 각 항목의 내용이 그 기기들의 내용을 대체합니다. 먼저 이 기기의 백업이 저장됩니다.';

  @override
  String get syncSetupIntro => '기기 간에 Trayzero 목록을 동기화하세요. 기기를 연결할 방법을 선택하세요.';

  @override
  String get syncSharedFolder => '공유 폴더';

  @override
  String get syncLanTitle => '로컬 Wi-Fi';

  @override
  String get syncBluetoothFallback => 'Bluetooth 대체 연결';

  @override
  String get syncBluetoothHostHelp =>
      '근처 기기가 Wi-Fi로 이 Mac에 연결할 수 없을 때 Bluetooth를 사용해요.';

  @override
  String get syncBluetoothHostFailed =>
      'Bluetooth를 켜고 Mac 시스템 설정에서 Trayzero를 허용한 다음 다시 시도하세요.';

  @override
  String get syncBluetoothPermissionHelp =>
      'Mac과 동기화하려면 Trayzero의 Bluetooth 접근을 허용하거나 두 기기를 같은 Wi-Fi에 연결하세요.';

  @override
  String get syncBluetoothOffHelp =>
      '두 기기 모두 Bluetooth를 켜거나 같은 Wi-Fi에 다시 연결하세요.';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero가 이 Mac을 확인하지 못했어요. 페어링한 Mac에 연결하는지 확인하세요.';

  @override
  String get syncBluetoothQrHelp =>
      'Wi-Fi를 사용할 수 없어요. Bluetooth를 켠 모바일 기기를 이 Mac 가까이에 두세요.';

  @override
  String get syncBluetoothRunning => 'Bluetooth로 동기화 중';

  @override
  String get syncBluetoothSynced => 'Bluetooth로 동기화됨';

  @override
  String get syncLanHost => '이 Mac에서 동기화 호스트 시작';

  @override
  String get syncLanHostHelp => '같은 Wi-Fi에 연결된 모바일 기기를 페어링하세요.';

  @override
  String get syncLanScan => '페어링 QR 코드 스캔';

  @override
  String get syncLanScanHint =>
      '같은 Wi-Fi에 연결한 후 Mac의 Trayzero에 표시된 페어링 코드를 스캔하세요.';

  @override
  String get syncLanScanInvalid => '이 QR 코드는 Trayzero Wi-Fi 페어링 코드가 아닙니다.';

  @override
  String get syncLanCameraDenied =>
      '페어링 코드를 스캔하려면 기기 설정에서 Trayzero의 카메라 접근을 허용하세요.';

  @override
  String get syncLanCameraUnavailable =>
      'Trayzero에서 카메라를 열 수 없습니다. 카메라를 사용 중인 다른 앱을 닫고 다시 시도하세요.';

  @override
  String get syncLanPairDevice => '모바일 기기 페어링';

  @override
  String get syncLanQrHint =>
      'Android 카메라 또는 WeChat으로 스캔하세요. Trayzero에서 기기 동기화를 열고 Mac에 연결을 눌러 스캔할 수도 있습니다.';

  @override
  String get syncLanQrLegacy => '이전 버전의 Trayzero용 코드 표시';

  @override
  String get syncLanQrLegacyHint =>
      'iOS / Android의 Trayzero에서 기기 동기화를 열고 Mac에 연결을 눌러 이 코드를 스캔하세요.';

  @override
  String get syncLanQrLabel => 'Trayzero Wi-Fi 페어링 QR 코드';

  @override
  String get syncLanNewCode => '새 코드';

  @override
  String get syncLanJoinTitle => 'Mac의 동기화 공간에 참여할까요?';

  @override
  String get syncLanJoinFailed =>
      'Mac에 연결하지 못했습니다. Mac에서 Trayzero를 열어 두고 두 기기가 같은 Wi-Fi에 연결되어 있는지 확인한 다음 새 페어링 코드로 다시 시도하세요.';

  @override
  String get syncLanHostStatus =>
      '기기를 동기화하는 동안 이 Mac을 잠자기 상태로 전환하지 말고 Trayzero를 열어 두세요.';

  @override
  String get syncLanHostUnavailable =>
      '이 Mac에서 Wi-Fi 동기화를 시작할 수 없습니다. 네트워크 연결을 확인하고 시스템 설정에서 Trayzero의 로컬 네트워크 접근을 허용하세요.';

  @override
  String get syncLanAccessRevoked =>
      '이 Android 기기의 접근 권한이 사라졌습니다. 이 기기에서 동기화를 중지한 후 Mac의 새 페어링 코드를 스캔하세요.';

  @override
  String get syncLanRetryWifi => 'Wi-Fi로 다시 시도';

  @override
  String get syncLanReconnect => 'QR 코드로 다시 연결';

  @override
  String get syncLanReconnectFailed =>
      '다시 연결할 수 없습니다. 처음 페어링한 Mac의 새 코드를 사용하고 두 기기가 같은 Wi-Fi에 연결되어 있는지 확인하세요.';

  @override
  String get syncLanNoPeers => '페어링된 모바일 기기가 없습니다';

  @override
  String syncLanRemove(String device) {
    return '“$device” 삭제';
  }

  @override
  String get syncLanRemoveHelp =>
      '이 기기는 더 이상 이 Mac의 Wi-Fi 동기화에 접근할 수 없습니다. 기존 목록은 유지됩니다.';

  @override
  String get syncLanStopHostingHelp =>
      '모바일 기기가 이 Mac과 더 이상 동기화되지 않습니다. 기존 목록은 각 기기에 유지됩니다.';

  @override
  String get syncLanDevicesHeading => '모바일 기기와 동기화';

  @override
  String get syncLanMacHeading => 'Mac과 동기화';

  @override
  String get syncLanConnectMac => 'Mac에 연결';

  @override
  String get syncLanRequirements =>
      'Mac이 잠자기 상태가 되지 않게 하고 Trayzero를 열어 두세요. 같은 Wi-Fi를 쓰거나 Bluetooth를 켠 채 가까이 있으세요.';

  @override
  String get syncLanLinuxRequirements =>
      '이 컴퓨터가 잠자기 상태가 되지 않게 하고 Trayzero를 열어 두세요. 같은 Wi-Fi 또는 로컬 네트워크를 사용하세요. 방화벽이 켜져 있으면 TCP 포트 43871을 허용하세요.';

  @override
  String get syncLanLinuxHostStatus =>
      '기기를 동기화하는 동안 이 컴퓨터를 잠자기 상태로 전환하지 말고 Trayzero를 열어 두세요.';

  @override
  String get syncLanLinuxHostUnavailable =>
      '이 컴퓨터에서 Wi-Fi 동기화를 시작할 수 없습니다. 네트워크 연결을 확인한 후 다시 시도하세요.';

  @override
  String get syncLanLinuxRemoveHelp =>
      '이 기기는 더 이상 이 컴퓨터의 Wi-Fi 동기화에 접근할 수 없습니다. 기존 목록은 유지됩니다.';

  @override
  String get syncLanPhoneSetupHint =>
      'Mac에서 Trayzero → 설정 → 데이터 → 기기 동기화를 열고 \'모바일 기기 페어링\' 또는 \'기기 추가\'를 선택하세요.';

  @override
  String get syncLanScanMac => 'Mac에 표시된 코드를 스캔하세요';

  @override
  String get syncLanScanWithDevice => '모바일 기기로 스캔하세요';

  @override
  String get syncLanConnecting => 'Mac에 연결하는 중…';

  @override
  String get syncLanFirstSync => '처음 동기화하는 중';

  @override
  String get syncLanFirstSyncHelp =>
      '모바일 기기와 Mac이 목록을 주고받는 동안 Trayzero를 열어 두세요.';

  @override
  String get syncLanMergeHelp =>
      '두 기기의 목록을 모두 유지하고 함께 동기화해요. 같은 항목이 양쪽에 있으면 다른 기기의 내용이 유지돼요. 따로 만든 항목은 따로 남아요. 먼저 이 기기의 백업이 저장돼요.';

  @override
  String get syncMergeKeepsAwayChanges =>
      '이 기기의 동기화가 멈춘 뒤 여기서 한 변경은 더 최신이면 유지됩니다.';

  @override
  String get syncLanPairAndSync => '페어링하고 동기화';

  @override
  String get syncLanPairIssue => 'Mac에 연결할 수 없어요';

  @override
  String get syncLanScanAgain => '새 코드 스캔';

  @override
  String get syncLanOpenSettings => '앱 설정 열기';

  @override
  String get syncLanCodeExpired => '페어링 코드가 만료됐어요';

  @override
  String get syncLanCodeExpiredHelp =>
      'Mac에서 페어링 코드를 새로 고친 다음 여기서 새 코드를 스캔하세요.';

  @override
  String get syncLanHostExpiredHelp => '코드를 새로 고쳐 모바일 기기에 새 초대를 보내세요.';

  @override
  String syncLanCodeCountdown(String time) {
    return '$time 후 코드 만료';
  }

  @override
  String syncLanPeerPaired(String device) {
    return '$device 페어링됨';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '$device의 첫 동기화가 끝났어요';
  }

  @override
  String get syncLanPairMoreHelp => '이 창을 닫거나 다른 기기를 추가할 수 있어요.';

  @override
  String get syncProgressConnected => '연결됨';

  @override
  String get syncProgressSending => '내 목록 보내는 중';

  @override
  String get syncProgressReceiving => '변경 사항 받는 중';

  @override
  String get syncProgressFiles => '첨부 파일';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '업데이트 $count개',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      '한동안 다른 기기에서 응답이 없어요. 그 기기에서 Trayzero가 열려 있고 화면이 켜져 있는지 확인하세요.';

  @override
  String syncProgressTook(String duration) {
    return '걸린 시간 $duration';
  }

  @override
  String get syncProgressDoneTitle => '목록이 동기화됐어요';

  @override
  String get syncLanAddDevice => '기기 추가';

  @override
  String get syncLanReady => '동기화 준비 완료';

  @override
  String syncLanWaitingForMac(String device) {
    return '$device 기다리는 중';
  }

  @override
  String syncLanSyncedWith(String device) {
    return '$device와(과) 목록 동기화됨';
  }

  @override
  String get syncLanWaitingHelp =>
      'Mac이 잠자기 상태가 되지 않게 하고 Trayzero를 열어 두세요. 같은 Wi-Fi에 연결하거나 Bluetooth를 켠 채 두 기기를 가까이 두세요.';

  @override
  String syncLanAccessTitle(String device) {
    return '$device과(와) 동기화하려면 접근을 허용하세요';
  }

  @override
  String get syncLanAccessTitleAny => '동기화하려면 접근을 허용하세요';

  @override
  String syncLanAccessHelp(String device) {
    return 'Trayzero가 Wi-Fi로 $device에 연결하려면 Android에서 허용해야 해요.';
  }

  @override
  String get syncLanAccessHostHelp =>
      '다른 기기가 Wi-Fi로 이 기기에 연결하려면 Android에서 허용해야 해요.';

  @override
  String get syncLanAccessBlockedHelp => '설정에서 Trayzero의 ‘근처 기기’를 켜세요.';

  @override
  String get syncLanAllowAccess => '접근 허용';

  @override
  String get syncLanAccessHintMac =>
      'Android에서 근처 기기에 대해 물어볼 거예요. Trayzero는 Wi-Fi로 Mac에 연결하는 데 이 권한을 사용해요.';

  @override
  String get syncLanAccessHintDevice =>
      'Android에서 근처 기기에 대해 물어볼 거예요. Trayzero는 Wi-Fi로 다른 기기에 연결하는 데 이 권한을 사용해요.';

  @override
  String get syncLanNeedsAccess => '접근 허용 필요';

  @override
  String get syncLanNoWifiTitle => '동기화하려면 Wi-Fi에 연결하세요';

  @override
  String syncLanNoWifiHelp(String device) {
    return '$device과(와) 같은 Wi-Fi를 사용하세요. 연결되면 동기화가 자동으로 시작돼요.';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      'Wi-Fi에 연결하거나 이 기기의 핫스팟을 켜고 다른 기기를 연결하세요. 그러면 동기화가 자동으로 시작돼요.';

  @override
  String get syncLanNoWifiHostStartHelp =>
      'Wi-Fi에 연결하거나 이 기기의 핫스팟을 켜고 다른 기기를 연결하세요.';

  @override
  String get syncLanNoWifiPairHelp => '코드를 표시한 기기와 같은 Wi-Fi를 사용하세요.';

  @override
  String get syncLanOpenWifiSettings => 'Wi-Fi 설정 열기';

  @override
  String syncLanNotFound(String device) {
    return '$device을(를) 찾을 수 없어요';
  }

  @override
  String get syncLanNotFoundHelp =>
      '그 기기에서 Trayzero를 열고 같은 Wi-Fi에 연결돼 있는지 확인하세요. Trayzero가 열려 있는 동안 이 기기에서 계속 찾아요.';

  @override
  String syncLanLookingFor(String device) {
    return '$device 찾는 중…';
  }

  @override
  String get syncLanTryAgain => '다시 시도';

  @override
  String get syncLanBluetoothAllowHelp =>
      'Bluetooth 접근을 허용하면 Wi-Fi 없이도 동기화할 수 있어요.';

  @override
  String get syncLanBluetoothOffHelp =>
      '두 기기에서 Bluetooth를 켜면 Wi-Fi 없이도 동기화할 수 있어요.';

  @override
  String get syncLanOpenBluetoothSettings => 'Bluetooth 설정 열기';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': '이 휴대폰의 연결이 해제됐어요',
      'other': '이 기기의 연결이 해제됐어요',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': '목록은 이 휴대폰에 그대로 있어요.',
      'other': '목록은 이 기기에 그대로 있어요.',
    });
    return '$device에서 제거됐어요. $_temp0';
  }

  @override
  String get syncLanWrongCodeTitle => '다른 기기의 코드예요';

  @override
  String syncLanWrongCodeHelp(String device) {
    return '$device에 표시된 코드를 스캔하세요.';
  }

  @override
  String get syncLanScanSameAgain => '다시 스캔';

  @override
  String get syncLanChangesSaved => '변경 사항은 이 기기에 저장돼 있어요.';

  @override
  String get syncLanDisconnected => 'Mac과 연결이 끊겼어요';

  @override
  String get syncLanPairAgain => '다시 페어링';

  @override
  String get syncLanPairAgainHelp =>
      '목록은 이 기기에 남아요. 설정 화면을 열어 Mac의 새 코드를 스캔하세요.';

  @override
  String get syncLanReturnToSetup => '설정 화면 열기';

  @override
  String syncLanManagePeer(String device) {
    return '$device 관리';
  }

  @override
  String get syncLanNoPeerReport => '아직 동기화 확인이 없어요';

  @override
  String get syncSetUp => '설정';

  @override
  String get assistantsTitle => 'AI 어시스턴트';

  @override
  String get assistantsRowOn => '켜짐';

  @override
  String get assistantsIntro =>
      '이 컴퓨터의 Claude Code, Codex, Claude Desktop 등 AI 앱이 목록을 읽고 인박스에 수집하며, 허용하면 항목을 변경할 수 있게 합니다.';

  @override
  String get assistantsSwitch => 'AI 어시스턴트 사용';

  @override
  String get assistantsCardLocalTitle => '이 컴퓨터에서 실행';

  @override
  String get assistantsCardLocalBody =>
      '어시스턴트는 서버가 아니라 여기에서 Trayzero에 연결합니다. Trayzero 계정이 필요 없고 Trayzero로 아무것도 보내지 않습니다.';

  @override
  String get assistantsCardProviderTitle => '어시스턴트 제공업체는 읽은 내용을 봅니다';

  @override
  String get assistantsCardProviderBody =>
      '어시스턴트가 읽은 작업은 Anthropic이나 OpenAI 같은 AI 서비스로 전송됩니다.';

  @override
  String get assistantsCardApproveTitle => '앱마다 직접 승인합니다';

  @override
  String get assistantsCardApproveBody =>
      '각 앱은 한 번 요청하고 자체 접근 수준을 받습니다. 언제든 연결을 끊을 수 있습니다.';

  @override
  String get assistantsCanDoHeading => '어시스턴트가 할 수 있는 일';

  @override
  String get assistantsCanRead => '읽기';

  @override
  String get assistantsCanReadBody =>
      '인박스, 다음 행동, 오늘, 프로젝트, 대기 중, 언젠가, 검색, 검토 요약.';

  @override
  String get assistantsCanCapture => '수집';

  @override
  String get assistantsCanCaptureBody =>
      '인박스에만 항목을 추가하고 다른 곳에는 추가하지 않습니다. 명확히 하기는 계속 직접 합니다.';

  @override
  String get assistantsNever => '어시스턴트는 아무것도 삭제하지 않으며 백업이나 동기화 키를 보지 않습니다.';

  @override
  String get assistantsUnavailable => '이 Trayzero 빌드에서는 AI 어시스턴트를 켤 수 없습니다.';

  @override
  String get assistantsReasonNotOfficial =>
      '이 Trayzero는 공식 빌드가 아닙니다. AI 어시스턴트를 사용하려면 공식 빌드를 설치하세요.';

  @override
  String get assistantsReasonIncomplete =>
      'Trayzero의 일부가 없습니다. AI 어시스턴트를 사용하려면 Trayzero를 다시 설치하세요.';

  @override
  String get assistantsReasonMoveApp =>
      'AI 어시스턴트를 사용하려면 Trayzero를 응용 프로그램 폴더로 옮긴 뒤 다시 여세요.';

  @override
  String get assistantsReasonPathTooLong =>
      '홈 폴더 경로가 너무 길어 AI 어시스턴트가 쓰는 로컬 연결을 만들 수 없습니다.';

  @override
  String get assistantsReasonPackage =>
      'Flatpak, Snap 또는 AppImage로 설치한 Trayzero에는 다른 앱이 연결할 수 없습니다. AI 어시스턴트를 사용하려면 .deb 패키지를 설치하세요.';

  @override
  String get assistantsNotOnThisDesktop => '이 컴퓨터에서는 아직 AI 어시스턴트를 사용할 수 없습니다.';

  @override
  String get assistantsStartFailed =>
      'Trayzero가 어시스턴트 연결 대기를 시작하지 못했습니다. AI 어시스턴트를 껐다가 다시 켜세요.';

  @override
  String get assistantsConnectHeading => '앱 연결';

  @override
  String get assistantsConnectIntro =>
      '사용하는 앱을 고르세요. 처음 연결할 때 Trayzero에 접근을 요청합니다.';

  @override
  String get assistantsOtherApp => '기타 앱';

  @override
  String get assistantsStepRunInTerminal => '터미널에서 실행';

  @override
  String get assistantsStepAddConfig => '앱의 MCP 설정에 추가';

  @override
  String get assistantsHintClaudeCode =>
      '--scope user를 쓰면 모든 프로젝트에서 Trayzero를 사용할 수 있습니다.';

  @override
  String get assistantsHintCodex =>
      'Codex CLI, Codex IDE 확장 프로그램, ChatGPT 데스크톱 앱에서 작동합니다. 이 앱들은 같은 설정을 공유합니다.';

  @override
  String get assistantsHintClaudeDesktop =>
      'Claude Desktop에서 설정, 개발자, 구성 편집을 엽니다. claude_desktop_config.json에 이 내용을 추가하고 Claude Desktop을 다시 시작하세요.';

  @override
  String get assistantsHintCursor => '~/.cursor/mcp.json에 이 내용을 추가하세요.';

  @override
  String get assistantsHintOther =>
      '로컬 MCP 서버를 실행하는 모든 앱. 웹과 휴대폰의 ChatGPT와 Claude에서는 사용할 수 없습니다.';

  @override
  String get assistantsCopy => '복사';

  @override
  String get assistantsCopied => '복사됨';

  @override
  String get assistantsStepAsk => '질문해 보기';

  @override
  String get assistantsStepAskBody =>
      '예: \"내 Trayzero 인박스에 뭐가 있어?\" 또는 \"\'여권 갱신\'을 인박스에 추가해 줘.\"';

  @override
  String get assistantsStepApprove => '여기에서 승인';

  @override
  String get assistantsStepApproveBody =>
      'Trayzero가 어떤 앱이 요청하는지 보여 주고 접근 수준을 고르게 합니다.';

  @override
  String get assistantsNoHelper =>
      '이 빌드에 trayzero-mcp 도우미가 없어 아직 복사할 내용이 없습니다.';

  @override
  String assistantsSetupAdd(String app) {
    return '$app에 Trayzero 추가';
  }

  @override
  String get assistantsInstallClaudeDesktop => 'Claude Desktop에 설치';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      '설정 파일을 저장할 위치를 선택하세요. 그러면 Claude Desktop이 파일을 열고 설치할지 묻습니다.';

  @override
  String get assistantsAddToCursor => 'Cursor에 추가';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor가 열리고 확인을 요청합니다. 최신 버전의 Cursor는 이름이 Grok Build입니다.';

  @override
  String assistantsSetupFinish(String app) {
    return '$app 앱을 여는 중입니다. 그 앱에서 확인하면 완료됩니다.';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return '이 컴퓨터에서 $app 앱을 찾을 수 없습니다. 설치한 뒤 다시 시도하거나 직접 설정하세요.';
  }

  @override
  String get assistantsSetupNotSaved =>
      '설정 파일을 저장할 수 없습니다. 다른 폴더를 사용하거나 직접 설정하세요.';

  @override
  String get assistantsSetupNotOpened =>
      '설정 파일은 저장했지만 Claude Desktop에서 열 수 없습니다. Claude Desktop 설정의 확장 프로그램 페이지로 파일을 끌어다 놓거나 직접 설정하세요.';

  @override
  String get assistantsSetupByHand => '직접 설정';

  @override
  String get assistantsSetupMoved => 'Trayzero를 다른 폴더로 옮기면 앱을 다시 설정하세요.';

  @override
  String get assistantsSetupHelp => '설정 도움말 및 문제 해결';

  @override
  String get assistantsConnectedHeading => '연결된 앱';

  @override
  String get assistantsNoApps => '아직 앱이 없습니다. 허용한 앱이 여기에 표시됩니다.';

  @override
  String get assistantsAccessRead => '읽기 전용';

  @override
  String get assistantsAccessReadBody => '목록을 보고 검색합니다.';

  @override
  String get assistantsAccessCapture => '읽기 및 수집';

  @override
  String get assistantsAccessCaptureBody => '인박스에 항목도 추가합니다. 권장.';

  @override
  String get assistantsConnectedNow => '지금 연결됨';

  @override
  String assistantsLastUsed(String when) {
    return '마지막 사용: $when';
  }

  @override
  String get assistantsNeverUsed => '아직 사용 안 함';

  @override
  String get assistantsDisconnect => '연결 끊기';

  @override
  String assistantsDisconnected(String app) {
    return '$app 연결을 끊었습니다. 다음에 연결할 때 다시 요청합니다.';
  }

  @override
  String assistantsAccessFor(String app) {
    return '$app 접근';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app에서 Trayzero를 사용하려고 합니다';
  }

  @override
  String assistantsApproveFrom(String path) {
    return '실행한 프로그램: $path';
  }

  @override
  String get assistantsApproveQuestion => '무엇을 허용할까요?';

  @override
  String get assistantsApproveWarning =>
      '방금 설정한 앱만 허용하세요. 예상치 못한 요청은 이 컴퓨터의 다른 프로그램에서 온 것일 수 있습니다.';

  @override
  String get assistantsAllow => '허용';

  @override
  String get assistantsDontAllow => '허용 안 함';

  @override
  String get assistantsPhoneHeadline => 'Claude나 Codex에서 목록 사용하기';

  @override
  String get assistantsPhoneLead =>
      '할 일을 물어보거나 채팅에서 작업을 기록하세요. AI 앱은 컴퓨터의 Trayzero에 연결되고, 추가한 내용은 이 휴대폰과 동기화됩니다.';

  @override
  String get assistantsPhoneStepsHeading => '세 단계로 설정';

  @override
  String get assistantsPhoneStepInstall => '컴퓨터에 Trayzero 설치';

  @override
  String get assistantsPhoneStepInstallBody => 'Mac, Linux 지원(무료 미리보기).';

  @override
  String get assistantsPhoneStepTurnOn => '거기서 AI 어시스턴트 켜기';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      '설정을 열고 AI 어시스턴트를 선택하세요. 사용하는 앱에 맞는 단계가 표시됩니다.';

  @override
  String get assistantsPhoneStepSync => '이 휴대폰과 동기화';

  @override
  String get assistantsPhoneStepSyncBody => '어시스턴트가 추가한 내용이 여기에 도착합니다.';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return '$device와(과) 동기화 중';
  }

  @override
  String get assistantsPhoneSyncOn => '기기 동기화 켜짐';

  @override
  String get assistantsPhoneSetUpSync => '동기화 설정';

  @override
  String get assistantsPhoneSendLink => '설정 링크를 컴퓨터로 보내기';

  @override
  String assistantsPhoneShareText(String url) {
    return 'Trayzero AI 어시스턴트 설정: $url';
  }

  @override
  String get assistantsPhoneShareSubject => 'Trayzero AI 어시스턴트 설정';

  @override
  String get assistantsPhoneOpenGuide => '설정 가이드 열기';

  @override
  String get assistantsPhoneShareFailed => '링크를 공유할 수 없습니다. 가이드를 여세요.';

  @override
  String get assistantsPhoneLabel => '어시스턴트가 추가한 항목은 명확히 할 때까지 그 이름이 표시됩니다.';

  @override
  String addedByLabel(String app) {
    return '$app에서 추가';
  }

  @override
  String get assistantsAccessChange => '읽기 및 변경';

  @override
  String get assistantsAccessChangeBody =>
      '항목을 변경하고 프로젝트도 추가합니다. 모든 변경은 먼저 직접 검토합니다.';

  @override
  String get assistantsCanChange => '변경';

  @override
  String get assistantsCanChangeBody =>
      '허용하면 항목을 완료하고, 옮기고, 날짜를 정하고, 편집하며 프로젝트를 추가합니다. 끄지 않는 한 모든 변경은 먼저 직접 검토합니다.';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app이(가) $count개를 변경하려고 합니다',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app의 설명';
  }

  @override
  String get assistantsReviewHint =>
      '적용하기 전에는 아무것도 바뀌지 않습니다. 2분 동안 응답이 없으면 변경이 거절됩니다.';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '변경 $count개 적용',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => '모두 거절';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field: $from에서 $to(으)로';
  }

  @override
  String get assistantsReviewShowAll => '모두 보기';

  @override
  String get assistantsReviewShowLess => '간단히 보기';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '변경 $count개를 적용했어요.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '변경 $count개를 적용하지 못했어요.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '변경 $count개는 그 뒤에 직접 편집해서 그대로 두었어요.',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · $apps 사용 중';
  }

  @override
  String get assistantsMenuOpen => 'Trayzero 열기';

  @override
  String get assistantsMenuQuit => 'Trayzero 종료';

  @override
  String get quickCaptureSettingsGroup => '어디서나 수집';

  @override
  String get showInMenuBar => '메뉴 막대에 표시';

  @override
  String get showInMenuBarDescription =>
      '메뉴 막대 아이콘에서 수집합니다. 창을 닫아도 Trayzero는 메뉴 막대에서 계속 실행됩니다.';

  @override
  String get captureShortcut => '수집 단축키';

  @override
  String captureShortcutDescription(String shortcut) {
    return '$shortcut(으)로 어느 앱에서나 수집 상자를 엽니다';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut은(는) 다른 앱에서 사용 중입니다. 다른 단축키를 선택하세요.';
  }

  @override
  String get changeCaptureShortcut => '단축키 변경…';

  @override
  String get recordShortcutTitle => '새 수집 단축키';

  @override
  String get recordShortcutBody =>
      '⌘, ⌥ 또는 ⌃를 포함한 새 단축키를 누르세요. Esc를 누르면 취소됩니다.';

  @override
  String get useDefaultShortcut => '기본값 사용';

  @override
  String get quickCaptureAdded => '인박스에 추가됨';

  @override
  String get openTrayzero => 'Trayzero 열기';

  @override
  String get quitTrayzero => 'Trayzero 종료';

  @override
  String get batchSetContext => '컨텍스트 설정…';

  @override
  String get batchMoveToSomeday => '‘언젠가 / 어쩌면’으로 옮기기';

  @override
  String get batchMoveToNextActions => '다음 행동으로 옮기기';

  @override
  String get batchClearSelection => '선택 해제';

  @override
  String get batchDeleteConfirmBody => '휴지통으로 옮겨요. 바로 실행 취소할 수 있어요.';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 프로젝트에서 뺐어요.',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목의 컨텍스트를 설정했어요.',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 보류했어요.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 $date로 옮겼어요.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목을 $date로 옮겼어요. 시간은 그대로예요.',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '선택한 $count개 항목 작업',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => '업데이트 확인…';

  @override
  String get menuFile => '파일';

  @override
  String get menuEdit => '편집';

  @override
  String get menuView => '보기';

  @override
  String get menuGo => '이동';

  @override
  String get menuWindow => '윈도우';

  @override
  String get menuHelp => '도움말';

  @override
  String get menuSpeech => '말하기';

  @override
  String get menuCloseWindow => '윈도우 닫기';

  @override
  String get menuRedo => '실행 복귀';

  @override
  String get menuCut => '오려두기';

  @override
  String get menuCopy => '복사하기';

  @override
  String get menuPaste => '붙여넣기';

  @override
  String get menuSelectAll => '전체 선택';

  @override
  String get syncLanNearby => '근처 기기와 동기화';

  @override
  String get syncLanNearbyHelp =>
      '같은 Wi-Fi에 있는 휴대폰이나 Mac을 연결하세요. 동기화하는 동안 두 기기 모두 Trayzero를 열어 두세요.';

  @override
  String get syncLanShowQr => 'QR 코드 표시';

  @override
  String get syncLanShowQrHelp => '동기화를 위해 계속 열어 둘 휴대폰에서 시작하세요.';

  @override
  String get syncLanScanQr => 'QR 코드 스캔';

  @override
  String get syncLanUseSharedFolder => '공유 폴더 사용';

  @override
  String get syncLanNearbyScanHint => '다른 기기의 Trayzero에 표시된 페어링 코드에 카메라를 맞추세요.';

  @override
  String get syncLanNearbyConnecting => '다른 기기에 연결하는 중…';

  @override
  String get syncLanSavingBackup => '먼저 백업을 저장하는 중…';

  @override
  String get syncLanNearbyConnectHelp => '코드를 표시한 기기에서 Trayzero를 열어 두세요.';

  @override
  String get syncLanNearbyFirstSyncHelp =>
      '두 기기가 목록을 주고받는 동안 둘 다 Trayzero를 열어 두세요.';

  @override
  String get syncLanNearbyExpiredHelp =>
      '코드를 표시한 기기에서 코드를 새로 고친 다음 새 코드를 스캔하세요.';

  @override
  String get syncLanNearbyJoinFailed =>
      '코드를 표시한 기기에서 Trayzero를 열어 두고 두 기기가 같은 Wi-Fi에 있는지 확인하세요. 요청이 뜨면 로컬 네트워크 접근을 허용한 다음 새 코드로 다시 시도하세요.';

  @override
  String get syncLanNearbyPairIssue => '다른 기기에 연결할 수 없어요';

  @override
  String get syncLanPhoneQrHint =>
      '다른 휴대폰에서 Trayzero → 기기 동기화를 열고 \'QR 코드 스캔\'을 탭하세요. 기기를 동기화해야 할 때는 여기서 Trayzero를 열어 두세요.';

  @override
  String get syncLanMacQrHint =>
      '다른 기기에서 Trayzero → 기기 동기화를 열고 \'QR 코드 스캔\' 또는 \'Mac에 연결\'을 탭하세요. Android에서는 카메라로도 스캔할 수 있어요.';

  @override
  String get syncLanPhoneHostUnavailable =>
      '이 휴대폰에서 Wi-Fi 동기화를 시작할 수 없어요. Wi-Fi에 연결하고 앱 설정에서 Trayzero의 로컬 네트워크 사용을 허용하세요.';

  @override
  String get syncLanPhoneHostStatus =>
      '기기를 동기화해야 할 때는 이 휴대폰에서 Trayzero를 열어 두세요.';

  @override
  String get syncLanOtherPhone => '페어링 코드를 표시한 휴대폰';

  @override
  String get syncLanPhoneRemoveHelp =>
      '이 기기는 더 이상 이 휴대폰을 통해 동기화하지 않아요. 이미 있는 목록은 그대로 남아요.';

  @override
  String get syncLanNearbyPairAgainHelp =>
      '목록은 이 기기에 남아요. 설정 화면을 열어 동기화할 기기의 새 코드를 스캔하세요.';

  @override
  String get syncLanNearbyStopHostingHelp =>
      '다른 기기는 더 이상 이 기기를 통해 동기화하지 않아요. 각 기기의 목록은 그대로 남아요.';

  @override
  String get syncLanNearbyReconnectFailed =>
      '처음 페어링한 기기의 새 페어링 코드를 사용하고 두 기기가 같은 Wi-Fi에 있는지 확인하세요.';

  @override
  String get assistantsLimitsHeading => '모든 앱에 적용되는 제한';

  @override
  String get assistantsHiddenAreas => '숨긴 영역';

  @override
  String get assistantsHiddenAreasNone => '없음. AI 앱이 모든 영역을 볼 수 있습니다.';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return 'AI 앱에 숨김: $areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => '아직 영역이 없습니다.';

  @override
  String get assistantsHiddenAreasBody =>
      '여기서 선택한 영역은 항목, 프로젝트, 메모, 참고 자료 모두 AI 앱에 보이지 않습니다. 영역이 없는 항목과 프로젝트는 계속 보입니다.';

  @override
  String assistantsHiddenAreaLost(String area) {
    return '숨긴 영역 “$area”이(가) 삭제되거나 교체되어, 그 안에 있던 내용에 이제 영역이 없을 수 있습니다. 비공개로 유지하기 위해 자체 영역이 없는 것은 AI 앱에 보이지 않습니다.';
  }

  @override
  String get assistantsHiddenAreaLostShow => '영역이 없는 것 보이기';

  @override
  String get assistantsHiddenAreaDelete =>
      '이 영역은 AI 앱에 숨겨져 있습니다. 삭제하면 ‘AI 어시스턴트’에서 바꿀 때까지 자체 영역이 없는 것은 AI 앱에 보이지 않습니다.';

  @override
  String get assistantsAskFirst => '변경 전에 묻기';

  @override
  String get assistantsAskFirstOn => '변경되기 전에 직접 검토합니다.';

  @override
  String assistantsAskFirstSome(String apps) {
    return '변경되기 전에 직접 검토합니다. 단, $apps은(는) 제외됩니다.';
  }

  @override
  String get assistantsAskFirstOff => '변경이 바로 적용됩니다. ‘최근 활동’에서 실행 취소할 수 있습니다.';

  @override
  String get assistantsAskFirstNoApps =>
      '변경되기 전에 직접 검토합니다. 지금은 항목을 변경할 수 있는 연결된 앱이 없습니다.';

  @override
  String assistantsAskFirstApp(String app) {
    return '$app의 변경 전에 묻기';
  }

  @override
  String get assistantsAskOffTitle => '묻지 않고 변경할까요?';

  @override
  String assistantsAskOffTitleApp(String app) {
    return '$app이(가) 묻지 않고 변경하게 할까요?';
  }

  @override
  String get assistantsAskOffBody =>
      '미리 보지 못한 채 항목이 바로 변경되고 프로젝트가 바로 추가됩니다. 어시스턴트가 실수하거나 읽은 글에 숨겨진 지시를 따르면 나중에야 알게 됩니다. 모든 내용은 ‘최근 활동’에 표시되며 30일 동안 실행 취소할 수 있습니다. AI 앱은 여전히 아무것도 삭제할 수 없고, 나중에 연결하는 앱은 먼저 묻습니다.';

  @override
  String get assistantsAskOffConfirm => '묻지 않기';

  @override
  String assistantsDontAskAgain(String app) {
    return '$app은(는) 다시 묻지 않기';
  }

  @override
  String get assistantsDontAskAgainBody =>
      '이제부터 이 앱의 변경은 미리 보지 못한 채 바로 적용됩니다. ‘최근 활동’에서 실행 취소할 수 있고, ‘AI 어시스턴트’에서 묻기를 다시 켤 수 있습니다.';

  @override
  String get assistantsIncludeNotes => '메모 포함';

  @override
  String get assistantsIncludeNotesOn =>
      'AI 앱이 메모, 프로젝트 결과, 첨부 이름을 읽고 검색할 수 있습니다.';

  @override
  String get assistantsIncludeNotesOff =>
      'AI 앱은 제목, 날짜, 컨텍스트, 프로젝트를 받지만 메모, 프로젝트 결과, 첨부 이름은 받지 않습니다.';

  @override
  String assistantsApproveHidden(String areas) {
    return '다음 숨긴 영역은 볼 수 없습니다: $areas';
  }

  @override
  String get assistantsApproveNoneHidden =>
      '숨긴 영역이 없습니다. 설정의 ‘AI 어시스턴트’에서 숨길 수 있습니다.';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app이(가) $count개를 변경했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => '최근 활동';

  @override
  String get assistantsActivityBody =>
      'AI 앱이 읽고 변경한 내용입니다. 이 컴퓨터에만 30일 동안 보관됩니다.';

  @override
  String get assistantsActivityEmpty => '아직 없습니다.';

  @override
  String get assistantsActivityAll => '모든 활동 보기';

  @override
  String get assistantsActivityClear => '활동 지우기';

  @override
  String get assistantsActivityClearTitle => '활동을 지울까요?';

  @override
  String get assistantsActivityClearBody =>
      '목록이 비워집니다. 항목은 그대로 유지되며, AI 앱이 변경한 내용을 여기서 더 이상 실행 취소할 수 없습니다.';

  @override
  String assistantsActivityRead(String list) {
    return '읽음: $list';
  }

  @override
  String get assistantsActivityReviewSummary => '검토 요약';

  @override
  String assistantsActivitySearch(String query) {
    return '“$query” 검색';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '검색 $count회',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '프로젝트 $count개',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return '“$title” 수집';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 수집',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return '“$title” 변경';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 변경',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return '프로젝트 “$title” 추가';
  }

  @override
  String assistantsActivityWanted(String title) {
    return '“$title” 변경 요청';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '변경 $count개 요청',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return '프로젝트 “$title” 추가 요청';
  }

  @override
  String get assistantsActivityDeclined => '거절함';

  @override
  String get assistantsActivityTimedOut => '제시간에 응답이 없어 변경 없음';

  @override
  String get assistantsActivityWithdrawn => '응답 전에 철회되어 변경 없음';

  @override
  String get assistantsActivityNotApplied => '적용할 수 없었음';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return '$total개 중 $applied개 적용';
  }

  @override
  String get assistantsActivityUndone => '실행 취소됨';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '일부 실행 취소됨: 그 뒤 편집한 $count개는 그대로 둠',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count회',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return '실행 취소: $what';
  }

  @override
  String get assistantsActivityCantUndo => '더 이상 실행 취소할 수 없습니다.';

  @override
  String get projectsFindHint => '프로젝트 찾기';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '다음 $count개',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => '최근';

  @override
  String projectPickerCreateNamed(String name) {
    return '\'$name\' 프로젝트 만들기';
  }

  @override
  String get projectPickerNotActive => '진행 중이 아님';

  @override
  String get projectPickerNotActiveHint => '항목을 옮기려면 프로젝트를 진행 중으로 바꾸세요.';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 더, $start~$end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => '캘린더에서 열기';

  @override
  String dayLineNotDone(String time) {
    return '$time · 미완료';
  }

  @override
  String get doDueGroupTitle => '마감';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 지연',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 지남',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return '$date부터 놓침';
  }

  @override
  String get dueSinceYesterday => '어제부터';

  @override
  String dueSinceTime(String time) {
    return '$time부터';
  }

  @override
  String get doPinnedNow => '지금';

  @override
  String doPinnedNowUntil(String time) {
    return '지금, $time까지';
  }

  @override
  String doPinnedNextIn(String duration) {
    return '$duration 후';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '행동 $count개',
      zero: '행동 없음',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '마감 $count개',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => '자동으로 업데이트 확인';

  @override
  String get updatesAutomaticSubtitle =>
      '하루에 한 번 Trayzero가 trayzero.app에 최신 버전을 확인합니다. 사용자나 목록에 관한 정보는 전송되지 않습니다.';

  @override
  String get updatesCheckNow => '업데이트 확인';

  @override
  String get updatesChecking => '확인 중…';

  @override
  String get updatesUpToDate => '최신 버전입니다';

  @override
  String get updatesCheckFailed => '업데이트를 확인하지 못했습니다. 나중에 다시 시도하세요.';

  @override
  String updateAvailableTitle(String version) {
    return 'Trayzero $version 사용 가능';
  }

  @override
  String get updateAvailableBody => '새 버전을 다운로드한 다음 열어서 설치하세요.';

  @override
  String get updateCriticalBody => '이 업데이트는 중요한 문제를 해결합니다. 곧 설치해 주세요.';

  @override
  String get updateDownload => '다운로드';

  @override
  String get updateSkipVersion => '이 버전 건너뛰기';

  @override
  String get updateLater => '나중에';

  @override
  String get updateReleaseNotes => '릴리스 노트';

  @override
  String get filterContextAll => '전체';

  @override
  String get filterClearContext => '컨텍스트 필터 해제';

  @override
  String get filterArea => '영역';

  @override
  String get filterAreaAll => '전체';

  @override
  String filterShownOfTotal(int shown, int total) {
    return '$total개 중 $shown개 표시';
  }

  @override
  String get filterAddedBy => '추가한 사람';

  @override
  String filterAddedByValue(String who) {
    return '추가한 사람: $who';
  }

  @override
  String get filterAddedByAnyone => '모두';

  @override
  String get filterAddedByMe => '나';

  @override
  String get filterAddedByAssistants => '어시스턴트';

  @override
  String get filterShowAll => '모두 보기';

  @override
  String get filterNothingAddedByYou => '직접 추가한 항목이 없어요';

  @override
  String get inboxSelectThese => '이 항목들 선택';

  @override
  String engageUpcomingStarts(String date) {
    return '$date 시작';
  }

  @override
  String get itemRowNoEstimate => '예상 시간 없음';

  @override
  String get projectsSortTooltip => '프로젝트 정렬';

  @override
  String projectsSortButton(String order) {
    return '정렬: $order';
  }

  @override
  String get projectsSortName => '이름';

  @override
  String get projectsSortRecent => '최근 변경';

  @override
  String get checklistTitle => '체크리스트';

  @override
  String checklistProgress(int done, int total) {
    return '$total개 중 $done개';
  }

  @override
  String get checklistAdd => '체크리스트 추가';

  @override
  String get checklistAddItem => '항목 추가';

  @override
  String get checklistNewItem => '새 항목';

  @override
  String get checklistRemoveItem => '항목 제거';

  @override
  String get checklistItemRemoved => '항목을 제거했습니다.';

  @override
  String get checklistUntickAll => '모두 선택 해제';

  @override
  String get checklistDelete => '체크리스트 삭제';

  @override
  String get checklistDeleted => '체크리스트를 삭제했습니다.';

  @override
  String get checklistTurnIntoProject => '프로젝트로 전환';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '액션 $count개가 있는 프로젝트로 전환했습니다.',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count줄을 체크리스트로 전환',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone => '메모에서 체크리스트로 옮겼습니다.';

  @override
  String get checklistAllTicked => '모두 체크했습니다.';

  @override
  String get checklistShow => '체크리스트 표시';

  @override
  String get checklistHide => '체크리스트 숨기기';
}
