// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get assistantsPlanPhase => 'Активный этап';

  @override
  String get assistantsPlanLeaving => 'Исчезнут из следующих действий';

  @override
  String get assistantsPlanEntering => 'Появятся в следующих действиях';

  @override
  String get assistantsPlanEnd => 'конец';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get add => 'Добавить';

  @override
  String get ok => 'ОК';

  @override
  String get next => 'Далее';

  @override
  String get back => 'Назад';

  @override
  String get skip => 'Пропустить';

  @override
  String get done => 'Готово';

  @override
  String get undo => 'Отменить';

  @override
  String get retry => 'Повторить';

  @override
  String get settings => 'Настройки';

  @override
  String get enable => 'Включить';

  @override
  String get none => 'Нет';

  @override
  String get notSet => 'Не задано';

  @override
  String get search => 'Поиск';

  @override
  String get select => 'Выбрать';

  @override
  String get selectItemsHint => 'Нажмите на элементы, которые нужно изменить';

  @override
  String get selectAll => 'Все';

  @override
  String get selectNone => 'Ничего';

  @override
  String get inbox => 'Входящие';

  @override
  String get projects => 'Проекты';

  @override
  String get review => 'Обзор';

  @override
  String get more => 'Ещё';

  @override
  String get navInbox => 'Входящие';

  @override
  String get navDo => 'Выполнить';

  @override
  String get navProjects => 'Проекты';

  @override
  String get navReview => 'Обзор';

  @override
  String get navMore => 'Ещё';

  @override
  String get capture => 'Сбор';

  @override
  String get clarify => 'Прояснение';

  @override
  String get organize => 'Организация';

  @override
  String get reflect => 'Обзор';

  @override
  String get engage => 'Выполнение';

  @override
  String get nextAction => 'Следующее действие';

  @override
  String get waitingFor => 'В ожидании';

  @override
  String get someday => 'Когда-нибудь';

  @override
  String get somedayMaybe => 'Когда-нибудь / Может быть';

  @override
  String get reference => 'Справочные материалы';

  @override
  String get calendar => 'Календарь';

  @override
  String get project => 'Проект';

  @override
  String get completed => 'Завершено';

  @override
  String get scheduled => 'Запланировано';

  @override
  String get needsClarifying => 'Требует прояснения';

  @override
  String get howGtdWorks => 'Как работает GTD';

  @override
  String get whatIsGtd => 'Что такое GTD?';

  @override
  String get onboardingPage1Title => 'Выгрузите из головы';

  @override
  String get onboardingPage1Body =>
      'Всё, что занимает ваше внимание — задача, идея, тревога — попадает во Входящие. Цель в том, чтобы освободить голову, а не сразу всё раскладывать.';

  @override
  String get onboardingPage2Title => 'Проясняйте по одному пункту за раз';

  @override
  String get onboardingPage2Body =>
      'Процесс проводит каждый собранный пункт через дерево решений GTD: требует ли он действия? Займёт меньше двух минут? Делегировать? Проект? Следующее действие?';

  @override
  String get onboardingPage3Title => 'Выполняйте, когда есть время';

  @override
  String get onboardingPage3Body =>
      'Вкладка «Выполнить» фильтрует следующие действия по контексту, энергии и доступному времени, чтобы вы всегда знали, чем можно заняться прямо сейчас.';

  @override
  String get onboardingPage4Title => 'Обзор ради доверия к системе';

  @override
  String get onboardingPage4Body =>
      'Еженедельный обзор поддерживает систему в порядке. Раз в неделю пройдитесь по всем спискам, очистите входящие и загляните вперёд.';

  @override
  String get onboardingSeedTitle => 'Вы готовы';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return 'Стандартные контексты (@телефон, @компьютер, @поручения, @дом, @офис, @где угодно, @ожидание) уже созданы для вас. Вы можете изменить их в разделе $more → $contexts.';
  }

  @override
  String get onboardingSeedSampleLabel => 'Создать пример проекта';

  @override
  String get onboardingSeedSampleSubtitle =>
      'Добавляет стартовый проект и несколько пунктов, чтобы приложение не было пустым.';

  @override
  String get projectSectionActive => 'Активные';

  @override
  String get projectSectionUnfiled => 'Без сферы';

  @override
  String get projectSectionOnHold => 'Приостановленные';

  @override
  String get projectSectionDropped => 'Отменённые';

  @override
  String get sampleProjectTitle => 'Получите максимум от GTD';

  @override
  String get sampleProjectOutcome =>
      'Ежедневно очищать входящие до нуля и проводить еженедельный обзор каждую пятницу.';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return 'Прочитать «$guide» в разделе «$more»';
  }

  @override
  String get sampleItemEmptyEmail =>
      'Переносить сюда всё из моей электронной почты';

  @override
  String get sampleItemScheduleReview =>
      'Запланировать повторяющийся еженедельный обзор по пятницам';

  @override
  String get seedContextPhone => '@телефон';

  @override
  String get seedContextComputer => '@компьютер';

  @override
  String get seedContextErrands => '@поручения';

  @override
  String get seedContextHome => '@дом';

  @override
  String get seedContextOffice => '@офис';

  @override
  String get seedContextAnywhere => '@где угодно';

  @override
  String get seedContextWaiting => '@ожидание';

  @override
  String get onboardingFinish => 'Поехали';

  @override
  String get inboxEmptyTitle => 'Входящие пусты';

  @override
  String get inboxEmptyMessage =>
      'Прояснять нечего. Нажмите «Сбор», чтобы выгрузить всё, что занимает ваше внимание — обработаете позже.';

  @override
  String get inboxEmptyMessageDesktop =>
      'Прояснять нечего. Нажмите «Сбор», чтобы выгрузить всё, что занимает ваше внимание — обработаете позже.';

  @override
  String get inboxEmptyAction => 'Собрать что-нибудь';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пунктов для прояснения',
      many: '$count пунктов для прояснения',
      few: '$count пункта для прояснения',
      one: '$count пункт для прояснения',
      zero: 'Нет пунктов для прояснения',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => 'Изменить все подробности';

  @override
  String get processInbox => 'Обработать входящие';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count пунктов?',
      many: 'Удалить $count пунктов?',
      few: 'Удалить $count пункта?',
      one: 'Удалить $count пункт?',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody =>
      'Они и их вложения будут удалены безвозвратно. Это действие нельзя отменить.';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count пунктов.',
      many: 'Удалено $count пунктов.',
      few: 'Удалено $count пункта.',
      one: 'Удалён $count пункт.',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Завершено $count пунктов.',
      many: 'Завершено $count пунктов.',
      few: 'Завершено $count пункта.',
      one: 'Завершён $count пункт.',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пунктов добавлено в проект.',
      many: '$count пунктов добавлено в проект.',
      few: '$count пункта добавлено в проект.',
      one: '$count пункт добавлен в проект.',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count пунктов привязаны к проекту и остаются во входящих до прояснения.',
      many:
          '$count пунктов привязаны к проекту и остаются во входящих до прояснения.',
      few:
          '$count пункта привязаны к проекту и остаются во входящих до прояснения.',
      one:
          '$count пункт привязан к проекту и остаётся во входящих до прояснения.',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пунктов перемещено в $destination.',
      many: '$count пунктов перемещено в $destination.',
      few: '$count пункта перемещено в $destination.',
      one: '$count пункт перемещён в $destination.',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return 'Выбрано: $count';
  }

  @override
  String captureShowProjects(int count) {
    return 'Показать все проекты ($count)';
  }

  @override
  String get captureTitle => 'Выгрузка мыслей';

  @override
  String get captureHint => 'О чём вы думаете?';

  @override
  String get captureToInbox => 'Собрать во входящие';

  @override
  String get captureNotesHint => 'Заметки (необязательно)';

  @override
  String get captureEmptyError => 'Введите что-нибудь для сбора';

  @override
  String get captureSubmit => 'Во входящие';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавить $count элемента во входящие',
      many: 'Добавить $count элементов во входящие',
      few: 'Добавить $count элемента во входящие',
      one: 'Добавить $count элемент во входящие',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента, по одному на строку',
      many: '$count элементов, по одному на строку',
      few: '$count элемента, по одному на строку',
      one: '$count элемент, по одному на строку',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => 'Оставить одним';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Разделить по запятым на $count элемента?',
      many: 'Разделить по запятым на $count элементов?',
      few: 'Разделить по запятым на $count элемента?',
      one: 'Разделить по запятым на $count элемент?',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => 'Разделить';

  @override
  String get captureNotesEachItem =>
      'Заметки будут добавлены к каждому элементу';

  @override
  String get dictate => 'Диктовать';

  @override
  String get stopDictation => 'Остановить диктовку';

  @override
  String get dictationUnavailable =>
      'Голосовой ввод недоступен. Вы можете ввести текст вручную.';

  @override
  String get processTitle => 'Обработать входящие';

  @override
  String get processCompleteTitle => 'Входящие пусты!';

  @override
  String get processCompleteNoItems => 'Прояснять нечего.';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return 'Вы разложили $filed, выполнили $doneNow менее чем за 2 минуты и удалили $trashed. Отличная работа.';
  }

  @override
  String processStepCounter(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String processItemsRemaining(int count) {
    return 'Осталось $count';
  }

  @override
  String get previousStepTooltip => 'Предыдущий шаг';

  @override
  String get skipItemTooltip => 'Пропустить';

  @override
  String get actionableQuestion => 'Требует ли это действий?';

  @override
  String get actionableYes => 'Да — требует действий';

  @override
  String get thirdTab => 'Третья вкладка';

  @override
  String get referenceInReview =>
      'Справочные материалы доступны в разделе «Обзор».';

  @override
  String get projectsInMore => 'Проекты доступны в разделе «Ещё».';

  @override
  String get referenceRename => 'Переименовать раздел';

  @override
  String get referenceRemove => 'Удалить раздел';

  @override
  String referenceRemoveTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String referenceRemoveBody(int count) {
    return 'Вернутся в список без раздела: $count.';
  }

  @override
  String get referenceNameTaken => 'Раздел с таким названием уже существует.';

  @override
  String get referenceFindSection => 'Найти раздел';

  @override
  String get referenceSearchHint => 'Поиск по разделам, записям и заметкам';

  @override
  String referenceCreateNamed(String name) {
    return 'Создать «$name»';
  }

  @override
  String get referenceNewSectionAction => 'Новый раздел…';

  @override
  String get actionableReference => 'Нет — оставить как справочный материал';

  @override
  String get actionableSomeday => 'Нет — когда-нибудь / может быть';

  @override
  String get actionableTrash => 'Удалить';

  @override
  String get twoMinQuestion => 'Займёт меньше 2 минут?';

  @override
  String get twoMinYes => 'Да — сделаю сейчас';

  @override
  String get delegateQuestion => 'Может ли это сделать кто-то другой?';

  @override
  String get waitingOnPromptTitle => 'Кого вы ждёте?';

  @override
  String get waitingOnPromptHint => 'Человек или система';

  @override
  String get recurrencePrompt => 'Повторять?';

  @override
  String get recurrenceOff => 'Не повторяется';

  @override
  String get capturedLabel => 'СОБРАНО';

  @override
  String get processEditCaptured => 'Изменить заголовок и заметки';

  @override
  String get clarifyNotActionable => 'Не требует действия';

  @override
  String get clarifyActionableLadder =>
      'Требует действия: первый вопрос, на который вы ответите «да»';

  @override
  String get clarifyMultiStepQuestion => 'Нужно больше одного шага?';

  @override
  String get clarifyDayQuestion => 'Это привязано к конкретному дню?';

  @override
  String get clarifyDoItNow => 'Сделать сейчас';

  @override
  String get clarifyKeepAsReference => 'Оставить как справочный материал';

  @override
  String get clarifyFileWaiting => 'Переместить в «В ожидании»';

  @override
  String clarifyCapturedOn(String date) {
    return 'Собрано: $date';
  }

  @override
  String get clarifyMoveHint => 'Перейти к другому пункту';

  @override
  String get listKeysMoveHint => 'Перейти';

  @override
  String get showKeyHints => 'Показать подсказки клавиш';

  @override
  String get hideKeyHints => 'Скрыть подсказки клавиш';

  @override
  String get keySpace => 'Пробел';

  @override
  String get engageTitle => 'Сделать сейчас';

  @override
  String engageUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count предстоящих действий',
      many: '$count предстоящих действий',
      few: '$count предстоящих действия',
      one: '$count предстоящее действие',
    );
    return '$_temp0';
  }

  @override
  String engageNextAvailable(String date) {
    return 'Ближайшее действие станет доступно $date.';
  }

  @override
  String get engageViewUpcoming => 'Посмотреть предстоящие действия';

  @override
  String get engageUpcomingTitle => 'Предстоящие действия';

  @override
  String get engageEmptyTitle => 'Пока нет следующих действий';

  @override
  String get engageEmptyMessage =>
      'Соберите что-нибудь или обработайте входящие, чтобы наполнить список следующих действий.';

  @override
  String get engageInlineEmpty =>
      'Пока нет следующих действий — соберите или обработайте входящие.';

  @override
  String get engageOpenInbox => 'Открыть входящие';

  @override
  String get engageNoMatchTitle => 'Ничего не найдено';

  @override
  String get hardLandscape => 'Календарь';

  @override
  String get hardLandscapeSubtitle => 'срок сегодня и просроченные';

  @override
  String get filterAllContexts => 'Все контексты';

  @override
  String get filterNoContext => 'Без контекста';

  @override
  String get filterAnyTime => 'Любое время';

  @override
  String get filterUnder5m => '< 5 мин';

  @override
  String get filterUnder15m => '< 15 мин';

  @override
  String get filterUnder30m => '< 30 мин';

  @override
  String get filterUnder1h => '< 1 ч';

  @override
  String get filterAnyEnergy => 'Любая энергия';

  @override
  String get filterTime => 'Время';

  @override
  String get filterTimeAny => 'Любое';

  @override
  String get filterEnergyAny => 'Любая';

  @override
  String get dayLineLabel => 'Календарь на сегодня';

  @override
  String dayLineFitButton(String duration, String title) {
    return '$duration до $title. Показать, что успею';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '$duration до $title';
  }

  @override
  String dayLineFitActive(String duration) {
    return 'Показано, что поместится: $duration';
  }

  @override
  String dayLineNow(String time) {
    return 'Сейчас, $time';
  }

  @override
  String get energyLow => 'Низкая';

  @override
  String get energyMedium => 'Средняя';

  @override
  String get energyHigh => 'Высокая';

  @override
  String get projectsTitle => 'Проекты';

  @override
  String get newProject => 'Новый проект';

  @override
  String get organizeLooseActionsTooltip =>
      'Организовать неприкреплённые действия';

  @override
  String get projectsEmptyTitle => 'Пока нет проектов';

  @override
  String get projectsEmptyMessage =>
      'Проект — это любой результат, требующий более одного действия. Создайте проект, чтобы объединить связанные следующие действия и уверенно двигаться к цели.';

  @override
  String get projectMissingNextAction => 'Следующее действие не задано';

  @override
  String get organizeActionsTitle => 'Организовать действия';

  @override
  String get organizeEmptyTitle => 'Ничего не осталось';

  @override
  String get organizeEmptyMessage =>
      'Каждое следующее действие уже относится к проекту. Новые непривязанные действия появятся здесь для организации.';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Привязать $count к проекту',
      many: 'Привязать $count к проекту',
      few: 'Привязать $count к проекту',
      one: 'Привязать $count к проекту',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => 'Добавить следующее действие';

  @override
  String get addNextActionHint => 'напр. Написать Саре о графике';

  @override
  String projectActionAdded(String title) {
    return 'Добавлено: $title';
  }

  @override
  String get addExistingActions => 'Добавить существующие действия';

  @override
  String get noUnassignedActionsMessage =>
      'Нет непривязанных следующих действий для добавления.';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавить $count',
      many: 'Добавить $count',
      few: 'Добавить $count',
      one: 'Добавить $count',
    );
    return '$_temp0';
  }

  @override
  String get editProject => 'Изменить проект';

  @override
  String get projectName => 'Название проекта';

  @override
  String get projectNameHint => 'напр. Запустить новый сайт';

  @override
  String get projectNameRequired => 'Введите название проекта';

  @override
  String get areaOfFocusOptional => 'Сфера ответственности (необязательно)';

  @override
  String get projectDefaultContext =>
      'Контекст по умолчанию для новых действий';

  @override
  String get unfiledOption => '— Без сферы —';

  @override
  String get dueDate => 'Срок';

  @override
  String get deleteProjectConfirmTitle => 'Удалить проект?';

  @override
  String get deleteProjectWarning =>
      'Привязанные к нему пункты останутся без проекта, но не будут удалены.';

  @override
  String get addActionFab => 'Добавить действие';

  @override
  String get projectOutcomeHint => 'Как выглядит «сделано»?';

  @override
  String get outcomeSection => 'Результат';

  @override
  String get nextActionsSection => 'Следующие действия';

  @override
  String get noNextActionsMessage => 'Пока нет следующих действий.';

  @override
  String get statusTooltip => 'Статус';

  @override
  String get reviewTitle => 'Обзор';

  @override
  String get weeklyReviewCardTitle => 'Еженедельный обзор';

  @override
  String get weeklyReviewCardSubtitle =>
      'Пройдитесь по входящим, спискам и проектам. Ритуал, который поддерживает доверие к системе.';

  @override
  String get calendarEmpty => 'Ничего не привязано к конкретному дню.';

  @override
  String get waitingForEmpty => 'Ничего не делегировано.';

  @override
  String get somedayEmpty => 'Нет пунктов «когда-нибудь / может быть».';

  @override
  String get referenceEmpty => 'Справочных материалов пока нет';

  @override
  String get referenceEmptyMessage =>
      'Прояснение элемента из входящих как справочного сохранит его здесь, при желании в разделе.';

  @override
  String get completedThisWeek => 'Завершено на этой неделе';

  @override
  String get completedThisWeekEmpty =>
      'На этой неделе пока ничего не завершено.';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пунктов',
      many: '$count пунктов',
      few: '$count пункта',
      one: '$count пункт',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => 'Требует пересмотра';

  @override
  String get calendarTodayAndUpcoming => 'Сегодня и далее';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пунктов просрочено',
      many: '$count пунктов просрочено',
      few: '$count пункта просрочено',
      one: '$count пункт просрочен',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => 'Освободите голову';

  @override
  String get reviewStep1Body =>
      'Соберите во входящие всё, что занимает ваше внимание, чтобы системе можно было доверять.';

  @override
  String get reviewStep2Title => 'Обработайте входящие до нуля';

  @override
  String get reviewStep2Body =>
      'Проясните каждый собранный пункт с помощью дерева решений, пока входящие не опустеют.';

  @override
  String get reviewStep3Title => 'Проверьте следующие действия';

  @override
  String get reviewStep3Body =>
      'Пробегитесь по каждому действию. Сделано? Отметьте выполненным. Устарело? Измените или удалите. Всё ещё актуально? Оставьте.';

  @override
  String get reviewStep4Title => 'Проверьте список ожидания';

  @override
  String get reviewStep4Body =>
      'Кто-нибудь вам ответил? Стоит ли напомнить? Обновите или удалите.';

  @override
  String get reviewStep5Title => 'Проверьте каждый проект';

  @override
  String get reviewStep5Body =>
      'Проверьте результат каждого проекта. Добавьте следующее действие для остановившихся проектов, приостановите их или отметьте завершёнными. Ожидание и запланированная работа тоже считаются движением вперёд.';

  @override
  String get reviewStep6Title => 'Оглянитесь назад и вперёд';

  @override
  String get reviewStep6Body =>
      'Нужно ли что-то довести до конца после событий прошлой недели? Есть ли что-то на ближайшие две недели, к чему можно подготовиться уже сейчас?';

  @override
  String get reviewStep7Title => 'Просмотрите «когда-нибудь / может быть»';

  @override
  String get reviewStep7Body =>
      'Стоит ли взяться за что-то из этого сейчас? Превратите это в проекты или следующие действия.';

  @override
  String reviewStepCounter(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String reviewNextStep(String step) {
    return 'Далее: $step';
  }

  @override
  String get finishReview => 'Завершить обзор';

  @override
  String get reviewCompleteSnackbar => 'Еженедельный обзор завершён';

  @override
  String get searchHint => 'Поиск по пунктам, заметкам';

  @override
  String get commandPaletteTitle => 'Поиск и команды';

  @override
  String get commandPaletteHint => 'Поиск пунктов или команда';

  @override
  String get commandPaletteGoTo => 'Перейти';

  @override
  String get commandPaletteActions => 'Действия';

  @override
  String get commandPaletteItems => 'Пункты';

  @override
  String get commandPaletteShowAllInSearch => 'Показать все в поиске';

  @override
  String get commandPaletteStartReview => 'Начать еженедельный обзор';

  @override
  String get commandPaletteSelectedItem => 'Выбранный пункт';

  @override
  String get commandPaletteSetDueDate => 'Указать срок';

  @override
  String get searchMinChars => 'Введите хотя бы два символа';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String searchNoResults(String query) {
    return 'Нет совпадений для «$query»';
  }

  @override
  String get searchNoMatchTitle => 'Ничего не найдено';

  @override
  String get searchNoMatchMessage =>
      'Ни один результат не подходит под текущие фильтры. Расширьте их или сбросьте фильтр.';

  @override
  String get filterAllProjects => 'Все проекты';

  @override
  String get filterCompleted => 'Завершено';

  @override
  String get statusInbox => 'Входящие';

  @override
  String get statusNext => 'Следующее';

  @override
  String get statusWaiting => 'В ожидании';

  @override
  String get statusSomeday => 'Когда-нибудь';

  @override
  String get statusReference => 'Справочные материалы';

  @override
  String get appearanceSection => 'Оформление';

  @override
  String get themeLabel => 'Тема';

  @override
  String get themeFollowSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get hapticFeedback => 'Тактильный отклик';

  @override
  String get homeScreenWidgetsSection => 'Виджеты на экране «Домой»';

  @override
  String get widgetAuto => 'Авто';

  @override
  String get widgetBackground => 'Фон';

  @override
  String get widgetOpacity => 'Непрозрачность фона';

  @override
  String get widgetForeground => 'Текст и значки';

  @override
  String get widgetTransparent => 'Прозрачный';

  @override
  String get widgetSolid => 'Сплошной';

  @override
  String get widgetResetColors => 'Сбросить цвета';

  @override
  String get widgetContrastOverride =>
      'При непрозрачности от 75% цвет текста и значков автоматически подбирается для контраста с фоном.';

  @override
  String get widgetContrastHint =>
      'Выберите светлый или тёмный текст, контрастирующий с обоями.';

  @override
  String get widgetClockLabel => 'Показывать время и дату';

  @override
  String get widgetTextLabel => 'Текст виджетов';

  @override
  String get widgetTextStandard => 'Обычный';

  @override
  String get widgetTextCompact => 'Компактный';

  @override
  String get widgetTextDescription =>
      'В компактном виде помещается больше задач. Виджеты по-прежнему учитывают размер текста на телефоне.';

  @override
  String get languageLabel => 'Язык';

  @override
  String get languageFollowSystem => 'Системный язык';

  @override
  String get firstWeekdayLabel => 'Первый день недели';

  @override
  String get firstWeekdaySystem => 'Автоматически';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day, по региону устройства';
  }

  @override
  String get contextsLabel => 'Контексты';

  @override
  String get areasOfFocusLabel => 'Сферы ответственности';

  @override
  String get sidebarActiveProjects => 'Активные проекты';

  @override
  String get widenSidebar => 'Расширить боковую панель';

  @override
  String get narrowSidebar => 'Сузить боковую панель';

  @override
  String get sidebarWidth => 'Ширина боковой панели';

  @override
  String get calendarSyncLabel => 'Синхронизация календаря';

  @override
  String get remindersSection => 'Напоминания';

  @override
  String get weeklyReviewNudge => 'Напоминание о еженедельном обзоре';

  @override
  String get weeklyReviewNudgeDescription =>
      'Мягкое напоминание каждую пятницу в 16:00.';

  @override
  String get remindBeforeDue => 'Напоминать до наступления срока';

  @override
  String get remindBeforeDueOff => 'Выкл. · только уведомление в момент срока';

  @override
  String get deferSurfaceLabel => 'Напоминать о пунктах без времени в';

  @override
  String get deferSurfaceDescription =>
      'для дат начала, сроков и пунктов на весь день';

  @override
  String get checkingNotificationStatus => 'Проверка статуса уведомлений…';

  @override
  String exportBackupError(String error) {
    return 'Не удалось экспортировать: $error';
  }

  @override
  String get weeklyBackupReminder =>
      'Еженедельное напоминание о резервной копии';

  @override
  String get weeklyBackupReminderDescription =>
      'Напоминать мне каждое воскресное утро об экспорте и сохранении.';

  @override
  String notificationDueTitle(String title) {
    return 'Срок: $title';
  }

  @override
  String notificationSoonTitle(String title) {
    return 'Скоро: $title';
  }

  @override
  String notificationReadyTitle(String title) {
    return 'Можно начинать: $title';
  }

  @override
  String get notificationReadyBody => 'Отложенный пункт снова доступен.';

  @override
  String get notificationWeeklyReviewTitle => 'Время еженедельного обзора';

  @override
  String get notificationWeeklyReviewBody =>
      'Пройдитесь по входящим, спискам и проектам, чтобы системе можно было доверять.';

  @override
  String get notificationBackupTitle =>
      'Сделайте резервную копию данных Trayzero';

  @override
  String notificationBackupBody(String more, String backup) {
    return 'Откройте $more → $backup, чтобы сохранить копию вне этого устройства.';
  }

  @override
  String get notificationActionSnooze => 'Отложить на 1 день';

  @override
  String get notificationActionSnooze10Minutes => 'Отложить на 10 минут';

  @override
  String get notificationActionSnooze1Hour => 'Отложить на 1 час';

  @override
  String get notificationActionSnoozeTomorrow => 'Отложить до завтра';

  @override
  String get notificationActionDoneShort => 'Готово';

  @override
  String get notificationActionSnooze1HourShort => 'Через 1 ч';

  @override
  String get notificationActionSnoozeTomorrowShort => 'Завтра';

  @override
  String get snoozeRemindsAgain => 'Напомнит снова';

  @override
  String get snoozeCancel => 'Отменить откладывание';

  @override
  String get notificationActionDone => 'Отметить выполненным';

  @override
  String get notificationActionMoveToNextActions =>
      'Перенести в «Следующие действия»';

  @override
  String get notificationActionStartReview => 'Начать обзор';

  @override
  String get notificationActionBackUpNow => 'Создать копию';

  @override
  String get notificationChannelName => 'Напоминания';

  @override
  String get notificationChannelDescription =>
      'Напоминания Trayzero о задачах и обзорах';

  @override
  String get importConfirmTitle => 'Импортировать эту резервную копию?';

  @override
  String importConfirmBody(String sections) {
    return 'Это добавит или обновит $sections.\n\nСуществующие записи с тем же идентификатором будут перезаписаны версией из резервной копии. Это действие нельзя отменить.';
  }

  @override
  String get importButton => 'Импортировать';

  @override
  String get importFromPasteTitle => 'Вставить JSON резервной копии';

  @override
  String get importFromPasteDescription =>
      'Вставьте текст резервной копии вместо этого.';

  @override
  String get pasteBackupHint => 'Вставьте JSON резервной копии…';

  @override
  String get crashReports => 'Отправлять отчёты о сбоях';

  @override
  String get crashReportsDescription =>
      'Анонимные отчёты о сбоях и ошибках через Sentry. Личные данные не собираются. По умолчанию выключено.';

  @override
  String get crashReportsEnabled =>
      'Отчёты о сбоях будут отправлены при следующем запуске';

  @override
  String get crashReportsDisabled => 'Отчёты о сбоях отключены';

  @override
  String get showOnboardingAgain => 'Показать введение снова';

  @override
  String get versionLabel => 'Версия';

  @override
  String get settingsFooter =>
      'Local-first. Ваши данные хранятся на этом устройстве. Вдохновлено методологией Getting Things Done Дэвида Аллена.';

  @override
  String get editTitle => 'Изменить';

  @override
  String get saveError => 'Не удалось сохранить изменения. Попробуйте ещё раз.';

  @override
  String get itemDeletedWhileEditing =>
      'Этот пункт удалён, поэтому последние изменения не сохранены.';

  @override
  String get savedIndicator => 'Сохранено';

  @override
  String get inspectorSaving => 'Сохранение…';

  @override
  String get inspectorNotSaved => 'Не сохранено';

  @override
  String get titleLabel => 'Заголовок';

  @override
  String get titleRequired => 'Введите заголовок';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return 'Нужен заголовок. Если выйти, останется «$title».';
  }

  @override
  String get notesLabel => 'Заметки';

  @override
  String get statusSection => 'Статус';

  @override
  String get contextSection => 'Контекст';

  @override
  String get energySection => 'Энергия';

  @override
  String get timeEstimateSection => 'Оценка времени';

  @override
  String get waitingOnSection => 'В ожидании';

  @override
  String get waitingOnHint => 'Кого или чего вы ждёте?';

  @override
  String get projectSection => 'Проект';

  @override
  String get datesSection => 'Даты';

  @override
  String get dueLabel => 'Срок';

  @override
  String get dueByLabel => 'Срок до';

  @override
  String dueByDate(String date) {
    return 'Срок до $date';
  }

  @override
  String get deadlineBeforeStart => 'Срок не может быть раньше даты начала.';

  @override
  String get deferUntilLabel => 'Отложить до';

  @override
  String get repeatSection => 'Повтор';

  @override
  String get recurrenceNeedsDeferHint =>
      'Добавьте дату «Отложить до» выше, чтобы включить повтор — повторение работает за счёт сдвига этой даты вперёд.';

  @override
  String get recurrenceNeedsDueDateHint =>
      'Добавьте дату срока или «Отложить до» выше, чтобы включить повтор — повторение работает за счёт сдвига этой даты вперёд.';

  @override
  String get recurrenceExplanation =>
      'Когда вы завершите этот пункт, появится следующий экземпляр со сдвинутыми датами.';

  @override
  String get recurrenceNoDateNextActionError =>
      'Пункт повторяется, но у него нет даты «Отложить до», поэтому его завершение не создаст следующего вхождения. Добавьте дату «Отложить до» выше или выключите повтор.';

  @override
  String get recurrenceNoDateError =>
      'Пункт повторяется, но у него нет даты срока или «Отложить до», поэтому его завершение не создаст следующего вхождения. Добавьте дату выше или выключите повтор.';

  @override
  String get attachmentsSection => 'Вложения';

  @override
  String get markComplete => 'Отметить выполненным';

  @override
  String get inspectorMove => 'Переместить…';

  @override
  String get moreDetails => 'Подробнее';

  @override
  String get reopen => 'Открыть снова';

  @override
  String get deleteItemConfirmTitle => 'Удалить пункт?';

  @override
  String get deleteItemConfirmBody => 'Это действие нельзя отменить.';

  @override
  String get completeError => 'Не удалось завершить этот пункт.';

  @override
  String get reopenError => 'Не удалось открыть этот пункт снова.';

  @override
  String get remindersBlockedWarning =>
      'Напоминания заблокированы в системных настройках — уведомления не будут приходить.';

  @override
  String get remindersOffWarning =>
      'Напоминания выключены — уведомления не будут приходить.';

  @override
  String get preciseReminderOffWarning =>
      'Точное время напоминаний выключено — короткие напоминания могут задерживаться.';

  @override
  String get allowExactAlarms => 'Разрешить точные сигналы';

  @override
  String get noContextsAvailable =>
      'Пока нет контекстов — добавьте их в настройках.';

  @override
  String get noActiveProjects => 'Пока нет активных проектов.';

  @override
  String get attachmentPhoto => 'Фото';

  @override
  String get attachmentCamera => 'Камера';

  @override
  String get attachmentVoiceMemo => 'Голосовая заметка';

  @override
  String get attachmentStop => 'Стоп';

  @override
  String get remove => 'Удалить';

  @override
  String get imageViewerClose => 'Закрыть';

  @override
  String imageViewerCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String attachmentPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      many: '$count фото',
      few: '$count фото',
      one: '$count фото',
    );
    return '$_temp0';
  }

  @override
  String attachmentAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count голосовых заметок',
      many: '$count голосовых заметок',
      few: '$count голосовые заметки',
      one: '$count голосовая заметка',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлов',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => 'Сфера ответственности';

  @override
  String get useProjectArea => 'Использовать сферу проекта';

  @override
  String projectAreaName(String name) {
    return '$name (из проекта)';
  }

  @override
  String get filterNoArea => 'Без сферы';

  @override
  String get filterAllAreas => 'Все сферы';

  @override
  String get areasUsage =>
      'Назначайте сферы в сведениях о задачах и проектах. Переключайтесь между ними с помощью фильтра в списке следующих действий.';

  @override
  String get areasTitle => 'Сферы ответственности';

  @override
  String get newArea => 'Новая сфера';

  @override
  String get renameArea => 'Переименовать сферу';

  @override
  String get areasEmptyMessage =>
      'Создайте сферу, например «Дом», «Учёба» или «Личное», чтобы группировать задачи и проекты.';

  @override
  String get areaNameHint => 'напр. Здоровье, Карьера, Семья';

  @override
  String deleteAreaConfirmTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get deleteAreaWarning =>
      'Задачи и проекты сохранятся. Их привязки к этой сфере будут удалены.';

  @override
  String get contextsTitle => 'Контексты';

  @override
  String get newContext => 'Новый контекст';

  @override
  String get editContext => 'Изменить контекст';

  @override
  String get contextsEmptyMessage =>
      'Пока нет контекстов. Контексты помечают действия тем, где или чем их можно выполнить (@телефон, @дом, @поручения).';

  @override
  String get nameLabel => 'Название';

  @override
  String get iconLabel => 'Значок';

  @override
  String get colorLabel => 'Цвет';

  @override
  String deleteContextConfirmTitle(String name) {
    return 'Удалить $name?';
  }

  @override
  String get deleteContextWarning =>
      'Пункты, использующие этот контекст, потеряют его.';

  @override
  String get contextNameTaken => 'Контекст с таким названием уже существует.';

  @override
  String get calendarSyncTitle => 'Синхронизация календаря';

  @override
  String get calendarSyncIntro =>
      'Дублируйте пункты со сроками в системный календарь и переносите события с меткой «#gtd» обратно во входящие Trayzero.';

  @override
  String get enableCalendarSync => 'Включить синхронизацию календаря';

  @override
  String get targetCalendar => 'Целевой календарь';

  @override
  String get calendarAccessDenied =>
      'Доступ к календарю запрещён. Предоставьте его, чтобы выбрать целевой календарь.';

  @override
  String get grantCalendarAccess => 'Предоставить доступ к календарю';

  @override
  String get noCalendarsAvailable =>
      'Пока нет доступных календарей. Если вы только что предоставили доступ, подождите немного и повторите. Также проверьте, что синхронизация календаря включена для вашей учётной записи в системных настройках Календаря/Учётных записей.';

  @override
  String get mirrorOutAction => 'Пункты → календарь';

  @override
  String get importInAction => 'События #gtd → входящие';

  @override
  String mirrorOutSuccess(int written) {
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: 'Продублировано $written пунктов',
      many: 'Продублировано $written пунктов',
      few: 'Продублировано $written пункта',
      one: 'Продублирован $written пункт',
    );
    return '$_temp0';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return 'Продублировано пунктов: $written, удалено устаревших: $removed';
  }

  @override
  String importInSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count событий календаря',
      many: 'Импортировано $count событий календаря',
      few: 'Импортировано $count события календаря',
      one: 'Импортировано $count событие календаря',
    );
    return '$_temp0';
  }

  @override
  String get mirroringProgress => 'Дублирование…';

  @override
  String get importingProgress => 'Импорт…';

  @override
  String get calendarSyncTip =>
      'Совет: напишите «#gtd» в любом месте названия события календаря, и оно появится во входящих Trayzero при следующей синхронизации.';

  @override
  String get gtdDiagramTitle => 'Как работает GTD';

  @override
  String get gtdDiagramSubtitle =>
      'Пять шагов, чтобы вынести все незакрытые дела из головы в систему, которой вы доверяете. Нажмите на выделенный список, чтобы перейти к нему.';

  @override
  String get gtdDiagramSubtitleDesktop =>
      'Пять шагов, чтобы вынести все незакрытые дела из головы в систему, которой вы доверяете. Щёлкните выделенный список, чтобы перейти к нему.';

  @override
  String get gtdAttribution => 'Метод Дэвида Аллена · gettingthingsdone.com';

  @override
  String get youAreHere => 'Вы здесь';

  @override
  String get gtdStage1Body =>
      'Бросайте всё, что занимает ваше внимание, во Входящие — задачи, идеи, тревоги. Без фильтрации и сортировки.';

  @override
  String get captureHomeScreenTitle => 'Запись с экрана «Домой»';

  @override
  String get captureAndroidWidgetHelp =>
      'Добавьте виджет «Входящие», чтобы записать мысль и вернуться на экран «Домой». Чтобы видеть и названия записей, выберите «Список входящих» в галерее виджетов.';

  @override
  String get captureWidgetManual =>
      'Нажмите и удерживайте экран «Домой» и выберите «Виджеты» → Trayzero → «Входящие» Trayzero.';

  @override
  String get captureAddWidget => 'Добавить виджет «Входящие»';

  @override
  String get captureIosWidgetHelp =>
      'Нажмите и удерживайте экран «Домой», выберите «Изменить» → «Добавить виджет», найдите Trayzero и выберите виджет «Входящие». Чтобы видеть и названия записей, выберите «Список входящих» в галерее виджетов.';

  @override
  String get capturePinShortcutHelp =>
      'Для быстрого доступа создайте команду с действием Trayzero «Добавить во „Входящие“». Для поля «Текст» выберите «Спрашивать каждый раз», затем выберите в меню команды «На экран „Домой“».';

  @override
  String get captureShortcutsHelp =>
      'В приложении «Команды» найдите Trayzero и запустите «Добавить во „Входящие“», чтобы сохранить текст без открытия Trayzero.';

  @override
  String get captureOpenShortcuts => 'Открыть «Команды»';

  @override
  String get gtdStage2Body =>
      'Берите по одному пункту за раз и решайте, что это. Процесс проводит каждый пункт через это дерево решений:';

  @override
  String get gtdStage3Body =>
      'Результат попадает в нужный список, так что ничего больше не живёт у вас в голове.';

  @override
  String get gtdStage3Footnote =>
      'В ожидании / Календарь / Когда-нибудь / Справочные материалы находятся в разделе «Обзор».';

  @override
  String get gtdStage4Body =>
      'Регулярно просматривайте свои списки — особенно во время еженедельного обзора — чтобы системе можно было доверять.';

  @override
  String get gtdStage5Body =>
      'Просто делайте работу — выбирайте действия по контексту, времени, энергии и приоритету с ясной головой.';

  @override
  String get decisionNotActionableQ => 'Не требует действия?';

  @override
  String get decisionNotActionableA =>
      'Удалить, «Когда-нибудь/Может быть» или в справочные материалы';

  @override
  String get decisionTwoMinQ => 'Займёт меньше 2 минут?';

  @override
  String get decisionTwoMinA => 'Сделайте прямо сейчас';

  @override
  String get decisionDelegateQ => 'Должен сделать кто-то другой?';

  @override
  String get decisionDelegateA => 'Делегировать → В ожидании';

  @override
  String get decisionMultiStepQ => 'Нужно больше одного шага?';

  @override
  String get decisionMultiStepA => 'Сделать это проектом';

  @override
  String get decisionOtherwiseQ => 'Иначе';

  @override
  String get decisionOtherwiseA =>
      'Определите самое ближайшее следующее действие';

  @override
  String get supportTitle => 'Поддержать Trayzero';

  @override
  String get supportIntro =>
      'Trayzero бесплатен, и все функции разблокированы. Если он вам помогает, вы можете внести вклад — это сохраняет приложение независимым и без рекламы.';

  @override
  String get supportUnavailable => 'Варианты поддержки сейчас недоступны.';

  @override
  String get supportTipHeader => 'Оставить чаевые';

  @override
  String get supportTipSmall => 'Небольшие чаевые';

  @override
  String get supportTipLarge => 'Крупные чаевые';

  @override
  String get supportSupporterYearly => 'Покровитель — ежегодно';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / год · выгоднее всего · поддерживает разработку';
  }

  @override
  String get supportSupporterMonthly => 'Покровитель — ежемесячно';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / месяц · отмена в любой момент';
  }

  @override
  String supportOpeningStore(String store) {
    return 'Открываем $store…';
  }

  @override
  String get supportRestoring => 'Восстанавливаем покупки…';

  @override
  String get supportRestore => 'Восстановить покупки';

  @override
  String get supportRestoreSubtitle =>
      'Уже покровитель? Восстановите на этом устройстве.';

  @override
  String get supportAutoRenewNote =>
      'Подписки продлеваются автоматически, пока вы не отмените их в настройках.';

  @override
  String get legalPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get legalTermsOfUse => 'Условия использования';

  @override
  String get supportThanksTip => 'Огромное спасибо! 💙';

  @override
  String get supportThanksSupporter => 'Теперь вы покровитель — спасибо! 💙';

  @override
  String get supportRestored => 'Покупки восстановлены. С возвращением! 💙';

  @override
  String get supportRestoreNone => 'Прежних покупок не найдено.';

  @override
  String get supportBadgeYearly => 'Покровитель · ежегодно';

  @override
  String get supportBadgeMonthly => 'Покровитель · ежемесячно';

  @override
  String get supportBadgeGeneric => 'Покровитель';

  @override
  String get supportBadgeSubtitle =>
      'Спасибо, что помогаете Trayzero оставаться независимым.';

  @override
  String get calendarLookupFailed =>
      'Не удалось загрузить календари. Проверьте синхронизацию аккаунта в приложении календаря и повторите попытку.';

  @override
  String get calendarPermissionHelp =>
      'Если запрос разрешения не появляется, разрешите доступ к календарю в настройках приложения и вернитесь сюда.';

  @override
  String get calendarOpenSettings => 'Открыть настройки приложения';

  @override
  String get calendarSettingsFailed =>
      'Откройте настройки устройства и разрешите Trayzero доступ к календарю.';

  @override
  String get calendarSelectionUnavailable =>
      'Ранее выбранный календарь больше недоступен. Выберите другой календарь.';

  @override
  String get dockIconAmber => 'Янтарный';

  @override
  String get dockIconSystem => 'Система';

  @override
  String get dockIcon => 'Значок в Dock';

  @override
  String get dockIconDescription =>
      'Выберите значок в Dock для запущенного Trayzero. Выбор сохранится на этом Mac после обновления.';

  @override
  String get finderIcon => 'Использовать значок в Finder и поиске';

  @override
  String get finderIconInstructions =>
      'Скопируйте значок и откройте Finder. Выделите Trayzero, нажмите ⌘I, щёлкните маленький значок слева вверху и нажмите ⌘V. После обновления может потребоваться повторить эти действия.';

  @override
  String get finderIconCopyFailed =>
      'Не удалось скопировать значок. Повторите попытку.';

  @override
  String get copyIconAndOpenFinder => 'Скопировать значок и открыть Finder';

  @override
  String get appIcon => 'Значок приложения';

  @override
  String get appIconAndroidDescription =>
      'Выберите значок главного экрана независимо от цвета приложения. Лаунчер может обновить его с задержкой или применить свой оттенок.';

  @override
  String get appIconDescription =>
      'Выберите значок независимо от цвета приложения. Устройство может применить свой оттенок. iOS показывает уведомление при смене значка.';

  @override
  String get appIconChangeFailed =>
      'Не удалось изменить значок. Повторите попытку, пока Trayzero открыт.';

  @override
  String get textSizeLabel => 'Размер текста';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return 'Увеличивает или уменьшает текст и значки на этом компьютере. Можно также нажать $bigger и $smaller.';
  }

  @override
  String get textSizeBigger => 'Крупнее текст';

  @override
  String get textSizeSmaller => 'Мельче текст';

  @override
  String get textSizeDefault => 'Стандартный размер текста';

  @override
  String get textSizeReset => 'Сбросить';

  @override
  String get textSizeSearchTerms =>
      'масштаб, зум, zoom, увеличить, уменьшить, шрифт';

  @override
  String get appColor => 'Цвет приложения';

  @override
  String get appColorDescription =>
      'Работает в светлом и тёмном режимах. Цвета списков GTD сохраняют своё значение.';

  @override
  String get paletteAmber => 'Янтарный Trayzero — По умолчанию';

  @override
  String get paletteBlue => 'Синий';

  @override
  String get paletteCyan => 'Циан';

  @override
  String get paletteTeal => 'Бирюзовый';

  @override
  String get paletteGreen => 'Зелёный';

  @override
  String get paletteViolet => 'Фиолетовый';

  @override
  String get paletteRose => 'Розовый';

  @override
  String get appIconNotificationNote =>
      'При планировании напоминаний уведомления Android используют цвет выбранного значка приложения. Существующие уведомления обновляются при повторном планировании. Некоторые устройства могут показывать исходный значок приложения.';

  @override
  String get appearanceSaveFailed =>
      'Не удалось сохранить оформление. Восстановлена предыдущая настройка.';

  @override
  String mirrorOutPendingCleanup(int count) {
    return 'Осталось удалить событий календаря: $count. Повторите синхронизацию.';
  }

  @override
  String get weeklyReviewResume => 'Продолжить еженедельный обзор';

  @override
  String get weeklyReviewStartOver => 'Начать заново';

  @override
  String get weeklyReviewStartOverTitle => 'Начать еженедельный обзор заново?';

  @override
  String get weeklyReviewStartOverBody =>
      'Ваш прогресс в этом обзоре будет сброшен, и вы начнёте с первого шага. Изменения, уже внесённые в пункты и проекты, сохранятся.';

  @override
  String get weeklyReviewProgressSaved =>
      'При выходе ваш прогресс сохраняется.';

  @override
  String get weeklyReviewSaveError =>
      'Не удалось сохранить прогресс. Попробуйте ещё раз.';

  @override
  String get weeklyReviewActionError =>
      'Не удалось сохранить изменение. Попробуйте ещё раз.';

  @override
  String get weeklyReviewListEmpty => 'Здесь нечего проверять.';

  @override
  String get weeklyReviewProjectAwaiting =>
      'Ожидаемые или запланированные действия продвигают проект.';

  @override
  String get weeklyReviewProjectMoving => 'Следующее действие определено';

  @override
  String get weeklyReviewOpenProject => 'Открыть проект';

  @override
  String get processTwoMinNo => 'Нет — продолжить уточнение';

  @override
  String get twoMinRule =>
      'Правило двух минут: если выполнить проще, чем записать, сделайте это сразу.';

  @override
  String get delegateYes => 'Да — делегировать и ждать ответа';

  @override
  String get delegateNo => 'Нет — это моя задача';

  @override
  String get singleStepQuestion => 'Это одно конкретное действие?';

  @override
  String get singleStepYes => 'Да — одно следующее действие';

  @override
  String get singleStepProject => 'Нет — это проект';

  @override
  String get processCreateAndSetUpProject => 'Создать и настроить проект';

  @override
  String get processCreateProjectAndContinue => 'Создать и продолжить';

  @override
  String get processBackToInbox => 'Вернуться к обработке входящих';

  @override
  String get projectOriginalCapture => 'Исходная запись';

  @override
  String get projectRule =>
      'Проект — это результат, для которого нужно больше одного действия и который можно получить в течение года.';

  @override
  String get deferQuestion => 'Когда можно это сделать?';

  @override
  String get deferAsap => 'Доступно сейчас';

  @override
  String get deferCalendar => 'В определённый день или время';

  @override
  String get deferChooseDate => 'Отложить до даты';

  @override
  String get processDetailsTitle => 'Добавить детали';

  @override
  String get processFileNextAction => 'Сохранить как следующее действие';

  @override
  String get processFileCalendar => 'Сохранить в календаре';

  @override
  String minutesShort(int minutes) {
    return '$minutes мин';
  }

  @override
  String minutesCompact(int minutes) {
    return '$minutes мин';
  }

  @override
  String deferredUntilSummary(String date) {
    return 'Отложено до $date';
  }

  @override
  String get recurrenceDaily => 'Ежедневно';

  @override
  String get recurrenceWeekly => 'Еженедельно';

  @override
  String get recurrenceMonthly => 'Ежемесячно';

  @override
  String get recurrenceYearly => 'Ежегодно';

  @override
  String get createProject => 'Создать';

  @override
  String get projectPickerTitle => 'Переместить в проект';

  @override
  String get projectMoved => 'Перемещено в проект.';

  @override
  String get projectDetached => 'Убрано из проекта.';

  @override
  String get noProject => 'Без проекта';

  @override
  String repeatNumberRangeError(int minimum) {
    return 'Введите число от $minimum до 999.';
  }

  @override
  String get decreaseRepeatInterval => 'Уменьшить интервал повторения';

  @override
  String get increaseRepeatInterval => 'Увеличить интервал повторения';

  @override
  String get decreaseRepeatCount => 'Уменьшить число повторений';

  @override
  String get increaseRepeatCount => 'Увеличить число повторений';

  @override
  String get repeatOn => 'Повторять по';

  @override
  String get repeatMonthlyOn => 'В';

  @override
  String get repeatDayOfMonth => 'День месяца';

  @override
  String repeatOnDayNumber(int day) {
    return '$day-го числа';
  }

  @override
  String get repeatLastDay => 'Последний день';

  @override
  String repeatDatesPreview(String dates) {
    return 'Даты: $dates';
  }

  @override
  String get repeatDayOfWeek => 'День недели';

  @override
  String get repeatFirst => 'Первое';

  @override
  String get repeatSecond => 'Второе';

  @override
  String get repeatThird => 'Третье';

  @override
  String get repeatFourth => 'Четвёртое';

  @override
  String get repeatFifth => 'Пятое';

  @override
  String get repeatLast => 'Последнее';

  @override
  String get repeatEnds => 'Завершение';

  @override
  String get repeatNever => 'Никогда';

  @override
  String get repeatOnDate => 'В указанную дату';

  @override
  String get repeatAfterCount => 'После заданного числа повторений';

  @override
  String get weekdayListSeparator => ', ';

  @override
  String get dueToday => 'Срок сегодня';

  @override
  String get reschedule => 'Перенести';

  @override
  String get complete => 'Завершить';

  @override
  String get drop => 'Отказаться';

  @override
  String get trash => 'Корзина';

  @override
  String itemEnergyLabel(String energy) {
    return 'Энергия: $energy';
  }

  @override
  String waitingOnPerson(String person) {
    return 'Ожидание: $person';
  }

  @override
  String dueOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Просрочено · $days дней',
      few: 'Просрочено · $days дня',
      one: 'Просрочено · $days день',
    );
    return '$_temp0';
  }

  @override
  String dueTodayAt(String time) {
    return 'Срок сегодня, $time';
  }

  @override
  String get itemRowToday => 'Сегодня';

  @override
  String get itemRowTomorrow => 'Завтра';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day, весь день';
  }

  @override
  String get itemRowOpenProject => 'Открыть проект';

  @override
  String selectItem(String title) {
    return 'Выбрать $title';
  }

  @override
  String markItemDone(String title) {
    return 'Отметить «$title» как выполненное';
  }

  @override
  String repeatLastOnDate(String date) {
    return 'Последний раз: $date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'После $count повторений',
      one: 'После $count повторения',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · до $date';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$pattern · $count повторений',
      few: '$pattern · $count повторения',
      one: '$pattern · $count повторение',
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
      'first': '1-е',
      'second': '2-е',
      'third': '3-е',
      'fourth': '4-е',
      'fifth': '5-е',
      'other': 'последнее',
    });
    return '$cadence: $weekday ($_temp0 повторение)';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadence: последний день';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Раз в $count дней',
      few: 'Раз в $count дня',
      one: 'Раз в $count день',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Раз в $count недель',
      few: 'Раз в $count недели',
      one: 'Раз в $count неделю',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Раз в $count месяцев',
      few: 'Раз в $count месяца',
      one: 'Раз в $count месяц',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Раз в $count лет',
      few: 'Раз в $count года',
      one: 'Раз в $count год',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => 'Добавить и продолжить';

  @override
  String captureAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Во входящие добавлено $count элементов',
      few: 'Во входящие добавлено $count элемента',
      one: 'Во входящие добавлен $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get folderBackupChoose => 'Выбрать папку резервных копий';

  @override
  String get folderBackupSaving => 'Создание копии…';

  @override
  String get folderBackupOff => 'Автоматическое копирование выключено.';

  @override
  String get folderBackupNever => 'Успешных резервных копий пока нет.';

  @override
  String folderBackupLastSuccess(String date) {
    return 'Последняя копия: $date';
  }

  @override
  String get folderBackupFailed =>
      'Не удалось создать копию. Проверьте доступ к папке и свободное место и повторите попытку.';

  @override
  String get folderBackupHistoryWarning =>
      'Копия сохранена, но удалить старые копии не удалось.';

  @override
  String get folderBackupNow => 'Создать копию';

  @override
  String get doViewToday => 'Сегодня';

  @override
  String get doViewNextActions => 'Следующие действия';

  @override
  String get todayPlanCardTitle => 'Спланируйте день';

  @override
  String get todayPlanCardBody =>
      'Выберите, на чём сосредоточитесь сегодня. Это займёт около двух минут.';

  @override
  String get todayPlanAction => 'Спланировать день';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пункта с прошлых дней требуют решения',
      many: '$count пунктов с прошлых дней требуют решения',
      few: '$count пункта с прошлых дней требуют решения',
      one: '$count пункт с прошлых дней требует решения',
    );
    return '$_temp0';
  }

  @override
  String get todayFocusHeader => 'Фокус';

  @override
  String todayDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выполнено сегодня',
      many: '$count выполнено сегодня',
      few: '$count выполнено сегодня',
      one: '$count выполнен сегодня',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return 'Оценка: примерно $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count без оценки',
    );
    return '$_temp0';
  }

  @override
  String durationHoursShort(int hours) {
    return '$hours ч';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String durationHoursCompact(int hours) {
    return '$hours ч';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String durationHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours часа',
      many: '$hours часов',
      few: '$hours часа',
      one: '$hours час',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты',
      many: '$minutes минут',
      few: '$minutes минуты',
      one: '$minutes минута',
    );
    return '$_temp0';
  }

  @override
  String get todayEmptyTitle => 'В фокусе пока ничего нет';

  @override
  String get todayEmptyMessage =>
      'Отметьте следующие действия звёздочкой, чтобы взяться за них сегодня, или спланируйте день.';

  @override
  String get focusAddTooltip => 'Добавить в «Сегодня»';

  @override
  String get focusRemoveTooltip => 'Убрать из «Сегодня»';

  @override
  String focusAddItem(String title) {
    return 'Добавить «$title» в «Сегодня»';
  }

  @override
  String focusRemoveItem(String title) {
    return 'Убрать «$title» из «Сегодня»';
  }

  @override
  String get focusError => 'Не удалось обновить «Сегодня». Попробуйте ещё раз.';

  @override
  String get planTodayIntro =>
      'Отметьте звёздочкой то, за что возьмётесь сегодня. Не перегружайте список — всё остальное останется в ваших списках.';

  @override
  String get planSectionCarryOver => 'С прошлых дней';

  @override
  String get planCarryOverHint =>
      'Пункты, которые вы не оставите, вернутся в свои списки, когда вы начнёте день.';

  @override
  String get planKeepAll => 'Оставить все';

  @override
  String get planSectionCalendar => 'Календарь';

  @override
  String get planOnToday => 'В «Сегодня»';

  @override
  String get planSectionWaiting => 'Пора напомнить';

  @override
  String get planSectionAvailable => 'Доступно с сегодняшнего дня';

  @override
  String get planEmpty =>
      'Пока нечего планировать. Разберите входящие, чтобы появились следующие действия.';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пункта в фокусе на сегодня',
      many: '$count пунктов в фокусе на сегодня',
      few: '$count пункта в фокусе на сегодня',
      one: '$count пункт в фокусе на сегодня',
      zero: 'В фокусе пока ничего нет',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => 'Начать день';

  @override
  String get planDoneSnackbar => 'День спланирован';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'День спланирован · $count пункта возвращены в списки',
      many: 'День спланирован · $count пунктов возвращены в списки',
      few: 'День спланирован · $count пункта возвращены в списки',
      one: 'День спланирован · $count пункт возвращён в список',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError => 'Не удалось сохранить план. Попробуйте ещё раз.';

  @override
  String get captureTipDates =>
      'Совет: добавьте @контекст, #проект, +метку или дату на английском, например «tomorrow».';

  @override
  String get captureTipSigils =>
      'Совет: добавьте @контекст, #проект или +метку.';

  @override
  String startsOnDate(String date) {
    return 'Начало $date';
  }

  @override
  String dueOnDate(String date) {
    return 'Срок $date';
  }

  @override
  String captureChipProject(String name) {
    return 'Проект: $name';
  }

  @override
  String get captureKeepAsText => 'Оставить текстом';

  @override
  String get captureRecognized => 'Распознанные детали';

  @override
  String deferUseStartDate(String date) {
    return 'Начать $date';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return 'Нет активности $days+ дней';
  }

  @override
  String get weeklyReviewMarkReviewed => 'Отметить проверенным';

  @override
  String get weeklyReviewReviewed => 'Проверено';

  @override
  String weeklyReviewLastReviewed(String date) {
    return 'Последняя проверка $date';
  }

  @override
  String get weeklyReviewNeverReviewed => 'Ещё не проверялся';

  @override
  String get weeklyReviewLastFinishedToday => 'Последний раз завершён: сегодня';

  @override
  String get weeklyReviewLastFinishedYesterday =>
      'Последний раз завершён: вчера';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Последний раз завершён: $_temp0 назад';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return 'Проверено $done из $total';
  }

  @override
  String get importFromApp => 'Импорт из другого приложения';

  @override
  String get importSourcePlainText => 'Обычный текст / TaskPaper';

  @override
  String get importHintTodoist =>
      'Меню проекта › Экспорт как шаблон › CSV или ZIP-копия из Настройки › Резервные копии.';

  @override
  String get importHintTickTick =>
      'На сайте TickTick: Настройки › Аккаунт › Резервное копирование и импорт › Создать копию (CSV).';

  @override
  String get importHintNirvana =>
      'В веб-версии Nirvana экспортируйте данные в CSV или JSON.';

  @override
  String get importHintOmniFocus =>
      'Выберите проекты, затем Правка › Копировать как TaskPaper. Вставьте сюда или сохраните файлом.';

  @override
  String get importHintPlainText =>
      'Things: скопируйте задачи и вставьте сюда, по одной на строку. Только обычный текст; экспорт базы данных Things не поддерживается.';

  @override
  String get importChooseFile => 'Выбрать файл';

  @override
  String get importPasteText => 'Вставить текст';

  @override
  String get importPasteTitle => 'Вставить задачи';

  @override
  String get importPasteHint =>
      'Одна задача в строке. Сделайте отступ под строкой с «:» в конце, чтобы создать проект.';

  @override
  String get importPasteContinue => 'Просмотр';

  @override
  String get importPreviewNothingYet => 'Пока ничего не добавлено.';

  @override
  String get importPreviewProjects => 'Проекты';

  @override
  String get importProjectNew => 'Новый';

  @override
  String get importProjectExisting => 'В существующий';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count действия',
      many: '$count действий',
      few: '$count действия',
      one: '$count действие',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return 'Новые: $names';
  }

  @override
  String importContextsExisting(String names) {
    return 'Уже есть: $names';
  }

  @override
  String get importGoodToKnow => 'Полезно знать';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено $count выполненной или отменённой задачи',
      many: 'Пропущено $count выполненных или отменённых задач',
      few: 'Пропущены $count выполненные или отменённые задачи',
      one: 'Пропущена $count выполненная или отменённая задача',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count действия со сроком попадут в Календарь',
      many: '$count действий со сроком попадут в Календарь',
      few: '$count действия со сроком попадут в Календарь',
      one: '$count действие со сроком попадёт в Календарь',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нечитаемой даты сохранено в заметках',
      many: '$count нечитаемых дат сохранено в заметках',
      few: '$count нечитаемые даты сохранены в заметках',
      one: '$count нечитаемая дата сохранена в заметках',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count правила повтора сохранено в заметках',
      many: '$count правил повтора сохранено в заметках',
      few: '$count правила повтора сохранены в заметках',
      one: '$count правило повтора сохранено в заметках',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подзадачи станут отдельными действиями',
      many: '$count подзадач станут отдельными действиями',
      few: '$count подзадачи станут отдельными действиями',
      one: '$count подзадача станет отдельным действием',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У $count задач раздел указан в заметках',
      many: 'У $count задач раздел указан в заметках',
      few: 'У $count задач раздел указан в заметках',
      one: 'У $count задачи раздел указан в заметках',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У $count задач приоритет, флаг или исполнитель не импортируются',
      many: 'У $count задач приоритет, флаг или исполнитель не импортируются',
      few: 'У $count задач приоритет, флаг или исполнитель не импортируются',
      one: 'У $count задачи приоритет, флаг или исполнитель не импортируются',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено $count строки без названия',
      many: 'Пропущено $count строк без названия',
      few: 'Пропущены $count строки без названия',
      one: 'Пропущена $count строка без названия',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'В $count проекта с последовательными и параллельными разделами все разделы теперь идут по порядку',
      many:
          'В $count проектах с последовательными и параллельными разделами все разделы теперь идут по порядку',
      few:
          'В $count проектах с последовательными и параллельными разделами все разделы теперь идут по порядку',
      one:
          'В $count проекте с последовательными и параллельными разделами все разделы теперь идут по порядку',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count задачи',
      many: 'Добавлено $count задач',
      few: 'Добавлены $count задачи',
      one: 'Добавлена $count задача',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => 'Последний импорт';

  @override
  String get importUndoConfirmTitle => 'Отменить этот импорт?';

  @override
  String get importUndoHint =>
      'При отмене импорта будут удалены задачи, которые остались без изменений. Задачи, которые вы изменили, сохранятся.';

  @override
  String importUndoKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранено изменённых задач: $count.',
      many: 'Сохранено $count изменённых задач.',
      few: 'Сохранены $count изменённые задачи.',
      one: 'Сохранена $count изменённая задача.',
    );
    return '$_temp0';
  }

  @override
  String get importDoneBody =>
      'Передумали? Отмена удалит ровно то, что добавил этот импорт, и ничего больше.';

  @override
  String get importPrioritiesTurnedOn =>
      'Приоритеты действий включены, чтобы импортированные приоритеты были видны. Их можно отключить в разделе «Ещё» › «Рабочий процесс».';

  @override
  String get importUndo => 'Отменить импорт';

  @override
  String get importFinish => 'Готово';

  @override
  String get importUndoneTitle => 'Импорт отменён';

  @override
  String get importUndoneBody => 'Всё, что добавил этот импорт, удалено.';

  @override
  String get importRemindersBlockedBody =>
      'Включите уведомления, чтобы получать напоминания об импортированных задачах.';

  @override
  String get importRemindersFailed =>
      'Некоторые напоминания пока не удалось запланировать. Они будут установлены при следующем запуске приложения.';

  @override
  String importErrorUnrecognized(String source) {
    return 'Это не похоже на экспорт $source. Проверьте шаги и попробуйте снова.';
  }

  @override
  String get importErrorNoTasks => 'Нет открытых задач для импорта.';

  @override
  String get importErrorUnreadable =>
      'Не удаётся прочитать файл. Выберите экспорт в виде текста, CSV или ZIP.';

  @override
  String get importErrorInvalidJson =>
      'Этот файл Mindwtr повреждён или неполон. Экспортируйте резервную копию ещё раз и повторите попытку.';

  @override
  String get importErrorEncrypted =>
      'Этот файл Mindwtr зашифрован, поэтому Trayzero не может его прочитать. В Mindwtr выберите Настройки → Данные → Экспорт резервной копии (JSON) вместо файла синхронизации.';

  @override
  String get importErrorWrite => 'Импорт не удался. Ничего не добавлено.';

  @override
  String get importErrorUndo => 'Не удалось отменить импорт. Попробуйте снова.';

  @override
  String get tagsAndPeopleLabel => 'Метки и люди';

  @override
  String get tagsEmptyMessage =>
      'Метки отмечают задачи во всех списках. Отметьте метку как человека, чтобы вести повестку того, что с ним обсудить. Совет: при записи введите +метка.';

  @override
  String get newTag => 'Новая метка';

  @override
  String get editTag => 'Изменить метку';

  @override
  String get tagPersonSwitch => 'Человек';

  @override
  String get tagPersonSwitchHint => 'Ведёт повестку того, что обсудить';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count открытой задачи',
      many: '$count открытых задач',
      few: '$count открытые задачи',
      one: '$count открытая задача',
      zero: 'Нет открытых задач',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Её используют $count открытой задачи. Задачи останутся, удалится только метка.',
      many:
          'Её используют $count открытых задач. Задачи останутся, удалится только метка.',
      few:
          'Её используют $count открытые задачи. Задачи останутся, удалится только метка.',
      one:
          'Её использует $count открытая задача. Задача останется, удалится только метка.',
      zero: 'Ни одна открытая задача её не использует.',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => 'Объединить метки?';

  @override
  String tagMergeBody(String source, String target) {
    return '«$target» уже есть. Объединить с ней «$source»?';
  }

  @override
  String get tagMergeAction => 'Объединить';

  @override
  String get addTag => 'Добавить метку';

  @override
  String get tagPickerHint => 'Найдите или создайте метку';

  @override
  String tagCreate(String name) {
    return 'Создать «$name»';
  }

  @override
  String tagCreatePerson(String name) {
    return 'Создать человека «$name»';
  }

  @override
  String get tagsSection => 'Метки';

  @override
  String tagChipSemantics(String name) {
    return 'Метка: $name';
  }

  @override
  String personChipSemantics(String name) {
    return 'Человек: $name';
  }

  @override
  String removeTagTooltip(String name) {
    return 'Убрать $name';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ещё $count метки',
      many: 'ещё $count меток',
      few: 'ещё $count метки',
      one: 'ещё $count метка',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => 'Метка';

  @override
  String get filterAnyTag => 'Любая метка';

  @override
  String get agendasTitle => 'Повестки';

  @override
  String agendasPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека',
      many: '$count человек',
      few: '$count человека',
      one: '$count человек',
    );
    return '$_temp0';
  }

  @override
  String agendaAddHint(String name) {
    return 'Добавить, что обсудить с $name';
  }

  @override
  String get agendaAddTooltip => 'Добавить в повестку';

  @override
  String agendaEmpty(String name) {
    return 'Пока нечего обсудить с $name.';
  }

  @override
  String get agendaNotFound => 'Этого человека больше нет.';

  @override
  String captureChipNewTag(String name) {
    return 'Новая метка: $name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › выберите Tasks › экспортируйте JSON. Распакуйте архив и выберите Tasks.json. Списки сохраняются в заметках; выполненные задачи попадают в «Готово».';

  @override
  String get importDuplicateWarning =>
      'Эти же данные уже импортировались на этом устройстве. Повторный импорт создаст дубликаты задач. Отмените, если ещё одна копия не нужна.';

  @override
  String get importHintThings =>
      'Выберите main.sqlite или ZIP папки экспортированной базы Things 3. iPhone/iPad: Настройки › Основные › Диагностика › Ввести код › 491348 › Отправить базу. Сохраните в «Файлы», распакуйте .aar и сожмите папку в ZIP. Mac: закройте Things перед копированием. Повторы и напоминания настройте заново.';

  @override
  String importWarnDetailsInNotes(int count) {
    return 'У $count задач дополнительные сведения сохранены в заметках';
  }

  @override
  String get importWarnThingsRecurrence =>
      'Повторы Things не импортируются. Шаблоны пропускаются; настройте повторы импортированных задач заново.';

  @override
  String importWarnSourceReminders(int count) {
    return 'Не импортированы настройки напоминаний источника: $count';
  }

  @override
  String get importAppleHint =>
      'Выберите списки напоминаний на этом устройстве. Импортируются только незавершённые напоминания.';

  @override
  String get importAppleChooseLists => 'Выбрать списки';

  @override
  String get importAppleReloadLists => 'Обновить списки';

  @override
  String get importAppleNoLists =>
      'На этом устройстве нет доступных списков напоминаний.';

  @override
  String get importAppleDenied =>
      'Доступ к напоминаниям отключён. Разрешите Trayzero доступ в настройках iOS и повторите попытку.';

  @override
  String get importAppleUnavailable =>
      'Не удалось прочитать напоминания Apple. Повторите попытку.';

  @override
  String get importAppleListsChanged =>
      'Выбранный список больше недоступен. Обновите списки и выберите заново.';

  @override
  String get importAppleLimits =>
      'Напоминания Apple останутся без изменений. Теги Apple, флажки, вложения, структура подзадач, приоритеты и исходные оповещения не копируются. Повторный импорт может создать дубликаты задач.';

  @override
  String get importHintMicrosoftTodo =>
      'Войдите, чтобы скопировать списки и незавершённые задачи. Проверьте данные перед импортом: повторный импорт может создать дубликаты.';

  @override
  String get importMicrosoftUnavailable =>
      'Импорт из Microsoft To Do недоступен в этой сборке.';

  @override
  String get importMicrosoftSignInError =>
      'Не удалось войти в Microsoft или сеанс истёк. Войдите снова.';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft не разрешила доступ к задачам. Проверьте разрешения или обратитесь в свою организацию.';

  @override
  String get importMicrosoftNetworkError =>
      'Не удалось прочитать все задачи Microsoft. Ничего не импортировано. Проверьте подключение и повторите попытку.';

  @override
  String importWarnSourceDetails(int count) {
    return 'Количество задач с вложениями, настройками напоминаний или статусами, которые не импортируются: $count.';
  }

  @override
  String get moreGroupOrganize => 'Организация';

  @override
  String get moreGroupPreferences => 'Настройки';

  @override
  String get skipDelegationTitle => 'Пропускать делегирование при уточнении';

  @override
  String get skipDelegationDescription =>
      'После шага с правилом двух минут сразу переходить к вопросу об одном действии.';

  @override
  String get todaySettingTitle => '«Сегодня» и план на день';

  @override
  String get todaySettingDescription =>
      'Добавляет на вкладку «Выполнить» вид «Сегодня»: отмечайте звёздочкой, на чём сосредоточитесь, и планируйте каждое утро. Необязательно — GTD работает и без этого.';

  @override
  String get moreGroupData => 'Данные';

  @override
  String get moreGroupWorkflow => 'Рабочий процесс';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count напоминания включено',
      many: '$count напоминаний включено',
      few: '$count напоминания включены',
      one: '$count напоминание включено',
      zero: 'Все выключены',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => 'Вкл.';

  @override
  String get moreOff => 'Выкл.';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => 'Напоминания заблокированы';

  @override
  String get moreRemindersBlockedBody =>
      'Уведомления отключены, поэтому напоминания не смогут вас оповестить.';

  @override
  String get moreBackupFailedTitle => 'Не удалось создать резервную копию';

  @override
  String get moreBackupFailedBody =>
      'Автоматическую копию не удалось сохранить. Проверьте папку и свободное место.';

  @override
  String get moreFix => 'Исправить';

  @override
  String get moreBackupRestore => 'Резервные копии';

  @override
  String get moreBackupSubtitleOff => 'Автокопирование выключено';

  @override
  String get moreBackupSubtitleFailed => 'Копирование не удалось';

  @override
  String get moreImportSources => 'Todoist, TickTick, OmniFocus и другие';

  @override
  String get moreSupportTrailing => 'Необязательно';

  @override
  String get moreSupportTrailingSupporter => 'Поддерживающий';

  @override
  String get moreAboutPrivacy => 'О приложении и конфиденциальность';

  @override
  String get moreHowGtdWorks => 'Как работает GTD';

  @override
  String get moreNudgesGroup => 'Напоминания';

  @override
  String get moreTimingGroup => 'Время';

  @override
  String get moreLeadOff => 'Выкл.';

  @override
  String get moreLead10 => 'За 10 минут';

  @override
  String get moreLead30 => 'За 30 минут';

  @override
  String get moreLead60 => 'За 1 час';

  @override
  String get moreLead1440 => 'За 1 день';

  @override
  String moreLeadOther(int minutes) {
    return 'За $minutes мин.';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return 'Восстановлено: $_temp0.';
  }

  @override
  String get moreBackupEmpty => 'В этой копии нет записей для восстановления.';

  @override
  String get moreCouldntOpenLink => 'Не удалось открыть ссылку';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version (сборка $build)';
  }

  @override
  String get supportBestValue => 'Выгодное предложение';

  @override
  String get importListIntro =>
      'Выберите, где сейчас хранятся ваши задачи. Перед добавлением вы увидите предпросмотр.';

  @override
  String get importGroupDirect => 'Подключиться напрямую';

  @override
  String get importGroupFile => 'Из файла экспорта';

  @override
  String get importGroupOther => 'Другое';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'CSV-шаблон или ZIP-резервная копия';

  @override
  String get importSubThings => 'ZIP базы данных или main.sqlite';

  @override
  String get importSubTickTick => 'CSV-резервная копия';

  @override
  String importMindwtrRepeatedRows(int count) {
    return 'Пропущено повторяющихся строк в файле: $count.';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return 'Уже импортировано: $count. Эти задачи будут пропущены.';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    return 'Будет импортировано задач: $imported из $total';
  }

  @override
  String importArchivedTask(String title) {
    return '«$title» в архиве и будет пропущена.';
  }

  @override
  String importArchivedTasks(int count) {
    return 'Архивные задачи будут пропущены ($count)';
  }

  @override
  String importCancelledTask(String title) {
    return '«$title» отменена и будет пропущена.';
  }

  @override
  String importCancelledTasks(int count) {
    return 'Отменённые задачи будут пропущены ($count)';
  }

  @override
  String importOneTimeTask(String title) {
    return '«$title» будет импортирована без повторения.';
  }

  @override
  String importOneTimeTasks(int count) {
    return 'Задачи будут импортированы без повторения ($count)';
  }

  @override
  String get importStepMindwtr =>
      'В Mindwtr откройте Настройки → Данные → Экспорт резервной копии (JSON). Экспорт CSV тоже подходит.';

  @override
  String get importNoteMindwtr =>
      'Первый контекст назначается задаче. Остальные сохраняются как теги.';

  @override
  String get importSubNirvana => 'Экспорт CSV или JSON';

  @override
  String get importSubOmniFocus => 'Файл TaskPaper или вставка';

  @override
  String get importSubPlainText => 'Вставьте список, одна задача в строке';

  @override
  String get importSubApple => 'Выберите списки на этом устройстве';

  @override
  String get importSubMicrosoft => 'Списки и открытые задачи';

  @override
  String get importChipOnDevice => 'На устройстве';

  @override
  String get importChipSignIn => 'Вход';

  @override
  String get importBackupFooter => 'Восстанавливаете резервную копию Trayzero?';

  @override
  String get importBackupFooterLink => 'Резервное копирование';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => 'Скопировать код';

  @override
  String get importCodeCopied => 'Код скопирован';

  @override
  String get importConnect => 'Подключить';

  @override
  String get importStepGoogleTasks1 =>
      'Откройте Google Takeout и выберите только Tasks.';

  @override
  String get importStepGoogleTasks2 =>
      'Экспортируйте и скачайте ZIP, когда Google пришлёт письмо.';

  @override
  String get importStepGoogleTasks3 =>
      'Выберите ZIP ниже. Распаковывать не нужно.';

  @override
  String get importOpenTakeout => 'Открыть Google Takeout';

  @override
  String importOpenLinkFailed(String host) {
    return 'Не удалось открыть страницу. Откройте $host в браузере.';
  }

  @override
  String get importSubSplendo => 'Через Google Tasks';

  @override
  String get importStepSplendo1 =>
      'В SplenDO включите синхронизацию с Google Tasks и дождитесь её завершения.';

  @override
  String get importNoteSplendo =>
      'Время и повторы могут не перенестись. Проверьте такие задачи после импорта. Списки сохраняются в заметках; выполненные задачи попадают в «Готово».';

  @override
  String get importNoteGoogleTasks =>
      'Списки сохраняются в заметках; выполненные задачи попадают в «Готово».';

  @override
  String get importStepTodoist1 =>
      'Откройте меню проекта и выберите «Экспортировать как шаблон» (CSV).';

  @override
  String get importStepTodoist2 =>
      'Либо сохраните ZIP-резервную копию в Настройки › Резервные копии.';

  @override
  String get importStepTodoist3 => 'Выберите файл ниже.';

  @override
  String get importStepTickTick1 =>
      'На сайте TickTick откройте Настройки › Аккаунт.';

  @override
  String get importStepTickTick2 =>
      'Откройте «Резервная копия и импорт» и нажмите «Создать копию» (CSV).';

  @override
  String get importStepTickTick3 => 'Выберите CSV ниже.';

  @override
  String get importStepNirvana1 =>
      'В веб-приложении Nirvana экспортируйте данные в CSV или JSON.';

  @override
  String get importStepNirvana2 => 'Выберите файл ниже.';

  @override
  String get importStepOmniFocus1 => 'В OmniFocus выберите свои проекты.';

  @override
  String get importStepOmniFocus2 =>
      'Выберите «Правка › Скопировать как TaskPaper».';

  @override
  String get importStepOmniFocus3 =>
      'Вставьте текст ниже или сохраните его в файл и выберите его.';

  @override
  String get importStepPlainText1 =>
      'Скопируйте задачи из любого приложения, по одной в строке.';

  @override
  String get importStepPlainText2 =>
      'Нажмите «Вставить текст» ниже и вставьте их.';

  @override
  String get importStepPlainText2Desktop =>
      'Нажмите «Вставить текст» ниже и вставьте их.';

  @override
  String get importNotePlainText =>
      'Только простой импорт текста. Экспорт баз данных других приложений не поддерживается.';

  @override
  String get importStepApple1 => 'Нажмите «Выбрать списки» ниже.';

  @override
  String get importStepApple2 =>
      'Разрешите доступ к «Напоминаниям», когда появится запрос.';

  @override
  String get importStepApple3 =>
      'Отметьте списки, которые хотите импортировать.';

  @override
  String get importNoteApple =>
      'Импортируются только открытые напоминания. Ваши напоминания Apple не изменятся.';

  @override
  String get importStepMicrosoft1 =>
      'Нажмите «Подключить» и войдите в Microsoft.';

  @override
  String get importStepMicrosoft2 =>
      'Trayzero скопирует ваши списки и открытые задачи.';

  @override
  String get importStepMicrosoft3 => 'Проверьте предпросмотр перед импортом.';

  @override
  String get importNoteMicrosoft => 'Повторный импорт может создать дубликаты.';

  @override
  String get importStepThingsIos1 =>
      'В Things откройте «Настройки › Основные › Диагностика › Ввести код» и введите:';

  @override
  String get importStepThingsIos2 =>
      'Нажмите «Отправить базу данных Things» и сохраните её в «Файлы».';

  @override
  String get importStepThingsIos3 =>
      'В «Файлах» распакуйте .aar, затем сожмите папку базы данных в ZIP.';

  @override
  String get importStepThingsIos4 => 'Выберите этот ZIP ниже.';

  @override
  String get importStepThingsMac1 => 'Закройте Things на Mac.';

  @override
  String get importStepThingsMac2 =>
      'Скопируйте Things Database.thingsdatabase из папки Things и сожмите копию в ZIP.';

  @override
  String get importStepThingsMac3 =>
      'Перенесите ZIP (или main.sqlite) на это устройство и выберите его ниже.';

  @override
  String get importNoteThings =>
      'Повторы и напоминания не переносятся. Создайте их заново после импорта.';

  @override
  String get importReviewTitle => 'Проверка импорта';

  @override
  String importFromSource(String source) {
    return 'Из $source';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count задачи',
      many: '$count задач',
      few: '$count задачи',
      one: '$count задача',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировать $count задачи',
      many: 'Импортировать $count задач',
      few: 'Импортировать $count задачи',
      one: 'Импортировать $count задачу',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return 'новых: $newCount · существующих: $existingCount';
  }

  @override
  String importShowAll(int count) {
    return 'Показать все ($count)';
  }

  @override
  String get importChooseTitle => 'Выберите, что импортировать';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отмечены все задачи ($count)',
      many: 'Отмечены все $count задач',
      few: 'Отмечены все $count задачи',
      one: 'Отмечена $count задача',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено задач: $count',
      many: 'Пропущено $count задач',
      few: 'Пропущены $count задачи',
      one: 'Пропущена $count задача',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => 'Выбрать все';

  @override
  String get importClearAll => 'Снять все';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen из $total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Импортировать $count из $total',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => 'Ничего не выбрано';

  @override
  String get importContextsAndTags => 'Контексты и теги';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count примечания',
      many: '$count примечаний',
      few: '$count примечания',
      one: '$count примечание',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => 'Напоминания включены';

  @override
  String get notificationStatusOnBody =>
      'Напоминания будут уведомлять вас на этом устройстве.';

  @override
  String get notificationStatusOffTitle => 'Напоминания выключены';

  @override
  String get notificationStatusOffBody =>
      'Напоминания запланированы, но не будут уведомлять вас, пока вы не разрешите уведомления.';

  @override
  String get notificationStatusBlockedTitle => 'Напоминания заблокированы';

  @override
  String get notificationStatusBlockedBody =>
      'Уведомления для Trayzero отключены в настройках системы. Напоминания не будут уведомлять вас, пока вы не включите их там.';

  @override
  String get notificationActionEnable => 'Включить уведомления';

  @override
  String get notificationActionTurnOn => 'Включить';

  @override
  String get notificationActionOpenSettings => 'Открыть настройки';

  @override
  String get notificationPrimerTitle => 'Включить напоминания?';

  @override
  String get notificationPrimerBody =>
      'Trayzero напоминает о сроках и еженедельном обзоре, показывая уведомление на этом устройстве. Ничего не отправляется на сервер — напоминания планируются локально.\n\nСейчас устройство запросит разрешение на показ уведомлений.';

  @override
  String get notificationPrimerNotNow => 'Не сейчас';

  @override
  String get notificationPrimerContinue => 'Продолжить';

  @override
  String get notificationPromptFailed =>
      'Не удалось открыть запрос на уведомления.';

  @override
  String get notificationAlreadyOn => 'Напоминания уже включены.';

  @override
  String get notificationOpenedSettings =>
      'Системные настройки открыты — включите уведомления для Trayzero.';

  @override
  String get notificationStayOff =>
      'Напоминания остаются выключенными. Включить их можно в любой момент в разделе «Ещё» → «Напоминания».';

  @override
  String get notificationNowOn => 'Напоминания включены.';

  @override
  String get notificationBlocked => 'Уведомления для Trayzero заблокированы.';

  @override
  String get exactAlarmSettingsFailed =>
      'Не удалось открыть настройки точных будильников.';

  @override
  String get exactAlarmAlreadyOn => 'Точное время напоминаний уже включено.';

  @override
  String get exactAlarmNowOn => 'Точное время напоминаний включено.';

  @override
  String get exactAlarmStaysOff =>
      'Точное время напоминаний остаётся выключенным. Короткие напоминания могут задерживаться.';

  @override
  String get attachmentRemoved => 'Вложение удалено.';

  @override
  String get discardCaptureTitle => 'Отменить эту запись?';

  @override
  String get discardCaptureBody => 'Введённый текст будет потерян.';

  @override
  String get keepEditing => 'Продолжить редактирование';

  @override
  String get discard => 'Отменить';

  @override
  String get processFiledSnackbar => 'Разобрано.';

  @override
  String get errorLoadTitle => 'Не удалось загрузить';

  @override
  String get errorLoadBody => 'Ваши данные в безопасности. Попробуйте ещё раз.';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента добавлено во входящие',
      many: '$count элементов добавлено во входящие',
      few: '$count элемента добавлено во входящие',
      one: '$count элемент добавлен во входящие',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => 'Фильтр по проекту';

  @override
  String get projectStatusActive => 'Активный';

  @override
  String get projectStatusOnHold => 'На паузе';

  @override
  String get projectStatusSomeday => 'Когда-нибудь';

  @override
  String get projectStatusDone => 'Завершён';

  @override
  String get projectStatusDropped => 'Отменён';

  @override
  String get projectChangeStatus => 'Изменить статус';

  @override
  String get projectShare => 'Поделиться копией…';

  @override
  String get projectShareTitle => 'Поделиться копией';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count открытого действия',
      many: '$count открытых действий',
      few: '$count открытых действия',
      one: '$count открытое действие',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раздела',
      many: '$count разделов',
      few: '$count раздела',
      one: '$count раздел',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => 'Включить заметки';

  @override
  String get projectShareIncludeCompleted => 'Включить завершённые';

  @override
  String get projectShareCopyNote =>
      'Отправляет копию. Последующие изменения не синхронизируются.';

  @override
  String get projectShareAction => 'Поделиться';

  @override
  String get projectShareCopy => 'Копировать текст';

  @override
  String projectShareOpenLink(String link) {
    return 'Открыть в Trayzero: $link';
  }

  @override
  String get projectShareCopied => 'Скопировано. Вставьте в любое сообщение.';

  @override
  String get projectShareFailed =>
      'Не удалось открыть меню «Поделиться». Используйте «Копировать текст».';

  @override
  String get importSharedProjectNotice =>
      'Этот текст — проект Trayzero. Импортируйте его как копию или сохраните текст одним элементом во входящих.';

  @override
  String get importSharedAddToInbox => 'Добавить 1 элементом во входящие';

  @override
  String get projectInactiveBanner =>
      'Действия проекта скрыты в разделе «Выполнить», пока он снова не станет активным.';

  @override
  String get projectMakeActive => 'Сделать активным';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': 'Проект снова активен',
      'onHold': 'Проект поставлен на паузу',
      'someday': 'Проект перенесён в «Когда-нибудь»',
      'done': 'Проект отмечен как завершённый',
      'dropped': 'Проект отменён',
      'other': 'Статус проекта изменён',
    });
    return '$_temp0';
  }

  @override
  String get projectModePhases => 'Этапы';

  @override
  String projectPhaseProgress(int number, int total) {
    return 'Этап $number из $total';
  }

  @override
  String get projectPhasesHint =>
      'Завершите раздел, чтобы начать следующий. Действия вне разделов независимы.';

  @override
  String get projectAllAtOnce => 'Все сразу';

  @override
  String get projectOneAtATime => 'По одному';

  @override
  String get projectModeParallel => 'Параллельно';

  @override
  String get projectModeSequential => 'По очереди';

  @override
  String get projectSequentialHint =>
      'В разделе «Выполнить» виден только первый открытый шаг. Перетаскивайте, чтобы изменить порядок.';

  @override
  String get projectStepNext => 'Следующий';

  @override
  String get projectStepQueued => 'В очереди';

  @override
  String get projectStepsSection => 'Шаги';

  @override
  String projectProgressDone(int done, int total) {
    return '$done из $total выполнено';
  }

  @override
  String projectDueOn(String date) {
    return 'Срок $date';
  }

  @override
  String get projectStepWaiting => 'Ожидание';

  @override
  String get projectNextActionPrompt => 'Каков самый ближайший конкретный шаг?';

  @override
  String get projectReferenceNote => 'Заметка';

  @override
  String get projectAddSection => 'Добавить раздел';

  @override
  String get projectSectionNewTitle => 'Новый раздел';

  @override
  String get projectSectionRename => 'Переименовать';

  @override
  String get projectSectionRenameTitle => 'Переименовать раздел';

  @override
  String get projectSectionNameHint => 'Название раздела';

  @override
  String get projectSectionMoveUp => 'Вверх';

  @override
  String get projectSectionMoveDown => 'Вниз';

  @override
  String get projectSectionDelete => 'Удалить раздел';

  @override
  String projectSectionDeleted(String name) {
    return 'Раздел «$name» удалён';
  }

  @override
  String projectSectionAddAction(String name) {
    return 'Добавить действие в «$name»';
  }

  @override
  String get projectSectionOptions => 'Параметры раздела';

  @override
  String get projectSequentialSectionsHint =>
      'В «Выполнить» виден первый открытый шаг каждого раздела. Перетаскивайте, чтобы изменить порядок или раздел.';

  @override
  String get itemProjectSection => 'Раздел';

  @override
  String get itemProjectSectionNone => 'Без раздела';

  @override
  String get projectAwaitingTooltip =>
      'Ожидание — движется за счёт ожидающих или запланированных пунктов';

  @override
  String get projectStalledTooltip =>
      'Застопорился — нет следующего действия, ожидающего или запланированного пункта';

  @override
  String get projectStalledBanner =>
      'Застопорился — нет следующего действия, ожидающего или запланированного пункта. Добавьте следующее действие, чтобы сдвинуть проект с места.';

  @override
  String get projectAwaitingBanner =>
      'Проект движется только за счёт ожидающих или запланированных пунктов. Добавьте следующее действие, чтобы он не остановился, когда те завершатся.';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count следующих действия',
      many: '$count следующих действий',
      few: '$count следующих действия',
      one: '$count следующее действие',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count в ожидании',
      many: '$count в ожидании',
      few: '$count в ожидании',
      one: '$count в ожидании',
    );
    return '$_temp0';
  }

  @override
  String projectsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count активного',
      many: '$count активных',
      few: '$count активных',
      one: '$count активный',
    );
    return '$_temp0';
  }

  @override
  String get projectsFilterLabel => 'Фильтр проектов';

  @override
  String get projectsFilterAll => 'Все';

  @override
  String get projectsFilterNoNextAction => 'Без следующего действия';

  @override
  String get projectsAllMovingTitle => 'Все активные проекты движутся';

  @override
  String get projectsAllMovingMessage =>
      'У каждого есть следующее действие, или он чего-то ждёт.';

  @override
  String get projectsShowAll => 'Показать все проекты';

  @override
  String get projectRowNextActionHint => 'Каково следующее действие?';

  @override
  String projectAddNextActionFor(String project) {
    return 'Добавить следующее действие в проект «$project»';
  }

  @override
  String get projectEditorOr => 'Или';

  @override
  String get projectPutOnHold => 'Поставить на паузу';

  @override
  String get projectMarkDone => 'Отметить завершённым';

  @override
  String get projectNextActionSaveHint =>
      'Сохранить и перейти к следующему проекту без действия';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ожидание: $count пункта',
      many: 'Ожидание: $count пунктов',
      few: 'Ожидание: $count пункта',
      one: 'Ожидание: $count пункт',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => 'Одно действие запланировано в календаре';

  @override
  String projectMoreSteps(int count) {
    return 'ещё $count';
  }

  @override
  String get projectNextActionLater => 'Следующее действие начнётся позже';

  @override
  String engageHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Фильтры скрывают $count следующих действия',
      many: 'Фильтры скрывают $count следующих действий',
      few: 'Фильтры скрывают $count следующих действия',
      one: 'Фильтры скрывают $count следующее действие',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    return 'Скрыто фильтрами: $count';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скрыто $count шага проекта в очереди',
      many: 'Скрыто $count шагов проекта в очереди',
      few: 'Скрыто $count шага проекта в очереди',
      one: 'Скрыт $count шаг проекта в очереди',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return 'Завершено. Далее: $title';
  }

  @override
  String get filterReset => 'Сбросить';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У вас уже есть $count проекта.',
      many: 'У вас уже есть $count проектов.',
      few: 'У вас уже есть $count проекта.',
      one: 'У вас уже есть $count проект.',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable => 'Покупки сейчас недоступны.';

  @override
  String get purchaseErrProducts =>
      'Не удалось загрузить товары. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get purchaseErrOption => 'Этот вариант сейчас недоступен.';

  @override
  String get purchaseErrNetwork =>
      'Ошибка сети. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get purchaseErrNotAllowed => 'Покупки на этом устройстве запрещены.';

  @override
  String get purchaseErrPending => 'Ваша покупка ожидает подтверждения.';

  @override
  String get purchaseErrAlreadyOwned =>
      'Это у вас уже есть — попробуйте «Восстановить покупки».';

  @override
  String get purchaseErrStore =>
      'У магазина возникли проблемы. Попробуйте позже.';

  @override
  String get purchaseErrUnknown =>
      'Что-то пошло не так при покупке. Попробуйте ещё раз.';

  @override
  String get backupErrEmpty => 'Резервная копия пуста — импортировать нечего.';

  @override
  String get backupErrInvalidJson =>
      'Это не корректный JSON. Убедитесь, что выбран полный, не изменённый файл резервной копии Trayzero.';

  @override
  String get backupErrNotBackup =>
      'Этот файл не является резервной копией Trayzero.';

  @override
  String get backupErrNewerVersion =>
      'Эта резервная копия создана более новой версией приложения. Обновите Trayzero и повторите импорт.';

  @override
  String get backupErrUnrecognized =>
      'Этот файл не похож на резервную копию Trayzero.';

  @override
  String get backupErrInvalidData =>
      'Эта резервная копия содержит недопустимые данные и не может быть импортирована.';

  @override
  String get backupErrReminders =>
      'Данные восстановлены, но некоторые напоминания обновить не удалось. Повторите импорт, чтобы обновить их.';

  @override
  String get backupErrRestoreFailed =>
      'При восстановлении что-то пошло не так. Ваши существующие данные этой попыткой не изменены.';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пункта',
      many: '$count пунктов',
      few: '$count пункта',
      one: '$count пункт',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count проекта',
      many: '$count проектов',
      few: '$count проекта',
      one: '$count проект',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count контекста',
      many: '$count контекстов',
      few: '$count контекста',
      one: '$count контекст',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count области',
      many: '$count областей',
      few: '$count области',
      one: '$count область',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вложения',
      many: '$count вложений',
      few: '$count вложения',
      one: '$count вложение',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count обзора',
      many: '$count обзоров',
      few: '$count обзора',
      one: '$count обзор',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => 'Восстановить из папки с копиями';

  @override
  String get restoreFolderIntro =>
      'Выберите папку, в которую Trayzero сохраняет копии, например папку iCloud Drive, Google Drive или Syncthing. При восстановлении копия объединяется с данными на этом устройстве; ничего из уже имеющегося не удаляется.';

  @override
  String get restoreFolderChoose => 'Выбрать папку резервных копий';

  @override
  String get restoreFolderChange => 'Выбрать другую папку';

  @override
  String restoreFolderFrom(String name) {
    return 'Папка: $name';
  }

  @override
  String get restoreFolderEmpty => 'В этой папке нет резервных копий Trayzero.';

  @override
  String get restoreFolderFailed =>
      'Не удалось открыть папку. Убедитесь, что она по-прежнему доступна, или выберите её снова.';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => 'Не удаётся прочитать файл';

  @override
  String get restoreFolderReading => 'Чтение…';

  @override
  String get onboardingRestoreAction => 'Восстановить резервную копию Trayzero';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Нет свежей копии уже $_temp0.';
  }

  @override
  String get folderBackupRepairHint =>
      'Выберите папку снова, если копирование перестало работать.';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Нет свежей копии уже $_temp0 · нажмите, чтобы исправить';
  }

  @override
  String get backupPromptTitle => 'Копируйте задачи автоматически';

  @override
  String get backupPromptBody =>
      'Вы уже многое записали. Выберите папку в своём облаке или приложении синхронизации, и Trayzero будет хранить там 10 последних копий. Это резервное копирование, а не синхронизация.';

  @override
  String get backupPromptAction => 'Выбрать папку';

  @override
  String get backupPromptDismiss => 'Нет, спасибо';

  @override
  String backupCardHealthy(String date) {
    return 'Копия создана $date';
  }

  @override
  String get backupCardOffBody =>
      'Включите, чтобы после каждого изменения сохранять копию в папку.';

  @override
  String get backupCardTurnOn => 'Включить';

  @override
  String get backupCardChooseAgain => 'Выбрать папку снова';

  @override
  String get backupCardTryAgain => 'Повторить';

  @override
  String get backupGroupBackUp => 'Резервное копирование';

  @override
  String get backupGroupRestore => 'Восстановление';

  @override
  String get backupAutoTitle => 'Копировать автоматически';

  @override
  String get backupAutoSubtitle => 'После каждого изменения';

  @override
  String get backupFolderTitle => 'Папка с копиями';

  @override
  String get backupDesktopSave => 'Сохранить резервную копию…';

  @override
  String get backupDesktopSaveSubtitle =>
      'Перенесите данные с помощью файла резервной копии';

  @override
  String get backupDesktopOpen => 'Открыть резервную копию…';

  @override
  String get backupDesktopFootnote =>
      'Чтобы перенести данные, сохраните резервную копию на одном устройстве и откройте её на другом.';

  @override
  String get backupDesktopReading => 'Открываем резервную копию…';

  @override
  String get backupDesktopSaving => 'Сохраняем резервную копию…';

  @override
  String get backupDesktopSaved => 'Резервная копия сохранена.';

  @override
  String get backupDesktopOpenError =>
      'Не удалось прочитать файл резервной копии. Убедитесь, что он доступен, и повторите попытку.';

  @override
  String get backupDesktopSaveError =>
      'Не удалось сохранить файл резервной копии. Повторите попытку или выберите другое место.';

  @override
  String get backupDesktopNeverSaved => 'Ещё не сохранялась';

  @override
  String get backupDesktopLastSavedToday => 'Последнее сохранение: сегодня';

  @override
  String get backupDesktopLastSavedYesterday => 'Последнее сохранение: вчера';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Последнее сохранение: $_temp0 назад';
  }

  @override
  String get backupDesktopPromptTitle => 'Сохраните резервную копию задач';

  @override
  String get backupDesktopPromptBody =>
      'Ваши задачи хранятся только на этом компьютере. Сохраните файл резервной копии в надёжном месте, например в облачной папке или на внешнем диске.';

  @override
  String get backupDesktopPromptDismiss => 'Не сейчас';

  @override
  String get backupExportTitle => 'Экспортировать копию';

  @override
  String get backupExportSubtitle => 'Один раз поделиться файлом копии';

  @override
  String get backupRestoreTitle => 'Восстановить копию';

  @override
  String get backupRestoreRowSubtitle => 'Из папки или файла';

  @override
  String get backupRestoreSheetBody =>
      'Выберите, где лежит копия. Вы увидите её содержимое до любых изменений.';

  @override
  String get backupRestoreFromFolder => 'Из папки с копиями';

  @override
  String get backupRestoreFromFolderHint =>
      'Рекомендуется: выберите сохранённую копию';

  @override
  String get backupRestoreFromFile => 'Из файла';

  @override
  String get backupRestoreFromFileHint => 'Резервная копия Trayzero (.json)';

  @override
  String get backupRestorePaste => 'Вставить текст копии';

  @override
  String get backupFootnote =>
      'Это резервная копия, а не синхронизация: папку между устройствами переносит ваше облако или приложение синхронизации.';

  @override
  String get backupCardJustNow => 'Копия создана только что';

  @override
  String backupCardMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты',
      many: '$minutes минут',
      few: '$minutes минуты',
      one: '$minutes минуту',
    );
    return 'Копия создана $_temp0 назад';
  }

  @override
  String backupCardHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours часа',
      many: '$hours часов',
      few: '$hours часа',
      one: '$hours час',
    );
    return 'Копия создана $_temp0 назад';
  }

  @override
  String get backupCardYesterday => 'Копия создана вчера';

  @override
  String get backupHowItWorks => 'Как это работает';

  @override
  String get backupHowTitle => 'Как работает резервное копирование';

  @override
  String get backupHowSaves =>
      'После изменений Trayzero сохраняет JSON-копию данных в выбранную папку и хранит 10 последних копий.';

  @override
  String get backupHowSync =>
      'Ваше облако или приложение синхронизации (например, iCloud Drive, Google Drive или Syncthing) переносит эту папку на другие устройства. Сам Trayzero ничего не загружает и не синхронизирует.';

  @override
  String get backupHowMove =>
      'Чтобы перейти на другое устройство, выберите «Восстановить копию», затем «Из папки с копиями».';

  @override
  String get microphoneAccessDenied =>
      'Доступ к микрофону выключен. Разрешите его в настройках, чтобы записать голосовую заметку.';

  @override
  String get filterTimeEnergy => 'Время и энергия';

  @override
  String get clearDate => 'Очистить дату';

  @override
  String get reorderHandle => 'Перетащите, чтобы изменить порядок';

  @override
  String get todayReorderPriorityOff =>
      '«Сначала высокий приоритет» выключено, чтобы сохранить ваш порядок.';

  @override
  String get calendarConnectionTitle => 'Подключение календаря';

  @override
  String get calendarTogether => 'Все планы вместе.';

  @override
  String get calendarConnectionIntro =>
      'Ваши обязательства из Trayzero рядом с остальными планами на день.';

  @override
  String get calendarConnect => 'Подключить календарь';

  @override
  String get calendarScope =>
      'Публикуются только запланированные элементы Календаря Trayzero. Обычные сроки задач остаются в Trayzero.';

  @override
  String get calendarAutomatic => 'Автоматические обновления';

  @override
  String get calendarAutomaticHelp =>
      'Обновляется при использовании Trayzero и при повторном открытии.';

  @override
  String get calendarPaused => 'Приостановлено';

  @override
  String get calendarConnected => 'Подключено';

  @override
  String get calendarNeedsAttention => 'Требуется действие';

  @override
  String get calendarPauseHelp =>
      'Существующие события сохраняются. Изменения ждут возобновления обновлений или нажатия «Обновить сейчас».';

  @override
  String calendarLinkedCount(int count) {
    return 'Связанных событий: $count';
  }

  @override
  String calendarLastUpdated(String when) {
    return 'Последнее обновление: $when';
  }

  @override
  String get calendarChangesWaiting => 'Изменения ожидают обновления';

  @override
  String get calendarUpdateNow => 'Обновить сейчас';

  @override
  String get calendarManage => 'Управление подключением';

  @override
  String get calendarWorking => 'Обновление подключения календаря…';

  @override
  String get calendarRestoreAccess => 'Восстановить доступ';

  @override
  String get calendarUpdateFailed =>
      'Не удалось применить часть изменений. Выше показано последнее успешное обновление. Попробуйте ещё раз.';

  @override
  String get calendarRemovalPending => 'Ожидается удаление';

  @override
  String calendarRemoveFailed(int count) {
    return 'Не удалось удалить событий: $count. Автоматические обновления остановлены. Повторите удаление или отключите календарь, сохранив оставшиеся события.';
  }

  @override
  String get calendarSaveFailed =>
      'Не удалось сохранить изменение. Проверьте настройки подключения и попробуйте ещё раз.';

  @override
  String get calendarNoWritable =>
      'Нет доступных для записи календарей. Добавьте календарь в настройках устройства и попробуйте ещё раз.';

  @override
  String get calendarChangeDestination => 'Изменить календарь назначения';

  @override
  String get calendarChooseDestination => 'Выберите календарь';

  @override
  String get calendarMoveHelp =>
      'Связанные события будут перенесены в новый календарь. Остальные останутся на месте. Текущая настройка автоматических обновлений сохранится.';

  @override
  String calendarSetupCount(int count) {
    return 'Будут опубликованы запланированные элементы: $count. Существующие связи будут использованы повторно, если доступны.';
  }

  @override
  String get calendarMoveEvents => 'Перенести связанные события';

  @override
  String get calendarConnectAndAdd => 'Подключить и добавить события';

  @override
  String get calendarDisconnect => 'Отключить календарь';

  @override
  String get calendarDisconnectQuestion => 'Отключить календарь?';

  @override
  String get calendarDisconnectHelp =>
      'Выберите, что делать со связанными событиями. Элементы Trayzero и остальные события сохранятся.';

  @override
  String get calendarKeepEvents => 'Сохранить события в календаре';

  @override
  String get calendarKeepHelp =>
      'Остановить обновления и сохранить события. При повторном подключении связи можно использовать снова.';

  @override
  String calendarRemoveEvents(int count) {
    return 'Удалить связанные события: $count';
  }

  @override
  String get calendarRemoveHelp =>
      'Удаляются только события этого подключения. Неудачные удаления можно повторить.';

  @override
  String get calendarHowItWorks => 'Как работают связанные события';

  @override
  String get calendarRules =>
      'Trayzero публикует запланированные элементы Календаря в выбранный календарь устройства. Обычные сроки задач не включаются.\n\nРедактируйте названия, заметки, время и повторения в Trayzero. Обновление может перезаписать изменения из приложения календаря. Сейчас события длятся один час.\n\nЗавершение, удаление в корзину или перенос элемента из Календаря удаляет связанное событие при следующем обновлении. Повторяющаяся серия переходит к следующему событию.\n\nПауза сохраняет события и связи. При отключении можно сохранить или удалить связанные события. Отключение никогда не удаляет элементы Trayzero.\n\nУ пунктов с отметкой «Просто прийти» событие сохраняется после того, как оно прошло.';

  @override
  String get calendarBringEvents => 'Импортировать события в Trayzero';

  @override
  String get calendarImportCopies =>
      'Выберите события для копирования во Входящие или Календарь. Копии не отражают последующие изменения оригиналов. Оригиналы остаются без изменений.';

  @override
  String get calendarChooseEvents => 'Выбрать события';

  @override
  String get calendarImportSource => 'Выбрать исходный календарь';

  @override
  String get calendarImportDestination => 'Добавить выбранные события в';

  @override
  String calendarAddSelected(int count) {
    return 'Добавить событий: $count';
  }

  @override
  String get calendarNoImportEvents =>
      'Нет новых событий для импорта. Уже добавленные или связанные с Trayzero события исключены. Период: последние 7 дней и следующий год.';

  @override
  String get calendarImportFailed =>
      'Не удалось импортировать события. Проверьте доступ к календарю и попробуйте ещё раз.';

  @override
  String get calendarDeviceHelp =>
      'Используется календарь устройства. Аккаунт Trayzero не нужен. Общий календарь могут видеть другие люди с доступом к нему.';

  @override
  String planFollowUpOnDate(String date) {
    return 'Связаться $date';
  }

  @override
  String planScheduledOnDate(String date) {
    return 'Запланировано на $date';
  }

  @override
  String get rateTrayzero => 'Оценить Trayzero';

  @override
  String get sendFeedback => 'Отправить отзыв';

  @override
  String get feedbackEmailSubject => 'Отзыв о Trayzero';

  @override
  String get referenceBrowse => 'Посмотреть все';

  @override
  String referenceBrowseCount(int count) {
    return 'Все справочные материалы ($count)';
  }

  @override
  String get referenceNewSection => 'Новый раздел';

  @override
  String get referenceFile => 'Выбрать раздел';

  @override
  String get referenceSectionLabel => 'Раздел';

  @override
  String get referenceAll => 'Все материалы';

  @override
  String get referenceUnfiled => 'Без раздела';

  @override
  String get referenceLoadError => 'Не удалось загрузить материалы.';

  @override
  String backupReferenceSections(int count) {
    return 'Разделы материалов ($count)';
  }

  @override
  String get somedayNoSection => 'Без раздела';

  @override
  String get somedayMoveToSection => 'Переместить в раздел';

  @override
  String get somedayMoveToSectionAction => 'Переместить в раздел…';

  @override
  String get somedayOpenList => 'Открыть «Когда-нибудь / Может быть»';

  @override
  String somedaySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раздела',
      many: '$count разделов',
      few: '$count раздела',
      one: '$count раздел',
    );
    return '$_temp0';
  }

  @override
  String somedayRemoveSectionBody(int count) {
    return 'Окажутся без раздела: $count.';
  }

  @override
  String get somedaySectionLabel => 'Раздел «Когда-нибудь»';

  @override
  String backupSomedaySections(int count) {
    return 'Разделы «Когда-нибудь» ($count)';
  }

  @override
  String get prioritySection => 'Приоритет';

  @override
  String get actionPriorities => 'Использовать приоритеты действий';

  @override
  String get actionPrioritiesDescription =>
      'Назначайте приоритет при уточнении и сортируйте следующие действия по важности.';

  @override
  String get highestPriorityFirst => 'Сначала высокий приоритет';

  @override
  String get usualOrder => 'Обычный порядок';

  @override
  String get priorityLow => 'Низкий';

  @override
  String get priorityMedium => 'Средний';

  @override
  String get priorityHigh => 'Высокий';

  @override
  String priorityLabel(String level) {
    return 'Приоритет: $level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return 'Что дальше с проектом «$project»?';
  }

  @override
  String get nextStepPromptMessage =>
      'Это был последний открытый шаг в проекте. Добавьте следующее действие, чтобы проект не застопорился.';

  @override
  String get nextStepPromptCompleteProject => 'Завершить проект';

  @override
  String get nextStepPromptNotNow => 'Не сейчас';

  @override
  String get projectAddReference => 'Добавить справочный материал';

  @override
  String projectReferenceCount(int count) {
    return 'Справочные материалы ($count)';
  }

  @override
  String projectShowAllReferences(int count) {
    return 'Показать все материалы ($count)';
  }

  @override
  String get projectShowFewerReferences => 'Показать меньше материалов';

  @override
  String get projectRemoveReference => 'Убрать из проекта';

  @override
  String get projectReferenceRemoved =>
      'Материал убран из проекта, но остался в справочных материалах.';

  @override
  String get projectDeleteReference => 'Удалить справочный материал';

  @override
  String get projectDeleteReferenceTitle => 'Удалить справочный материал?';

  @override
  String get projectDeleteReferenceBody =>
      'Справочный материал и все его вложения будут удалены без возможности восстановления.';

  @override
  String get trayzeroHelp => 'Справка Trayzero';

  @override
  String get appointmentSwitch => 'Просто прийти';

  @override
  String get appointmentSwitchHelp => 'Завершается само, когда пройдёт';

  @override
  String get clarifyAppointmentDoor =>
      'Встреча или событие, на котором нужно быть';

  @override
  String get clarifyAppointmentQuestion =>
      'Это встреча или событие, на котором нужно быть?';

  @override
  String get clarifyAppointment => 'Встреча';

  @override
  String get calendarLengthOther => 'Другая';

  @override
  String get calendarLengthOtherTitle => 'Длительность в минутах';

  @override
  String calendarLengthOtherError(int max) {
    return 'Введите от 1 до $max минут';
  }

  @override
  String get allDaySwitch => 'Весь день';

  @override
  String get allDaySwitchHelp => 'На день, а не на время';

  @override
  String get unscheduleTooltip => 'Убрать из календаря';

  @override
  String get unscheduledSnackbar =>
      'Убрано из календаря. Перемещено в Следующие действия.';

  @override
  String get calendarLengthHint =>
      'Также задаёт длительность. Без значения — 1 час.';

  @override
  String get reviewCalendarLookBack =>
      'Последние 7 дней: что-то нужно довести до конца?';

  @override
  String get reviewCalendarAhead => 'Открытые и предстоящие';

  @override
  String get shareLinkBroken =>
      'Ссылка на общий список неполная или требует более новой версии Trayzero.';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пункта запланировано или со сроком',
      many: '$count пунктов запланировано или со сроком',
      few: '$count пункта запланировано или со сроком',
      one: '$count пункт запланирован или со сроком',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать ещё $count',
      many: 'Показать ещё $count',
      few: 'Показать ещё $count',
      one: 'Показать ещё $count',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => 'Показать меньше';

  @override
  String get datePickerAddTime => 'Добавить время';

  @override
  String datePickerNoTimeHelp(String time) {
    return 'Без времени напоминание придёт в $time';
  }

  @override
  String get datePickerRemoveTime => 'Убрать время';

  @override
  String get projectSetupFirstActionHint =>
      'Добавьте первое следующее действие. У каждого шага может быть свой срок.';

  @override
  String get syncTitle => 'Синхронизация устройств';

  @override
  String get syncRowOn => 'Включена';

  @override
  String get syncNeedsAttention => 'Требует внимания';

  @override
  String get syncIntro =>
      'Пусть Trayzero выглядит одинаково на телефоне, планшете и компьютере. Изменения передаются через выбранную вами папку, например такую, которую поддерживает в актуальном состоянии Syncthing, и шифруются, так что прочесть их могут только ваши устройства. Серверы Trayzero в этом не участвуют.';

  @override
  String get syncDeviceNameLabel => 'Название этого устройства';

  @override
  String get syncChooseFolder => 'Выбрать папку синхронизации';

  @override
  String get syncChooseFolderHelp =>
      'Для начала выберите пустую папку или папку, с которой уже синхронизируются другие ваши устройства.';

  @override
  String get syncCreateTitle => 'Начать синхронизацию здесь?';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzero подготовит папку «$folder» для синхронизации и добавит в неё списки с этого устройства. Чтобы добавить другие устройства, выберите на них ту же папку.';
  }

  @override
  String get syncCreateAction => 'Начать синхронизацию';

  @override
  String get syncKeySavePrompt =>
      'Синхронизация включена. Сохраните ключ синхронизации в надёжном месте: он позволяет подключить устройство, когда других нет под рукой.';

  @override
  String get syncJoinTitle => 'Подключите свои устройства';

  @override
  String get syncJoinWaiting =>
      'Откройте Trayzero на одном из других устройств и перейдите в Ещё → Синхронизация устройств. Оно спросит, пускать ли это устройство.';

  @override
  String get syncJoinCompareCode =>
      'Убедитесь, что на другом устройстве показан тот же код, и подтвердите там.';

  @override
  String get syncJoinDeclined =>
      'Другое устройство отклонило запрос. Можно попробовать снова.';

  @override
  String get syncJoined =>
      'Это устройство теперь синхронизируется с остальными.';

  @override
  String get syncJoinWithKey => 'Использовать ключ синхронизации';

  @override
  String get syncKeyFieldLabel => 'Ключ синхронизации';

  @override
  String get syncKeyInvalid =>
      'Это не ключ синхронизации Trayzero. Проверьте, нет ли опечатки.';

  @override
  String get syncKeyWrong =>
      'Этот ключ не открывает синхронизацию в этой папке.';

  @override
  String get syncJoinAction => 'Подключиться';

  @override
  String get syncNewerFormat =>
      'Другое устройство использует более новую версию Trayzero. Сначала обновите Trayzero на этом устройстве.';

  @override
  String get syncSyncing => 'Синхронизация…';

  @override
  String syncLastSynced(String time) {
    return 'Последняя синхронизация: $time';
  }

  @override
  String get syncNotYet => 'Ещё не синхронизировано';

  @override
  String get syncSyncedJustNow => 'Синхронизировано только что';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return 'Синхронизировано $minutes мин назад';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours часа',
      many: '$hours часов',
      few: '$hours часа',
      one: '$hours час',
    );
    return 'Синхронизировано $_temp0 назад';
  }

  @override
  String get syncSidebarNeedsAttention => 'Синхронизация требует внимания';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '«$device»: последняя синхронизация $date';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count устройства давно не синхронизировалось',
      many: '$count устройств давно не синхронизировались',
      few: '$count устройства давно не синхронизировались',
      one: '$count устройство давно не синхронизировалось',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return 'Изменения с устройства «$device» после $date могут отсутствовать.';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Последние изменения с $count устройства могут отсутствовать.',
      many: 'Последние изменения с $count устройств могут отсутствовать.',
      few: 'Последние изменения с $count устройств могут отсутствовать.',
      one: 'Последние изменения с $count устройства могут отсутствовать.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Синхронизировать сейчас';

  @override
  String get syncFolderLabel => 'Папка';

  @override
  String get syncChooseFolderAgain => 'Выбрать папку снова';

  @override
  String get syncDevices => 'Устройства';

  @override
  String get syncThisDevice => 'Это устройство';

  @override
  String syncLastSeen(String time) {
    return 'Последний раз в сети: $time';
  }

  @override
  String syncRequestTitle(String name) {
    return '«$name» хочет подключиться';
  }

  @override
  String get syncRequestReview => 'Проверить';

  @override
  String syncApproveTitle(String name) {
    return 'Пустить «$name»?';
  }

  @override
  String syncApproveWaiting(String name) {
    return 'Ждём, когда «$name» покажет свой код…';
  }

  @override
  String syncApproveCompare(String name) {
    return 'Подтверждайте, только если «$name» показывает тот же код.';
  }

  @override
  String get syncApprove => 'Подтвердить';

  @override
  String get syncDecline => 'Отклонить';

  @override
  String get syncApproveElsewhere => 'Другое ваше устройство уже ответило.';

  @override
  String syncApproveWithdrawn(String name) {
    return '«$name» отозвало запрос.';
  }

  @override
  String syncApproved(String name) {
    return '«$name» теперь может синхронизироваться.';
  }

  @override
  String get syncShowKey => 'Показать ключ синхронизации';

  @override
  String get syncKeyExplain =>
      'С этим ключом устройство можно подключить, даже когда других нет под рукой. Храните его в тайне: любой, у кого есть ключ и папка, сможет прочитать ваши списки.';

  @override
  String get syncCopyKey => 'Копировать ключ';

  @override
  String get syncKeyCopied => 'Ключ синхронизации скопирован';

  @override
  String get syncLeave => 'Остановить синхронизацию на этом устройстве';

  @override
  String get syncLeaveBody =>
      'Ваши списки останутся на этом устройстве, а остальные устройства продолжат синхронизироваться без него. Чтобы снова синхронизироваться, подключитесь заново.';

  @override
  String get syncLeaveAction => 'Остановить синхронизацию';

  @override
  String get syncReidentified =>
      'Это устройство восстановлено из копии, поэтому теперь синхронизируется как новое.';

  @override
  String get syncIssueLocation =>
      'Trayzero не может открыть папку синхронизации. Возможно, её переместили или доступ был отозван.';

  @override
  String get syncIssueMissingKey =>
      'На этом устройстве больше нет ключа синхронизации, например после восстановления. Остановите синхронизацию здесь и подключитесь заново.';

  @override
  String get syncIssueDifferentSpace =>
      'В папке теперь другая синхронизация. Выберите папку синхронизации снова.';

  @override
  String get syncIssueDamaged =>
      'Файл в папке синхронизации пока нельзя прочитать. Если папка ещё копируется, это пройдёт само.';

  @override
  String get syncIssueFailed =>
      'Последняя синхронизация не завершилась. Trayzero попробует снова.';

  @override
  String get syncActionFailed => 'Не получилось. Попробуйте ещё раз.';

  @override
  String get syncWrongFolder => 'В этой папке другая синхронизация.';

  @override
  String get syncDeviceNameAndroid => 'Телефон Android';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'ПК с Windows';

  @override
  String get syncDeviceNameLinux => 'Компьютер с Linux';

  @override
  String get syncRenameTitle => 'Переименовать это устройство';

  @override
  String get syncKeyQrHint =>
      'Подключаемое устройство может отсканировать этот код вместо ввода ключа.';

  @override
  String get syncKeyQrLabel => 'QR-код ключа синхронизации';

  @override
  String get syncScanKey => 'Сканировать QR-код';

  @override
  String get syncScanTitle => 'Сканирование ключа синхронизации';

  @override
  String get syncScanHint =>
      'Наведите камеру на QR-код, который показывает «Показать ключ синхронизации» на устройстве, уже участвующем в синхронизации.';

  @override
  String get syncScanNotKey =>
      'Этот QR-код не является ключом синхронизации Trayzero.';

  @override
  String get syncScanDenied =>
      'Trayzero нужен доступ к камере, чтобы отсканировать код. Разрешите его в настройках устройства или введите ключ вручную.';

  @override
  String get syncScanUnavailable => 'Камера недоступна. Введите ключ вручную.';

  @override
  String get syncScanType => 'Ввести ключ вручную';

  @override
  String get syncJoinHasData =>
      'На этом устройстве уже есть собственные списки. Что с ними сделать, когда оно присоединится к вашим другим устройствам?';

  @override
  String get syncJoinMerge => 'Объединить';

  @override
  String get syncJoinMergeHelp =>
      'Добавить то, что здесь, к спискам ваших других устройств. Если на них уже есть тот же элемент, сохранится их версия. Элементы, созданные отдельно на каждом устройстве, останутся отдельными. Сначала сохраняется резервная копия.';

  @override
  String get syncJoinReplace => 'Заменить данные этого устройства';

  @override
  String get syncJoinReplaceHelp =>
      'Удалить то, что есть на этом устройстве, и использовать вместо этого списки ваших других устройств. Сначала сохраняется резервная копия.';

  @override
  String get syncReplaceTitle => 'Заменить данные этого устройства?';

  @override
  String get syncReplaceBody =>
      'Всё, что есть в Trayzero на этом устройстве (элементы, проекты, контексты, теги и вложения), будет удалено и заменено списками с ваших других устройств. Настройки, параметры напоминаний и выбор календарей на этом устройстве сохранятся.';

  @override
  String syncReplaceBackupFolder(String folder) {
    return 'Перед удалением Trayzero сохранит резервную копию этого устройства в вашей папке резервных копий «$folder».';
  }

  @override
  String get syncReplaceBackupShare =>
      'Перед удалением Trayzero откроет меню «Поделиться», чтобы вы сохранили резервную копию этого устройства в надёжном месте. Если закрыть его без сохранения, ничего не изменится.';

  @override
  String get syncReplaceBackupFile =>
      'Перед удалением Trayzero спросит, куда сохранить резервную копию этого устройства. Если отменить, ничего не изменится.';

  @override
  String get syncReplaceAction => 'Сохранить копию и заменить';

  @override
  String syncReplacedInFolder(String folder) {
    return 'Теперь на этом устройстве списки ваших других устройств. Прежние данные сохранены в папке резервных копий «$folder». Вернуть их можно в разделе «Ещё» → «Резервные копии».';
  }

  @override
  String get syncReplacedSaved =>
      'Теперь на этом устройстве списки ваших других устройств. Сохраните только что созданную резервную копию: вернуть прежние данные можно в разделе «Ещё» → «Резервные копии».';

  @override
  String get syncReplaceNothing =>
      'Ваши другие устройства ещё не синхронизировали списки, поэтому нечем заменить данные этого устройства. Дайте одному из них сначала синхронизироваться или выберите «Объединить».';

  @override
  String get syncReplaceNotReady =>
      'Ваши другие устройства ещё готовят данные. Ничего не изменилось. Повторите попытку через несколько минут.';

  @override
  String get syncReplaceNoBackup =>
      'Резервная копия не была сохранена, поэтому ничего не изменилось.';

  @override
  String get syncReplaceSavedTitle => 'Резервная копия сохранена?';

  @override
  String get syncReplaceSavedBody =>
      'Меню «Поделиться» не может сказать, сохранён ли файл. Замена удаляет данные на этом устройстве, поэтому продолжайте, только если копия сохранена и её можно открыть снова.';

  @override
  String get syncReplaceSavedNo => 'Не сохранена';

  @override
  String get syncReplaceSavedYes => 'Да, сохранена';

  @override
  String get syncReplaceChanged =>
      'После создания копии на этом устройстве что-то отредактировали, поэтому ничего не изменено. Повторите попытку, чтобы создать новую копию.';

  @override
  String syncSafetyBackupFolder(String folder) {
    return 'Резервная копия будет сохранена в папке резервных копий «$folder».';
  }

  @override
  String get syncSafetyBackupShare =>
      'Trayzero откроет меню «Поделиться», чтобы вы сохранили резервную копию в надёжном месте. Если закрыть его без сохранения, ничего не изменится.';

  @override
  String get syncSafetyBackupStillGood =>
      'Только что сохранённая копия всё ещё актуальна, новая не нужна.';

  @override
  String get syncSafetyBackupFile =>
      'Trayzero спросит, куда сохранить резервную копию. Если отменить, ничего не изменится.';

  @override
  String get syncSafetyBackupSavedBody =>
      'Меню «Поделиться» не может сказать, сохранён ли файл. Продолжайте, только если копия сохранена и её можно открыть снова.';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count элемента с этого устройства добавлены в списки ваших других устройств.',
      many:
          '$count элементов с этого устройства добавлены в списки ваших других устройств.',
      few:
          '$count элемента с этого устройства добавлены в списки ваших других устройств.',
      one:
          '$count элемент с этого устройства добавлен в списки ваших других устройств.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count элемента отличались на ваших других устройствах — теперь здесь их версия.',
      many:
          '$count элементов отличались на ваших других устройствах — теперь здесь их версия.',
      few:
          '$count элемента отличались на ваших других устройствах — теперь здесь их версия.',
      one:
          '$count элемент отличался на ваших других устройствах — теперь здесь их версия.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return 'Резервная копия, сделанная до подключения, лежит в папке резервных копий «$folder». Вернуть данные можно в разделе «Ещё» → «Резервные копии».';
  }

  @override
  String get syncMergeBackupSaved =>
      'Сохраните резервную копию, сделанную до подключения: вернуть данные можно в разделе «Ещё» → «Резервные копии».';

  @override
  String get syncRestoreAllDevices =>
      'Синхронизация включена, поэтому восстановление затронет все синхронизируемые устройства: версия каждого элемента из копии заменит их версию. Сначала сохраняется резервная копия этого устройства.';

  @override
  String get syncSetupIntro =>
      'Синхронизируйте списки Trayzero между устройствами. Выберите способ подключения устройств.';

  @override
  String get syncSharedFolder => 'Общая папка';

  @override
  String get syncLanTitle => 'Локальная сеть Wi-Fi';

  @override
  String get syncBluetoothFallback => 'Резервный Bluetooth';

  @override
  String get syncBluetoothHostHelp =>
      'Использовать Bluetooth, когда устройства поблизости не могут подключиться к этому Mac по Wi-Fi.';

  @override
  String get syncBluetoothHostFailed =>
      'Включите Bluetooth и разрешите Trayzero в Системных настройках Mac, затем повторите попытку.';

  @override
  String get syncBluetoothPermissionHelp =>
      'Разрешите Trayzero доступ к Bluetooth для синхронизации с Mac или подключите оба устройства к одной сети Wi-Fi.';

  @override
  String get syncBluetoothOffHelp =>
      'Включите Bluetooth на обоих устройствах или снова подключите их к одной сети Wi-Fi.';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero не удалось проверить подлинность этого Mac. Убедитесь, что подключаетесь к тому Mac, с которым было сопряжение.';

  @override
  String get syncBluetoothQrHelp =>
      'Wi-Fi недоступен. Держите мобильное устройство рядом с этим Mac с включённым Bluetooth.';

  @override
  String get syncBluetoothRunning => 'Синхронизация по Bluetooth';

  @override
  String get syncBluetoothSynced => 'Синхронизировано по Bluetooth';

  @override
  String get syncLanHost => 'Запустить синхронизацию на этом Mac';

  @override
  String get syncLanHostHelp =>
      'Подключите мобильное устройство к той же сети Wi-Fi.';

  @override
  String get syncLanScan => 'Сканировать QR-код подключения';

  @override
  String get syncLanScanHint =>
      'Подключитесь к той же сети Wi-Fi и отсканируйте код подключения из Trayzero на Mac.';

  @override
  String get syncLanScanInvalid =>
      'Это не QR-код подключения Trayzero по Wi-Fi.';

  @override
  String get syncLanCameraDenied =>
      'Разрешите Trayzero доступ к камере в настройках устройства, чтобы отсканировать код подключения.';

  @override
  String get syncLanCameraUnavailable =>
      'Trayzero не удалось открыть камеру. Закройте другие приложения, использующие камеру, и повторите попытку.';

  @override
  String get syncLanPairDevice => 'Подключить мобильное устройство';

  @override
  String get syncLanQrHint =>
      'Отсканируйте код камерой Android или через WeChat. Также можно открыть синхронизацию устройств в Trayzero и нажать «Подключиться к Mac».';

  @override
  String get syncLanQrLegacy => 'Показать код для старых версий Trayzero';

  @override
  String get syncLanQrLegacyHint =>
      'На мобильном устройстве откройте синхронизацию устройств в Trayzero и нажмите «Подключиться к Mac», чтобы отсканировать этот код.';

  @override
  String get syncLanQrLabel => 'QR-код подключения Trayzero по Wi-Fi';

  @override
  String get syncLanNewCode => 'Новый код';

  @override
  String get syncLanJoinTitle =>
      'Присоединиться к пространству синхронизации Mac?';

  @override
  String get syncLanJoinFailed =>
      'Не удалось подключиться к Mac. Оставьте Trayzero открытым на Mac, проверьте, что оба устройства в одной сети Wi-Fi, и попробуйте новый код.';

  @override
  String get syncLanHostStatus =>
      'Во время синхронизации Mac должен быть активен, а Trayzero — открыт.';

  @override
  String get syncLanHostUnavailable =>
      'Не удалось запустить синхронизацию по Wi-Fi на этом Mac. Проверьте сетевое подключение и разрешите Trayzero доступ к локальной сети в системных настройках.';

  @override
  String get syncLanAccessRevoked =>
      'У этого устройства Android больше нет доступа. Остановите синхронизацию на нём и отсканируйте новый код подключения на Mac.';

  @override
  String get syncLanRetryWifi => 'Повторить по Wi-Fi';

  @override
  String get syncLanReconnect => 'Переподключиться по QR-коду';

  @override
  String get syncLanReconnectFailed =>
      'Не удалось восстановить подключение. Используйте новый код с того Mac, к которому вы подключались, и проверьте, что оба устройства в одной сети Wi-Fi.';

  @override
  String get syncLanNoPeers => 'Устройства iOS / Android пока не подключены';

  @override
  String syncLanRemove(String device) {
    return 'Удалить «$device»';
  }

  @override
  String get syncLanRemoveHelp =>
      'Устройство потеряет доступ к синхронизации с этим Mac по Wi-Fi. Списки на устройстве сохранятся.';

  @override
  String get syncLanStopHostingHelp =>
      'Устройства iOS / Android перестанут синхронизироваться с этим Mac. Списки на каждом из устройств сохранятся.';

  @override
  String get syncLanDevicesHeading => 'Синхронизация с мобильными устройствами';

  @override
  String get syncLanMacHeading => 'Синхронизация с Mac';

  @override
  String get syncLanConnectMac => 'Подключиться к Mac';

  @override
  String get syncLanRequirements =>
      'Не давайте Mac уснуть и держите Trayzero открытым. Используйте одну сеть Wi-Fi или будьте рядом с включённым Bluetooth.';

  @override
  String get syncLanLinuxRequirements =>
      'Не давайте этому компьютеру уснуть и держите Trayzero открытым. Используйте одну сеть Wi-Fi или локальную сеть. Если включён брандмауэр, разрешите TCP-порт 43871.';

  @override
  String get syncLanLinuxHostStatus =>
      'Во время синхронизации этот компьютер должен быть активен, а Trayzero — открыт.';

  @override
  String get syncLanLinuxHostUnavailable =>
      'Не удалось запустить синхронизацию по Wi-Fi на этом компьютере. Проверьте сетевое подключение и повторите попытку.';

  @override
  String get syncLanLinuxRemoveHelp =>
      'Устройство потеряет доступ к синхронизации с этим компьютером по Wi-Fi. Списки на устройстве сохранятся.';

  @override
  String get syncLanPhoneSetupHint =>
      'На Mac откройте Trayzero → Настройки → Данные → Синхронизация устройств и выберите «Подключить мобильное устройство» или «Добавить устройство».';

  @override
  String get syncLanScanMac => 'Отсканируйте код на Mac';

  @override
  String get syncLanScanWithDevice => 'Отсканируйте мобильным устройством';

  @override
  String get syncLanConnecting => 'Подключение к Mac…';

  @override
  String get syncLanFirstSync => 'Первая синхронизация';

  @override
  String get syncLanFirstSyncHelp =>
      'Держите Trayzero открытым, пока мобильное устройство и Mac обмениваются списками.';

  @override
  String get syncLanMergeHelp =>
      'Списки на обоих устройствах сохранятся и будут синхронизироваться вместе. Если на обоих есть один и тот же пункт, сохранится версия другого устройства. Пункты, созданные отдельно, останутся отдельными. Сначала сохраняется резервная копия этого устройства.';

  @override
  String get syncMergeKeepsAwayChanges =>
      'Изменения, сделанные здесь после того, как это устройство перестало синхронизироваться, сохранятся, если они новее.';

  @override
  String get syncLanPairAndSync => 'Подключить и синхронизировать';

  @override
  String get syncLanPairIssue => 'Не удалось подключиться к Mac';

  @override
  String get syncLanScanAgain => 'Сканировать новый код';

  @override
  String get syncLanOpenSettings => 'Открыть настройки приложения';

  @override
  String get syncLanCodeExpired => 'Код подключения истёк';

  @override
  String get syncLanCodeExpiredHelp =>
      'Обновите код подключения на Mac и отсканируйте новый здесь.';

  @override
  String get syncLanHostExpiredHelp =>
      'Обновите код, чтобы отправить мобильному устройству новое приглашение.';

  @override
  String syncLanCodeCountdown(String time) {
    return 'Код истечёт через $time';
  }

  @override
  String syncLanPeerPaired(String device) {
    return 'Устройство «$device» подключено';
  }

  @override
  String syncLanPeerSynced(String device) {
    return 'Устройство «$device» завершило первую синхронизацию';
  }

  @override
  String get syncLanPairMoreHelp =>
      'Можно закрыть это окно или добавить ещё одно устройство.';

  @override
  String get syncProgressConnected => 'Подключено';

  @override
  String get syncProgressSending => 'Отправка ваших списков';

  @override
  String get syncProgressReceiving => 'Получение изменений';

  @override
  String get syncProgressFiles => 'Вложения';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count обновления',
      many: '$count обновлений',
      few: '$count обновления',
      one: '$count обновление',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      'От другого устройства давно ничего не приходит. Проверьте, что Trayzero на нём открыт, а экран включён.';

  @override
  String syncProgressTook(String duration) {
    return 'Заняло $duration';
  }

  @override
  String get syncProgressDoneTitle => 'Ваши списки синхронизированы';

  @override
  String get syncLanAddDevice => 'Добавить устройство';

  @override
  String get syncLanReady => 'Готово к синхронизации';

  @override
  String syncLanWaitingForMac(String device) {
    return 'Ожидание устройства «$device»';
  }

  @override
  String syncLanSyncedWith(String device) {
    return 'Списки синхронизированы с устройством «$device»';
  }

  @override
  String get syncLanWaitingHelp =>
      'Не давайте Mac уснуть и держите Trayzero открытым. Подключитесь к одной сети Wi-Fi или поднесите устройства ближе друг к другу с включённым Bluetooth.';

  @override
  String syncLanAccessTitle(String device) {
    return 'Разрешите доступ для синхронизации с «$device»';
  }

  @override
  String get syncLanAccessTitleAny => 'Разрешите доступ для синхронизации';

  @override
  String syncLanAccessHelp(String device) {
    return 'Android требуется ваше согласие, чтобы Trayzero мог подключиться к «$device» по Wi-Fi.';
  }

  @override
  String get syncLanAccessHostHelp =>
      'Android требуется ваше согласие, чтобы другие ваши устройства могли подключаться к этому по Wi-Fi.';

  @override
  String get syncLanAccessBlockedHelp =>
      'Включите «Устройства поблизости» для Trayzero в настройках.';

  @override
  String get syncLanAllowAccess => 'Разрешить доступ';

  @override
  String get syncLanAccessHintMac =>
      'Android спросит об устройствах поблизости. Это нужно Trayzero, чтобы подключиться к вашему Mac по Wi-Fi.';

  @override
  String get syncLanAccessHintDevice =>
      'Android спросит об устройствах поблизости. Это нужно Trayzero, чтобы подключиться к другому устройству по Wi-Fi.';

  @override
  String get syncLanNeedsAccess => 'Нужен доступ';

  @override
  String get syncLanNoWifiTitle => 'Подключитесь к Wi-Fi для синхронизации';

  @override
  String syncLanNoWifiHelp(String device) {
    return 'Используйте ту же сеть Wi-Fi, что и «$device». Синхронизация начнётся сама после подключения.';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      'Подключитесь к Wi-Fi или включите точку доступа на этом устройстве и подключите к ней другие свои устройства. После этого синхронизация начнётся сама.';

  @override
  String get syncLanNoWifiHostStartHelp =>
      'Подключитесь к Wi-Fi или включите точку доступа на этом устройстве и подключите к ней другое устройство.';

  @override
  String get syncLanNoWifiPairHelp =>
      'Используйте ту же сеть Wi-Fi, что и устройство, показывающее код.';

  @override
  String get syncLanOpenWifiSettings => 'Открыть настройки Wi-Fi';

  @override
  String syncLanNotFound(String device) {
    return 'Не удалось найти «$device»';
  }

  @override
  String get syncLanNotFoundHelp =>
      'Откройте на нём Trayzero и проверьте, что оно в той же сети Wi-Fi. Это устройство продолжает поиск, пока Trayzero открыт.';

  @override
  String syncLanLookingFor(String device) {
    return 'Поиск устройства «$device»…';
  }

  @override
  String get syncLanTryAgain => 'Повторить';

  @override
  String get syncLanBluetoothAllowHelp =>
      'Можно также разрешить доступ к Bluetooth, чтобы синхронизироваться без Wi-Fi.';

  @override
  String get syncLanBluetoothOffHelp =>
      'Можно также включить Bluetooth на обоих устройствах, чтобы синхронизироваться без Wi-Fi.';

  @override
  String get syncLanOpenBluetoothSettings => 'Открыть настройки Bluetooth';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Этот телефон отключён',
      'other': 'Это устройство отключено',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Ваши списки по-прежнему на этом телефоне.',
      'other': 'Ваши списки по-прежнему на этом устройстве.',
    });
    return 'Его удалили на устройстве «$device». $_temp0';
  }

  @override
  String get syncLanWrongCodeTitle => 'Этот код с другого устройства';

  @override
  String syncLanWrongCodeHelp(String device) {
    return 'Отсканируйте код, который показывает «$device».';
  }

  @override
  String get syncLanScanSameAgain => 'Сканировать ещё раз';

  @override
  String get syncLanChangesSaved =>
      'Ваши изменения сохранены на этом устройстве.';

  @override
  String get syncLanDisconnected => 'Отключено от Mac';

  @override
  String get syncLanPairAgain => 'Подключить снова';

  @override
  String get syncLanPairAgainHelp =>
      'Ваши списки остаются на этом устройстве. Откройте настройку, чтобы отсканировать новый код с Mac.';

  @override
  String get syncLanReturnToSetup => 'Открыть настройку';

  @override
  String syncLanManagePeer(String device) {
    return 'Управление устройством «$device»';
  }

  @override
  String get syncLanNoPeerReport => 'Подтверждения синхронизации пока нет';

  @override
  String get syncSetUp => 'Настроить';

  @override
  String get assistantsTitle => 'ИИ-ассистенты';

  @override
  String get assistantsRowOn => 'Вкл.';

  @override
  String get assistantsIntro =>
      'Позвольте Claude Code, Codex, Claude Desktop и другим ИИ-приложениям на этом компьютере читать ваши списки, добавлять во Входящие и, если вы разрешите, изменять элементы.';

  @override
  String get assistantsSwitch => 'Использовать ИИ-ассистентов';

  @override
  String get assistantsCardLocalTitle => 'Работает на этом компьютере';

  @override
  String get assistantsCardLocalBody =>
      'Ассистенты подключаются к Trayzero здесь, а не к серверу. Без аккаунта Trayzero, ничего не отправляется в Trayzero.';

  @override
  String get assistantsCardProviderTitle =>
      'Поставщик ассистента видит то, что он читает';

  @override
  String get assistantsCardProviderBody =>
      'Задачи, которые читает ассистент, уходят в его ИИ-сервис, например Anthropic или OpenAI.';

  @override
  String get assistantsCardApproveTitle => 'Вы одобряете каждое приложение';

  @override
  String get assistantsCardApproveBody =>
      'Каждое приложение спрашивает один раз и получает свой уровень доступа. Его можно отключить в любой момент.';

  @override
  String get assistantsCanDoHeading => 'Что может ассистент';

  @override
  String get assistantsCanRead => 'Чтение';

  @override
  String get assistantsCanReadBody =>
      'Входящие, следующие действия, Сегодня, проекты, Ожидание, Когда-нибудь, поиск и сводка для обзора.';

  @override
  String get assistantsCanCapture => 'Сбор';

  @override
  String get assistantsCanCaptureBody =>
      'Добавлять элементы во Входящие и больше никуда. Разбираете их по-прежнему вы.';

  @override
  String get assistantsNever =>
      'Ассистенты никогда ничего не удаляют и не видят ваши резервные копии и ключ синхронизации.';

  @override
  String get assistantsUnavailable =>
      'В этой сборке Trayzero нельзя включить ИИ-ассистентов.';

  @override
  String get assistantsReasonNotOfficial =>
      'Эта копия Trayzero не является официальной сборкой. Установите официальную, чтобы использовать ИИ-ассистентов.';

  @override
  String get assistantsReasonIncomplete =>
      'Часть Trayzero отсутствует. Переустановите Trayzero, чтобы использовать ИИ-ассистентов.';

  @override
  String get assistantsReasonMoveApp =>
      'Переместите Trayzero в папку «Программы» и откройте снова, чтобы использовать ИИ-ассистентов.';

  @override
  String get assistantsReasonPathTooLong =>
      'Путь к вашей домашней папке слишком длинный для локального подключения, которое используют ИИ-ассистенты.';

  @override
  String get assistantsReasonPackage =>
      'Другие приложения не могут подключиться к Trayzero, установленному как Flatpak, Snap или AppImage. Установите пакет .deb, чтобы использовать ИИ-ассистентов.';

  @override
  String get assistantsNotOnThisDesktop =>
      'ИИ-ассистенты пока недоступны на этом компьютере.';

  @override
  String get assistantsStartFailed =>
      'Trayzero не удалось начать ожидать ассистентов. Выключите и снова включите ИИ-ассистентов.';

  @override
  String get assistantsConnectHeading => 'Подключить приложение';

  @override
  String get assistantsConnectIntro =>
      'Выберите приложение. При первом подключении оно запросит доступ к Trayzero.';

  @override
  String get assistantsOtherApp => 'Другое приложение';

  @override
  String get assistantsStepRunInTerminal => 'Выполните это в терминале';

  @override
  String get assistantsStepAddConfig =>
      'Добавьте это в настройки MCP приложения';

  @override
  String get assistantsHintClaudeCode =>
      '--scope user делает Trayzero доступным во всех проектах.';

  @override
  String get assistantsHintCodex =>
      'Работает в Codex CLI, расширении Codex для IDE и приложении ChatGPT для компьютера: у них общие настройки.';

  @override
  String get assistantsHintClaudeDesktop =>
      'В Claude Desktop откройте Настройки, Разработчик, Изменить конфигурацию. Добавьте это в claude_desktop_config.json и перезапустите Claude Desktop.';

  @override
  String get assistantsHintCursor => 'Добавьте это в ~/.cursor/mcp.json.';

  @override
  String get assistantsHintOther =>
      'Любое приложение, которое запускает локальные MCP-серверы. ChatGPT и Claude в браузере и на телефоне этого не могут.';

  @override
  String get assistantsCopy => 'Копировать';

  @override
  String get assistantsCopied => 'Скопировано';

  @override
  String get assistantsStepAsk => 'Задайте вопрос';

  @override
  String get assistantsStepAskBody =>
      'Например: \"Что во Входящих Trayzero?\" или \"Добавь \'продлить паспорт\' во Входящие.\"';

  @override
  String get assistantsStepApprove => 'Одобрите здесь';

  @override
  String get assistantsStepApproveBody =>
      'Trayzero показывает, какое приложение запрашивает доступ, и даёт выбрать его уровень.';

  @override
  String get assistantsNoHelper =>
      'В этой сборке нет помощника trayzero-mcp, поэтому копировать пока нечего.';

  @override
  String assistantsSetupAdd(String app) {
    return 'Добавьте Trayzero в $app';
  }

  @override
  String get assistantsInstallClaudeDesktop => 'Установить в Claude Desktop';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      'Выберите, где сохранить файл настройки. Затем Claude Desktop откроет его и предложит установить.';

  @override
  String get assistantsAddToCursor => 'Добавить в Cursor';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor откроется и попросит подтверждение. Новые версии Cursor называются Grok Build.';

  @override
  String assistantsSetupFinish(String app) {
    return '$app открывается. Подтвердите добавление там, чтобы закончить.';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return '$app не удалось найти на этом компьютере. Установите приложение и повторите попытку или настройте его вручную.';
  }

  @override
  String get assistantsSetupNotSaved =>
      'Не удалось сохранить файл настройки. Выберите другую папку или настройте приложение вручную.';

  @override
  String get assistantsSetupNotOpened =>
      'Файл настройки сохранён, но Claude Desktop не смог его открыть. Перетащите файл на страницу «Расширения» в настройках Claude Desktop или настройте приложение вручную.';

  @override
  String get assistantsSetupByHand => 'Настроить вручную';

  @override
  String get assistantsSetupMoved =>
      'Если вы переместите Trayzero в другую папку, настройте приложения заново.';

  @override
  String get assistantsSetupHelp => 'Помощь с настройкой и решение проблем';

  @override
  String get assistantsConnectedHeading => 'Подключённые приложения';

  @override
  String get assistantsNoApps =>
      'Приложений пока нет. Каждое появится здесь после разрешения.';

  @override
  String get assistantsAccessRead => 'Только чтение';

  @override
  String get assistantsAccessReadBody => 'Просматривать списки и искать в них.';

  @override
  String get assistantsAccessCapture => 'Чтение и сбор';

  @override
  String get assistantsAccessCaptureBody =>
      'Также добавлять элементы во Входящие. Рекомендуется.';

  @override
  String get assistantsConnectedNow => 'Подключено сейчас';

  @override
  String assistantsLastUsed(String when) {
    return 'Последнее использование: $when';
  }

  @override
  String get assistantsNeverUsed => 'Ещё не использовалось';

  @override
  String get assistantsDisconnect => 'Отключить';

  @override
  String assistantsDisconnected(String app) {
    return '$app отключено. При следующем подключении оно спросит снова.';
  }

  @override
  String assistantsAccessFor(String app) {
    return 'Доступ для $app';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app хочет использовать Trayzero';
  }

  @override
  String assistantsApproveFrom(String path) {
    return 'Запущено из $path';
  }

  @override
  String get assistantsApproveQuestion => 'Что ему можно?';

  @override
  String get assistantsApproveWarning =>
      'Разрешайте только приложения, которые вы только что настроили. Неожиданный запрос может исходить от другой программы на этом компьютере.';

  @override
  String get assistantsAllow => 'Разрешить';

  @override
  String get assistantsDontAllow => 'Не разрешать';

  @override
  String get assistantsPhoneHeadline =>
      'Работайте со списками из Claude или Codex';

  @override
  String get assistantsPhoneLead =>
      'Спросите, что у вас на очереди, или добавляйте задачи прямо из чата. ИИ-приложения подключаются к Trayzero на компьютере, а то, что они добавят, синхронизируется с этим телефоном.';

  @override
  String get assistantsPhoneStepsHeading => 'Настройка в три шага';

  @override
  String get assistantsPhoneStepInstall => 'Установите Trayzero на компьютер';

  @override
  String get assistantsPhoneStepInstallBody =>
      'Mac или Linux, бесплатная предварительная версия.';

  @override
  String get assistantsPhoneStepTurnOn => 'Включите там ИИ-ассистентов';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      'Откройте «Настройки», затем «ИИ-ассистенты». Trayzero покажет шаги для вашего приложения.';

  @override
  String get assistantsPhoneStepSync => 'Синхронизируйте с этим телефоном';

  @override
  String get assistantsPhoneStepSyncBody =>
      'Чтобы добавленное ассистентом появилось здесь.';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return 'Синхронизация с $device';
  }

  @override
  String get assistantsPhoneSyncOn => 'Синхронизация устройств включена';

  @override
  String get assistantsPhoneSetUpSync => 'Настроить синхронизацию';

  @override
  String get assistantsPhoneSendLink => 'Отправить ссылку на компьютер';

  @override
  String assistantsPhoneShareText(String url) {
    return 'Настройка ИИ-ассистентов для Trayzero: $url';
  }

  @override
  String get assistantsPhoneShareSubject =>
      'Trayzero: настройка ИИ-ассистентов';

  @override
  String get assistantsPhoneOpenGuide => 'Открыть инструкцию';

  @override
  String get assistantsPhoneShareFailed =>
      'Не удалось поделиться ссылкой. Откройте инструкцию.';

  @override
  String get assistantsPhoneLabel =>
      'Элементы, добавленные ассистентом, показывают его имя, пока вы их не разберёте.';

  @override
  String addedByLabel(String app) {
    return 'Добавлено: $app';
  }

  @override
  String get assistantsAccessChange => 'Чтение и изменение';

  @override
  String get assistantsAccessChangeBody =>
      'Также изменять элементы и добавлять проекты. Каждое изменение вы сначала проверяете.';

  @override
  String get assistantsCanChange => 'Изменение';

  @override
  String get assistantsCanChangeBody =>
      'Завершать, переносить, датировать и править элементы и добавлять проекты, если вы разрешите. Каждое изменение вы сначала проверяете, если не отключите это.';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app: запрос на $count изменения',
      many: '$app: запрос на $count изменений',
      few: '$app: запрос на $count изменения',
      one: '$app: запрос на $count изменение',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app пишет';
  }

  @override
  String get assistantsReviewHint =>
      'Ничего не изменится, пока вы не примените. Через 2 минуты без ответа изменения отклоняются.';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Применить $count изменения',
      many: 'Применить $count изменений',
      few: 'Применить $count изменения',
      one: 'Применить $count изменение',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => 'Отклонить все';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field: было $from, станет $to';
  }

  @override
  String get assistantsReviewShowAll => 'Показать всё';

  @override
  String get assistantsReviewShowLess => 'Свернуть';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Применено $count изменения.',
      many: 'Применено $count изменений.',
      few: 'Применено $count изменения.',
      one: 'Применено $count изменение.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось применить $count изменения.',
      many: 'Не удалось применить $count изменений.',
      few: 'Не удалось применить $count изменения.',
      one: 'Не удалось применить $count изменение.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count изменения: вы правили их позже.',
      many: 'Осталось $count изменений: вы правили их позже.',
      few: 'Осталось $count изменения: вы правили их позже.',
      one: 'Осталось $count изменение: вы правили его позже.',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · используется: $apps';
  }

  @override
  String get assistantsMenuOpen => 'Открыть Trayzero';

  @override
  String get assistantsMenuQuit => 'Завершить Trayzero';

  @override
  String get quickCaptureSettingsGroup => 'Сбор из любого места';

  @override
  String get showInMenuBar => 'Показывать в строке меню';

  @override
  String get showInMenuBarDescription =>
      'Собирайте через значок в строке меню. После закрытия окна Trayzero продолжит работать там.';

  @override
  String get captureShortcut => 'Сочетание для сбора';

  @override
  String captureShortcutDescription(String shortcut) {
    return '$shortcut открывает поле сбора в любом приложении';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut занято другим приложением. Выберите другое сочетание.';
  }

  @override
  String get changeCaptureShortcut => 'Изменить сочетание…';

  @override
  String get recordShortcutTitle => 'Новое сочетание для сбора';

  @override
  String get recordShortcutBody =>
      'Нажмите новое сочетание с ⌘, ⌥ или ⌃. Esc — отмена.';

  @override
  String get useDefaultShortcut => 'По умолчанию';

  @override
  String get quickCaptureAdded => 'Добавлено во входящие';

  @override
  String get openTrayzero => 'Открыть Trayzero';

  @override
  String get quitTrayzero => 'Завершить Trayzero';

  @override
  String get batchSetContext => 'Задать контекст…';

  @override
  String get batchMoveToSomeday => 'Перенести в «Когда-нибудь / Может быть»';

  @override
  String get batchMoveToNextActions => 'Перенести в следующие действия';

  @override
  String get batchClearSelection => 'Снять выделение';

  @override
  String get batchDeleteConfirmBody =>
      'Они попадут в корзину. Сразу после этого действие можно отменить.';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пунктов убрано из проектов.',
      many: '$count пунктов убрано из проектов.',
      few: '$count пункта убрано из проектов.',
      one: '$count пункт убран из проекта.',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Контекст задан для $count пунктов.',
      many: 'Контекст задан для $count пунктов.',
      few: 'Контекст задан для $count пунктов.',
      one: 'Контекст задан для $count пункта.',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отложено $count пунктов.',
      many: 'Отложено $count пунктов.',
      few: 'Отложено $count пункта.',
      one: 'Отложен $count пункт.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На $date перенесено $count пунктов.',
      many: 'На $date перенесено $count пунктов.',
      few: 'На $date перенесено $count пункта.',
      one: 'На $date перенесён $count пункт.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На $date перенесено $count пунктов. Время сохранено.',
      many: 'На $date перенесено $count пунктов. Время сохранено.',
      few: 'На $date перенесено $count пункта. Время сохранено.',
      one: 'На $date перенесён $count пункт. Время сохранено.',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Действия для $count выбранных пунктов',
      many: 'Действия для $count выбранных пунктов',
      few: 'Действия для $count выбранных пунктов',
      one: 'Действия для $count выбранного пункта',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => 'Проверить обновления…';

  @override
  String get menuFile => 'Файл';

  @override
  String get menuEdit => 'Правка';

  @override
  String get menuView => 'Вид';

  @override
  String get menuGo => 'Переход';

  @override
  String get menuWindow => 'Окно';

  @override
  String get menuHelp => 'Справка';

  @override
  String get menuSpeech => 'Речь';

  @override
  String get menuCloseWindow => 'Закрыть окно';

  @override
  String get menuRedo => 'Повторить';

  @override
  String get menuCut => 'Вырезать';

  @override
  String get menuCopy => 'Скопировать';

  @override
  String get menuPaste => 'Вставить';

  @override
  String get menuSelectAll => 'Выбрать все';

  @override
  String get syncLanNearby => 'Синхронизация поблизости';

  @override
  String get syncLanNearbyHelp =>
      'Подключите телефоны или Mac к одной сети Wi-Fi. Держите Trayzero открытым на обоих устройствах во время синхронизации.';

  @override
  String get syncLanShowQr => 'Показать QR-код';

  @override
  String get syncLanShowQrHelp =>
      'Начните с телефона, на котором Trayzero будет открыт для синхронизации.';

  @override
  String get syncLanScanQr => 'Сканировать QR-код';

  @override
  String get syncLanUseSharedFolder => 'Использовать общую папку';

  @override
  String get syncLanNearbyScanHint =>
      'Наведите камеру на код подключения, который показывает Trayzero на другом устройстве.';

  @override
  String get syncLanNearbyConnecting => 'Подключение к другому устройству…';

  @override
  String get syncLanSavingBackup => 'Сначала сохраняется резервная копия…';

  @override
  String get syncLanNearbyConnectHelp =>
      'Держите Trayzero открытым на устройстве, где показан код.';

  @override
  String get syncLanNearbyFirstSyncHelp =>
      'Держите Trayzero открытым на обоих устройствах, пока они обмениваются списками.';

  @override
  String get syncLanNearbyExpiredHelp =>
      'Обновите код на устройстве, где он показан, и отсканируйте новый.';

  @override
  String get syncLanNearbyJoinFailed =>
      'Держите Trayzero открытым на устройстве с кодом и проверьте, что оба устройства в одной сети Wi-Fi. Разрешите доступ к локальной сети, если появится запрос, и попробуйте новый код.';

  @override
  String get syncLanNearbyPairIssue =>
      'Не удалось подключиться к другому устройству';

  @override
  String get syncLanPhoneQrHint =>
      'На другом телефоне откройте Trayzero → Синхронизация устройств и нажмите «Сканировать QR-код». Держите Trayzero открытым здесь, когда устройствам нужно синхронизироваться.';

  @override
  String get syncLanMacQrHint =>
      'На другом устройстве откройте Trayzero → Синхронизация устройств и нажмите «Сканировать QR-код» или «Подключиться к Mac». На Android можно также сканировать камерой.';

  @override
  String get syncLanPhoneHostUnavailable =>
      'Не удалось запустить синхронизацию по Wi-Fi на этом телефоне. Подключитесь к Wi-Fi и разрешите Trayzero доступ к локальной сети в настройках приложения.';

  @override
  String get syncLanPhoneHostStatus =>
      'Держите Trayzero открытым на этом телефоне, когда устройствам нужно синхронизироваться.';

  @override
  String get syncLanOtherPhone => 'телефон с кодом подключения';

  @override
  String get syncLanPhoneRemoveHelp =>
      'Это устройство перестанет синхронизироваться через этот телефон. Оно сохранит уже имеющиеся списки.';

  @override
  String get syncLanNearbyPairAgainHelp =>
      'Ваши списки остаются на этом устройстве. Откройте настройку, чтобы отсканировать новый код с устройства, с которым хотите синхронизироваться.';

  @override
  String get syncLanNearbyStopHostingHelp =>
      'Другие устройства перестанут синхронизироваться через это устройство. Каждое сохранит свои списки.';

  @override
  String get syncLanNearbyReconnectFailed =>
      'Используйте новый код подключения с устройства, с которым вы изначально подключались, и проверьте, что оба устройства в одной сети Wi-Fi.';

  @override
  String get assistantsLimitsHeading => 'Ограничения для всех приложений';

  @override
  String get assistantsHiddenAreas => 'Скрытые сферы';

  @override
  String get assistantsHiddenAreasNone => 'Нет. ИИ-приложения видят все сферы.';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return 'Скрыты от ИИ-приложений: $areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => 'У вас пока нет сфер.';

  @override
  String get assistantsHiddenAreasBody =>
      'ИИ-приложения не видят ничего из отмеченных здесь сфер: ни элементов, ни проектов, ни заметок, ни справочных материалов. Элементы и проекты без сферы остаются видимыми.';

  @override
  String assistantsHiddenAreaLost(String area) {
    return 'Скрытая сфера «$area» удалена или заменена, поэтому у её содержимого теперь может не быть сферы. Чтобы оно осталось закрытым, ИИ-приложения не видят ничего, у чего нет собственной сферы.';
  }

  @override
  String get assistantsHiddenAreaLostShow => 'Показывать то, что без сферы';

  @override
  String get assistantsHiddenAreaDelete =>
      'Эта сфера скрыта от ИИ-приложений. После удаления они не увидят ничего без собственной сферы, пока вы не измените это в разделе «ИИ-ассистенты».';

  @override
  String get assistantsAskFirst => 'Спрашивать перед изменениями';

  @override
  String get assistantsAskFirstOn => 'Вы проверяете изменения до их внесения.';

  @override
  String assistantsAskFirstSome(String apps) {
    return 'Вы проверяете изменения до их внесения, кроме изменений от $apps.';
  }

  @override
  String get assistantsAskFirstOff =>
      'Изменения вносятся сразу. Их можно отменить в разделе «Недавние действия».';

  @override
  String get assistantsAskFirstNoApps =>
      'Вы проверяете изменения до их внесения. Сейчас ни одно подключённое приложение не может менять элементы.';

  @override
  String assistantsAskFirstApp(String app) {
    return 'Спрашивать перед изменениями от $app';
  }

  @override
  String get assistantsAskOffTitle => 'Вносить изменения без вопроса?';

  @override
  String assistantsAskOffTitleApp(String app) {
    return 'Разрешить $app вносить изменения без вопроса?';
  }

  @override
  String get assistantsAskOffBody =>
      'Элементы меняются и проекты добавляются сразу, до того как вы это увидите. Если ассистент ошибётся или выполнит инструкции, спрятанные в прочитанном тексте, вы узнаете об этом потом. Всё попадает в «Недавние действия», где это можно отменить в течение 30 дней. ИИ-приложения по-прежнему ничего не могут удалить, а приложение, подключённое позже, сначала спросит.';

  @override
  String get assistantsAskOffConfirm => 'Не спрашивать';

  @override
  String assistantsDontAskAgain(String app) {
    return 'Больше не спрашивать о $app';
  }

  @override
  String get assistantsDontAskAgainBody =>
      'Теперь его изменения вносятся сразу, до того как вы их увидите. Их можно отменить в «Недавних действиях», а вопрос снова включить в разделе «ИИ-ассистенты».';

  @override
  String get assistantsIncludeNotes => 'Включать заметки';

  @override
  String get assistantsIncludeNotesOn =>
      'ИИ-приложения могут читать заметки, результаты проектов и названия вложений и искать по ним.';

  @override
  String get assistantsIncludeNotesOff =>
      'ИИ-приложения получают названия, даты, контексты и проекты, но не заметки, результаты проектов и названия вложений.';

  @override
  String assistantsApproveHidden(String areas) {
    return 'Приложение не увидит эти скрытые сферы: $areas.';
  }

  @override
  String get assistantsApproveNoneHidden =>
      'Скрытых сфер нет. Скрыть их можно в настройках, в разделе «ИИ-ассистенты».';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app: внесено $count изменения.',
      many: '$app: внесено $count изменений.',
      few: '$app: внесено $count изменения.',
      one: '$app: внесено $count изменение.',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => 'Недавние действия';

  @override
  String get assistantsActivityBody =>
      'Что ИИ-приложения прочитали и изменили. Хранится 30 дней, только на этом компьютере.';

  @override
  String get assistantsActivityEmpty => 'Пока ничего.';

  @override
  String get assistantsActivityAll => 'Показать все действия';

  @override
  String get assistantsActivityClear => 'Очистить действия';

  @override
  String get assistantsActivityClearTitle => 'Очистить действия?';

  @override
  String get assistantsActivityClearBody =>
      'Список станет пустым. Ваши элементы останутся как есть, а изменения ИИ-приложений больше нельзя будет отменить отсюда.';

  @override
  String assistantsActivityRead(String list) {
    return 'Прочитано: $list';
  }

  @override
  String get assistantsActivityReviewSummary => 'Сводка для обзора';

  @override
  String assistantsActivitySearch(String query) {
    return 'Поиск «$query»';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count поиска',
      many: '$count поисков',
      few: '$count поиска',
      one: '$count поиск',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count проекта',
      many: '$count проектов',
      few: '$count проекта',
      one: '$count проект',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return 'Добавлено во Входящие: «$title»';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено во Входящие $count элемента',
      many: 'Добавлено во Входящие $count элементов',
      few: 'Добавлено во Входящие $count элемента',
      one: 'Добавлен во Входящие $count элемент',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return 'Изменено: «$title»';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Внесено $count изменения',
      many: 'Внесено $count изменений',
      few: 'Внесено $count изменения',
      one: 'Внесено $count изменение',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return 'Добавлен проект «$title»';
  }

  @override
  String assistantsActivityWanted(String title) {
    return 'Запрос на изменение «$title»';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Запрос на $count изменения',
      many: 'Запрос на $count изменений',
      few: 'Запрос на $count изменения',
      one: 'Запрос на $count изменение',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return 'Запрос на добавление проекта «$title»';
  }

  @override
  String get assistantsActivityDeclined => 'Вы отклонили';

  @override
  String get assistantsActivityTimedOut =>
      'Нет ответа вовремя, ничего не изменено';

  @override
  String get assistantsActivityWithdrawn =>
      'Отозвано до вашего ответа, ничего не изменено';

  @override
  String get assistantsActivityNotApplied => 'Не удалось применить';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return 'Применено $applied из $total';
  }

  @override
  String get assistantsActivityUndone => 'Отменено';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отменено частично: $count осталось, изменены позже',
      many: 'Отменено частично: $count осталось, изменены позже',
      few: 'Отменено частично: $count осталось, изменены позже',
      one: 'Отменено частично: $count осталось, изменено позже',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раза',
      many: '$count раз',
      few: '$count раза',
      one: '$count раз',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return 'Отменить: $what';
  }

  @override
  String get assistantsActivityCantUndo => 'Это больше нельзя отменить.';

  @override
  String get projectsFindHint => 'Найти проект';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count действия',
      many: '$count действий',
      few: '$count действия',
      one: '$count действие',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => 'Недавние';

  @override
  String projectPickerCreateNamed(String name) {
    return 'Создать проект «$name»';
  }

  @override
  String get projectPickerNotActive => 'Неактивные';

  @override
  String get projectPickerNotActiveHint =>
      'Сделайте проект активным, чтобы переместить в него элементы.';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count пункта, $start–$end',
      many: 'Ещё $count пунктов, $start–$end',
      few: 'Ещё $count пункта, $start–$end',
      one: 'Ещё $count пункт, $start–$end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пункта · $start–$end',
      many: '$count пунктов · $start–$end',
      few: '$count пункта · $start–$end',
      one: '$count пункт · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => 'Открыть в Календаре';

  @override
  String dayLineNotDone(String time) {
    return '$time · не сделано';
  }

  @override
  String get doDueGroupTitle => 'Сроки';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count просрочено',
      many: '$count просрочено',
      few: '$count просрочено',
      one: '$count просрочен',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'просрочено на $count дня',
      many: 'просрочено на $count дней',
      few: 'просрочено на $count дня',
      one: 'просрочено на $count день',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return 'Пропущено с $date';
  }

  @override
  String get dueSinceYesterday => 'со вчерашнего дня';

  @override
  String dueSinceTime(String time) {
    return 'с $time';
  }

  @override
  String get doPinnedNow => 'Сейчас';

  @override
  String doPinnedNowUntil(String time) {
    return 'Сейчас, до $time';
  }

  @override
  String doPinnedNextIn(String duration) {
    return 'через $duration';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count действия',
      many: '$count действий',
      few: '$count действия',
      one: '$count действие',
      zero: 'Нет действий',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count к сроку',
      many: '$count к сроку',
      few: '$count к сроку',
      one: '$count к сроку',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => 'Проверять обновления автоматически';

  @override
  String get updatesAutomaticSubtitle =>
      'Раз в день Trayzero запрашивает у trayzero.app последнюю версию. Никаких сведений о вас или ваших списках не отправляется.';

  @override
  String get updatesCheckNow => 'Проверить обновления';

  @override
  String get updatesChecking => 'Проверка…';

  @override
  String get updatesUpToDate => 'У вас последняя версия';

  @override
  String get updatesCheckFailed =>
      'Не удалось проверить обновления. Повторите попытку позже.';

  @override
  String updateAvailableTitle(String version) {
    return 'Доступен Trayzero $version';
  }

  @override
  String get updateAvailableBody =>
      'Скачайте новую версию и откройте её, чтобы установить.';

  @override
  String get updateCriticalBody =>
      'Это обновление исправляет важную проблему. Установите его поскорее.';

  @override
  String get updateDownload => 'Скачать';

  @override
  String get updateSkipVersion => 'Пропустить эту версию';

  @override
  String get updateLater => 'Позже';

  @override
  String get updateReleaseNotes => 'Что нового';

  @override
  String get filterContextAll => 'Все';

  @override
  String get filterClearContext => 'Сбросить фильтр контекста';

  @override
  String get filterArea => 'Сфера';

  @override
  String get filterAreaAll => 'Все';

  @override
  String filterShownOfTotal(int shown, int total) {
    return 'Показано $shown из $total';
  }

  @override
  String get filterAddedBy => 'Кто добавил';

  @override
  String filterAddedByValue(String who) {
    return 'Кто добавил: $who';
  }

  @override
  String get filterAddedByAnyone => 'Все';

  @override
  String get filterAddedByMe => 'Я';

  @override
  String get filterAddedByAssistants => 'Ассистенты';

  @override
  String get filterShowAll => 'Показать все';

  @override
  String get filterNothingAddedByYou => 'Вы ничего сюда не добавляли';

  @override
  String get inboxSelectThese => 'Выбрать эти';

  @override
  String engageUpcomingStarts(String date) {
    return 'начало $date';
  }

  @override
  String get itemRowNoEstimate => 'Время не оценено';

  @override
  String get projectsSortTooltip => 'Сортировать проекты';

  @override
  String projectsSortButton(String order) {
    return 'Сортировка: $order';
  }

  @override
  String get projectsSortName => 'Название';

  @override
  String get projectsSortRecent => 'Недавно изменённые';

  @override
  String get checklistTitle => 'Чек-лист';

  @override
  String checklistProgress(int done, int total) {
    return '$done из $total';
  }

  @override
  String get checklistAdd => 'Добавить чек-лист';

  @override
  String get checklistAddItem => 'Добавить пункт';

  @override
  String get checklistNewItem => 'Новый пункт';

  @override
  String get checklistRemoveItem => 'Удалить пункт';

  @override
  String get checklistItemRemoved => 'Пункт удалён.';

  @override
  String get checklistUntickAll => 'Снять все отметки';

  @override
  String get checklistDelete => 'Удалить чек-лист';

  @override
  String get checklistDeleted => 'Чек-лист удалён.';

  @override
  String get checklistTurnIntoProject => 'Превратить в проект';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Превращено в проект с $count действия.',
      many: 'Превращено в проект с $count действиями.',
      few: 'Превращено в проект с $count действиями.',
      one: 'Превращено в проект с $count действием.',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Превратить $count строки в чек-лист',
      many: 'Превратить $count строк в чек-лист',
      few: 'Превратить $count строки в чек-лист',
      one: 'Превратить $count строку в чек-лист',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone => 'Перенесено из заметок в чек-лист.';

  @override
  String get checklistAllTicked => 'Всё отмечено.';

  @override
  String get checklistShow => 'Показать чек-лист';

  @override
  String get checklistHide => 'Скрыть чек-лист';
}
