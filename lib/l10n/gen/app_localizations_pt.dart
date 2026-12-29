// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get assistantsPlanPhase => 'Fase ativa';

  @override
  String get assistantsPlanLeaving => 'Saem de Próximas ações';

  @override
  String get assistantsPlanEntering => 'Entram em Próximas ações';

  @override
  String get assistantsPlanEnd => 'fim';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String get delete => 'Excluir';

  @override
  String get add => 'Adicionar';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Próximo';

  @override
  String get back => 'Voltar';

  @override
  String get skip => 'Pular';

  @override
  String get done => 'Concluído';

  @override
  String get undo => 'Desfazer';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get settings => 'Ajustes';

  @override
  String get enable => 'Ativar';

  @override
  String get none => 'Nenhum';

  @override
  String get notSet => 'Não definido';

  @override
  String get search => 'Buscar';

  @override
  String get select => 'Selecionar';

  @override
  String get selectItemsHint => 'Toque nos itens que quer alterar';

  @override
  String get selectAll => 'Tudo';

  @override
  String get selectNone => 'Nenhum';

  @override
  String get inbox => 'Caixa de entrada';

  @override
  String get projects => 'Projetos';

  @override
  String get review => 'Revisar';

  @override
  String get more => 'Mais';

  @override
  String get navInbox => 'Caixa';

  @override
  String get navDo => 'Fazer';

  @override
  String get navProjects => 'Projetos';

  @override
  String get navReview => 'Revisar';

  @override
  String get navMore => 'Mais';

  @override
  String get capture => 'Capturar';

  @override
  String get clarify => 'Esclarecer';

  @override
  String get organize => 'Organizar';

  @override
  String get reflect => 'Refletir';

  @override
  String get engage => 'Executar';

  @override
  String get nextAction => 'Próxima ação';

  @override
  String get waitingFor => 'Aguardando';

  @override
  String get someday => 'Algum dia';

  @override
  String get somedayMaybe => 'Algum dia / talvez';

  @override
  String get reference => 'Referência';

  @override
  String get calendar => 'Agenda';

  @override
  String get project => 'Projeto';

  @override
  String get completed => 'Concluído';

  @override
  String get scheduled => 'Agendado';

  @override
  String get needsClarifying => 'A esclarecer';

  @override
  String get howGtdWorks => 'Como o GTD funciona';

  @override
  String get whatIsGtd => 'O que é GTD?';

  @override
  String get onboardingPage1Title => 'Tire isso da cabeça';

  @override
  String get onboardingPage1Body =>
      'Tudo o que estiver ocupando sua mente — uma tarefa, uma ideia, uma preocupação — vai para a Caixa de entrada. A intenção é liberar a mente, organizar fica para depois.';

  @override
  String get onboardingPage2Title => 'Esclareça, um item de cada vez';

  @override
  String get onboardingPage2Body =>
      'O fluxo de Esclarecer passa cada item capturado pela árvore de decisão do GTD: é acionável? Leva menos de dois minutos? Delegar? É um projeto? Uma próxima ação?';

  @override
  String get onboardingPage3Title => 'Execute quando tiver tempo';

  @override
  String get onboardingPage3Body =>
      'A aba Fazer filtra suas próximas ações por contexto, energia e tempo disponível — você sempre sabe o que pode estar fazendo agora.';

  @override
  String get onboardingPage4Title => 'Revise para manter a confiança';

  @override
  String get onboardingPage4Body =>
      'A Revisão Semanal mantém o sistema honesto. Uma vez por semana, passe por cada lista, esvazie a caixa e olhe para frente.';

  @override
  String get onboardingSeedTitle => 'Tudo pronto';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return 'Contextos padrão (@telefone, @computador, @recados, @casa, @escritório, @qualquerLugar, @aguardando) já estão prontos. Você pode adicionar ou editar em $more → $contexts.';
  }

  @override
  String get onboardingSeedSampleLabel => 'Criar um projeto de exemplo';

  @override
  String get onboardingSeedSampleSubtitle =>
      'Adiciona um projeto inicial e alguns itens para que o app não fique vazio.';

  @override
  String get projectSectionActive => 'Ativos';

  @override
  String get projectSectionUnfiled => 'Sem pasta';

  @override
  String get projectSectionOnHold => 'Em espera';

  @override
  String get projectSectionDropped => 'Descartados';

  @override
  String get sampleProjectTitle => 'Aproveite o máximo do GTD';

  @override
  String get sampleProjectOutcome =>
      'Zerar a caixa de entrada todos os dias e fazer uma revisão semanal toda sexta-feira.';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return 'Ler “$guide” em $more';
  }

  @override
  String get sampleItemEmptyEmail =>
      'Esvaziar minha caixa de entrada de e-mail aqui';

  @override
  String get sampleItemScheduleReview =>
      'Agendar uma revisão semanal recorrente às sextas-feiras';

  @override
  String get seedContextPhone => '@telefone';

  @override
  String get seedContextComputer => '@computador';

  @override
  String get seedContextErrands => '@recados';

  @override
  String get seedContextHome => '@casa';

  @override
  String get seedContextOffice => '@escritório';

  @override
  String get seedContextAnywhere => '@qualquerLugar';

  @override
  String get seedContextWaiting => '@aguardando';

  @override
  String get onboardingFinish => 'Vamos lá';

  @override
  String get inboxEmptyTitle => 'Caixa zerada';

  @override
  String get inboxEmptyMessage =>
      'Nada a esclarecer. Toque em Capturar para despejar tudo o que estiver na sua cabeça — você esclarece depois.';

  @override
  String get inboxEmptyMessageDesktop =>
      'Nada a esclarecer. Clique em Capturar para despejar tudo o que estiver na sua cabeça — você esclarece depois.';

  @override
  String get inboxEmptyAction => 'Capturar algo';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens para esclarecer',
      one: '$count item para esclarecer',
      zero: 'Nenhum item para esclarecer',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => 'Editar todos os detalhes';

  @override
  String get processInbox => 'Esclarecer caixa';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Excluir $count itens?',
      one: 'Excluir $count item?',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody =>
      'Isso remove os itens e seus anexos de forma permanente. Não dá para desfazer.';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens excluídos.',
      one: '$count item excluído.',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens concluídos.',
      one: '$count item concluído.',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens arquivados no projeto.',
      one: '$count item arquivado no projeto.',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count itens vinculados ao projeto. Continuam na caixa de entrada para esclarecer.',
      one:
          '$count item vinculado ao projeto. Continua na caixa de entrada para esclarecer.',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens movidos para $destination.',
      one: '$count item movido para $destination.',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return '$count selecionados';
  }

  @override
  String captureShowProjects(int count) {
    return 'Ver todos os $count projetos';
  }

  @override
  String get captureTitle => 'Esvazie a mente';

  @override
  String get captureHint => 'O que está na sua cabeça?';

  @override
  String get captureToInbox => 'Capturar na caixa de entrada';

  @override
  String get captureNotesHint => 'Notas (opcional)';

  @override
  String get captureEmptyError => 'Escreva algo para capturar';

  @override
  String get captureSubmit => 'Adicionar à caixa';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count à caixa',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens, um por linha',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => 'Manter como um';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dividir nas vírgulas em $count?',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => 'Dividir';

  @override
  String get captureNotesEachItem => 'As notas são adicionadas a cada item';

  @override
  String get dictate => 'Ditar';

  @override
  String get stopDictation => 'Parar ditado';

  @override
  String get dictationUnavailable =>
      'O ditado não está disponível. Você ainda pode digitar o que deseja capturar.';

  @override
  String get processTitle => 'Esclarecer caixa';

  @override
  String get processCompleteTitle => 'Caixa zerada!';

  @override
  String get processCompleteNoItems => 'Não há mais nada para esclarecer.';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return 'Você arquivou $filed, despachou $doneNow em menos de 2 minutos e descartou $trashed. Mandou bem.';
  }

  @override
  String processStepCounter(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String processItemsRemaining(int count) {
    return '$count restantes';
  }

  @override
  String get previousStepTooltip => 'Passo anterior';

  @override
  String get skipItemTooltip => 'Pular';

  @override
  String get actionableQuestion => 'Requer ação?';

  @override
  String get actionableYes => 'Sim — há algo a fazer';

  @override
  String get thirdTab => 'Terceira aba';

  @override
  String get referenceInReview =>
      'As referências estão disponíveis em Revisar.';

  @override
  String get projectsInMore => 'Os projetos estão disponíveis em Mais.';

  @override
  String get referenceRename => 'Renomear seção';

  @override
  String get referenceRemove => 'Remover seção';

  @override
  String referenceRemoveTitle(String name) {
    return 'Remover “$name”?';
  }

  @override
  String referenceRemoveBody(int count) {
    return 'Referências que voltarão a ficar sem seção: $count.';
  }

  @override
  String get referenceNameTaken => 'Já existe uma seção com esse nome.';

  @override
  String get referenceFindSection => 'Buscar seção';

  @override
  String get referenceSearchHint => 'Buscar seções, itens e notas';

  @override
  String referenceCreateNamed(String name) {
    return 'Criar “$name”';
  }

  @override
  String get referenceNewSectionAction => 'Nova seção…';

  @override
  String get actionableReference => 'Não — guardar como referência';

  @override
  String get actionableSomeday => 'Não — algum dia / talvez';

  @override
  String get actionableTrash => 'Descartar';

  @override
  String get twoMinQuestion => 'Leva menos de 2 minutos?';

  @override
  String get twoMinYes => 'Sim — faço agora';

  @override
  String get delegateQuestion => 'Outra pessoa pode fazer?';

  @override
  String get waitingOnPromptTitle => 'Você está esperando quem?';

  @override
  String get waitingOnPromptHint => 'Nome ou sistema';

  @override
  String get recurrencePrompt => 'Repete?';

  @override
  String get recurrenceOff => 'Não repete';

  @override
  String get capturedLabel => 'CAPTURADO';

  @override
  String get processEditCaptured => 'Editar título e notas';

  @override
  String get clarifyNotActionable => 'Não requer ação';

  @override
  String get clarifyActionableLadder =>
      'Requer ação: a primeira pergunta a que você responder sim';

  @override
  String get clarifyMultiStepQuestion => 'Precisa de mais de um passo?';

  @override
  String get clarifyDayQuestion => 'É para um dia específico?';

  @override
  String get clarifyDoItNow => 'Fazer agora';

  @override
  String get clarifyKeepAsReference => 'Guardar como referência';

  @override
  String get clarifyFileWaiting => 'Mover para Aguardando';

  @override
  String clarifyCapturedOn(String date) {
    return 'Capturado: $date';
  }

  @override
  String get clarifyMoveHint => 'Ir para outro item';

  @override
  String get listKeysMoveHint => 'Navegar';

  @override
  String get showKeyHints => 'Mostrar dicas de teclas';

  @override
  String get hideKeyHints => 'Ocultar dicas de teclas';

  @override
  String get keySpace => 'Espaço';

  @override
  String get engageTitle => 'Fazer agora';

  @override
  String engageUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ações futuras',
      one: '$count ação futura',
    );
    return '$_temp0';
  }

  @override
  String engageNextAvailable(String date) {
    return 'Próxima ação disponível em $date.';
  }

  @override
  String get engageViewUpcoming => 'Ver ações futuras';

  @override
  String get engageUpcomingTitle => 'Ações futuras';

  @override
  String get engageEmptyTitle => 'Ainda não há próximas ações';

  @override
  String get engageEmptyMessage =>
      'Capture algo ou esclareça sua caixa de entrada para montar sua lista de próximas ações.';

  @override
  String get engageInlineEmpty =>
      'Ainda sem próximas ações — capture algo ou esclareça sua caixa.';

  @override
  String get engageOpenInbox => 'Abrir caixa';

  @override
  String get engageNoMatchTitle => 'Nada combina';

  @override
  String get hardLandscape => 'Agenda';

  @override
  String get hardLandscapeSubtitle => 'vencem hoje ou estão atrasados';

  @override
  String get filterAllContexts => 'Todos os contextos';

  @override
  String get filterNoContext => 'Sem contexto';

  @override
  String get filterAnyTime => 'Qualquer duração';

  @override
  String get filterUnder5m => '< 5 min';

  @override
  String get filterUnder15m => '< 15 min';

  @override
  String get filterUnder30m => '< 30 min';

  @override
  String get filterUnder1h => '< 1 h';

  @override
  String get filterAnyEnergy => 'Qualquer energia';

  @override
  String get filterTime => 'Tempo';

  @override
  String get filterTimeAny => 'Qualquer';

  @override
  String get filterEnergyAny => 'Qualquer';

  @override
  String get dayLineLabel => 'Calendário de hoje';

  @override
  String dayLineFitButton(String duration, String title) {
    return '$duration até $title. Mostrar o que cabe';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '$duration até $title';
  }

  @override
  String dayLineFitActive(String duration) {
    return 'Mostrando o que cabe em $duration';
  }

  @override
  String dayLineNow(String time) {
    return 'Agora, $time';
  }

  @override
  String get energyLow => 'Baixa';

  @override
  String get energyMedium => 'Média';

  @override
  String get energyHigh => 'Alta';

  @override
  String get projectsTitle => 'Projetos';

  @override
  String get newProject => 'Novo projeto';

  @override
  String get organizeLooseActionsTooltip => 'Organizar ações soltas';

  @override
  String get projectsEmptyTitle => 'Ainda sem projetos';

  @override
  String get projectsEmptyMessage =>
      'Um projeto é qualquer resultado que precise de mais de uma ação. Crie um para agrupar as próximas ações relacionadas e seguir rumo a um resultado claro.';

  @override
  String get projectMissingNextAction => 'Sem próxima ação definida';

  @override
  String get organizeActionsTitle => 'Organizar ações';

  @override
  String get organizeEmptyTitle => 'Nada solto';

  @override
  String get organizeEmptyMessage =>
      'Todas as próximas ações já estão em algum projeto. Novas ações sem projeto aparecerão aqui para você organizar.';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Atribuir $count a um projeto',
      one: 'Atribuir $count a um projeto',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => 'Adicionar próxima ação';

  @override
  String get addNextActionHint => 'ex.: Mandar o cronograma para a Sara';

  @override
  String projectActionAdded(String title) {
    return 'Adicionada: $title';
  }

  @override
  String get addExistingActions => 'Adicionar ações existentes';

  @override
  String get noUnassignedActionsMessage =>
      'Não há próximas ações sem projeto para trazer.';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count',
      one: 'Adicionar $count',
    );
    return '$_temp0';
  }

  @override
  String get editProject => 'Editar projeto';

  @override
  String get projectName => 'Nome do projeto';

  @override
  String get projectNameHint => 'ex.: Lançar o novo site';

  @override
  String get projectNameRequired => 'Digite um nome de projeto';

  @override
  String get areaOfFocusOptional => 'Área de responsabilidade (opcional)';

  @override
  String get projectDefaultContext => 'Contexto padrão para novas ações';

  @override
  String get unfiledOption => '— Sem pasta —';

  @override
  String get dueDate => 'Vencimento';

  @override
  String get deleteProjectConfirmTitle => 'Excluir projeto?';

  @override
  String get deleteProjectWarning =>
      'Os itens vinculados ficam órfãos, mas não são excluídos.';

  @override
  String get addActionFab => 'Adicionar ação';

  @override
  String get projectOutcomeHint => 'Como é o resultado \"pronto\"?';

  @override
  String get outcomeSection => 'Resultado';

  @override
  String get nextActionsSection => 'Próximas ações';

  @override
  String get noNextActionsMessage => 'Ainda sem próximas ações.';

  @override
  String get statusTooltip => 'Status';

  @override
  String get reviewTitle => 'Revisar';

  @override
  String get weeklyReviewCardTitle => 'Revisão semanal';

  @override
  String get weeklyReviewCardSubtitle =>
      'Passe pela sua caixa, suas listas e seus projetos. O ritual que mantém o sistema confiável.';

  @override
  String get calendarEmpty => 'Nada amarrado a um dia específico.';

  @override
  String get waitingForEmpty => 'Nada delegado.';

  @override
  String get somedayEmpty => 'Sem itens para algum dia.';

  @override
  String get referenceEmpty => 'Ainda não há itens de referência';

  @override
  String get referenceEmptyMessage =>
      'Esclareça um item da Caixa de entrada como Referência para guardá-lo aqui, opcionalmente em uma seção.';

  @override
  String get completedThisWeek => 'Concluído nesta semana';

  @override
  String get completedThisWeekEmpty => 'Nada concluído ainda nesta semana.';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => 'Decidir de novo';

  @override
  String get calendarTodayAndUpcoming => 'Hoje e em breve';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens em atraso',
      one: '$count item em atraso',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => 'Esvazie a cabeça';

  @override
  String get reviewStep1Body =>
      'Capture na caixa tudo o que estiver na sua mente, para que o sistema possa ser confiável.';

  @override
  String get reviewStep2Title => 'Esclareça a caixa até zerar';

  @override
  String get reviewStep2Body =>
      'Esclareça cada item capturado pela árvore de decisão até a caixa ficar vazia.';

  @override
  String get reviewStep3Title => 'Revise suas próximas ações';

  @override
  String get reviewStep3Body =>
      'Olhe cada ação. Feita? Marque. Velha? Edite ou apague. Ainda é a próxima? Deixe estar.';

  @override
  String get reviewStep4Title => 'Revise sua lista de aguardando';

  @override
  String get reviewStep4Body =>
      'Alguém respondeu? Precisa cobrar? Atualize ou remova.';

  @override
  String get reviewStep5Title => 'Revise cada projeto';

  @override
  String get reviewStep5Body =>
      'Revê cada resultado. Adiciona uma próxima ação aos projetos parados, coloca-os em pausa ou marca-os como concluídos. As tarefas em espera e agendadas também contam como progresso.';

  @override
  String get reviewStep6Title => 'Olhe para trás e para a frente';

  @override
  String get reviewStep6Body =>
      'Algo da agenda da semana passada precisa de acompanhamento? Há algo nas próximas duas semanas para o qual você possa se preparar desde já?';

  @override
  String get reviewStep7Title => 'Revise algum dia / talvez';

  @override
  String get reviewStep7Body =>
      'Vale a pena assumir alguma coisa daqui agora? Promova para projeto ou próxima ação.';

  @override
  String reviewStepCounter(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String reviewNextStep(String step) {
    return 'Próximo: $step';
  }

  @override
  String get finishReview => 'Finalizar revisão';

  @override
  String get reviewCompleteSnackbar => 'Revisão semanal concluída';

  @override
  String get searchHint => 'Buscar itens, notas';

  @override
  String get commandPaletteTitle => 'Pesquisa e comandos';

  @override
  String get commandPaletteHint => 'Busque itens ou digite um comando';

  @override
  String get commandPaletteGoTo => 'Ir para';

  @override
  String get commandPaletteActions => 'Ações';

  @override
  String get commandPaletteItems => 'Itens';

  @override
  String get commandPaletteShowAllInSearch => 'Mostrar todos na busca';

  @override
  String get commandPaletteStartReview => 'Iniciar revisão semanal';

  @override
  String get commandPaletteSelectedItem => 'Item selecionado';

  @override
  String get commandPaletteSetDueDate => 'Definir vencimento';

  @override
  String get searchMinChars => 'Digite pelo menos dois caracteres';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get clearSearch => 'Limpar busca';

  @override
  String searchNoResults(String query) {
    return 'Sem resultados para \"$query\"';
  }

  @override
  String get searchNoMatchTitle => 'Nada combina';

  @override
  String get searchNoMatchMessage =>
      'Nenhum resultado se encaixa nos filtros atuais. Tente afrouxá-los ou remova-os.';

  @override
  String get filterAllProjects => 'Todos os projetos';

  @override
  String get filterCompleted => 'Concluídos';

  @override
  String get statusInbox => 'Caixa';

  @override
  String get statusNext => 'Próxima';

  @override
  String get statusWaiting => 'Aguardando';

  @override
  String get statusSomeday => 'Algum dia';

  @override
  String get statusReference => 'Referência';

  @override
  String get appearanceSection => 'Aparência';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeFollowSystem => 'Padrão do sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get hapticFeedback => 'Retorno tátil';

  @override
  String get homeScreenWidgetsSection => 'Widgets da tela de início';

  @override
  String get widgetAuto => 'Auto';

  @override
  String get widgetBackground => 'Fundo';

  @override
  String get widgetOpacity => 'Opacidade do fundo';

  @override
  String get widgetForeground => 'Texto e ícones';

  @override
  String get widgetTransparent => 'Transparente';

  @override
  String get widgetSolid => 'Opaco';

  @override
  String get widgetResetColors => 'Redefinir cores';

  @override
  String get widgetContrastOverride =>
      'Com opacidade de 75% ou mais, o texto e os ícones se ajustam para contrastar com o fundo.';

  @override
  String get widgetContrastHint =>
      'Escolha um texto claro ou escuro que contraste com o papel de parede.';

  @override
  String get widgetClockLabel => 'Mostrar hora e data';

  @override
  String get widgetTextLabel => 'Texto dos widgets';

  @override
  String get widgetTextStandard => 'Padrão';

  @override
  String get widgetTextCompact => 'Compacto';

  @override
  String get widgetTextDescription =>
      'O modo compacto mostra mais tarefas. Os widgets continuam seguindo o tamanho do texto do seu telefone.';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageFollowSystem => 'Padrão do sistema';

  @override
  String get firstWeekdayLabel => 'Primeiro dia da semana';

  @override
  String get firstWeekdaySystem => 'Automático';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day, conforme a região do dispositivo';
  }

  @override
  String get contextsLabel => 'Contextos';

  @override
  String get areasOfFocusLabel => 'Áreas de responsabilidade';

  @override
  String get sidebarActiveProjects => 'Projetos ativos';

  @override
  String get widenSidebar => 'Alargar a barra lateral';

  @override
  String get narrowSidebar => 'Estreitar a barra lateral';

  @override
  String get sidebarWidth => 'Largura da barra lateral';

  @override
  String get calendarSyncLabel => 'Sincronizar com a agenda';

  @override
  String get remindersSection => 'Lembretes';

  @override
  String get weeklyReviewNudge => 'Lembrete de revisão semanal';

  @override
  String get weeklyReviewNudgeDescription =>
      'Um lembrete sutil toda sexta-feira às 16h.';

  @override
  String get remindBeforeDue => 'Avisar antes do vencimento';

  @override
  String get remindBeforeDueOff => 'Desligado · só um alerta no vencimento';

  @override
  String get deferSurfaceLabel => 'Itens sem hora me lembram às';

  @override
  String get deferSurfaceDescription =>
      'para datas de início, vencimentos e itens de dia inteiro';

  @override
  String get checkingNotificationStatus =>
      'Verificando o estado das notificações…';

  @override
  String exportBackupError(String error) {
    return 'Não foi possível exportar: $error';
  }

  @override
  String get weeklyBackupReminder => 'Lembrete semanal de backup';

  @override
  String get weeklyBackupReminderDescription =>
      'Me lembre todo domingo de manhã de exportar e salvar.';

  @override
  String notificationDueTitle(String title) {
    return 'Vence: $title';
  }

  @override
  String notificationSoonTitle(String title) {
    return 'Em breve: $title';
  }

  @override
  String notificationReadyTitle(String title) {
    return 'Disponível: $title';
  }

  @override
  String get notificationReadyBody => 'Seu item adiado já está disponível.';

  @override
  String get notificationWeeklyReviewTitle => 'Hora da revisão semanal';

  @override
  String get notificationWeeklyReviewBody =>
      'Revise sua caixa de entrada, listas e projetos para manter seu sistema confiável.';

  @override
  String get notificationBackupTitle =>
      'Faça backup dos seus dados do Trayzero';

  @override
  String notificationBackupBody(String more, String backup) {
    return 'Abra $more → $backup para salvar uma cópia fora deste aparelho.';
  }

  @override
  String get notificationActionSnooze => 'Adiar 1 dia';

  @override
  String get notificationActionSnooze10Minutes => 'Adiar 10 minutos';

  @override
  String get notificationActionSnooze1Hour => 'Adiar 1 hora';

  @override
  String get notificationActionSnoozeTomorrow => 'Adiar até amanhã';

  @override
  String get notificationActionDoneShort => 'Concluída';

  @override
  String get notificationActionSnooze1HourShort => 'Em 1 hora';

  @override
  String get notificationActionSnoozeTomorrowShort => 'Amanhã';

  @override
  String get snoozeRemindsAgain => 'Novo lembrete';

  @override
  String get snoozeCancel => 'Cancelar adiamento';

  @override
  String get notificationActionDone => 'Marcar como concluída';

  @override
  String get notificationActionMoveToNextActions => 'Mover para Próximas ações';

  @override
  String get notificationActionStartReview => 'Começar revisão';

  @override
  String get notificationActionBackUpNow => 'Fazer backup agora';

  @override
  String get notificationChannelName => 'Lembretes';

  @override
  String get notificationChannelDescription =>
      'Lembretes do Trayzero para tarefas e revisões';

  @override
  String get importConfirmTitle => 'Importar este backup?';

  @override
  String importConfirmBody(String sections) {
    return 'Isso vai adicionar ou atualizar $sections.\n\nEntradas existentes com o mesmo id serão sobrescritas pela versão do backup. Isso não pode ser desfeito.';
  }

  @override
  String get importButton => 'Importar';

  @override
  String get importFromPasteTitle => 'Colar JSON do backup';

  @override
  String get importFromPasteDescription =>
      'Cole o texto do backup em vez de escolher arquivo.';

  @override
  String get pasteBackupHint => 'Cole o JSON aqui…';

  @override
  String get crashReports => 'Enviar relatórios de falha';

  @override
  String get crashReportsDescription =>
      'Relatórios anônimos de falhas e erros via Sentry. Nenhum dado pessoal é coletado. Desligado por padrão.';

  @override
  String get crashReportsEnabled =>
      'Os relatórios de falha serão enviados na próxima abertura';

  @override
  String get crashReportsDisabled => 'Relatórios de falha desligados';

  @override
  String get showOnboardingAgain => 'Mostrar a introdução de novo';

  @override
  String get versionLabel => 'Versão';

  @override
  String get settingsFooter =>
      'Local primeiro. Seus dados são armazenados neste aparelho. Inspirado na metodologia Getting Things Done de David Allen.';

  @override
  String get editTitle => 'Editar';

  @override
  String get saveError =>
      'Não foi possível salvar as alterações. Tente novamente.';

  @override
  String get itemDeletedWhileEditing =>
      'Este item foi excluído, então suas últimas alterações não foram salvas.';

  @override
  String get savedIndicator => 'Salvo';

  @override
  String get inspectorSaving => 'Salvando…';

  @override
  String get inspectorNotSaved => 'Não salvo';

  @override
  String get titleLabel => 'Título';

  @override
  String get titleRequired => 'Digite um título';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return 'O título é obrigatório. Ao sair, fica “$title”.';
  }

  @override
  String get notesLabel => 'Notas';

  @override
  String get statusSection => 'Status';

  @override
  String get contextSection => 'Contexto';

  @override
  String get energySection => 'Energia';

  @override
  String get timeEstimateSection => 'Tempo estimado';

  @override
  String get waitingOnSection => 'Aguardando';

  @override
  String get waitingOnHint => 'Quem ou o que você está aguardando?';

  @override
  String get projectSection => 'Projeto';

  @override
  String get datesSection => 'Datas';

  @override
  String get dueLabel => 'Vence';

  @override
  String get dueByLabel => 'Prazo até';

  @override
  String dueByDate(String date) {
    return 'Prazo até $date';
  }

  @override
  String get deadlineBeforeStart =>
      'O prazo deve ser igual ou posterior à data de início.';

  @override
  String get deferUntilLabel => 'Adiar até';

  @override
  String get repeatSection => 'Repetição';

  @override
  String get recurrenceNeedsDeferHint =>
      'Adicione uma data de Adiamento acima para ativar a repetição — a recorrência empurra essa data para a frente.';

  @override
  String get recurrenceNeedsDueDateHint =>
      'Adicione uma data de Vencimento ou Adiamento acima para ativar a repetição — a recorrência empurra essa data para a frente.';

  @override
  String get recurrenceExplanation =>
      'Ao concluir este item, a próxima ocorrência aparece com as datas deslocadas.';

  @override
  String get recurrenceNoDateNextActionError =>
      'Este item se repete mas não tem data de Adiamento, então concluí-lo não cria a próxima ocorrência. Adicione uma data de Adiamento acima ou desligue a repetição.';

  @override
  String get recurrenceNoDateError =>
      'Este item se repete mas não tem Vencimento nem Adiamento, então concluí-lo não cria a próxima ocorrência. Adicione uma data acima ou desligue a repetição.';

  @override
  String get attachmentsSection => 'Anexos';

  @override
  String get markComplete => 'Marcar como concluído';

  @override
  String get inspectorMove => 'Mover…';

  @override
  String get moreDetails => 'Mais detalhes';

  @override
  String get reopen => 'Reabrir';

  @override
  String get deleteItemConfirmTitle => 'Excluir este item?';

  @override
  String get deleteItemConfirmBody => 'Não dá para desfazer.';

  @override
  String get completeError => 'Não foi possível concluir este item.';

  @override
  String get reopenError => 'Não foi possível reabrir este item.';

  @override
  String get remindersBlockedWarning =>
      'Os lembretes estão bloqueados nos ajustes do sistema — você não vai ser avisado.';

  @override
  String get remindersOffWarning =>
      'Os lembretes estão desligados — você não vai ser avisado.';

  @override
  String get preciseReminderOffWarning =>
      'A precisão dos lembretes está desligada — lembretes curtos podem atrasar.';

  @override
  String get allowExactAlarms => 'Permitir alarmes exatos';

  @override
  String get noContextsAvailable =>
      'Ainda sem contextos — adicione alguns nos Ajustes.';

  @override
  String get noActiveProjects => 'Ainda sem projetos ativos.';

  @override
  String get attachmentPhoto => 'Foto';

  @override
  String get attachmentCamera => 'Câmera';

  @override
  String get attachmentVoiceMemo => 'Áudio';

  @override
  String get attachmentStop => 'Parar';

  @override
  String get remove => 'Remover';

  @override
  String get imageViewerClose => 'Fechar';

  @override
  String imageViewerCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String attachmentPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '$count foto',
    );
    return '$_temp0';
  }

  @override
  String attachmentAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas de voz',
      one: '$count nota de voz',
    );
    return '$_temp0';
  }

  @override
  String attachmentFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '$count arquivo',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => 'Área de foco';

  @override
  String get useProjectArea => 'Usar a área do projeto';

  @override
  String projectAreaName(String name) {
    return '$name (do projeto)';
  }

  @override
  String get filterNoArea => 'Sem área';

  @override
  String get filterAllAreas => 'Todas as áreas';

  @override
  String get areasUsage =>
      'Atribua áreas nos detalhes das tarefas e dos projetos. Use o filtro de áreas em Próximas ações para alternar entre elas.';

  @override
  String get areasTitle => 'Áreas de responsabilidade';

  @override
  String get newArea => 'Nova área';

  @override
  String get renameArea => 'Renomear área';

  @override
  String get areasEmptyMessage =>
      'Crie uma área como Casa, Estudos ou Pessoal para agrupar tarefas e projetos.';

  @override
  String get areaNameHint => 'ex.: Saúde, Carreira, Família';

  @override
  String deleteAreaConfirmTitle(String name) {
    return 'Excluir \"$name\"?';
  }

  @override
  String get deleteAreaWarning =>
      'As tarefas e os projetos serão mantidos. As atribuições a esta área serão removidas.';

  @override
  String get contextsTitle => 'Contextos';

  @override
  String get newContext => 'Novo contexto';

  @override
  String get editContext => 'Editar contexto';

  @override
  String get contextsEmptyMessage =>
      'Ainda sem contextos. Contextos marcam ações por onde ou com o quê dá para fazer (@telefone, @casa, @recados).';

  @override
  String get nameLabel => 'Nome';

  @override
  String get iconLabel => 'Ícone';

  @override
  String get colorLabel => 'Cor';

  @override
  String deleteContextConfirmTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get deleteContextWarning =>
      'Itens que usam este contexto vão perdê-lo.';

  @override
  String get contextNameTaken => 'Já existe um contexto com esse nome.';

  @override
  String get calendarSyncTitle => 'Sincronizar com a agenda';

  @override
  String get calendarSyncIntro =>
      'Espelha itens com vencimento na agenda do sistema e traz de volta para a caixa de entrada do Trayzero eventos marcados com \"#gtd\".';

  @override
  String get enableCalendarSync => 'Ativar sincronização com a agenda';

  @override
  String get targetCalendar => 'Agenda de destino';

  @override
  String get calendarAccessDenied =>
      'Acesso à agenda negado. Conceda para escolher uma agenda de destino.';

  @override
  String get grantCalendarAccess => 'Conceder acesso à agenda';

  @override
  String get noCalendarsAvailable =>
      'Nenhuma agenda disponível ainda. Se você acabou de conceder acesso, espere um momento e tente de novo. Verifique também se a sincronização da agenda está ligada para sua conta nos ajustes do sistema.';

  @override
  String get mirrorOutAction => 'Espelhar itens → agenda';

  @override
  String get importInAction => 'Importar eventos #gtd → caixa';

  @override
  String mirrorOutSuccess(int written) {
    return '$written itens espelhados';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return '$written itens espelhados, $removed obsoletos removidos';
  }

  @override
  String importInSuccess(int count) {
    return '$count eventos da agenda importados';
  }

  @override
  String get mirroringProgress => 'Espelhando…';

  @override
  String get importingProgress => 'Importando…';

  @override
  String get calendarSyncTip =>
      'Dica: coloque \"#gtd\" em qualquer lugar do título de um evento da agenda e ele aparecerá na sua caixa do Trayzero na próxima sincronização.';

  @override
  String get gtdDiagramTitle => 'Como o GTD funciona';

  @override
  String get gtdDiagramSubtitle =>
      'Cinco passos para tirar cada laço aberto da sua cabeça e colocá-lo em um sistema confiável. Toque em uma lista destacada para ir direto até lá.';

  @override
  String get gtdDiagramSubtitleDesktop =>
      'Cinco passos para tirar cada laço aberto da sua cabeça e colocá-lo em um sistema confiável. Clique em uma lista destacada para ir direto até lá.';

  @override
  String get gtdAttribution =>
      'Metodologia de David Allen · gettingthingsdone.com';

  @override
  String get youAreHere => 'Você está aqui';

  @override
  String get gtdStage1Body =>
      'Jogue na Caixa tudo o que estiver ocupando sua mente — tarefas, ideias, preocupações. Sem filtrar, sem organizar, ainda não.';

  @override
  String get captureHomeScreenTitle => 'Captura pela tela de início';

  @override
  String get captureAndroidWidgetHelp =>
      'Adicione o widget da caixa de entrada para capturar uma ideia e voltar à tela de início. Para ver também os títulos, escolha Lista da caixa de entrada na galeria de widgets.';

  @override
  String get captureWidgetManual =>
      'Mantenha pressionada a tela de início e escolha Widgets → Trayzero → Caixa de entrada do Trayzero.';

  @override
  String get captureAddWidget => 'Adicionar widget da caixa de entrada';

  @override
  String get captureIosWidgetHelp =>
      'Mantenha pressionada a tela de início, toque em Editar → Adicionar Widget, procure Trayzero e escolha o widget da caixa de entrada. Para ver também os títulos, escolha Lista da caixa de entrada na galeria de widgets.';

  @override
  String get capturePinShortcutHelp =>
      'Para acessar com um toque, crie um atalho com a ação “Adicionar à caixa de entrada” do Trayzero. Defina Texto como “Perguntar Sempre” e escolha “Adicionar à Tela de Início” no menu do atalho.';

  @override
  String get captureShortcutsHelp =>
      'No app Atalhos, procure Trayzero e execute “Adicionar à caixa de entrada” para capturar texto sem abrir o Trayzero.';

  @override
  String get captureOpenShortcuts => 'Abrir Atalhos';

  @override
  String get gtdStage2Body =>
      'Pegue um item de cada vez e decida o que é. O fluxo de Esclarecer passa cada um por esta árvore de decisão:';

  @override
  String get gtdStage3Body =>
      'O resultado vai parar na lista certa, para que nada mais viva na sua cabeça.';

  @override
  String get gtdStage3Footnote =>
      'Aguardando / Agenda / Algum dia / Referência ficam em Revisar.';

  @override
  String get gtdStage4Body =>
      'Revise suas listas regularmente — principalmente na Revisão Semanal — para que o sistema continue confiável.';

  @override
  String get gtdStage5Body =>
      'Só faça o trabalho — escolha ações por contexto, tempo, energia e prioridade, com a mente limpa.';

  @override
  String get decisionNotActionableQ => 'Não é acionável?';

  @override
  String get decisionNotActionableA =>
      'Descartar, Algum dia/talvez ou Referência';

  @override
  String get decisionTwoMinQ => 'Menos de 2 minutos?';

  @override
  String get decisionTwoMinA => 'Faça agora mesmo';

  @override
  String get decisionDelegateQ => 'Outra pessoa deveria fazer?';

  @override
  String get decisionDelegateA => 'Delegar → Aguardando';

  @override
  String get decisionMultiStepQ => 'Precisa de mais de um passo?';

  @override
  String get decisionMultiStepA => 'Vire um Projeto';

  @override
  String get decisionOtherwiseQ => 'Caso contrário';

  @override
  String get decisionOtherwiseA => 'Defina a próxima ação concreta';

  @override
  String get supportTitle => 'Apoiar o Trayzero';

  @override
  String get supportIntro =>
      'O Trayzero é gratuito, com todos os recursos liberados. Se ele te ajuda, você pode contribuir — isso mantém o app independente e sem anúncios.';

  @override
  String get supportUnavailable =>
      'As opções de apoio estão indisponíveis no momento.';

  @override
  String get supportTipHeader => 'Deixar uma gorjeta';

  @override
  String get supportTipSmall => 'Gorjeta pequena';

  @override
  String get supportTipLarge => 'Gorjeta grande';

  @override
  String get supportSupporterYearly => 'Apoiador — anual';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / ano · melhor valor · apoia o desenvolvimento';
  }

  @override
  String get supportSupporterMonthly => 'Apoiador — mensal';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / mês · cancele quando quiser';
  }

  @override
  String supportOpeningStore(String store) {
    return 'Abrindo $store…';
  }

  @override
  String get supportRestoring => 'Restaurando compras…';

  @override
  String get supportRestore => 'Restaurar compras';

  @override
  String get supportRestoreSubtitle =>
      'Já é apoiador? Restaure neste dispositivo.';

  @override
  String get supportAutoRenewNote =>
      'As assinaturas renovam automaticamente até serem canceladas nos Ajustes.';

  @override
  String get legalPrivacyPolicy => 'Política de Privacidade';

  @override
  String get legalTermsOfUse => 'Termos de Uso';

  @override
  String get supportThanksTip => 'Muitíssimo obrigado! 💙';

  @override
  String get supportThanksSupporter => 'Você agora é apoiador — obrigado! 💙';

  @override
  String get supportRestored => 'Compras restauradas. Bem-vindo de volta! 💙';

  @override
  String get supportRestoreNone => 'Nenhuma compra anterior encontrada.';

  @override
  String get supportBadgeYearly => 'Apoiador · anual';

  @override
  String get supportBadgeMonthly => 'Apoiador · mensal';

  @override
  String get supportBadgeGeneric => 'Apoiador';

  @override
  String get supportBadgeSubtitle =>
      'Obrigado por manter o Trayzero independente.';

  @override
  String get calendarLookupFailed =>
      'Não foi possível carregar os calendários. Verifique a sincronização da conta no aplicativo Calendário e tente novamente.';

  @override
  String get calendarPermissionHelp =>
      'Se a solicitação não aparecer, permita o acesso ao calendário nas configurações do aplicativo e volte aqui.';

  @override
  String get calendarOpenSettings => 'Abrir configurações do aplicativo';

  @override
  String get calendarSettingsFailed =>
      'Abra as configurações do dispositivo e permita que o Trayzero acesse o calendário.';

  @override
  String get calendarSelectionUnavailable =>
      'O calendário selecionado não está mais disponível. Escolha outro calendário.';

  @override
  String get dockIconAmber => 'Âmbar';

  @override
  String get dockIconSystem => 'Sistema';

  @override
  String get dockIcon => 'Ícone do Dock';

  @override
  String get dockIconDescription =>
      'Escolha o ícone no Dock enquanto o Trayzero estiver aberto. A escolha permanece neste Mac após as atualizações.';

  @override
  String get finderIcon => 'Usar este ícone no Finder e na busca';

  @override
  String get finderIconInstructions =>
      'Copie o ícone e abra o Finder. Com o Trayzero selecionado, pressione ⌘I, clique no ícone pequeno no canto superior esquerdo e pressione ⌘V. Talvez seja preciso repetir após uma atualização.';

  @override
  String get finderIconCopyFailed =>
      'Não foi possível copiar o ícone. Tente novamente.';

  @override
  String get copyIconAndOpenFinder => 'Copiar ícone e abrir o Finder';

  @override
  String get appIcon => 'Ícone do app';

  @override
  String get appIconAndroidDescription =>
      'Escolha um ícone da tela inicial independente da cor do app. O inicializador pode levar um momento para atualizar ou aplicar sua própria tonalidade.';

  @override
  String get appIconDescription =>
      'Escolha um ícone independente da cor do app. O dispositivo pode aplicar sua própria tonalidade. O iOS mostra um aviso ao alterar o ícone.';

  @override
  String get appIconChangeFailed =>
      'Não foi possível alterar o ícone. Tente novamente com o Trayzero aberto.';

  @override
  String get textSizeLabel => 'Tamanho do texto';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return 'Aumenta ou diminui o texto e os ícones neste computador. Você também pode pressionar $bigger e $smaller.';
  }

  @override
  String get textSizeBigger => 'Texto maior';

  @override
  String get textSizeSmaller => 'Texto menor';

  @override
  String get textSizeDefault => 'Tamanho de texto padrão';

  @override
  String get textSizeReset => 'Redefinir';

  @override
  String get textSizeSearchTerms => 'zoom, ampliar, aumentar, diminuir, fonte';

  @override
  String get appColor => 'Cor do app';

  @override
  String get appColorDescription =>
      'Funciona nos modos claro e escuro. As cores das listas GTD mantêm seu significado.';

  @override
  String get paletteAmber => 'Âmbar Trayzero — Padrão';

  @override
  String get paletteBlue => 'Azul';

  @override
  String get paletteCyan => 'Ciano';

  @override
  String get paletteTeal => 'Azul-petróleo';

  @override
  String get paletteGreen => 'Verde';

  @override
  String get paletteViolet => 'Violeta';

  @override
  String get paletteRose => 'Rosa';

  @override
  String get appIconNotificationNote =>
      'As notificações Android usam a cor do ícone do app selecionado ao agendar lembretes. As notificações existentes são atualizadas ao serem reagendadas. Alguns dispositivos podem exibir o ícone original do app.';

  @override
  String get appearanceSaveFailed =>
      'Não foi possível salvar a aparência. A configuração anterior foi restaurada.';

  @override
  String mirrorOutPendingCleanup(int count) {
    return 'Ainda há $count eventos do calendário para remover. Sincronize novamente.';
  }

  @override
  String get weeklyReviewResume => 'Retomar revisão semanal';

  @override
  String get weeklyReviewStartOver => 'Recomeçar';

  @override
  String get weeklyReviewStartOverTitle => 'Recomeçar a revisão semanal?';

  @override
  String get weeklyReviewStartOverBody =>
      'Seu progresso nesta revisão será apagado e você recomeçará do primeiro passo. As alterações já feitas em itens e projetos são mantidas.';

  @override
  String get weeklyReviewProgressSaved => 'Seu progresso é salvo ao sair.';

  @override
  String get weeklyReviewSaveError =>
      'Não foi possível salvar seu progresso. Tente novamente.';

  @override
  String get weeklyReviewActionError =>
      'Não foi possível salvar esta alteração. Tente novamente.';

  @override
  String get weeklyReviewListEmpty => 'Nada para revisar aqui.';

  @override
  String get weeklyReviewProjectAwaiting =>
      'O trabalho pendente ou agendado faz este projeto avançar.';

  @override
  String get weeklyReviewProjectMoving => 'Próxima ação definida';

  @override
  String get weeklyReviewOpenProject => 'Abrir projeto';

  @override
  String get processTwoMinNo => 'Não — continuar esclarecendo';

  @override
  String get twoMinRule =>
      'A regra dos dois minutos: se fazer leva menos tempo que registrar, faça agora.';

  @override
  String get delegateYes => 'Sim — delegar e aguardar uma resposta';

  @override
  String get delegateNo => 'Não — é minha responsabilidade';

  @override
  String get singleStepQuestion => 'É uma única ação concreta?';

  @override
  String get singleStepYes => 'Sim — uma única próxima ação';

  @override
  String get singleStepProject => 'Não — é um projeto';

  @override
  String get processCreateAndSetUpProject => 'Criar e configurar o projeto';

  @override
  String get processCreateProjectAndContinue => 'Criar e continuar';

  @override
  String get processBackToInbox =>
      'Voltar ao processamento da caixa de entrada';

  @override
  String get projectOriginalCapture => 'Captura original';

  @override
  String get projectRule =>
      'Um projeto é um resultado que exige mais de uma ação e pode ser concluído em até um ano.';

  @override
  String get deferQuestion => 'Quando você pode fazer isso?';

  @override
  String get deferAsap => 'Disponível agora';

  @override
  String get deferCalendar => 'Num dia ou horário específico';

  @override
  String get deferChooseDate => 'Adiar até uma data';

  @override
  String get processDetailsTitle => 'Adicionar detalhes';

  @override
  String get processFileNextAction => 'Salvar como próxima ação';

  @override
  String get processFileCalendar => 'Salvar no calendário';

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
    return 'Adiado até $date';
  }

  @override
  String get recurrenceDaily => 'Diariamente';

  @override
  String get recurrenceWeekly => 'Semanalmente';

  @override
  String get recurrenceMonthly => 'Mensalmente';

  @override
  String get recurrenceYearly => 'Anualmente';

  @override
  String get createProject => 'Criar';

  @override
  String get projectPickerTitle => 'Mover para um projeto';

  @override
  String get projectMoved => 'Movido para um projeto.';

  @override
  String get projectDetached => 'Removido do projeto.';

  @override
  String get noProject => 'Sem projeto';

  @override
  String repeatNumberRangeError(int minimum) {
    return 'Digite um número de $minimum a 999.';
  }

  @override
  String get decreaseRepeatInterval => 'Diminuir o intervalo de repetição';

  @override
  String get increaseRepeatInterval => 'Aumentar o intervalo de repetição';

  @override
  String get decreaseRepeatCount => 'Diminuir o número de repetições';

  @override
  String get increaseRepeatCount => 'Aumentar o número de repetições';

  @override
  String get repeatOn => 'Repetir em';

  @override
  String get repeatMonthlyOn => 'Em';

  @override
  String get repeatDayOfMonth => 'Dia do mês';

  @override
  String repeatOnDayNumber(int day) {
    return 'No dia $day';
  }

  @override
  String get repeatLastDay => 'Último dia';

  @override
  String repeatDatesPreview(String dates) {
    return 'Datas: $dates';
  }

  @override
  String get repeatDayOfWeek => 'Dia da semana';

  @override
  String get repeatFirst => 'Primeiro';

  @override
  String get repeatSecond => 'Segundo';

  @override
  String get repeatThird => 'Terceiro';

  @override
  String get repeatFourth => 'Quarto';

  @override
  String get repeatFifth => 'Quinto';

  @override
  String get repeatLast => 'Último';

  @override
  String get repeatEnds => 'Termina';

  @override
  String get repeatNever => 'Nunca';

  @override
  String get repeatOnDate => 'Em uma data';

  @override
  String get repeatAfterCount => 'Após um número de vezes';

  @override
  String get weekdayListSeparator => ', ';

  @override
  String get dueToday => 'Vence hoje';

  @override
  String get reschedule => 'Reagendar';

  @override
  String get complete => 'Concluir';

  @override
  String get drop => 'Descartar';

  @override
  String get trash => 'Lixeira';

  @override
  String itemEnergyLabel(String energy) {
    return 'Energia: $energy';
  }

  @override
  String waitingOnPerson(String person) {
    return 'Aguardando $person';
  }

  @override
  String dueOverdueDays(int days) {
    return 'Atrasado · $days d';
  }

  @override
  String dueTodayAt(String time) {
    return 'Vence hoje, $time';
  }

  @override
  String get itemRowToday => 'Hoje';

  @override
  String get itemRowTomorrow => 'Amanhã';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day, dia inteiro';
  }

  @override
  String get itemRowOpenProject => 'Abrir projeto';

  @override
  String selectItem(String title) {
    return 'Selecionar $title';
  }

  @override
  String markItemDone(String title) {
    return 'Marcar $title como concluído';
  }

  @override
  String repeatLastOnDate(String date) {
    return 'Última vez em $date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Após $count ocorrências',
      one: 'Após $count ocorrência',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · até $date';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$pattern · $count ocorrências',
      one: '$pattern · $count ocorrência',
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
      'first': 'primeira',
      'second': 'segunda',
      'third': 'terceira',
      'fourth': 'quarta',
      'fifth': 'quinta',
      'other': 'última',
    });
    return '$cadence · $_temp0 ocorrência de $weekday';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadence · último dia';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count dias',
      one: 'Todos os dias',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count semanas',
      one: 'Toda semana',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count meses',
      one: 'Todo mês',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count anos',
      one: 'Todo ano',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => 'Adicionar e continuar';

  @override
  String captureAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens adicionados à caixa de entrada',
      one: '$count item adicionado à caixa de entrada',
    );
    return '$_temp0';
  }

  @override
  String get folderBackupChoose => 'Escolher pasta de backup';

  @override
  String get folderBackupSaving => 'Fazendo backup…';

  @override
  String get folderBackupOff => 'Os backups automáticos estão desativados.';

  @override
  String get folderBackupNever => 'Nenhum backup concluído ainda.';

  @override
  String folderBackupLastSuccess(String date) {
    return 'Último backup: $date';
  }

  @override
  String get folderBackupFailed =>
      'Falha no backup. Verifique o acesso à pasta e o espaço livre e tente novamente.';

  @override
  String get folderBackupHistoryWarning =>
      'Backup salvo, mas não foi possível remover os backups antigos.';

  @override
  String get folderBackupNow => 'Fazer backup agora';

  @override
  String get doViewToday => 'Hoje';

  @override
  String get doViewNextActions => 'Próximas ações';

  @override
  String get todayPlanCardTitle => 'Planeje seu dia';

  @override
  String get todayPlanCardBody =>
      'Escolha em que vai se concentrar hoje. Leva cerca de dois minutos.';

  @override
  String get todayPlanAction => 'Planejar hoje';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens de antes precisam de uma decisão',
      one: '$count item de antes precisa de uma decisão',
    );
    return '$_temp0';
  }

  @override
  String get todayFocusHeader => 'Foco';

  @override
  String todayDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concluídos hoje',
      one: '$count concluído hoje',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return 'Estimativa: cerca de $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sem estimativa',
      one: '$count sem estimativa',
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
    return '$hours h';
  }

  @override
  String durationHoursMinutesCompact(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '$hours hora',
    );
    return '$_temp0';
  }

  @override
  String durationMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '$minutes minuto',
    );
    return '$_temp0';
  }

  @override
  String get todayEmptyTitle => 'Nada em foco ainda';

  @override
  String get todayEmptyMessage =>
      'Marque próximas ações com estrela para se comprometer com elas hoje, ou planeje seu dia.';

  @override
  String get focusAddTooltip => 'Adicionar a Hoje';

  @override
  String get focusRemoveTooltip => 'Remover de Hoje';

  @override
  String focusAddItem(String title) {
    return 'Adicionar $title a Hoje';
  }

  @override
  String focusRemoveItem(String title) {
    return 'Remover $title de Hoje';
  }

  @override
  String get focusError => 'Não foi possível atualizar Hoje. Tente novamente.';

  @override
  String get planTodayIntro =>
      'Marque com estrela o que vai assumir hoje. Mantenha curto — todo o resto continua nas suas listas.';

  @override
  String get planSectionCarryOver => 'De antes';

  @override
  String get planCarryOverHint =>
      'Os itens que você não mantiver voltam para suas listas quando você começar o dia.';

  @override
  String get planKeepAll => 'Manter todos';

  @override
  String get planSectionCalendar => 'Agenda';

  @override
  String get planOnToday => 'Em Hoje';

  @override
  String get planSectionWaiting => 'Acompanhamentos pendentes';

  @override
  String get planSectionAvailable => 'Disponíveis a partir de hoje';

  @override
  String get planEmpty =>
      'Ainda não há nada para planejar. Processe sua caixa de entrada para criar próximas ações.';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count em foco para hoje',
      one: '$count em foco para hoje',
      zero: 'Nada em foco ainda',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => 'Começar meu dia';

  @override
  String get planDoneSnackbar => 'Seu dia está planejado';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dia planejado · $count itens voltaram para as listas',
      one: 'Dia planejado · $count item voltou para a lista',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError =>
      'Não foi possível salvar seu plano. Tente novamente.';

  @override
  String get captureTipDates =>
      'Dica: adicione @contexto, #projeto, +etiqueta ou uma data em inglês como “tomorrow”.';

  @override
  String get captureTipSigils =>
      'Dica: adicione @contexto, #projeto ou +etiqueta.';

  @override
  String startsOnDate(String date) {
    return 'Começa $date';
  }

  @override
  String dueOnDate(String date) {
    return 'Vence $date';
  }

  @override
  String captureChipProject(String name) {
    return 'Projeto: $name';
  }

  @override
  String get captureKeepAsText => 'Manter como texto';

  @override
  String get captureRecognized => 'Detalhes reconhecidos';

  @override
  String deferUseStartDate(String date) {
    return 'Começar em $date';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return 'Sem atividade há $days+ dias';
  }

  @override
  String get weeklyReviewMarkReviewed => 'Marcar como revisado';

  @override
  String get weeklyReviewReviewed => 'Revisado';

  @override
  String weeklyReviewLastReviewed(String date) {
    return 'Revisado pela última vez em $date';
  }

  @override
  String get weeklyReviewNeverReviewed => 'Ainda não revisado';

  @override
  String get weeklyReviewLastFinishedToday => 'Concluída pela última vez hoje';

  @override
  String get weeklyReviewLastFinishedYesterday =>
      'Concluída pela última vez ontem';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return 'Concluída pela última vez há $_temp0';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return 'Revisados $done de $total';
  }

  @override
  String get importFromApp => 'Importar de outro app';

  @override
  String get importSourcePlainText => 'Texto simples / TaskPaper';

  @override
  String get importHintTodoist =>
      'Menu do projeto › Exportar como modelo › CSV, ou um ZIP de backup em Configurações › Backups.';

  @override
  String get importHintTickTick =>
      'No site do TickTick: Configurações › Conta › Backup e importação › Gerar backup (CSV).';

  @override
  String get importHintNirvana =>
      'No app web do Nirvana, exporte seus dados como CSV ou JSON.';

  @override
  String get importHintOmniFocus =>
      'Selecione projetos e depois Editar › Copiar como TaskPaper. Cole aqui ou salve como arquivo.';

  @override
  String get importHintPlainText =>
      'Things: copie as tarefas e cole aqui, uma por linha. Apenas texto básico; exportações do banco de dados do Things não são compatíveis.';

  @override
  String get importChooseFile => 'Escolher arquivo';

  @override
  String get importPasteText => 'Colar texto';

  @override
  String get importPasteTitle => 'Colar tarefas';

  @override
  String get importPasteHint =>
      'Uma tarefa por linha. Recue tarefas sob uma linha terminada em “:” para criar um projeto.';

  @override
  String get importPasteContinue => 'Pré-visualizar';

  @override
  String get importPreviewNothingYet => 'Nada foi adicionado ainda.';

  @override
  String get importPreviewProjects => 'Projetos';

  @override
  String get importProjectNew => 'Novo';

  @override
  String get importProjectExisting => 'Adiciona ao existente';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ações',
      one: '$count ação',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return 'Novos: $names';
  }

  @override
  String importContextsExisting(String names) {
    return 'Você já tem: $names';
  }

  @override
  String get importGoodToKnow => 'Bom saber';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas concluídas ou descartadas ignoradas',
      one: '$count tarefa concluída ou descartada ignorada',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ações com prazo vão para o Calendário',
      one: '$count ação com prazo vai para o Calendário',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datas ilegíveis ficam nas notas',
      one: '$count data ilegível fica nas notas',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regras de repetição ficam nas notas',
      one: '$count regra de repetição fica nas notas',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subtarefas viram ações separadas',
      one: '$count subtarefa vira uma ação separada',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas anotam sua seção nas notas',
      one: '$count tarefa anota sua seção nas notas',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tarefas tinham prioridade, sinalização ou responsável que não é importado',
      one:
          '$count tarefa tinha prioridade, sinalização ou responsável que não é importado',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas sem título ignoradas',
      one: '$count linha sem título ignorada',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Em $count projetos que misturavam seções sequenciais e paralelas, todas as seções agora seguem em ordem',
      one:
          'Em $count projeto que misturava seções sequenciais e paralelas, todas as seções agora seguem em ordem',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas adicionadas',
      one: '$count tarefa adicionada',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => 'Última importação';

  @override
  String get importUndoConfirmTitle => 'Desfazer esta importação?';

  @override
  String get importUndoHint =>
      'Ao desfazer a importação, as tarefas que continuam como foram importadas são removidas. As tarefas que você alterou são mantidas.';

  @override
  String importUndoKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas que você alterou foram mantidas.',
      one: '$count tarefa que você alterou foi mantida.',
    );
    return '$_temp0';
  }

  @override
  String get importDoneBody =>
      'Mudou de ideia? Desfazer remove exatamente o que esta importação adicionou, e nada mais.';

  @override
  String get importPrioritiesTurnedOn =>
      'As prioridades de ações foram ativadas para mostrar as importadas. Você pode desativá-las em Mais › Fluxo de trabalho.';

  @override
  String get importUndo => 'Desfazer importação';

  @override
  String get importFinish => 'Concluir';

  @override
  String get importUndoneTitle => 'Importação desfeita';

  @override
  String get importUndoneBody =>
      'Tudo o que esta importação adicionou foi removido.';

  @override
  String get importRemindersBlockedBody =>
      'Ative as notificações para receber lembretes das tarefas importadas.';

  @override
  String get importRemindersFailed =>
      'Alguns lembretes ainda não puderam ser agendados. Eles serão definidos na próxima vez que o app abrir.';

  @override
  String importErrorUnrecognized(String source) {
    return 'Isto não parece uma exportação do $source. Confira os passos e tente de novo.';
  }

  @override
  String get importErrorNoTasks => 'Nenhuma tarefa aberta para importar.';

  @override
  String get importErrorUnreadable =>
      'Não é possível ler este arquivo. Escolha uma exportação em texto, CSV ou ZIP.';

  @override
  String get importErrorInvalidJson =>
      'Este arquivo do Mindwtr está danificado ou incompleto. Exporte o backup novamente e tente de novo.';

  @override
  String get importErrorEncrypted =>
      'Este arquivo do Mindwtr está criptografado, então o Trayzero não consegue lê-lo. No Mindwtr, escolha Configurações → Dados → Exportar backup (JSON) em vez do arquivo de sincronização.';

  @override
  String get importErrorWrite => 'A importação falhou. Nada foi adicionado.';

  @override
  String get importErrorUndo =>
      'Não foi possível desfazer a importação. Tente de novo.';

  @override
  String get tagsAndPeopleLabel => 'Etiquetas e pessoas';

  @override
  String get tagsEmptyMessage =>
      'Etiquetas marcam itens em todas as listas. Marque uma etiqueta como pessoa para manter uma pauta do que conversar com ela. Dica: digite +etiqueta ao capturar.';

  @override
  String get newTag => 'Nova etiqueta';

  @override
  String get editTag => 'Editar etiqueta';

  @override
  String get tagPersonSwitch => 'Pessoa';

  @override
  String get tagPersonSwitchHint => 'Mantém uma pauta do que conversar';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens abertos',
      one: '$count item aberto',
      zero: 'Nenhum item aberto',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count itens abertos a usam. Eles continuam; só a etiqueta é removida.',
      one: '$count item aberto a usa. Ele continua; só a etiqueta é removida.',
      zero: 'Nenhum item aberto a usa.',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => 'Mesclar etiquetas?';

  @override
  String tagMergeBody(String source, String target) {
    return '“$target” já existe. Mesclar “$source” com ela?';
  }

  @override
  String get tagMergeAction => 'Mesclar';

  @override
  String get addTag => 'Adicionar etiqueta';

  @override
  String get tagPickerHint => 'Busque ou crie uma etiqueta';

  @override
  String tagCreate(String name) {
    return 'Criar “$name”';
  }

  @override
  String tagCreatePerson(String name) {
    return 'Criar pessoa “$name”';
  }

  @override
  String get tagsSection => 'Etiquetas';

  @override
  String tagChipSemantics(String name) {
    return 'Etiqueta: $name';
  }

  @override
  String personChipSemantics(String name) {
    return 'Pessoa: $name';
  }

  @override
  String removeTagTooltip(String name) {
    return 'Remover $name';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mais $count etiquetas',
      one: 'mais $count etiqueta',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => 'Etiqueta';

  @override
  String get filterAnyTag => 'Qualquer etiqueta';

  @override
  String get agendasTitle => 'Pautas';

  @override
  String agendasPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas',
      one: '$count pessoa',
    );
    return '$_temp0';
  }

  @override
  String agendaAddHint(String name) {
    return 'Adicione algo para conversar com $name';
  }

  @override
  String get agendaAddTooltip => 'Adicionar à pauta';

  @override
  String agendaEmpty(String name) {
    return 'Ainda nada para conversar com $name.';
  }

  @override
  String get agendaNotFound => 'Esta pessoa não existe mais.';

  @override
  String captureChipNewTag(String name) {
    return 'Nova etiqueta: $name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › selecione Tasks › exporte JSON. Descompacte o download e escolha Tasks.json. As listas ficam nas notas; as tarefas concluídas vão para Concluído.';

  @override
  String get importDuplicateWarning =>
      'Esta mesma entrada já foi importada neste dispositivo. Importar novamente duplicará as tarefas. Cancele se não quiser outra cópia.';

  @override
  String get importHintThings =>
      'Escolha main.sqlite ou um ZIP da pasta da base exportada do Things 3. iPhone/iPad: Ajustes › Geral › Diagnóstico › Inserir código › 491348 › Enviar base. Salve em Arquivos, descompacte .aar e compacte a pasta como ZIP. Mac: encerre o Things antes de copiar. Reconfigure repetições e lembretes.';

  @override
  String importWarnDetailsInNotes(int count) {
    return '$count tarefas mantêm detalhes adicionais nas notas';
  }

  @override
  String get importWarnThingsRecurrence =>
      'As repetições do Things não são importadas. Os modelos são ignorados; reconfigure as repetições das tarefas importadas.';

  @override
  String importWarnSourceReminders(int count) {
    return '$count configurações de lembretes de origem não são importadas';
  }

  @override
  String get importAppleHint =>
      'Escolha listas de lembretes neste dispositivo. Apenas lembretes pendentes são importados.';

  @override
  String get importAppleChooseLists => 'Escolher listas';

  @override
  String get importAppleReloadLists => 'Recarregar listas';

  @override
  String get importAppleNoLists =>
      'Não há listas de lembretes disponíveis neste dispositivo.';

  @override
  String get importAppleDenied =>
      'O acesso aos Lembretes está desativado. Permita o acesso ao Trayzero nos Ajustes do iOS e tente novamente.';

  @override
  String get importAppleUnavailable =>
      'Não foi possível ler os Lembretes da Apple. Tente novamente.';

  @override
  String get importAppleListsChanged =>
      'Uma lista selecionada não está mais disponível. Recarregue as listas e selecione novamente.';

  @override
  String get importAppleLimits =>
      'Seus lembretes da Apple permanecem inalterados. Etiquetas da Apple, sinalizadores, anexos, estrutura de subtarefas, prioridades e alertas originais não são copiados. Importar novamente pode duplicar tarefas.';

  @override
  String get importHintMicrosoftTodo =>
      'Entre para copiar listas e tarefas pendentes. Revise antes de importar; importar novamente pode criar duplicatas.';

  @override
  String get importMicrosoftUnavailable =>
      'A importação do Microsoft To Do não está disponível nesta versão.';

  @override
  String get importMicrosoftSignInError =>
      'O login da Microsoft falhou ou expirou. Entre novamente.';

  @override
  String get importMicrosoftPermissionError =>
      'A Microsoft não permitiu acesso às tarefas. Verifique as permissões ou contate sua organização.';

  @override
  String get importMicrosoftNetworkError =>
      'Não foi possível ler todas as tarefas da Microsoft. Nada foi importado. Verifique sua conexão e tente novamente.';

  @override
  String importWarnSourceDetails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tarefas têm anexos, configurações de lembrete ou estados que não são importados',
      one:
          '$count tarefa tem anexos, configurações de lembrete ou um estado que não são importados',
    );
    return '$_temp0';
  }

  @override
  String get moreGroupOrganize => 'Organizar';

  @override
  String get moreGroupPreferences => 'Preferências';

  @override
  String get skipDelegationTitle => 'Pular a etapa de delegação ao esclarecer';

  @override
  String get skipDelegationDescription =>
      'Vá direto à pergunta sobre a ação única após a etapa dos dois minutos.';

  @override
  String get todaySettingTitle => 'Hoje e planejamento diário';

  @override
  String get todaySettingDescription =>
      'Adiciona uma visualização Hoje em Fazer: marque com estrela no que vai focar e planeje cada manhã. Opcional — o GTD funciona sem ela.';

  @override
  String get moreGroupData => 'Dados';

  @override
  String get moreGroupWorkflow => 'Fluxo de trabalho';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lembretes ativados',
      one: '$count lembrete ativado',
      zero: 'Todos desativados',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => 'Ativado';

  @override
  String get moreOff => 'Desativado';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => 'Os lembretes estão bloqueados';

  @override
  String get moreRemindersBlockedBody =>
      'As notificações estão desativadas, então os lembretes não podem avisar você.';

  @override
  String get moreBackupFailedTitle => 'Falha no backup';

  @override
  String get moreBackupFailedBody =>
      'Não foi possível salvar o backup automático. Verifique a pasta e o espaço livre.';

  @override
  String get moreFix => 'Corrigir';

  @override
  String get moreBackupRestore => 'Backup e restauração';

  @override
  String get moreBackupSubtitleOff => 'O backup automático está desativado';

  @override
  String get moreBackupSubtitleFailed => 'Falha no backup';

  @override
  String get moreImportSources => 'Todoist, TickTick, OmniFocus e mais';

  @override
  String get moreSupportTrailing => 'Opcional';

  @override
  String get moreSupportTrailingSupporter => 'Apoiador';

  @override
  String get moreAboutPrivacy => 'Sobre e privacidade';

  @override
  String get moreHowGtdWorks => 'Como o GTD funciona';

  @override
  String get moreNudgesGroup => 'Avisos';

  @override
  String get moreTimingGroup => 'Horários';

  @override
  String get moreLeadOff => 'Desativado';

  @override
  String get moreLead10 => '10 minutos antes';

  @override
  String get moreLead30 => '30 minutos antes';

  @override
  String get moreLead60 => '1 hora antes';

  @override
  String get moreLead1440 => '1 dia antes';

  @override
  String moreLeadOther(int minutes) {
    return '$minutes minutos antes';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens restaurados',
      one: '$count item restaurado',
    );
    return '$_temp0.';
  }

  @override
  String get moreBackupEmpty => 'Este backup não tem itens para restaurar.';

  @override
  String get moreCouldntOpenLink => 'Não foi possível abrir o link';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version (build $build)';
  }

  @override
  String get supportBestValue => 'Melhor custo-benefício';

  @override
  String get importListIntro =>
      'Escolha onde suas tarefas estão agora. Você verá uma prévia antes de qualquer coisa ser adicionada.';

  @override
  String get importGroupDirect => 'Conectar diretamente';

  @override
  String get importGroupFile => 'De um arquivo de exportação';

  @override
  String get importGroupOther => 'Qualquer outra coisa';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'Modelo CSV ou ZIP de backup';

  @override
  String get importSubThings => 'ZIP do banco de dados ou main.sqlite';

  @override
  String get importSubTickTick => 'CSV de backup';

  @override
  String importMindwtrRepeatedRows(int count) {
    return 'Linhas repetidas ignoradas neste arquivo: $count.';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return 'Já importadas: $count. Estas tarefas serão ignoradas.';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total tarefas',
      one: '$total tarefa',
    );
    return '$imported de $_temp0 para importar';
  }

  @override
  String importArchivedTask(String title) {
    return '“$title” está arquivada e será ignorada.';
  }

  @override
  String importArchivedTasks(int count) {
    return '$count tarefas arquivadas serão ignoradas';
  }

  @override
  String importCancelledTask(String title) {
    return '“$title” foi cancelada e será ignorada.';
  }

  @override
  String importCancelledTasks(int count) {
    return '$count tarefas canceladas serão ignoradas';
  }

  @override
  String importOneTimeTask(String title) {
    return '“$title” será importada sem repetição.';
  }

  @override
  String importOneTimeTasks(int count) {
    return '$count tarefas serão importadas sem repetição';
  }

  @override
  String get importStepMindwtr =>
      'No Mindwtr, abra Configurações → Dados → Exportar backup (JSON). A exportação CSV também funciona.';

  @override
  String get importNoteMindwtr =>
      'O primeiro contexto é atribuído à tarefa. Os demais são salvos como etiquetas.';

  @override
  String get importSubNirvana => 'Exportação CSV ou JSON';

  @override
  String get importSubOmniFocus => 'Arquivo TaskPaper ou colar';

  @override
  String get importSubPlainText => 'Cole uma lista, uma tarefa por linha';

  @override
  String get importSubApple => 'Escolha listas neste dispositivo';

  @override
  String get importSubMicrosoft => 'Listas e tarefas abertas';

  @override
  String get importChipOnDevice => 'No dispositivo';

  @override
  String get importChipSignIn => 'Entrar';

  @override
  String get importBackupFooter => 'Restaurando um backup do Trayzero?';

  @override
  String get importBackupFooterLink => 'Backup e restauração';

  @override
  String get importThingsDeviceIos => 'iPhone / iPad';

  @override
  String get importThingsDeviceMac => 'Mac';

  @override
  String get importCopyCode => 'Copiar código';

  @override
  String get importCodeCopied => 'Código copiado';

  @override
  String get importConnect => 'Conectar';

  @override
  String get importStepGoogleTasks1 =>
      'Abra o Google Takeout e selecione apenas Tasks.';

  @override
  String get importStepGoogleTasks2 =>
      'Exporte e baixe o ZIP quando o Google enviar o e-mail.';

  @override
  String get importStepGoogleTasks3 =>
      'Escolha o ZIP abaixo. Não é preciso descompactar.';

  @override
  String get importOpenTakeout => 'Abrir o Google Takeout';

  @override
  String importOpenLinkFailed(String host) {
    return 'Não foi possível abrir a página. Acesse $host no navegador.';
  }

  @override
  String get importSubSplendo => 'Pelo Google Tasks';

  @override
  String get importStepSplendo1 =>
      'No SplenDO, ative a sincronização com o Google Tasks e aguarde a conclusão.';

  @override
  String get importNoteSplendo =>
      'Horários e repetições podem não ser transferidos. Confira essas tarefas após importar. As listas ficam nas notas; tarefas concluídas vão para Concluído.';

  @override
  String get importNoteGoogleTasks =>
      'As listas ficam nas notas; tarefas concluídas vão para Concluído.';

  @override
  String get importStepTodoist1 =>
      'Abra o menu de um projeto e escolha Exportar como modelo (CSV).';

  @override
  String get importStepTodoist2 =>
      'Ou salve um ZIP de backup em Configurações › Backups.';

  @override
  String get importStepTodoist3 => 'Escolha o arquivo abaixo.';

  @override
  String get importStepTickTick1 =>
      'No site do TickTick, abra Configurações › Conta.';

  @override
  String get importStepTickTick2 =>
      'Abra Backup e importação e toque em Gerar backup (CSV).';

  @override
  String get importStepTickTick3 => 'Escolha o CSV abaixo.';

  @override
  String get importStepNirvana1 =>
      'No app web do Nirvana, exporte seus dados como CSV ou JSON.';

  @override
  String get importStepNirvana2 => 'Escolha o arquivo abaixo.';

  @override
  String get importStepOmniFocus1 => 'No OmniFocus, selecione seus projetos.';

  @override
  String get importStepOmniFocus2 => 'Escolha Editar › Copiar como TaskPaper.';

  @override
  String get importStepOmniFocus3 =>
      'Cole o texto abaixo ou salve como arquivo e escolha-o.';

  @override
  String get importStepPlainText1 =>
      'Copie suas tarefas de qualquer app, uma tarefa por linha.';

  @override
  String get importStepPlainText2 => 'Toque em Colar texto abaixo e cole-as.';

  @override
  String get importStepPlainText2Desktop =>
      'Clique em Colar texto abaixo e cole-as.';

  @override
  String get importNotePlainText =>
      'Somente importação de texto básico. Exportações de banco de dados de outros apps não são compatíveis.';

  @override
  String get importStepApple1 => 'Toque em Escolher listas abaixo.';

  @override
  String get importStepApple2 =>
      'Permita o acesso aos Lembretes quando solicitado.';

  @override
  String get importStepApple3 => 'Marque as listas que deseja importar.';

  @override
  String get importNoteApple =>
      'Somente lembretes abertos são importados. Seus lembretes da Apple não são alterados.';

  @override
  String get importStepMicrosoft1 => 'Toque em Conectar e entre na Microsoft.';

  @override
  String get importStepMicrosoft2 =>
      'O Trayzero copia suas listas e tarefas abertas.';

  @override
  String get importStepMicrosoft3 => 'Revise a prévia antes de importar.';

  @override
  String get importNoteMicrosoft => 'Importar novamente pode criar duplicatas.';

  @override
  String get importStepThingsIos1 =>
      'No Things, abra Ajustes › Geral › Diagnóstico › Inserir código e digite:';

  @override
  String get importStepThingsIos2 =>
      'Toque em Enviar banco de dados do Things e salve em Arquivos.';

  @override
  String get importStepThingsIos3 =>
      'Em Arquivos, descompacte o .aar e compacte a pasta do banco de dados em ZIP.';

  @override
  String get importStepThingsIos4 => 'Escolha esse ZIP abaixo.';

  @override
  String get importStepThingsMac1 => 'Feche o Things no seu Mac.';

  @override
  String get importStepThingsMac2 =>
      'Copie Things Database.thingsdatabase da pasta do Things e compacte a cópia em ZIP.';

  @override
  String get importStepThingsMac3 =>
      'Mova o ZIP (ou o main.sqlite) para este dispositivo e escolha-o abaixo.';

  @override
  String get importNoteThings =>
      'Repetições e lembretes não são transferidos. Recrie-os após importar.';

  @override
  String get importReviewTitle => 'Revisar importação';

  @override
  String importFromSource(String source) {
    return 'De $source';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas',
      one: '$count tarefa',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count tarefas',
      one: 'Importar $count tarefa',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return '$newCount novos · $existingCount existentes';
  }

  @override
  String importShowAll(int count) {
    return 'Ver todos ($count)';
  }

  @override
  String get importChooseTitle => 'Escolha o que importar';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Todas as $count tarefas marcadas',
      one: '$count tarefa marcada',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas deixadas de fora',
      one: '$count tarefa deixada de fora',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => 'Marcar tudo';

  @override
  String get importClearAll => 'Desmarcar tudo';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen de $total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Importar $count de $total tarefas',
      one: 'Importar $count de $total tarefa',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => 'Nada selecionado';

  @override
  String get importContextsAndTags => 'Contextos e etiquetas';

  @override
  String importNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas',
      one: '$count nota',
    );
    return '$_temp0';
  }

  @override
  String get notificationStatusOnTitle => 'Lembretes ativados';

  @override
  String get notificationStatusOnBody =>
      'Os lembretes vão avisar você neste dispositivo.';

  @override
  String get notificationStatusOffTitle => 'Lembretes desativados';

  @override
  String get notificationStatusOffBody =>
      'Os lembretes estão agendados, mas não vão avisar você até que você permita as notificações.';

  @override
  String get notificationStatusBlockedTitle => 'Lembretes bloqueados';

  @override
  String get notificationStatusBlockedBody =>
      'As notificações do Trayzero estão desativadas nas configurações do sistema. Os lembretes não vão avisar você até que você as reative lá.';

  @override
  String get notificationActionEnable => 'Ativar notificações';

  @override
  String get notificationActionTurnOn => 'Ativar';

  @override
  String get notificationActionOpenSettings => 'Abrir Ajustes';

  @override
  String get notificationPrimerTitle => 'Ativar lembretes?';

  @override
  String get notificationPrimerBody =>
      'O Trayzero lembra você de prazos e da sua revisão semanal exibindo uma notificação neste dispositivo. Nada é enviado a um servidor: os lembretes são agendados localmente.\n\nAgora seu dispositivo vai pedir permissão para exibir notificações.';

  @override
  String get notificationPrimerNotNow => 'Agora não';

  @override
  String get notificationPrimerContinue => 'Continuar';

  @override
  String get notificationPromptFailed =>
      'Não foi possível abrir o pedido de notificação.';

  @override
  String get notificationAlreadyOn => 'Os lembretes já estão ativados.';

  @override
  String get notificationOpenedSettings =>
      'Configurações do sistema abertas: ative as notificações do Trayzero.';

  @override
  String get notificationStayOff =>
      'Os lembretes continuam desativados. Você pode ativá-los quando quiser em Mais → Lembretes.';

  @override
  String get notificationNowOn => 'Os lembretes estão ativados.';

  @override
  String get notificationBlocked =>
      'As notificações estão bloqueadas para o Trayzero.';

  @override
  String get exactAlarmSettingsFailed =>
      'Não foi possível abrir as configurações de alarmes exatos.';

  @override
  String get exactAlarmAlreadyOn =>
      'O horário preciso dos lembretes já está ativado.';

  @override
  String get exactAlarmNowOn => 'O horário preciso dos lembretes está ativado.';

  @override
  String get exactAlarmStaysOff =>
      'O horário preciso dos lembretes continua desativado. Lembretes de curto prazo podem atrasar.';

  @override
  String get attachmentRemoved => 'Anexo removido.';

  @override
  String get discardCaptureTitle => 'Descartar esta captura?';

  @override
  String get discardCaptureBody => 'O que você digitou será perdido.';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get discard => 'Descartar';

  @override
  String get processFiledSnackbar => 'Arquivado.';

  @override
  String get errorLoadTitle => 'Não foi possível carregar';

  @override
  String get errorLoadBody => 'Seus dados estão seguros. Tente novamente.';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens adicionados à caixa de entrada',
      one: '$count item adicionado à caixa de entrada',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => 'Filtrar por projeto';

  @override
  String get projectStatusActive => 'Ativo';

  @override
  String get projectStatusOnHold => 'Em espera';

  @override
  String get projectStatusSomeday => 'Algum dia';

  @override
  String get projectStatusDone => 'Concluído';

  @override
  String get projectStatusDropped => 'Descartado';

  @override
  String get projectChangeStatus => 'Alterar status';

  @override
  String get projectShare => 'Compartilhar uma cópia…';

  @override
  String get projectShareTitle => 'Compartilhar uma cópia';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ações em aberto',
      one: '$count ação em aberto',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seções',
      one: '$count seção',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => 'Incluir notas';

  @override
  String get projectShareIncludeCompleted => 'Incluir concluídas';

  @override
  String get projectShareCopyNote =>
      'Envia uma cópia. Alterações posteriores não serão sincronizadas.';

  @override
  String get projectShareAction => 'Compartilhar';

  @override
  String get projectShareCopy => 'Copiar texto';

  @override
  String projectShareOpenLink(String link) {
    return 'Abrir no Trayzero: $link';
  }

  @override
  String get projectShareCopied => 'Copiado. Cole em qualquer mensagem.';

  @override
  String get projectShareFailed =>
      'Não foi possível abrir o compartilhamento. Use Copiar texto.';

  @override
  String get importSharedProjectNotice =>
      'Este texto compartilhado é um projeto do Trayzero. Importe-o como cópia ou mantenha o texto como um item da caixa de entrada.';

  @override
  String get importSharedAddToInbox =>
      'Adicionar como 1 item à caixa de entrada';

  @override
  String get projectInactiveBanner =>
      'Suas ações ficam ocultas em Fazer até que o projeto volte a ficar ativo.';

  @override
  String get projectMakeActive => 'Ativar';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': 'O projeto está ativo novamente',
      'onHold': 'Projeto colocado em espera',
      'someday': 'Projeto movido para Algum dia',
      'done': 'Projeto marcado como concluído',
      'dropped': 'Projeto descartado',
      'other': 'Status do projeto alterado',
    });
    return '$_temp0';
  }

  @override
  String get projectModePhases => 'Fases';

  @override
  String projectPhaseProgress(int number, int total) {
    return 'Fase $number de $total';
  }

  @override
  String get projectPhasesHint =>
      'Conclua cada seção antes de iniciar a próxima. Ações sem seção são independentes.';

  @override
  String get projectAllAtOnce => 'Todas de uma vez';

  @override
  String get projectOneAtATime => 'Uma de cada vez';

  @override
  String get projectModeParallel => 'Em paralelo';

  @override
  String get projectModeSequential => 'Sequencial';

  @override
  String get projectSequentialHint =>
      'Só a primeira etapa aberta aparece em Fazer. Arraste para mudar a ordem.';

  @override
  String get projectStepNext => 'Próxima';

  @override
  String get projectStepQueued => 'Na fila';

  @override
  String get projectStepsSection => 'Etapas';

  @override
  String projectProgressDone(int done, int total) {
    return '$done de $total concluídas';
  }

  @override
  String projectDueOn(String date) {
    return 'Vence $date';
  }

  @override
  String get projectStepWaiting => 'Aguardando';

  @override
  String get projectNextActionPrompt => 'Qual é o próximo passo físico?';

  @override
  String get projectReferenceNote => 'Nota';

  @override
  String get projectAddSection => 'Adicionar seção';

  @override
  String get projectSectionNewTitle => 'Nova seção';

  @override
  String get projectSectionRename => 'Renomear';

  @override
  String get projectSectionRenameTitle => 'Renomear seção';

  @override
  String get projectSectionNameHint => 'Nome da seção';

  @override
  String get projectSectionMoveUp => 'Mover para cima';

  @override
  String get projectSectionMoveDown => 'Mover para baixo';

  @override
  String get projectSectionDelete => 'Excluir seção';

  @override
  String projectSectionDeleted(String name) {
    return 'Seção “$name” excluída';
  }

  @override
  String projectSectionAddAction(String name) {
    return 'Adicionar ação a “$name”';
  }

  @override
  String get projectSectionOptions => 'Opções da seção';

  @override
  String get projectSequentialSectionsHint =>
      'Cada seção mostra sua primeira etapa aberta em Fazer. Arraste para mudar a ordem ou a seção.';

  @override
  String get itemProjectSection => 'Seção';

  @override
  String get itemProjectSectionNone => 'Sem seção';

  @override
  String get projectAwaitingTooltip =>
      'Aguardando: avançando por itens em espera ou agendados';

  @override
  String get projectStalledTooltip =>
      'Parado: sem próxima ação, item em espera ou agendado';

  @override
  String get projectStalledBanner =>
      'Parado: nenhuma próxima ação, item em espera ou agendado. Adicione uma próxima ação para colocá-lo em andamento.';

  @override
  String get projectAwaitingBanner =>
      'Este projeto está avançando apenas por itens em espera ou agendados. Considere adicionar uma próxima ação de acompanhamento para que ele não pare quando eles forem resolvidos.';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count próximas ações',
      one: '$count próxima ação',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count em espera',
      one: '$count em espera',
    );
    return '$_temp0';
  }

  @override
  String projectsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ativos',
      one: '$count ativo',
      zero: '$count ativo',
    );
    return '$_temp0';
  }

  @override
  String get projectsFilterLabel => 'Filtrar projetos';

  @override
  String get projectsFilterAll => 'Todos';

  @override
  String get projectsFilterNoNextAction => 'Sem próxima ação';

  @override
  String get projectsAllMovingTitle =>
      'Todos os projetos ativos estão avançando';

  @override
  String get projectsAllMovingMessage =>
      'Cada um tem uma próxima ação ou está aguardando algo.';

  @override
  String get projectsShowAll => 'Mostrar todos os projetos';

  @override
  String get projectRowNextActionHint => 'Qual é a próxima ação?';

  @override
  String projectAddNextActionFor(String project) {
    return 'Adicionar próxima ação a “$project”';
  }

  @override
  String get projectEditorOr => 'Ou';

  @override
  String get projectPutOnHold => 'Colocar em espera';

  @override
  String get projectMarkDone => 'Marcar como concluído';

  @override
  String get projectNextActionSaveHint =>
      'Salvar e ir para o próximo projeto sem próxima ação';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aguardando $count itens',
      one: 'Aguardando $count item',
      zero: 'Aguardando $count item',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => 'Há uma ação agendada no calendário';

  @override
  String projectMoreSteps(int count) {
    return 'mais $count';
  }

  @override
  String get projectNextActionLater => 'A próxima ação começa mais tarde';

  @override
  String engageHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count próximas ações estão ocultas pelos seus filtros',
      one: '$count próxima ação está oculta pelos seus filtros',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ocultas pelos filtros',
      one: '$count oculta pelos filtros',
    );
    return '$_temp0';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etapas de projeto na fila ocultas',
      one: '$count etapa de projeto na fila oculta',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return 'Concluído. A seguir: $title';
  }

  @override
  String get filterReset => 'Redefinir';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você já tem $count projetos.',
      one: 'Você já tem $count projeto.',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable =>
      'As compras não estão disponíveis no momento.';

  @override
  String get purchaseErrProducts =>
      'Não foi possível carregar os produtos. Verifique sua conexão e tente novamente.';

  @override
  String get purchaseErrOption => 'Essa opção não está disponível no momento.';

  @override
  String get purchaseErrNetwork =>
      'Erro de rede. Verifique sua conexão e tente novamente.';

  @override
  String get purchaseErrNotAllowed =>
      'Compras não são permitidas neste dispositivo.';

  @override
  String get purchaseErrPending => 'Sua compra está aguardando aprovação.';

  @override
  String get purchaseErrAlreadyOwned =>
      'Você já possui isto: tente restaurar compras.';

  @override
  String get purchaseErrStore =>
      'A loja está com problemas. Tente novamente mais tarde.';

  @override
  String get purchaseErrUnknown =>
      'Algo deu errado com a compra. Tente novamente.';

  @override
  String get backupErrEmpty =>
      'O backup está vazio: não há nada para importar.';

  @override
  String get backupErrInvalidJson =>
      'Isto não é um JSON válido. Verifique se você selecionou um arquivo de backup do Trayzero completo e sem edições.';

  @override
  String get backupErrNotBackup => 'Este arquivo não é um backup do Trayzero.';

  @override
  String get backupErrNewerVersion =>
      'Este backup foi criado por uma versão mais recente do app. Atualize o Trayzero e tente importar novamente.';

  @override
  String get backupErrUnrecognized =>
      'Este arquivo não parece ser um backup do Trayzero.';

  @override
  String get backupErrInvalidData =>
      'Este backup contém dados inválidos e não pode ser importado.';

  @override
  String get backupErrReminders =>
      'Seus dados foram restaurados, mas alguns lembretes não puderam ser atualizados. Repita a importação para atualizá-los.';

  @override
  String get backupErrRestoreFailed =>
      'Algo deu errado durante a restauração. Seus dados existentes não foram alterados por esta tentativa.';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projetos',
      one: '$count projeto',
    );
    return '$_temp0';
  }

  @override
  String backupCountContexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contextos',
      one: '$count contexto',
    );
    return '$_temp0';
  }

  @override
  String backupCountAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áreas',
      one: '$count área',
    );
    return '$_temp0';
  }

  @override
  String backupCountAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anexos',
      one: '$count anexo',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count revisões',
      one: '$count revisão',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => 'Restaurar da pasta de backup';

  @override
  String get restoreFolderIntro =>
      'Escolha a pasta onde o Trayzero salva os backups, por exemplo uma mantida pelo iCloud Drive, Google Drive ou Syncthing. A restauração mescla o backup com os dados deste dispositivo; nada que já esteja aqui é apagado.';

  @override
  String get restoreFolderChoose => 'Escolher pasta de backup';

  @override
  String get restoreFolderChange => 'Escolher outra pasta';

  @override
  String restoreFolderFrom(String name) {
    return 'Pasta: $name';
  }

  @override
  String get restoreFolderEmpty =>
      'Nenhum backup do Trayzero encontrado nesta pasta.';

  @override
  String get restoreFolderFailed =>
      'Não foi possível abrir esta pasta. Verifique se ela ainda está disponível ou escolha-a novamente.';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => 'Não é possível ler este arquivo';

  @override
  String get restoreFolderReading => 'Lendo…';

  @override
  String get onboardingRestoreAction => 'Restaurar um backup do Trayzero';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return 'Sem backup recente há $_temp0.';
  }

  @override
  String get folderBackupRepairHint =>
      'Escolha a pasta novamente se os backups pararam de funcionar.';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return 'Sem backup recente há $_temp0 · toque para reparar';
  }

  @override
  String get backupPromptTitle =>
      'Faça backup das suas tarefas automaticamente';

  @override
  String get backupPromptBody =>
      'Você já capturou bastante. Escolha uma pasta na sua própria nuvem ou app de sincronização e o Trayzero manterá lá os últimos 10 backups. É backup, não sincronização.';

  @override
  String get backupPromptAction => 'Escolher pasta';

  @override
  String get backupPromptDismiss => 'Agora não';

  @override
  String backupCardHealthy(String date) {
    return 'Backup feito $date';
  }

  @override
  String get backupCardOffBody =>
      'Ative para salvar uma cópia em uma pasta após cada alteração.';

  @override
  String get backupCardTurnOn => 'Ativar';

  @override
  String get backupCardChooseAgain => 'Escolher pasta novamente';

  @override
  String get backupCardTryAgain => 'Tentar novamente';

  @override
  String get backupGroupBackUp => 'Fazer backup';

  @override
  String get backupGroupRestore => 'Restaurar';

  @override
  String get backupAutoTitle => 'Fazer backup automaticamente';

  @override
  String get backupAutoSubtitle => 'Após cada alteração';

  @override
  String get backupFolderTitle => 'Pasta de backup';

  @override
  String get backupDesktopSave => 'Salvar backup…';

  @override
  String get backupDesktopSaveSubtitle =>
      'Transfira seus dados com um arquivo de backup';

  @override
  String get backupDesktopOpen => 'Abrir backup…';

  @override
  String get backupDesktopFootnote =>
      'Para transferir seus dados, salve um backup em um dispositivo e abra-o no outro.';

  @override
  String get backupDesktopReading => 'Abrindo backup…';

  @override
  String get backupDesktopSaving => 'Salvando backup…';

  @override
  String get backupDesktopSaved => 'Backup salvo.';

  @override
  String get backupDesktopOpenError =>
      'Não foi possível ler o arquivo de backup. Verifique se ele está disponível e tente novamente.';

  @override
  String get backupDesktopSaveError =>
      'Não foi possível salvar o arquivo de backup. Tente novamente ou escolha outro local.';

  @override
  String get backupDesktopNeverSaved => 'Nunca salvo';

  @override
  String get backupDesktopLastSavedToday => 'Último backup salvo hoje';

  @override
  String get backupDesktopLastSavedYesterday => 'Último backup salvo ontem';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return 'Último backup salvo há $_temp0';
  }

  @override
  String get backupDesktopPromptTitle => 'Salve um backup das suas tarefas';

  @override
  String get backupDesktopPromptBody =>
      'Suas tarefas estão armazenadas apenas neste computador. Salve um arquivo de backup em um lugar seguro, como uma pasta na nuvem ou um disco externo.';

  @override
  String get backupDesktopPromptDismiss => 'Agora não';

  @override
  String get backupExportTitle => 'Exportar uma cópia';

  @override
  String get backupExportSubtitle =>
      'Compartilhar um arquivo de backup uma vez';

  @override
  String get backupRestoreTitle => 'Restaurar um backup';

  @override
  String get backupRestoreRowSubtitle => 'Da sua pasta ou de um arquivo';

  @override
  String get backupRestoreSheetBody =>
      'Escolha onde está o seu backup. Você verá o que há nele antes de qualquer mudança.';

  @override
  String get backupRestoreFromFolder => 'Da pasta de backup';

  @override
  String get backupRestoreFromFolderHint =>
      'Recomendado: escolha um backup salvo';

  @override
  String get backupRestoreFromFile => 'De um arquivo';

  @override
  String get backupRestoreFromFileHint => 'Um backup do Trayzero (.json)';

  @override
  String get backupRestorePaste => 'Colar texto do backup';

  @override
  String get backupFootnote =>
      'É backup, não sincronização: sua nuvem ou app de sincronização leva a pasta entre dispositivos.';

  @override
  String get backupCardJustNow => 'Backup feito agora mesmo';

  @override
  String backupCardMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '$minutes minuto',
    );
    return 'Backup feito há $_temp0';
  }

  @override
  String backupCardHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '$hours hora',
    );
    return 'Backup feito há $_temp0';
  }

  @override
  String get backupCardYesterday => 'Backup feito ontem';

  @override
  String get backupHowItWorks => 'Como funciona';

  @override
  String get backupHowTitle => 'Como funciona o backup';

  @override
  String get backupHowSaves =>
      'Depois de cada alteração, o Trayzero salva uma cópia JSON dos seus dados na pasta escolhida e mantém as 10 mais recentes.';

  @override
  String get backupHowSync =>
      'Sua nuvem ou app de sincronização (por exemplo iCloud Drive, Google Drive ou Syncthing) leva essa pasta aos seus outros dispositivos. O próprio Trayzero nunca envia nem sincroniza nada.';

  @override
  String get backupHowMove =>
      'Para mudar para outro dispositivo, escolha “Restaurar um backup” e depois “Da pasta de backup”.';

  @override
  String get microphoneAccessDenied =>
      'O acesso ao microfone está desativado. Permita-o nas Configurações para gravar um áudio.';

  @override
  String get filterTimeEnergy => 'Tempo e energia';

  @override
  String get clearDate => 'Limpar data';

  @override
  String get reorderHandle => 'Arraste para reordenar';

  @override
  String get todayReorderPriorityOff =>
      '“Maior prioridade primeiro” foi desativado para manter sua ordem.';

  @override
  String get calendarConnectionTitle => 'Conexão com o calendário';

  @override
  String get calendarTogether => 'Seus planos, juntos.';

  @override
  String get calendarConnectionIntro =>
      'Veja seus compromissos do Trayzero junto com o restante do seu dia.';

  @override
  String get calendarConnect => 'Conectar calendário';

  @override
  String get calendarScope =>
      'Somente itens agendados no Calendário do Trayzero são publicados. Prazos comuns de tarefas ficam no Trayzero.';

  @override
  String get calendarAutomatic => 'Atualizações automáticas';

  @override
  String get calendarAutomaticHelp =>
      'Atualiza enquanto você usa o Trayzero e ao reabri-lo.';

  @override
  String get calendarPaused => 'Pausado';

  @override
  String get calendarConnected => 'Conectado';

  @override
  String get calendarNeedsAttention => 'Requer atenção';

  @override
  String get calendarPauseHelp =>
      'Os eventos existentes são mantidos. As alterações aguardam até você retomar as atualizações ou escolher Atualizar agora.';

  @override
  String calendarLinkedCount(int count) {
    return '$count eventos vinculados';
  }

  @override
  String calendarLastUpdated(String when) {
    return 'Última atualização: $when';
  }

  @override
  String get calendarChangesWaiting => 'Alterações aguardando atualização';

  @override
  String get calendarUpdateNow => 'Atualizar agora';

  @override
  String get calendarManage => 'Gerenciar conexão';

  @override
  String get calendarWorking => 'Atualizando conexão com o calendário…';

  @override
  String get calendarRestoreAccess => 'Restaurar acesso';

  @override
  String get calendarUpdateFailed =>
      'Algumas alterações não foram aplicadas. A última atualização bem-sucedida aparece acima. Tente novamente.';

  @override
  String get calendarRemovalPending => 'Remoção pendente';

  @override
  String calendarRemoveFailed(int count) {
    return 'Não foi possível remover $count eventos. As atualizações automáticas estão paradas. Tente remover novamente ou desconecte e mantenha os eventos restantes.';
  }

  @override
  String get calendarSaveFailed =>
      'Não foi possível salvar esta alteração. Verifique as configurações da conexão e tente novamente.';

  @override
  String get calendarNoWritable =>
      'Não há calendários editáveis. Adicione um nos ajustes de calendário do dispositivo e tente novamente.';

  @override
  String get calendarChangeDestination => 'Alterar destino';

  @override
  String get calendarChooseDestination => 'Escolha seu calendário';

  @override
  String get calendarMoveHelp =>
      'Os eventos vinculados serão movidos para o novo calendário. Os demais permanecem onde estão. A configuração atual das atualizações automáticas será mantida.';

  @override
  String calendarSetupCount(int count) {
    return 'Serão publicados $count itens agendados. Vínculos existentes serão reutilizados quando disponíveis.';
  }

  @override
  String get calendarMoveEvents => 'Mover eventos vinculados';

  @override
  String get calendarConnectAndAdd => 'Conectar e adicionar eventos';

  @override
  String get calendarDisconnect => 'Desconectar calendário';

  @override
  String get calendarDisconnectQuestion => 'Desconectar calendário?';

  @override
  String get calendarDisconnectHelp =>
      'Escolha o que acontece com os eventos vinculados. Seus itens do Trayzero e outros eventos do calendário serão mantidos.';

  @override
  String get calendarKeepEvents => 'Manter eventos no meu calendário';

  @override
  String get calendarKeepHelp =>
      'Parar as atualizações e manter os eventos. Reconectar pode reutilizar esses vínculos.';

  @override
  String calendarRemoveEvents(int count) {
    return 'Remover $count eventos vinculados';
  }

  @override
  String get calendarRemoveHelp =>
      'Remover apenas eventos vinculados a esta conexão. Remoções com falha podem ser tentadas novamente.';

  @override
  String get calendarHowItWorks => 'Como funcionam os eventos vinculados';

  @override
  String get calendarRules =>
      'O Trayzero publica itens agendados do Calendário no calendário escolhido do dispositivo. Prazos comuns de tarefas são excluídos.\n\nEdite títulos, notas, horários e recorrências no Trayzero. Atualizações podem sobrescrever alterações feitas no aplicativo de calendário. Os eventos atualmente duram uma hora.\n\nConcluir, enviar para a lixeira ou mover um item para fora do Calendário remove o evento na próxima atualização. Uma série recorrente avança para a próxima ocorrência.\n\nPausar mantém os eventos e vínculos. Desconectar permite manter ou remover os eventos vinculados. Desconectar nunca apaga itens do Trayzero.\n\nItens marcados como “Só comparecer” mantêm o evento depois de acontecerem.';

  @override
  String get calendarBringEvents => 'Trazer eventos para o Trayzero';

  @override
  String get calendarImportCopies =>
      'Escolha eventos para copiar para sua Caixa de entrada ou Calendário. As cópias não acompanham alterações posteriores nos originais. Os originais permanecem inalterados.';

  @override
  String get calendarChooseEvents => 'Escolher eventos';

  @override
  String get calendarImportSource => 'Escolher calendário de origem';

  @override
  String get calendarImportDestination => 'Adicionar eventos selecionados a';

  @override
  String calendarAddSelected(int count) {
    return 'Adicionar $count eventos';
  }

  @override
  String get calendarNoImportEvents =>
      'Nenhum evento novo para importar. Eventos já adicionados ou vinculados ao Trayzero são excluídos. O período cobre os últimos 7 dias e o próximo ano.';

  @override
  String get calendarImportFailed =>
      'Não foi possível importar eventos. Verifique o acesso ao calendário e tente novamente.';

  @override
  String get calendarDeviceHelp =>
      'Usa o calendário do dispositivo. Não precisa de conta Trayzero. Outras pessoas com acesso a um calendário compartilhado podem ver seus eventos.';

  @override
  String planFollowUpOnDate(String date) {
    return 'Acompanhar em $date';
  }

  @override
  String planScheduledOnDate(String date) {
    return 'Agendado para $date';
  }

  @override
  String get rateTrayzero => 'Avaliar o Trayzero';

  @override
  String get sendFeedback => 'Enviar feedback';

  @override
  String get feedbackEmailSubject => 'Feedback sobre o Trayzero';

  @override
  String get referenceBrowse => 'Ver todas';

  @override
  String referenceBrowseCount(int count) {
    return 'Ver todas as $count referências';
  }

  @override
  String get referenceNewSection => 'Nova seção';

  @override
  String get referenceFile => 'Escolher seção';

  @override
  String get referenceSectionLabel => 'Seção';

  @override
  String get referenceAll => 'Todas as referências';

  @override
  String get referenceUnfiled => 'Sem seção';

  @override
  String get referenceLoadError => 'Não foi possível carregar as referências.';

  @override
  String backupReferenceSections(int count) {
    return 'Seções de referência ($count)';
  }

  @override
  String get somedayNoSection => 'Sem seção';

  @override
  String get somedayMoveToSection => 'Mover para uma seção';

  @override
  String get somedayMoveToSectionAction => 'Mover para uma seção…';

  @override
  String get somedayOpenList => 'Abrir Algum dia / talvez';

  @override
  String somedaySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seções',
      one: '$count seção',
    );
    return '$_temp0';
  }

  @override
  String somedayRemoveSectionBody(int count) {
    return 'Itens que ficarão sem seção: $count.';
  }

  @override
  String get somedaySectionLabel => 'Seção de Algum dia';

  @override
  String backupSomedaySections(int count) {
    return 'Seções de Algum dia ($count)';
  }

  @override
  String get prioritySection => 'Prioridade';

  @override
  String get actionPriorities => 'Usar prioridades nas ações';

  @override
  String get actionPrioritiesDescription =>
      'Defina prioridades ao esclarecer e ordene as próximas ações por importância.';

  @override
  String get highestPriorityFirst => 'Maior prioridade primeiro';

  @override
  String get usualOrder => 'Ordem habitual';

  @override
  String get priorityLow => 'Baixa';

  @override
  String get priorityMedium => 'Média';

  @override
  String get priorityHigh => 'Alta';

  @override
  String priorityLabel(String level) {
    return 'Prioridade: $level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return 'Qual é o próximo passo em $project?';
  }

  @override
  String get nextStepPromptMessage =>
      'Essa era a última etapa aberta deste projeto. Adicione a próxima ação para mantê-lo em andamento.';

  @override
  String get nextStepPromptCompleteProject => 'Marcar projeto como concluído';

  @override
  String get nextStepPromptNotNow => 'Agora não';

  @override
  String get projectAddReference => 'Adicionar referência';

  @override
  String projectReferenceCount(int count) {
    return 'Referência ($count)';
  }

  @override
  String projectShowAllReferences(int count) {
    return 'Mostrar todas as referências ($count)';
  }

  @override
  String get projectShowFewerReferences => 'Mostrar menos referências';

  @override
  String get projectRemoveReference => 'Remover do projeto';

  @override
  String get projectReferenceRemoved =>
      'Removida do projeto e mantida em Referência.';

  @override
  String get projectDeleteReference => 'Excluir referência';

  @override
  String get projectDeleteReferenceTitle => 'Excluir a referência?';

  @override
  String get projectDeleteReferenceBody =>
      'Isso exclui permanentemente a referência e todos os seus anexos.';

  @override
  String get trayzeroHelp => 'Ajuda do Trayzero';

  @override
  String get appointmentSwitch => 'Só comparecer';

  @override
  String get appointmentSwitchHelp => 'Conclui sozinho quando termina';

  @override
  String get clarifyAppointmentDoor => 'Compromisso ou evento para comparecer';

  @override
  String get clarifyAppointmentQuestion =>
      'É um compromisso ou evento para comparecer?';

  @override
  String get clarifyAppointment => 'Compromisso';

  @override
  String get calendarLengthOther => 'Outra';

  @override
  String get calendarLengthOtherTitle => 'Duração em minutos';

  @override
  String calendarLengthOtherError(int max) {
    return 'Digite de 1 a $max minutos';
  }

  @override
  String get allDaySwitch => 'Dia inteiro';

  @override
  String get allDaySwitchHelp => 'Para um dia, não um horário';

  @override
  String get unscheduleTooltip => 'Tirar do calendário';

  @override
  String get unscheduledSnackbar =>
      'Tirado do calendário. Movido para Próximas ações.';

  @override
  String get calendarLengthHint =>
      'Também define quanto dura. 1 hora se não definido.';

  @override
  String get reviewCalendarLookBack => 'Últimos 7 dias: algo para acompanhar?';

  @override
  String get reviewCalendarAhead => 'Em aberto e em breve';

  @override
  String get shareLinkBroken =>
      'Este link de lista compartilhada está incompleto ou requer uma versão mais recente do Trayzero.';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens agendados ou com prazo',
      one: '$count item agendado ou com prazo',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar mais $count',
      one: 'Mostrar mais $count',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => 'Mostrar menos';

  @override
  String get datePickerAddTime => 'Adicionar um horário';

  @override
  String datePickerNoTimeHelp(String time) {
    return 'Sem horário, o lembrete chega às $time';
  }

  @override
  String get datePickerRemoveTime => 'Remover horário';

  @override
  String get projectSetupFirstActionHint =>
      'Adicione a primeira próxima ação. Cada etapa pode ter o próprio prazo.';

  @override
  String get syncTitle => 'Sincronizar aparelhos';

  @override
  String get syncRowOn => 'Ativada';

  @override
  String get syncNeedsAttention => 'Precisa de atenção';

  @override
  String get syncIntro =>
      'Mantenha o Trayzero igual no celular, no tablet e no computador. As alterações viajam por uma pasta que você escolhe, como uma que o Syncthing mantém em dia, criptografadas para que só os seus aparelhos possam lê-las. Nada passa pelos servidores do Trayzero.';

  @override
  String get syncDeviceNameLabel => 'Nome deste aparelho';

  @override
  String get syncChooseFolder => 'Escolher pasta de sincronização';

  @override
  String get syncChooseFolderHelp =>
      'Escolha uma pasta vazia para começar, ou a pasta com a qual seus outros aparelhos já sincronizam.';

  @override
  String get syncCreateTitle => 'Começar a sincronizar aqui?';

  @override
  String syncCreateBody(String folder) {
    return 'O Trayzero vai preparar “$folder” para sincronização e adicionar a ela as listas deste aparelho. Adicione seus outros aparelhos escolhendo a mesma pasta neles.';
  }

  @override
  String get syncCreateAction => 'Começar a sincronizar';

  @override
  String get syncKeySavePrompt =>
      'A sincronização está ativada. Guarde sua chave de sincronização em um lugar seguro: ela permite que um aparelho entre quando não há outro à mão.';

  @override
  String get syncJoinTitle => 'Conecte seus aparelhos';

  @override
  String get syncJoinWaiting =>
      'Abra o Trayzero em um dos seus outros aparelhos e vá em Mais → Sincronizar aparelhos. Ele vai perguntar se deve deixar este aparelho entrar.';

  @override
  String get syncJoinCompareCode =>
      'Confira se o seu outro aparelho mostra este mesmo código e aprove lá.';

  @override
  String get syncJoinDeclined =>
      'O seu outro aparelho recusou. Você pode tentar de novo.';

  @override
  String get syncJoined => 'Este aparelho agora sincroniza com os seus outros.';

  @override
  String get syncJoinWithKey => 'Usar uma chave de sincronização';

  @override
  String get syncKeyFieldLabel => 'Chave de sincronização';

  @override
  String get syncKeyInvalid =>
      'Essa não é uma chave de sincronização do Trayzero. Verifique se há algum erro de digitação.';

  @override
  String get syncKeyWrong => 'Essa chave não abre a sincronização desta pasta.';

  @override
  String get syncJoinAction => 'Entrar';

  @override
  String get syncNewerFormat =>
      'Outro aparelho usa uma versão mais nova do Trayzero. Atualize primeiro o Trayzero neste aparelho.';

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String syncLastSynced(String time) {
    return 'Última sincronização: $time';
  }

  @override
  String get syncNotYet => 'Ainda não sincronizou';

  @override
  String get syncSyncedJustNow => 'Sincronizado agora mesmo';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return 'Sincronizado há $minutes min';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '$hours hora',
    );
    return 'Sincronizado há $_temp0';
  }

  @override
  String get syncSidebarNeedsAttention => 'A sincronização precisa de atenção';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '“$device” sincronizado pela última vez em $date';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aparelhos não sincronizam há algum tempo',
      one: '$count aparelho não sincroniza há algum tempo',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return 'Alterações de “$device” desde $date podem estar faltando.';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alterações recentes de $count aparelhos podem estar faltando.',
      one: 'Alterações recentes de $count aparelho podem estar faltando.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncFolderLabel => 'Pasta';

  @override
  String get syncChooseFolderAgain => 'Escolher a pasta de novo';

  @override
  String get syncDevices => 'Aparelhos';

  @override
  String get syncThisDevice => 'Este aparelho';

  @override
  String syncLastSeen(String time) {
    return 'Visto por último: $time';
  }

  @override
  String syncRequestTitle(String name) {
    return '“$name” quer entrar';
  }

  @override
  String get syncRequestReview => 'Revisar';

  @override
  String syncApproveTitle(String name) {
    return 'Deixar “$name” entrar?';
  }

  @override
  String syncApproveWaiting(String name) {
    return 'Aguardando “$name” mostrar o código…';
  }

  @override
  String syncApproveCompare(String name) {
    return 'Aprove somente se “$name” mostrar este mesmo código.';
  }

  @override
  String get syncApprove => 'Aprovar';

  @override
  String get syncDecline => 'Recusar';

  @override
  String get syncApproveElsewhere => 'Outro dos seus aparelhos já respondeu.';

  @override
  String syncApproveWithdrawn(String name) {
    return '“$name” desistiu do pedido.';
  }

  @override
  String syncApproved(String name) {
    return '“$name” agora pode sincronizar.';
  }

  @override
  String get syncShowKey => 'Mostrar chave de sincronização';

  @override
  String get syncKeyExplain =>
      'Com esta chave, um aparelho pode entrar mesmo sem outro à mão. Mantenha-a em sigilo: quem tiver a chave e a pasta pode ler suas listas.';

  @override
  String get syncCopyKey => 'Copiar chave';

  @override
  String get syncKeyCopied => 'Chave de sincronização copiada';

  @override
  String get syncLeave => 'Parar de sincronizar neste aparelho';

  @override
  String get syncLeaveBody =>
      'Suas listas continuam neste aparelho, e seus outros aparelhos seguem sincronizando sem ele. Para sincronizar de novo, entre outra vez.';

  @override
  String get syncLeaveAction => 'Parar de sincronizar';

  @override
  String get syncReidentified =>
      'Este aparelho foi restaurado a partir de uma cópia, então agora sincroniza como um aparelho novo.';

  @override
  String get syncIssueLocation =>
      'O Trayzero não consegue acessar a pasta de sincronização. Ela pode ter sido movida ou o acesso foi removido.';

  @override
  String get syncIssueMissingKey =>
      'Este aparelho não tem mais a chave de sincronização, por exemplo após uma restauração. Pare de sincronizar aqui e entre de novo.';

  @override
  String get syncIssueDifferentSpace =>
      'A pasta agora contém outra sincronização. Escolha sua pasta de sincronização de novo.';

  @override
  String get syncIssueDamaged =>
      'Um arquivo da pasta de sincronização ainda não pode ser lido. Se a pasta ainda está sendo copiada, isso se resolve sozinho.';

  @override
  String get syncIssueFailed =>
      'A última sincronização não terminou. O Trayzero vai tentar de novo.';

  @override
  String get syncActionFailed => 'Não funcionou. Tente de novo.';

  @override
  String get syncWrongFolder => 'Essa pasta contém outra sincronização.';

  @override
  String get syncDeviceNameAndroid => 'Celular Android';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'PC com Windows';

  @override
  String get syncDeviceNameLinux => 'Computador Linux';

  @override
  String get syncRenameTitle => 'Renomear este dispositivo';

  @override
  String get syncKeyQrHint =>
      'Um dispositivo que está a entrar pode digitalizar este código em vez de escrever a chave.';

  @override
  String get syncKeyQrLabel => 'Código QR da sua chave de sincronização';

  @override
  String get syncScanKey => 'Digitalizar código QR';

  @override
  String get syncScanTitle => 'Digitalizar a chave de sincronização';

  @override
  String get syncScanHint =>
      'Aponte a câmera para o código QR que “Mostrar chave de sincronização” exibe em um dispositivo que já sincroniza.';

  @override
  String get syncScanNotKey =>
      'Esse código QR não é uma chave de sincronização do Trayzero.';

  @override
  String get syncScanDenied =>
      'O Trayzero precisa de acesso à câmera para ler o código. Permita nas configurações do dispositivo ou digite a chave.';

  @override
  String get syncScanUnavailable =>
      'A câmera não está disponível. Digite a chave.';

  @override
  String get syncScanType => 'Digitar a chave';

  @override
  String get syncJoinHasData =>
      'Este dispositivo já tem listas próprias. O que deve acontecer com elas quando ele se juntar aos seus outros dispositivos?';

  @override
  String get syncJoinMerge => 'Mesclar';

  @override
  String get syncJoinMergeHelp =>
      'Adicione o que está aqui às listas dos seus outros dispositivos. Se eles já tiverem o mesmo item, a versão deles é mantida. Itens criados separadamente em cada dispositivo continuam separados. Um backup é salvo antes.';

  @override
  String get syncJoinReplace => 'Substituir os dados deste dispositivo';

  @override
  String get syncJoinReplaceHelp =>
      'Exclui o que está neste dispositivo e usa as listas dos seus outros dispositivos. Um backup é salvo antes.';

  @override
  String get syncReplaceTitle => 'Substituir os dados deste dispositivo?';

  @override
  String get syncReplaceBody =>
      'Tudo o que o Trayzero tem neste dispositivo (itens, projetos, contextos, tags e anexos) será excluído e substituído pelas listas dos seus outros dispositivos. Os ajustes, as preferências de lembretes e as escolhas de calendário deste dispositivo permanecem.';

  @override
  String syncReplaceBackupFolder(String folder) {
    return 'Antes de excluir qualquer coisa, o Trayzero salva um backup deste dispositivo na sua pasta de backup “$folder”.';
  }

  @override
  String get syncReplaceBackupShare =>
      'Antes de excluir qualquer coisa, o Trayzero abre a folha de compartilhamento para você salvar um backup deste dispositivo em um lugar seguro. Se fechá-la sem salvar, nada é alterado.';

  @override
  String get syncReplaceBackupFile =>
      'Antes de excluir qualquer coisa, o Trayzero pergunta onde salvar um backup deste dispositivo. Se você cancelar, nada é alterado.';

  @override
  String get syncReplaceAction => 'Fazer backup e substituir';

  @override
  String syncReplacedInFolder(String folder) {
    return 'Este dispositivo agora tem as listas dos seus outros dispositivos. Os dados anteriores estão em backup na sua pasta de backup “$folder”. Mais → Backup e restauração pode recuperá-los.';
  }

  @override
  String get syncReplacedSaved =>
      'Este dispositivo agora tem as listas dos seus outros dispositivos. Guarde o backup que acabou de salvar: Mais → Backup e restauração pode recuperar os dados anteriores.';

  @override
  String get syncReplaceNothing =>
      'Seus outros dispositivos ainda não sincronizaram nenhuma lista, então não há nada para substituir os dados deste dispositivo. Deixe um deles sincronizar primeiro ou escolha Mesclar.';

  @override
  String get syncReplaceNotReady =>
      'Seus outros dispositivos ainda estão preparando os dados. Nada foi alterado. Tente novamente em alguns minutos.';

  @override
  String get syncReplaceNoBackup =>
      'O backup não foi salvo, então nada foi alterado.';

  @override
  String get syncReplaceSavedTitle => 'A cópia foi guardada?';

  @override
  String get syncReplaceSavedBody =>
      'A folha de partilha não sabe se o ficheiro foi guardado. Substituir remove os dados deste dispositivo, por isso só continue se guardou a cópia e consegue abri-la de novo.';

  @override
  String get syncReplaceSavedNo => 'Não guardada';

  @override
  String get syncReplaceSavedYes => 'Sim, está guardada';

  @override
  String get syncReplaceChanged =>
      'Algo foi editado neste dispositivo depois de a cópia ser feita, por isso nada foi alterado. Tente de novo para fazer uma cópia nova.';

  @override
  String syncSafetyBackupFolder(String folder) {
    return 'O backup vai para a sua pasta de backup “$folder”.';
  }

  @override
  String get syncSafetyBackupShare =>
      'O Trayzero abre a folha de compartilhamento para você salvar o backup em um lugar seguro. Se fechá-la sem salvar, nada é alterado.';

  @override
  String get syncSafetyBackupStillGood =>
      'O backup que você acabou de salvar ainda está atualizado, então não é preciso fazer outro.';

  @override
  String get syncSafetyBackupFile =>
      'O Trayzero pergunta onde salvar o backup. Se você cancelar, nada é alterado.';

  @override
  String get syncSafetyBackupSavedBody =>
      'A folha de compartilhamento não sabe se o arquivo foi guardado. Só continue se você salvou o backup e consegue abri-lo de novo.';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count itens deste dispositivo foram adicionados às listas dos seus outros dispositivos.',
      one:
          '$count item deste dispositivo foi adicionado às listas dos seus outros dispositivos.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count itens daqui eram diferentes nos seus outros dispositivos, então agora têm a versão deles.',
      one:
          '$count item daqui era diferente nos seus outros dispositivos, então agora tem a versão deles.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return 'Um backup de antes de entrar está na sua pasta de backup “$folder”. Mais → Backup e restauração pode recuperá-lo.';
  }

  @override
  String get syncMergeBackupSaved =>
      'Guarde o backup que você salvou antes de entrar: Mais → Backup e restauração pode recuperá-lo.';

  @override
  String get syncRestoreAllDevices =>
      'A sincronização está ativada, então esta restauração chega a todos os seus dispositivos sincronizados: a versão de cada item no backup substitui a deles. Um backup deste dispositivo é salvo antes.';

  @override
  String get syncSetupIntro =>
      'Mantenha suas listas do Trayzero sincronizadas entre dispositivos. Escolha como conectar seus dispositivos.';

  @override
  String get syncSharedFolder => 'Pasta compartilhada';

  @override
  String get syncLanTitle => 'Wi-Fi local';

  @override
  String get syncBluetoothFallback => 'Bluetooth como alternativa';

  @override
  String get syncBluetoothHostHelp =>
      'Usar Bluetooth quando aparelhos próximos não conseguirem alcançar este Mac pelo Wi-Fi.';

  @override
  String get syncBluetoothHostFailed =>
      'Ative o Bluetooth e permita o Trayzero nos Ajustes do Sistema do Mac; depois tente de novo.';

  @override
  String get syncBluetoothPermissionHelp =>
      'Permita o acesso ao Bluetooth para o Trayzero sincronizar com seu Mac, ou conecte os dois aparelhos ao mesmo Wi-Fi.';

  @override
  String get syncBluetoothOffHelp =>
      'Ative o Bluetooth nos dois aparelhos ou reconecte-os ao mesmo Wi-Fi.';

  @override
  String get syncBluetoothIdentityMismatch =>
      'O Trayzero não conseguiu verificar a identidade deste Mac. Confira se você está se conectando ao Mac emparelhado.';

  @override
  String get syncBluetoothQrHelp =>
      'O Wi-Fi não está disponível. Mantenha o dispositivo móvel perto deste Mac com o Bluetooth ativado.';

  @override
  String get syncBluetoothRunning => 'Sincronizando por Bluetooth';

  @override
  String get syncBluetoothSynced => 'Sincronizado por Bluetooth';

  @override
  String get syncLanHost => 'Hospedar a sincronização neste Mac';

  @override
  String get syncLanHostHelp =>
      'Emparelhe um dispositivo móvel na mesma rede Wi-Fi.';

  @override
  String get syncLanScan => 'Escanear código QR de emparelhamento';

  @override
  String get syncLanScanHint =>
      'Na mesma rede Wi-Fi, escaneie o código de emparelhamento exibido no Trayzero no seu Mac.';

  @override
  String get syncLanScanInvalid =>
      'Esse código QR não é um código de emparelhamento por Wi-Fi do Trayzero.';

  @override
  String get syncLanCameraDenied =>
      'Permita que o Trayzero acesse a câmera nas configurações do dispositivo para escanear o código de emparelhamento.';

  @override
  String get syncLanCameraUnavailable =>
      'O Trayzero não conseguiu abrir a câmera. Feche outros apps que estejam usando a câmera e tente novamente.';

  @override
  String get syncLanPairDevice => 'Emparelhar um dispositivo móvel';

  @override
  String get syncLanQrHint =>
      'Escaneie o código com a câmera do Android ou com o WeChat. Você também pode abrir Sincronizar aparelhos no Trayzero e tocar em Conectar a um Mac.';

  @override
  String get syncLanQrLegacy =>
      'Mostrar código para versões anteriores do Trayzero';

  @override
  String get syncLanQrLegacyHint =>
      'No seu dispositivo móvel, abra Sincronizar aparelhos no Trayzero e toque em Conectar a um Mac para escanear este código.';

  @override
  String get syncLanQrLabel =>
      'Código QR de emparelhamento do Trayzero por Wi-Fi';

  @override
  String get syncLanNewCode => 'Novo código';

  @override
  String get syncLanJoinTitle => 'Entrar no espaço de sincronização do Mac?';

  @override
  String get syncLanJoinFailed =>
      'Não foi possível conectar ao Mac. Mantenha o Trayzero aberto no Mac, verifique se os dois dispositivos estão na mesma rede Wi-Fi e tente com um código novo.';

  @override
  String get syncLanHostStatus =>
      'Mantenha este Mac ativo e o Trayzero aberto durante a sincronização.';

  @override
  String get syncLanHostUnavailable =>
      'Não foi possível iniciar a sincronização por Wi-Fi neste Mac. Verifique a conexão e permita que o Trayzero acesse a rede local nos Ajustes do Sistema.';

  @override
  String get syncLanAccessRevoked =>
      'Este dispositivo Android perdeu o acesso. Pare a sincronização aqui e escaneie um código de emparelhamento novo no Mac.';

  @override
  String get syncLanRetryWifi => 'Tentar novamente por Wi-Fi';

  @override
  String get syncLanReconnect => 'Reconectar com um código QR';

  @override
  String get syncLanReconnectFailed =>
      'Não foi possível reconectar. Use um código novo do Mac emparelhado originalmente e verifique se os dois dispositivos estão na mesma rede Wi-Fi.';

  @override
  String get syncLanNoPeers => 'Nenhum dispositivo móvel emparelhado';

  @override
  String syncLanRemove(String device) {
    return 'Remover “$device”';
  }

  @override
  String get syncLanRemoveHelp =>
      'Este dispositivo perderá acesso à sincronização por Wi-Fi deste Mac. As listas existentes serão mantidas.';

  @override
  String get syncLanStopHostingHelp =>
      'Os dispositivos móveis deixarão de sincronizar com este Mac. Cada dispositivo manterá as listas que já tem.';

  @override
  String get syncLanDevicesHeading =>
      'Sincronizar com seus dispositivos móveis';

  @override
  String get syncLanMacHeading => 'Sincronizar com seu Mac';

  @override
  String get syncLanConnectMac => 'Conectar a um Mac';

  @override
  String get syncLanRequirements =>
      'Mantenha seu Mac ativo e o Trayzero aberto. Use o mesmo Wi-Fi ou fique por perto com o Bluetooth ativado.';

  @override
  String get syncLanLinuxRequirements =>
      'Mantenha este computador ativo e o Trayzero aberto. Use o mesmo Wi-Fi ou rede local. Se houver um firewall ativo, permita a porta TCP 43871.';

  @override
  String get syncLanLinuxHostStatus =>
      'Mantenha este computador ativo e o Trayzero aberto durante a sincronização.';

  @override
  String get syncLanLinuxHostUnavailable =>
      'Não foi possível iniciar a sincronização por Wi-Fi neste computador. Verifique a conexão de rede e tente novamente.';

  @override
  String get syncLanLinuxRemoveHelp =>
      'Este dispositivo perderá acesso à sincronização por Wi-Fi deste computador. As listas existentes serão mantidas.';

  @override
  String get syncLanPhoneSetupHint =>
      'No seu Mac, abra Trayzero → Ajustes → Dados → Sincronizar aparelhos e escolha Emparelhar um dispositivo móvel ou Adicionar dispositivo.';

  @override
  String get syncLanScanMac => 'Escaneie o código no seu Mac';

  @override
  String get syncLanScanWithDevice => 'Escaneie com seu dispositivo móvel';

  @override
  String get syncLanConnecting => 'Conectando ao seu Mac…';

  @override
  String get syncLanFirstSync => 'Primeira sincronização';

  @override
  String get syncLanFirstSyncHelp =>
      'Mantenha o Trayzero aberto enquanto seu dispositivo móvel e seu Mac trocam as listas.';

  @override
  String get syncLanMergeHelp =>
      'Mantenha as listas dos dois aparelhos e sincronize-as juntas. Se os dois tiverem o mesmo item, a versão do outro aparelho é mantida. Itens criados separadamente continuam separados. Um backup deste aparelho é salvo antes.';

  @override
  String get syncMergeKeepsAwayChanges =>
      'As alterações feitas aqui desde que este dispositivo parou de sincronizar são mantidas quando forem mais recentes.';

  @override
  String get syncLanPairAndSync => 'Emparelhar e sincronizar';

  @override
  String get syncLanPairIssue => 'Não foi possível conectar ao Mac';

  @override
  String get syncLanScanAgain => 'Escanear um novo código';

  @override
  String get syncLanOpenSettings => 'Abrir ajustes do app';

  @override
  String get syncLanCodeExpired => 'Código de emparelhamento expirado';

  @override
  String get syncLanCodeExpiredHelp =>
      'No Mac, renove o código de emparelhamento e escaneie o novo aqui.';

  @override
  String get syncLanHostExpiredHelp =>
      'Renove o código para dar um novo convite ao seu dispositivo móvel.';

  @override
  String syncLanCodeCountdown(String time) {
    return 'O código expira em $time';
  }

  @override
  String syncLanPeerPaired(String device) {
    return '“$device” emparelhado';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '“$device” concluiu a primeira sincronização';
  }

  @override
  String get syncLanPairMoreHelp =>
      'Você pode fechar esta janela ou adicionar outro aparelho.';

  @override
  String get syncProgressConnected => 'Conectado';

  @override
  String get syncProgressSending => 'Enviando suas listas';

  @override
  String get syncProgressReceiving => 'Recebendo alterações';

  @override
  String get syncProgressFiles => 'Anexos';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atualizações',
      one: '$count atualização',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '$count arquivo',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      'Nada chega do outro aparelho há um tempo. Confira se o Trayzero ainda está aberto nele e se a tela está ligada.';

  @override
  String syncProgressTook(String duration) {
    return 'Levou $duration';
  }

  @override
  String get syncProgressDoneTitle => 'Suas listas estão sincronizadas';

  @override
  String get syncLanAddDevice => 'Adicionar dispositivo';

  @override
  String get syncLanReady => 'Pronto para sincronizar';

  @override
  String syncLanWaitingForMac(String device) {
    return 'Aguardando “$device”';
  }

  @override
  String syncLanSyncedWith(String device) {
    return 'Listas sincronizadas com “$device”';
  }

  @override
  String get syncLanWaitingHelp =>
      'Mantenha seu Mac ativo com o Trayzero aberto. Conecte-se ao mesmo Wi-Fi ou aproxime os dois aparelhos com o Bluetooth ativado.';

  @override
  String syncLanAccessTitle(String device) {
    return 'Permita o acesso para sincronizar com “$device”';
  }

  @override
  String get syncLanAccessTitleAny => 'Permita o acesso para sincronizar';

  @override
  String syncLanAccessHelp(String device) {
    return 'O Android precisa da sua permissão para o Trayzero se conectar a “$device” por Wi-Fi.';
  }

  @override
  String get syncLanAccessHostHelp =>
      'O Android precisa da sua permissão para seus outros aparelhos se conectarem a este por Wi-Fi.';

  @override
  String get syncLanAccessBlockedHelp =>
      'Ative Dispositivos próximos para o Trayzero nas Configurações.';

  @override
  String get syncLanAllowAccess => 'Permitir acesso';

  @override
  String get syncLanAccessHintMac =>
      'O Android vai perguntar sobre dispositivos próximos. O Trayzero usa isso para se conectar ao seu Mac por Wi-Fi.';

  @override
  String get syncLanAccessHintDevice =>
      'O Android vai perguntar sobre dispositivos próximos. O Trayzero usa isso para se conectar ao outro aparelho por Wi-Fi.';

  @override
  String get syncLanNeedsAccess => 'Precisa de acesso';

  @override
  String get syncLanNoWifiTitle => 'Conecte-se ao Wi-Fi para sincronizar';

  @override
  String syncLanNoWifiHelp(String device) {
    return 'Use o mesmo Wi-Fi que “$device”. A sincronização começa sozinha assim que você se conectar.';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      'Conecte-se a uma rede Wi-Fi ou ative o ponto de acesso deste aparelho e conecte seus outros aparelhos a ele. A sincronização começa sozinha depois disso.';

  @override
  String get syncLanNoWifiHostStartHelp =>
      'Conecte-se a uma rede Wi-Fi ou ative o ponto de acesso deste aparelho e conecte o outro aparelho a ele.';

  @override
  String get syncLanNoWifiPairHelp =>
      'Use o mesmo Wi-Fi que o aparelho que mostra o código.';

  @override
  String get syncLanOpenWifiSettings => 'Abrir configurações de Wi-Fi';

  @override
  String syncLanNotFound(String device) {
    return '“$device” não foi encontrado';
  }

  @override
  String get syncLanNotFoundHelp =>
      'Abra o Trayzero nele e confira se está no mesmo Wi-Fi. Este aparelho continua procurando enquanto o Trayzero estiver aberto.';

  @override
  String syncLanLookingFor(String device) {
    return 'Procurando “$device”…';
  }

  @override
  String get syncLanTryAgain => 'Tentar de novo';

  @override
  String get syncLanBluetoothAllowHelp =>
      'Você também pode permitir o acesso ao Bluetooth para sincronizar sem Wi-Fi.';

  @override
  String get syncLanBluetoothOffHelp =>
      'Você também pode ativar o Bluetooth nos dois aparelhos para sincronizar sem Wi-Fi.';

  @override
  String get syncLanOpenBluetoothSettings => 'Abrir configurações de Bluetooth';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Este celular foi desconectado',
      'other': 'Este aparelho foi desconectado',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Suas listas continuam neste celular.',
      'other': 'Suas listas continuam neste aparelho.',
    });
    return 'Ele foi removido em “$device”. $_temp0';
  }

  @override
  String get syncLanWrongCodeTitle => 'Esse código é de outro aparelho';

  @override
  String syncLanWrongCodeHelp(String device) {
    return 'Escaneie o código mostrado em “$device”.';
  }

  @override
  String get syncLanScanSameAgain => 'Escanear de novo';

  @override
  String get syncLanChangesSaved =>
      'Suas alterações estão salvas neste aparelho.';

  @override
  String get syncLanDisconnected => 'Desconectado do Mac';

  @override
  String get syncLanPairAgain => 'Emparelhar de novo';

  @override
  String get syncLanPairAgainHelp =>
      'Suas listas ficam neste aparelho. Abra a configuração para escanear um novo código do seu Mac.';

  @override
  String get syncLanReturnToSetup => 'Abrir configuração';

  @override
  String syncLanManagePeer(String device) {
    return 'Gerenciar “$device”';
  }

  @override
  String get syncLanNoPeerReport => 'Ainda sem confirmação de sincronização';

  @override
  String get syncSetUp => 'Configurar';

  @override
  String get assistantsTitle => 'Assistentes de IA';

  @override
  String get assistantsRowOn => 'Ativado';

  @override
  String get assistantsIntro =>
      'Deixe o Claude Code, o Codex, o Claude Desktop e outros apps de IA deste computador lerem suas listas, capturarem na sua Caixa de entrada e, se você permitir, alterarem itens.';

  @override
  String get assistantsSwitch => 'Usar assistentes de IA';

  @override
  String get assistantsCardLocalTitle => 'Roda neste computador';

  @override
  String get assistantsCardLocalBody =>
      'Os assistentes se conectam ao Trayzero aqui, não a um servidor. Sem conta Trayzero, nada é enviado ao Trayzero.';

  @override
  String get assistantsCardProviderTitle =>
      'O provedor do seu assistente vê o que ele lê';

  @override
  String get assistantsCardProviderBody =>
      'As tarefas que um assistente lê vão para o serviço de IA dele, como Anthropic ou OpenAI.';

  @override
  String get assistantsCardApproveTitle => 'Você aprova cada app';

  @override
  String get assistantsCardApproveBody =>
      'Cada app pede acesso uma vez e recebe o próprio nível. Desconecte quando quiser.';

  @override
  String get assistantsCanDoHeading => 'O que um assistente pode fazer';

  @override
  String get assistantsCanRead => 'Ler';

  @override
  String get assistantsCanReadBody =>
      'Caixa de entrada, próximas ações, Hoje, projetos, Aguardando, Algum dia, busca e um resumo da revisão.';

  @override
  String get assistantsCanCapture => 'Capturar';

  @override
  String get assistantsCanCaptureBody =>
      'Adicionar itens à sua Caixa de entrada e a nenhum outro lugar. Você continua esclarecendo-os.';

  @override
  String get assistantsNever =>
      'Os assistentes nunca apagam nada e nunca veem seus backups nem sua chave de sincronização.';

  @override
  String get assistantsUnavailable =>
      'Não é possível ativar os assistentes de IA nesta versão do Trayzero.';

  @override
  String get assistantsReasonNotOfficial =>
      'Esta cópia do Trayzero não é uma versão oficial. Instale a oficial para usar assistentes de IA.';

  @override
  String get assistantsReasonIncomplete =>
      'Falta uma parte do Trayzero. Reinstale o Trayzero para usar assistentes de IA.';

  @override
  String get assistantsReasonMoveApp =>
      'Mova o Trayzero para a pasta Aplicativos e abra-o de novo para usar assistentes de IA.';

  @override
  String get assistantsReasonPathTooLong =>
      'O caminho da sua pasta pessoal é longo demais para a conexão local que os assistentes de IA usam.';

  @override
  String get assistantsReasonPackage =>
      'Outros apps não conseguem acessar o Trayzero quando ele é instalado como Flatpak, Snap ou AppImage. Instale o pacote .deb para usar assistentes de IA.';

  @override
  String get assistantsNotOnThisDesktop =>
      'Os assistentes de IA ainda não estão disponíveis neste computador.';

  @override
  String get assistantsStartFailed =>
      'O Trayzero não conseguiu começar a aguardar os assistentes. Desative e ative de novo os assistentes de IA.';

  @override
  String get assistantsConnectHeading => 'Conectar um app';

  @override
  String get assistantsConnectIntro =>
      'Escolha o app que você usa. Ele pede acesso ao Trayzero na primeira conexão.';

  @override
  String get assistantsOtherApp => 'Outro app';

  @override
  String get assistantsStepRunInTerminal => 'Execute isto no terminal';

  @override
  String get assistantsStepAddConfig =>
      'Adicione isto às configurações MCP do app';

  @override
  String get assistantsHintClaudeCode =>
      '--scope user deixa o Trayzero disponível em todos os projetos.';

  @override
  String get assistantsHintCodex =>
      'Funciona no Codex CLI, na extensão do Codex para IDE e no app ChatGPT para computador, que compartilham estas configurações.';

  @override
  String get assistantsHintClaudeDesktop =>
      'No Claude Desktop, abra Configurações, Desenvolvedor, Editar configuração. Adicione isto ao claude_desktop_config.json e reinicie o Claude Desktop.';

  @override
  String get assistantsHintCursor => 'Adicione isto ao ~/.cursor/mcp.json.';

  @override
  String get assistantsHintOther =>
      'Qualquer app que execute servidores MCP locais. O ChatGPT e o Claude na web e no celular não conseguem.';

  @override
  String get assistantsCopy => 'Copiar';

  @override
  String get assistantsCopied => 'Copiado';

  @override
  String get assistantsStepAsk => 'Pergunte algo';

  @override
  String get assistantsStepAskBody =>
      'Por exemplo: \"O que tem na minha Caixa de entrada do Trayzero?\" ou \"Adicione \'renovar passaporte\' à minha Caixa de entrada.\"';

  @override
  String get assistantsStepApprove => 'Aprove aqui';

  @override
  String get assistantsStepApproveBody =>
      'O Trayzero mostra qual app está pedindo e deixa você escolher o acesso.';

  @override
  String get assistantsNoHelper =>
      'O auxiliar trayzero-mcp não está nesta versão, então ainda não há o que copiar.';

  @override
  String assistantsSetupAdd(String app) {
    return 'Adicionar o Trayzero ao $app';
  }

  @override
  String get assistantsInstallClaudeDesktop => 'Instalar no Claude Desktop';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      'Escolha onde salvar o arquivo de configuração. O Claude Desktop abre o arquivo e pergunta se você quer instalar.';

  @override
  String get assistantsAddToCursor => 'Adicionar ao Cursor';

  @override
  String get assistantsAddToCursorHint =>
      'O Cursor abre e pede sua confirmação. As versões novas do Cursor se chamam Grok Build.';

  @override
  String assistantsSetupFinish(String app) {
    return 'Abrindo o $app. Confirme lá para concluir.';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return 'O $app não foi encontrado neste computador. Instale-o e tente de novo, ou configure manualmente.';
  }

  @override
  String get assistantsSetupNotSaved =>
      'Não foi possível salvar o arquivo de configuração. Tente outra pasta ou configure manualmente.';

  @override
  String get assistantsSetupNotOpened =>
      'O arquivo de configuração foi salvo, mas o Claude Desktop não conseguiu abri-lo. Arraste-o para a página Extensões nas configurações do Claude Desktop ou configure manualmente.';

  @override
  String get assistantsSetupByHand => 'Configurar manualmente';

  @override
  String get assistantsSetupMoved =>
      'Se você mover o Trayzero para outra pasta, configure seus apps de novo.';

  @override
  String get assistantsSetupHelp =>
      'Ajuda de configuração e solução de problemas';

  @override
  String get assistantsConnectedHeading => 'Apps conectados';

  @override
  String get assistantsNoApps =>
      'Nenhum app ainda. Cada app aparece aqui depois que você permite.';

  @override
  String get assistantsAccessRead => 'Somente leitura';

  @override
  String get assistantsAccessReadBody => 'Ver suas listas e buscar nelas.';

  @override
  String get assistantsAccessCapture => 'Ler e capturar';

  @override
  String get assistantsAccessCaptureBody =>
      'Também adicionar itens à sua Caixa de entrada. Recomendado.';

  @override
  String get assistantsConnectedNow => 'Conectado agora';

  @override
  String assistantsLastUsed(String when) {
    return 'Último uso: $when';
  }

  @override
  String get assistantsNeverUsed => 'Ainda não usado';

  @override
  String get assistantsDisconnect => 'Desconectar';

  @override
  String assistantsDisconnected(String app) {
    return '$app foi desconectado. Ele pedirá de novo na próxima conexão.';
  }

  @override
  String assistantsAccessFor(String app) {
    return 'Acesso de $app';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app quer usar o Trayzero';
  }

  @override
  String assistantsApproveFrom(String path) {
    return 'Iniciado por $path';
  }

  @override
  String get assistantsApproveQuestion => 'O que ele pode fazer?';

  @override
  String get assistantsApproveWarning =>
      'Permita apenas apps que você acabou de configurar. Um pedido inesperado pode vir de outro programa neste computador.';

  @override
  String get assistantsAllow => 'Permitir';

  @override
  String get assistantsDontAllow => 'Não permitir';

  @override
  String get assistantsPhoneHeadline =>
      'Converse com suas listas pelo Claude ou Codex';

  @override
  String get assistantsPhoneLead =>
      'Pergunte o que está pendente ou capture tarefas de um chat. Apps de IA se conectam ao Trayzero no seu computador, e o que eles adicionam é sincronizado com este celular.';

  @override
  String get assistantsPhoneStepsHeading => 'Configure em três passos';

  @override
  String get assistantsPhoneStepInstall =>
      'Instale o Trayzero no seu computador';

  @override
  String get assistantsPhoneStepInstallBody =>
      'Mac ou Linux, como prévia gratuita.';

  @override
  String get assistantsPhoneStepTurnOn => 'Ative os assistentes de IA nele';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      'Abra Ajustes e depois Assistentes de IA. O Trayzero mostra os passos para o seu app.';

  @override
  String get assistantsPhoneStepSync => 'Sincronize com este celular';

  @override
  String get assistantsPhoneStepSyncBody =>
      'Para que o que um assistente adicionar chegue aqui.';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return 'Sincronizando com $device';
  }

  @override
  String get assistantsPhoneSyncOn => 'A sincronização está ativada';

  @override
  String get assistantsPhoneSetUpSync => 'Configurar sincronização';

  @override
  String get assistantsPhoneSendLink => 'Enviar o link para o meu computador';

  @override
  String assistantsPhoneShareText(String url) {
    return 'Configure os assistentes de IA do Trayzero: $url';
  }

  @override
  String get assistantsPhoneShareSubject =>
      'Configurar assistentes de IA no Trayzero';

  @override
  String get assistantsPhoneOpenGuide => 'Abrir o guia';

  @override
  String get assistantsPhoneShareFailed =>
      'Não foi possível compartilhar o link. Abra o guia.';

  @override
  String get assistantsPhoneLabel =>
      'Itens adicionados por um assistente mostram o nome dele até você esclarecê-los.';

  @override
  String addedByLabel(String app) {
    return 'Adicionado por $app';
  }

  @override
  String get assistantsAccessChange => 'Ler e alterar';

  @override
  String get assistantsAccessChangeBody =>
      'Também alterar itens e adicionar projetos. Você revisa cada alteração antes.';

  @override
  String get assistantsCanChange => 'Alterar';

  @override
  String get assistantsCanChangeBody =>
      'Concluir, mover, datar e editar itens, e adicionar projetos, se você permitir. Você revisa cada alteração antes, a menos que desative isso.';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app quer fazer $count alterações',
      one: '$app quer fazer $count alteração',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app diz';
  }

  @override
  String get assistantsReviewHint =>
      'Nada muda até você aplicar. Sem resposta em 2 minutos, as alterações são recusadas.';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aplicar $count alterações',
      one: 'Aplicar $count alteração',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => 'Recusar tudo';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field: de $from para $to';
  }

  @override
  String get assistantsReviewShowAll => 'Ver tudo';

  @override
  String get assistantsReviewShowLess => 'Ver menos';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações aplicadas.',
      one: '$count alteração aplicada.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível aplicar $count alterações.',
      one: 'Não foi possível aplicar $count alteração.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações foram mantidas: você as editou depois.',
      one: '$count alteração foi mantida: você a editou depois.',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · em uso por $apps';
  }

  @override
  String get assistantsMenuOpen => 'Abrir o Trayzero';

  @override
  String get assistantsMenuQuit => 'Sair do Trayzero';

  @override
  String get quickCaptureSettingsGroup => 'Capturar de qualquer lugar';

  @override
  String get showInMenuBar => 'Mostrar na barra de menus';

  @override
  String get showInMenuBarDescription =>
      'Capture pelo ícone da barra de menus. Ao fechar a janela, o Trayzero continua aberto ali.';

  @override
  String get captureShortcut => 'Atalho de captura';

  @override
  String captureShortcutDescription(String shortcut) {
    return '$shortcut abre a caixa de captura em qualquer app';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return '$shortcut já é usado por outro app. Escolha outro atalho.';
  }

  @override
  String get changeCaptureShortcut => 'Alterar atalho…';

  @override
  String get recordShortcutTitle => 'Novo atalho de captura';

  @override
  String get recordShortcutBody =>
      'Pressione o novo atalho, com ⌘, ⌥ ou ⌃. Esc cancela.';

  @override
  String get useDefaultShortcut => 'Usar o padrão';

  @override
  String get quickCaptureAdded => 'Adicionado à caixa de entrada';

  @override
  String get openTrayzero => 'Abrir o Trayzero';

  @override
  String get quitTrayzero => 'Encerrar o Trayzero';

  @override
  String get batchSetContext => 'Definir contexto…';

  @override
  String get batchMoveToSomeday => 'Mover para Algum dia / talvez';

  @override
  String get batchMoveToNextActions => 'Mover para Próximas ações';

  @override
  String get batchClearSelection => 'Limpar seleção';

  @override
  String get batchDeleteConfirmBody =>
      'Eles vão para a lixeira. Você pode desfazer logo em seguida.';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens retirados dos projetos.',
      one: '$count item retirado do projeto.',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Contexto definido para $count itens.',
      one: 'Contexto definido para $count item.',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens adiados.',
      one: '$count item adiado.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens reagendados ($date).',
      one: '$count item reagendado ($date).',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens reagendados ($date). Horários mantidos.',
      one: '$count item reagendado ($date). Horário mantido.',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ações para $count itens selecionados',
      one: 'Ações para $count item selecionado',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => 'Verificar Atualizações…';

  @override
  String get menuFile => 'Arquivo';

  @override
  String get menuEdit => 'Editar';

  @override
  String get menuView => 'Visualizar';

  @override
  String get menuGo => 'Ir';

  @override
  String get menuWindow => 'Janela';

  @override
  String get menuHelp => 'Ajuda';

  @override
  String get menuSpeech => 'Fala';

  @override
  String get menuCloseWindow => 'Fechar Janela';

  @override
  String get menuRedo => 'Refazer';

  @override
  String get menuCut => 'Recortar';

  @override
  String get menuCopy => 'Copiar';

  @override
  String get menuPaste => 'Colar';

  @override
  String get menuSelectAll => 'Selecionar Tudo';

  @override
  String get syncLanNearby => 'Sincronizar por perto';

  @override
  String get syncLanNearbyHelp =>
      'Conecte seus celulares ou um Mac no mesmo Wi-Fi. Mantenha o Trayzero aberto nos dois aparelhos enquanto sincronizam.';

  @override
  String get syncLanShowQr => 'Mostrar um código QR';

  @override
  String get syncLanShowQrHelp =>
      'Comece no celular que você vai manter aberto para sincronizar.';

  @override
  String get syncLanScanQr => 'Escanear um código QR';

  @override
  String get syncLanUseSharedFolder => 'Usar uma pasta compartilhada';

  @override
  String get syncLanNearbyScanHint =>
      'Aponte a câmera para o código de emparelhamento mostrado no Trayzero do outro aparelho.';

  @override
  String get syncLanNearbyConnecting => 'Conectando ao outro aparelho…';

  @override
  String get syncLanSavingBackup => 'Salvando um backup primeiro…';

  @override
  String get syncLanNearbyConnectHelp =>
      'Mantenha o Trayzero aberto no aparelho que mostra o código.';

  @override
  String get syncLanNearbyFirstSyncHelp =>
      'Mantenha o Trayzero aberto nos dois aparelhos enquanto eles trocam as listas.';

  @override
  String get syncLanNearbyExpiredHelp =>
      'Renove o código no aparelho que o mostra e escaneie o novo código.';

  @override
  String get syncLanNearbyJoinFailed =>
      'Mantenha o Trayzero aberto no aparelho que mostra o código e confira se os dois aparelhos estão no mesmo Wi-Fi. Permita o acesso à rede local se for pedido e tente um código novo.';

  @override
  String get syncLanNearbyPairIssue =>
      'Não foi possível conectar ao outro aparelho';

  @override
  String get syncLanPhoneQrHint =>
      'No outro celular, abra Trayzero → Sincronizar aparelhos e toque em Escanear um código QR. Mantenha o Trayzero aberto aqui sempre que seus aparelhos precisarem sincronizar.';

  @override
  String get syncLanMacQrHint =>
      'No outro aparelho, abra Trayzero → Sincronizar aparelhos e toque em Escanear um código QR ou Conectar a um Mac. No Android, você também pode escanear com a câmera.';

  @override
  String get syncLanPhoneHostUnavailable =>
      'Não foi possível iniciar a sincronização por Wi-Fi neste celular. Conecte-se ao Wi-Fi e permita que o Trayzero use a rede local nos ajustes do app.';

  @override
  String get syncLanPhoneHostStatus =>
      'Mantenha o Trayzero aberto neste celular sempre que seus aparelhos precisarem sincronizar.';

  @override
  String get syncLanOtherPhone =>
      'celular que mostra o código de emparelhamento';

  @override
  String get syncLanPhoneRemoveHelp =>
      'Este aparelho deixará de sincronizar por este celular. Ele mantém as listas que já tem.';

  @override
  String get syncLanNearbyPairAgainHelp =>
      'Suas listas ficam neste aparelho. Abra a configuração para escanear um código novo do aparelho com o qual você quer sincronizar.';

  @override
  String get syncLanNearbyStopHostingHelp =>
      'Os outros aparelhos deixarão de sincronizar por este. Cada aparelho mantém as próprias listas.';

  @override
  String get syncLanNearbyReconnectFailed =>
      'Use um código de emparelhamento novo do aparelho emparelhado originalmente e confira se os dois estão no mesmo Wi-Fi.';

  @override
  String get assistantsLimitsHeading => 'Limites para todos os apps';

  @override
  String get assistantsHiddenAreas => 'Áreas ocultas';

  @override
  String get assistantsHiddenAreasNone =>
      'Nenhuma. Os apps de IA veem todas as áreas.';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return 'Ocultas para os apps de IA: $areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => 'Você ainda não tem áreas.';

  @override
  String get assistantsHiddenAreasBody =>
      'Os apps de IA não veem nada das áreas marcadas aqui: nem itens, projetos, notas ou Referência. Itens e projetos sem área continuam visíveis.';

  @override
  String assistantsHiddenAreaLost(String area) {
    return 'A área oculta “$area” foi excluída ou substituída, então o que estava nela pode não ter área agora. Para manter isso privado, os apps de IA não veem nada que não tenha a própria área.';
  }

  @override
  String get assistantsHiddenAreaLostShow => 'Mostrar o que não tem área';

  @override
  String get assistantsHiddenAreaDelete =>
      'Esta área está oculta para os apps de IA. Depois de excluída, eles não verão nada sem área própria até você mudar isso em Assistentes de IA.';

  @override
  String get assistantsAskFirst => 'Perguntar antes de alterações';

  @override
  String get assistantsAskFirstOn =>
      'Você revisa as alterações antes de serem feitas.';

  @override
  String assistantsAskFirstSome(String apps) {
    return 'Você revisa as alterações antes de serem feitas, exceto as de $apps.';
  }

  @override
  String get assistantsAskFirstOff =>
      'As alterações são feitas na hora. Você pode desfazê-las em Atividade recente.';

  @override
  String get assistantsAskFirstNoApps =>
      'Você revisa as alterações antes de serem feitas. Nenhum app conectado pode alterar itens agora.';

  @override
  String assistantsAskFirstApp(String app) {
    return 'Perguntar antes de alterações de $app';
  }

  @override
  String get assistantsAskOffTitle => 'Fazer alterações sem perguntar?';

  @override
  String assistantsAskOffTitleApp(String app) {
    return 'Deixar $app fazer alterações sem perguntar?';
  }

  @override
  String get assistantsAskOffBody =>
      'Os itens são alterados e os projetos adicionados na hora, sem você ver antes. Se o assistente errar, ou seguir instruções escondidas em um texto que leu, você só saberá depois. Tudo aparece em Atividade recente, onde você pode desfazer por 30 dias. Os apps de IA continuam sem poder excluir nada, e um app conectado depois pergunta primeiro.';

  @override
  String get assistantsAskOffConfirm => 'Não perguntar';

  @override
  String assistantsDontAskAgain(String app) {
    return 'Não perguntar de novo sobre $app';
  }

  @override
  String get assistantsDontAskAgainBody =>
      'A partir de agora, as alterações dele são feitas na hora, sem você ver antes. Você pode desfazê-las em Atividade recente e voltar a ativar a pergunta em Assistentes de IA.';

  @override
  String get assistantsIncludeNotes => 'Incluir notas';

  @override
  String get assistantsIncludeNotesOn =>
      'Os apps de IA podem ler e buscar notas, resultados de projetos e nomes de anexos.';

  @override
  String get assistantsIncludeNotesOff =>
      'Os apps de IA recebem títulos, datas, contextos e projetos, mas não notas, resultados de projetos nem nomes de anexos.';

  @override
  String assistantsApproveHidden(String areas) {
    return 'Ele não verá estas áreas ocultas: $areas.';
  }

  @override
  String get assistantsApproveNoneHidden =>
      'Nenhuma área está oculta. Você pode ocultar áreas nos Ajustes, em Assistentes de IA.';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app fez $count alterações.',
      one: '$app fez $count alteração.',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => 'Atividade recente';

  @override
  String get assistantsActivityBody =>
      'O que os apps de IA leram e alteraram. Guardado por 30 dias, só neste computador.';

  @override
  String get assistantsActivityEmpty => 'Nada ainda.';

  @override
  String get assistantsActivityAll => 'Mostrar toda a atividade';

  @override
  String get assistantsActivityClear => 'Limpar atividade';

  @override
  String get assistantsActivityClearTitle => 'Limpar a atividade?';

  @override
  String get assistantsActivityClearBody =>
      'Isso esvazia a lista. Seus itens ficam como estão, e as alterações dos apps de IA não poderão mais ser desfeitas aqui.';

  @override
  String assistantsActivityRead(String list) {
    return 'Leu: $list';
  }

  @override
  String get assistantsActivityReviewSummary => 'Resumo da revisão';

  @override
  String assistantsActivitySearch(String query) {
    return 'Buscou “$query”';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buscas',
      one: '$count busca',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projetos',
      one: '$count projeto',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return 'Capturou “$title”';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Capturou $count itens',
      one: 'Capturou $count item',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return 'Alterou “$title”';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fez $count alterações',
      one: 'Fez $count alteração',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return 'Adicionou o projeto “$title”';
  }

  @override
  String assistantsActivityWanted(String title) {
    return 'Queria alterar “$title”';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Queria fazer $count alterações',
      one: 'Queria fazer $count alteração',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return 'Queria adicionar o projeto “$title”';
  }

  @override
  String get assistantsActivityDeclined => 'Você recusou';

  @override
  String get assistantsActivityTimedOut => 'Sem resposta a tempo, nada mudou';

  @override
  String get assistantsActivityWithdrawn =>
      'Retirado antes da sua resposta, nada mudou';

  @override
  String get assistantsActivityNotApplied => 'Não pôde ser aplicado';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return '$applied de $total aplicadas';
  }

  @override
  String get assistantsActivityUndone => 'Desfeito';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Desfeito em parte: $count foram mantidas, editadas depois',
      one: 'Desfeito em parte: $count foi mantida, editada depois',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezes',
      one: '$count vez',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return 'Desfazer: $what';
  }

  @override
  String get assistantsActivityCantUndo => 'Isso não pode mais ser desfeito.';

  @override
  String get projectsFindHint => 'Encontrar um projeto';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ações',
      one: '$count ação',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => 'Recentes';

  @override
  String projectPickerCreateNamed(String name) {
    return 'Criar o projeto \"$name\"';
  }

  @override
  String get projectPickerNotActive => 'Não ativos';

  @override
  String get projectPickerNotActiveHint =>
      'Ative um projeto para mover itens para ele.';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count itens, de $start a $end',
      one: 'Mais $count item, de $start a $end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens · $start–$end',
      one: '$count item · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => 'Abrir na Agenda';

  @override
  String dayLineNotDone(String time) {
    return '$time · não feito';
  }

  @override
  String get doDueGroupTitle => 'Prazos';

  @override
  String doDueGroupLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atrasados',
      one: '$count atrasado',
    );
    return '$_temp0';
  }

  @override
  String dueDaysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de atraso',
      one: '$count dia de atraso',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return 'Atrasado desde $date';
  }

  @override
  String get dueSinceYesterday => 'desde ontem';

  @override
  String dueSinceTime(String time) {
    return 'desde $time';
  }

  @override
  String get doPinnedNow => 'Agora';

  @override
  String doPinnedNowUntil(String time) {
    return 'Agora, até $time';
  }

  @override
  String doPinnedNextIn(String duration) {
    return 'em $duration';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ações',
      one: '$count ação',
      zero: 'Nenhuma ação',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count com prazo',
      one: '$count com prazo',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => 'Procurar atualizações automaticamente';

  @override
  String get updatesAutomaticSubtitle =>
      'Uma vez por dia, o Trayzero pergunta ao trayzero.app qual é a versão mais recente. Nada sobre você ou suas listas é enviado.';

  @override
  String get updatesCheckNow => 'Procurar atualizações';

  @override
  String get updatesChecking => 'Verificando…';

  @override
  String get updatesUpToDate => 'Você está com a versão mais recente';

  @override
  String get updatesCheckFailed =>
      'Não foi possível procurar atualizações. Tente novamente mais tarde.';

  @override
  String updateAvailableTitle(String version) {
    return 'Trayzero $version está disponível';
  }

  @override
  String get updateAvailableBody =>
      'Baixe a nova versão e abra-a para instalar.';

  @override
  String get updateCriticalBody =>
      'Esta atualização corrige um problema importante. Instale-a em breve.';

  @override
  String get updateDownload => 'Baixar';

  @override
  String get updateSkipVersion => 'Pular esta versão';

  @override
  String get updateLater => 'Mais tarde';

  @override
  String get updateReleaseNotes => 'Notas da versão';

  @override
  String get filterContextAll => 'Todos';

  @override
  String get filterClearContext => 'Limpar filtro de contexto';

  @override
  String get filterArea => 'Área';

  @override
  String get filterAreaAll => 'Todas';

  @override
  String filterShownOfTotal(int shown, int total) {
    return 'Mostrando $shown de $total';
  }

  @override
  String get filterAddedBy => 'Adicionado por';

  @override
  String filterAddedByValue(String who) {
    return 'Adicionado por: $who';
  }

  @override
  String get filterAddedByAnyone => 'Qualquer um';

  @override
  String get filterAddedByMe => 'Mim';

  @override
  String get filterAddedByAssistants => 'Assistentes';

  @override
  String get filterShowAll => 'Mostrar tudo';

  @override
  String get filterNothingAddedByYou => 'Você não adicionou nada aqui';

  @override
  String get inboxSelectThese => 'Selecionar estes';

  @override
  String engageUpcomingStarts(String date) {
    return 'começa em $date';
  }

  @override
  String get itemRowNoEstimate => 'Sem estimativa de tempo';

  @override
  String get projectsSortTooltip => 'Ordenar projetos';

  @override
  String projectsSortButton(String order) {
    return 'Ordenar: $order';
  }

  @override
  String get projectsSortName => 'Nome';

  @override
  String get projectsSortRecent => 'Alterados recentemente';

  @override
  String get checklistTitle => 'Checklist';

  @override
  String checklistProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get checklistAdd => 'Adicionar checklist';

  @override
  String get checklistAddItem => 'Adicionar item';

  @override
  String get checklistNewItem => 'Novo item';

  @override
  String get checklistRemoveItem => 'Remover item';

  @override
  String get checklistItemRemoved => 'Item removido.';

  @override
  String get checklistUntickAll => 'Desmarcar tudo';

  @override
  String get checklistDelete => 'Excluir checklist';

  @override
  String get checklistDeleted => 'Checklist excluída.';

  @override
  String get checklistTurnIntoProject => 'Transformar em projeto';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Transformado em um projeto com $count ações.',
      one: 'Transformado em um projeto com $count ação.',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Transformar $count linhas em checklist',
      one: 'Transformar $count linha em checklist',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone => 'Movido das notas para a checklist.';

  @override
  String get checklistAllTicked => 'Tudo marcado.';

  @override
  String get checklistShow => 'Mostrar checklist';

  @override
  String get checklistHide => 'Ocultar checklist';
}
