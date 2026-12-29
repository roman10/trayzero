// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get assistantsPlanPhase => 'Fase activa';

  @override
  String get assistantsPlanLeaving => 'Salen de Próximas acciones';

  @override
  String get assistantsPlanEntering => 'Se añaden a Próximas acciones';

  @override
  String get assistantsPlanEnd => 'final';

  @override
  String get appName => 'Trayzero';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get add => 'Añadir';

  @override
  String get ok => 'Aceptar';

  @override
  String get next => 'Siguiente';

  @override
  String get back => 'Atrás';

  @override
  String get skip => 'Omitir';

  @override
  String get done => 'Hecho';

  @override
  String get undo => 'Deshacer';

  @override
  String get retry => 'Reintentar';

  @override
  String get settings => 'Ajustes';

  @override
  String get enable => 'Activar';

  @override
  String get none => 'Ninguno';

  @override
  String get notSet => 'Sin definir';

  @override
  String get search => 'Buscar';

  @override
  String get select => 'Seleccionar';

  @override
  String get selectItemsHint => 'Toca los elementos que quieras cambiar';

  @override
  String get selectAll => 'Todo';

  @override
  String get selectNone => 'Ninguno';

  @override
  String get inbox => 'Bandeja de entrada';

  @override
  String get projects => 'Proyectos';

  @override
  String get review => 'Revisar';

  @override
  String get more => 'Más';

  @override
  String get navInbox => 'Bandeja';

  @override
  String get navDo => 'Hacer';

  @override
  String get navProjects => 'Proyectos';

  @override
  String get navReview => 'Revisar';

  @override
  String get navMore => 'Más';

  @override
  String get capture => 'Capturar';

  @override
  String get clarify => 'Aclarar';

  @override
  String get organize => 'Organizar';

  @override
  String get reflect => 'Revisar';

  @override
  String get engage => 'Hacer';

  @override
  String get nextAction => 'Siguiente acción';

  @override
  String get waitingFor => 'En espera';

  @override
  String get someday => 'Algún día';

  @override
  String get somedayMaybe => 'Algún día / Tal vez';

  @override
  String get reference => 'Referencia';

  @override
  String get calendar => 'Calendario';

  @override
  String get project => 'Proyecto';

  @override
  String get completed => 'Completado';

  @override
  String get scheduled => 'Programado';

  @override
  String get needsClarifying => 'Por aclarar';

  @override
  String get howGtdWorks => 'Flujo GTD';

  @override
  String get whatIsGtd => '¿Qué es GTD?';

  @override
  String get onboardingPage1Title => 'Sácatelo de la cabeza';

  @override
  String get onboardingPage1Body =>
      'Cualquier cosa que ocupe tu mente —una tarea, una idea, una preocupación— va a la Bandeja de entrada. El objetivo es liberar la mente, no organizar todavía.';

  @override
  String get onboardingPage2Title => 'Aclara, paso a paso';

  @override
  String get onboardingPage2Body =>
      'El proceso te guía por cada elemento: ¿es accionable? ¿Toma menos de dos minutos? ¿Delegar? ¿Es un proyecto? ¿Una siguiente acción?';

  @override
  String get onboardingPage3Title => 'Haz lo que importa';

  @override
  String get onboardingPage3Body =>
      'La pestaña Hacer filtra tus acciones por contexto, energía y tiempo. Así siempre sabes qué puedes estar haciendo ahora mismo.';

  @override
  String get onboardingPage4Title => 'Revisa para confiar';

  @override
  String get onboardingPage4Body =>
      'La Revisión Semanal mantiene tu sistema al día. Una vez por semana, repasa tus listas, vacía la bandeja y mira hacia adelante.';

  @override
  String get onboardingSeedTitle => 'Todo listo';

  @override
  String onboardingSeedBody(String more, String contexts) {
    return 'Hemos preparado contextos comunes (@teléfono, @ordenador, @recados, @casa, @oficina, @cualquier sitio, @en espera). Puedes personalizarlos en $more → $contexts.';
  }

  @override
  String get onboardingSeedSampleLabel => 'Crear proyecto de ejemplo';

  @override
  String get onboardingSeedSampleSubtitle =>
      'Añade un proyecto inicial para que no empieces de cero.';

  @override
  String get projectSectionActive => 'Activos';

  @override
  String get projectSectionUnfiled => 'Sin archivar';

  @override
  String get projectSectionOnHold => 'En pausa';

  @override
  String get projectSectionDropped => 'Descartados';

  @override
  String get sampleProjectTitle => 'Aprovecha GTD al máximo';

  @override
  String get sampleProjectOutcome =>
      'Vaciar la bandeja de entrada a cero cada día y hacer una revisión semanal cada viernes.';

  @override
  String sampleItemReadPrimer(String guide, String more) {
    return 'Leer «$guide» en $more';
  }

  @override
  String get sampleItemEmptyEmail =>
      'Vaciar aquí mi bandeja de entrada de correo';

  @override
  String get sampleItemScheduleReview =>
      'Programar una revisión semanal recurrente los viernes';

  @override
  String get seedContextPhone => '@teléfono';

  @override
  String get seedContextComputer => '@ordenador';

  @override
  String get seedContextErrands => '@recados';

  @override
  String get seedContextHome => '@casa';

  @override
  String get seedContextOffice => '@oficina';

  @override
  String get seedContextAnywhere => '@cualquier sitio';

  @override
  String get seedContextWaiting => '@en espera';

  @override
  String get onboardingFinish => '¡Vamos!';

  @override
  String get inboxEmptyTitle => 'Bandeja vacía';

  @override
  String get inboxEmptyMessage =>
      'Nada que aclarar. Usa Capturar para volcar lo que tengas en mente —lo procesarás después.';

  @override
  String get inboxEmptyMessageDesktop =>
      'Nada que aclarar. Haz clic en Capturar para volcar lo que tengas en mente —lo procesarás después.';

  @override
  String get inboxEmptyAction => 'Capturar algo';

  @override
  String inboxItemsToClarify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos por aclarar',
      one: '$count elemento por aclarar',
      zero: 'Sin elementos por aclarar',
    );
    return '$_temp0';
  }

  @override
  String get inboxEditAllDetails => 'Editar todos los detalles';

  @override
  String get processInbox => 'Procesar bandeja';

  @override
  String deleteItemsConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count elementos?',
      one: '¿Eliminar $count elemento?',
    );
    return '$_temp0';
  }

  @override
  String get deleteItemsConfirmBody =>
      'Se eliminarán permanentemente junto con sus adjuntos. No se puede deshacer.';

  @override
  String deletedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos eliminados.',
      one: '$count elemento eliminado.',
    );
    return '$_temp0';
  }

  @override
  String completedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos completados.',
      one: '$count elemento completado.',
    );
    return '$_temp0';
  }

  @override
  String filedItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivados en el proyecto.',
      one: '$count archivado en el proyecto.',
    );
    return '$_temp0';
  }

  @override
  String linkedInboxItemsSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vinculados al proyecto. Siguen en la bandeja de entrada por aclarar.',
      one:
          '$count vinculado al proyecto. Sigue en la bandeja de entrada por aclarar.',
    );
    return '$_temp0';
  }

  @override
  String movedItemsSnackbar(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movidos a $destination.',
      one: '$count movido a $destination.',
    );
    return '$_temp0';
  }

  @override
  String selectionCountTitle(int count) {
    return '$count seleccionados';
  }

  @override
  String captureShowProjects(int count) {
    return 'Ver los $count proyectos';
  }

  @override
  String get captureTitle => 'Vaciar la mente';

  @override
  String get captureHint => '¿Qué tienes en mente?';

  @override
  String get captureToInbox => 'Capturar en la bandeja de entrada';

  @override
  String get captureNotesHint => 'Notas (opcional)';

  @override
  String get captureEmptyError => 'Escribe algo para capturar';

  @override
  String get captureSubmit => 'A la bandeja';

  @override
  String captureSubmitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count a la bandeja',
    );
    return '$_temp0';
  }

  @override
  String captureSplitNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos, uno por línea',
    );
    return '$_temp0';
  }

  @override
  String get captureKeepAsOne => 'Mantener como uno';

  @override
  String captureCommaSuggestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Dividir en $count por las comas?',
    );
    return '$_temp0';
  }

  @override
  String get captureSplitAtCommas => 'Dividir';

  @override
  String get captureNotesEachItem => 'Las notas se añaden a cada elemento';

  @override
  String get dictate => 'Dictar';

  @override
  String get stopDictation => 'Parar dictado';

  @override
  String get dictationUnavailable =>
      'El dictado no está disponible. Puedes escribir lo que quieres capturar.';

  @override
  String get processTitle => 'Procesar bandeja';

  @override
  String get processCompleteTitle => '¡Bandeja vacía!';

  @override
  String get processCompleteNoItems => 'Todo aclarado.';

  @override
  String processCompleteStats(int filed, int doneNow, int trashed) {
    return 'Has archivado $filed, terminado $doneNow en menos de 2 minutos y descartado $trashed. ¡Buen trabajo!';
  }

  @override
  String processStepCounter(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String processItemsRemaining(int count) {
    return '$count restantes';
  }

  @override
  String get previousStepTooltip => 'Paso anterior';

  @override
  String get skipItemTooltip => 'Omitir';

  @override
  String get actionableQuestion => '¿Requiere acción?';

  @override
  String get actionableYes => 'Sí — hay algo que hacer';

  @override
  String get thirdTab => 'Tercera pestaña';

  @override
  String get referenceInReview => 'Puedes acceder a Referencia desde Revisar.';

  @override
  String get projectsInMore => 'Puedes acceder a Proyectos desde Más.';

  @override
  String get referenceRename => 'Cambiar nombre de sección';

  @override
  String get referenceRemove => 'Quitar sección';

  @override
  String referenceRemoveTitle(String name) {
    return '¿Quitar «$name»?';
  }

  @override
  String referenceRemoveBody(int count) {
    return 'Referencias que volverán a estar sin clasificar: $count.';
  }

  @override
  String get referenceNameTaken => 'Ya existe una sección con ese nombre.';

  @override
  String get referenceFindSection => 'Buscar sección';

  @override
  String get referenceSearchHint => 'Buscar secciones, elementos y notas';

  @override
  String referenceCreateNamed(String name) {
    return 'Crear «$name»';
  }

  @override
  String get referenceNewSectionAction => 'Nueva sección…';

  @override
  String get actionableReference => 'No — guardar como referencia';

  @override
  String get actionableSomeday => 'No — algún día / tal vez';

  @override
  String get actionableTrash => 'Eliminar';

  @override
  String get twoMinQuestion => '¿Toma menos de 2 minutos?';

  @override
  String get twoMinYes => 'Sí — lo hago ahora';

  @override
  String get delegateQuestion => '¿Puede hacerlo otra persona?';

  @override
  String get waitingOnPromptTitle => '¿A quién esperas?';

  @override
  String get waitingOnPromptHint => 'Nombre o sistema';

  @override
  String get recurrencePrompt => '¿Se repite?';

  @override
  String get recurrenceOff => 'No se repite';

  @override
  String get capturedLabel => 'CAPTURADO';

  @override
  String get processEditCaptured => 'Editar título y notas';

  @override
  String get clarifyNotActionable => 'No requiere acción';

  @override
  String get clarifyActionableLadder =>
      'Requiere acción: la primera pregunta a la que respondas sí';

  @override
  String get clarifyMultiStepQuestion => '¿Requiere más de un paso?';

  @override
  String get clarifyDayQuestion => '¿Corresponde a un día concreto?';

  @override
  String get clarifyDoItNow => 'Hacerlo ahora';

  @override
  String get clarifyKeepAsReference => 'Guardar como referencia';

  @override
  String get clarifyFileWaiting => 'Mover a En espera';

  @override
  String clarifyCapturedOn(String date) {
    return 'Capturado: $date';
  }

  @override
  String get clarifyMoveHint => 'Pasar a otro elemento';

  @override
  String get listKeysMoveHint => 'Navegar';

  @override
  String get showKeyHints => 'Mostrar sugerencias de teclas';

  @override
  String get hideKeyHints => 'Ocultar sugerencias de teclas';

  @override
  String get keySpace => 'Espacio';

  @override
  String get engageTitle => 'Hacer ahora';

  @override
  String engageUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones próximas',
      one: '$count acción próxima',
    );
    return '$_temp0';
  }

  @override
  String engageNextAvailable(String date) {
    return 'Próxima acción disponible el $date.';
  }

  @override
  String get engageViewUpcoming => 'Ver próximas acciones';

  @override
  String get engageUpcomingTitle => 'Próximas acciones';

  @override
  String get engageEmptyTitle => 'Sin siguientes acciones';

  @override
  String get engageEmptyMessage =>
      'Captura algo o procesa tu bandeja para llenar tu lista.';

  @override
  String get engageInlineEmpty =>
      'Sin siguientes acciones — captura algo o procesa tu bandeja.';

  @override
  String get engageOpenInbox => 'Abrir bandeja';

  @override
  String get engageNoMatchTitle => 'Sin coincidencias';

  @override
  String get hardLandscape => 'Calendario';

  @override
  String get hardLandscapeSubtitle => 'Vencen hoy & Atrasadas';

  @override
  String get filterAllContexts => 'Todos los contextos';

  @override
  String get filterNoContext => 'Sin contexto';

  @override
  String get filterAnyTime => 'Cualquier duración';

  @override
  String get filterUnder5m => '< 5 min';

  @override
  String get filterUnder15m => '< 15 min';

  @override
  String get filterUnder30m => '< 30 min';

  @override
  String get filterUnder1h => '< 1 h';

  @override
  String get filterAnyEnergy => 'Cualquier energía';

  @override
  String get filterTime => 'Tiempo';

  @override
  String get filterTimeAny => 'Cualquiera';

  @override
  String get filterEnergyAny => 'Cualquiera';

  @override
  String get dayLineLabel => 'Calendario de hoy';

  @override
  String dayLineFitButton(String duration, String title) {
    return '$duration hasta $title. Mostrar lo que cabe';
  }

  @override
  String dayLineFreeUntil(String duration, String title) {
    return '$duration hasta $title';
  }

  @override
  String dayLineFitActive(String duration) {
    return 'Mostrando lo que cabe en $duration';
  }

  @override
  String dayLineNow(String time) {
    return 'Ahora, $time';
  }

  @override
  String get energyLow => 'Baja';

  @override
  String get energyMedium => 'Media';

  @override
  String get energyHigh => 'Alta';

  @override
  String get projectsTitle => 'Proyectos';

  @override
  String get newProject => 'Nuevo proyecto';

  @override
  String get organizeLooseActionsTooltip => 'Organizar acciones sueltas';

  @override
  String get projectsEmptyTitle => 'Aún no hay proyectos';

  @override
  String get projectsEmptyMessage =>
      'Un proyecto es cualquier resultado que requiera más de una acción. Crea uno para agrupar tus tareas.';

  @override
  String get projectMissingNextAction => 'Sin siguiente acción definida';

  @override
  String get organizeActionsTitle => 'Organizar acciones';

  @override
  String get organizeEmptyTitle => 'Nada suelto';

  @override
  String get organizeEmptyMessage =>
      'Todas las acciones ya pertenecen a un proyecto. Las acciones nuevas sin asignar aparecerán aquí.';

  @override
  String assignToProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Asignar $count a proyecto',
      one: 'Asignar $count a proyecto',
    );
    return '$_temp0';
  }

  @override
  String get addNextActionTitle => 'Añadir siguiente acción';

  @override
  String get addNextActionHint => 'p. ej., Enviar cronograma a Sara';

  @override
  String projectActionAdded(String title) {
    return 'Añadida: $title';
  }

  @override
  String get addExistingActions => 'Añadir acciones existentes';

  @override
  String get noUnassignedActionsMessage => 'No hay acciones sin asignar.';

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count',
      one: 'Añadir $count',
    );
    return '$_temp0';
  }

  @override
  String get editProject => 'Editar proyecto';

  @override
  String get projectName => 'Nombre del proyecto';

  @override
  String get projectNameHint => 'p. ej., Lanzar la nueva web';

  @override
  String get projectNameRequired => 'Escribe un nombre de proyecto';

  @override
  String get areaOfFocusOptional => 'Área de enfoque (opcional)';

  @override
  String get projectDefaultContext =>
      'Contexto predeterminado para acciones nuevas';

  @override
  String get unfiledOption => '— Sin archivar —';

  @override
  String get dueDate => 'Vencimiento';

  @override
  String get deleteProjectConfirmTitle => '¿Eliminar proyecto?';

  @override
  String get deleteProjectWarning =>
      'Las acciones asignadas quedarán huérfanas pero no se eliminarán.';

  @override
  String get addActionFab => 'Añadir acción';

  @override
  String get projectOutcomeHint => '¿Cuál es el resultado deseado?';

  @override
  String get outcomeSection => 'Resultado';

  @override
  String get nextActionsSection => 'Siguientes acciones';

  @override
  String get noNextActionsMessage => 'Aún no hay siguientes acciones.';

  @override
  String get statusTooltip => 'Estado';

  @override
  String get reviewTitle => 'Revisar';

  @override
  String get weeklyReviewCardTitle => 'Revisión semanal';

  @override
  String get weeklyReviewCardSubtitle =>
      'Repasa tu bandeja, listas y proyectos. El ritual para mantener el sistema fiable.';

  @override
  String get calendarEmpty => 'Nada para un día concreto.';

  @override
  String get waitingForEmpty => 'Nada delegado.';

  @override
  String get somedayEmpty => 'Sin elementos para \'Algún día\'.';

  @override
  String get referenceEmpty => 'Aún no hay material de referencia';

  @override
  String get referenceEmptyMessage =>
      'Aclara un elemento de la bandeja de entrada como Referencia para guardarlo aquí, opcionalmente en una sección.';

  @override
  String get completedThisWeek => 'Completado esta semana';

  @override
  String get completedThisWeekEmpty => 'Nada completado todavía esta semana.';

  @override
  String bucketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '$count elemento',
    );
    return '$_temp0';
  }

  @override
  String get needsReDecision => 'Volver a decidir';

  @override
  String get calendarTodayAndUpcoming => 'Hoy y próximamente';

  @override
  String pastDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vencidos',
      one: '$count vencido',
    );
    return '$_temp0';
  }

  @override
  String get reviewStep1Title => 'Vacía la cabeza';

  @override
  String get reviewStep1Body =>
      'Captura en la bandeja todo lo que ocupe tu atención para poder confiar en el sistema.';

  @override
  String get reviewStep2Title => 'Bandeja a cero';

  @override
  String get reviewStep2Body =>
      'Aclara cada elemento siguiendo el árbol de decisión hasta vaciar la bandeja.';

  @override
  String get reviewStep3Title => 'Revisa tus acciones';

  @override
  String get reviewStep3Body =>
      'Mira cada acción. ¿Hecha? Márcala. ¿Obsoleta? Edítala o bórrala. ¿Sigue vigente? Déjala.';

  @override
  String get reviewStep4Title => 'Revisa tu lista \'En espera\'';

  @override
  String get reviewStep4Body =>
      '¿Alguna respuesta? ¿Toca hacer seguimiento? Actualiza o elimina.';

  @override
  String get reviewStep5Title => 'Revisa cada proyecto';

  @override
  String get reviewStep5Body =>
      'Revisa cada resultado. Añade una próxima acción a los proyectos estancados, ponlos en pausa o márcalos como completados. Las tareas en espera y programadas también cuentan como avance.';

  @override
  String get reviewStep6Title => 'Mira atrás y adelante';

  @override
  String get reviewStep6Body =>
      '¿Hay algo del calendario de la semana pasada que debas retomar? ¿Hay algo de las próximas dos semanas para lo que puedas prepararte ya?';

  @override
  String get reviewStep7Title => 'Revisa \'Algún día / Tal vez\'';

  @override
  String get reviewStep7Body =>
      '¿Algo aquí merece la pena ahora? Promuévelo a proyecto o siguiente acción.';

  @override
  String reviewStepCounter(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String reviewNextStep(String step) {
    return 'Siguiente: $step';
  }

  @override
  String get finishReview => 'Finalizar revisión';

  @override
  String get reviewCompleteSnackbar => 'Revisión semanal completada';

  @override
  String get searchHint => 'Buscar acciones, notas';

  @override
  String get commandPaletteTitle => 'Búsqueda y comandos';

  @override
  String get commandPaletteHint => 'Busca acciones o escribe un comando';

  @override
  String get commandPaletteGoTo => 'Ir a';

  @override
  String get commandPaletteActions => 'Acciones';

  @override
  String get commandPaletteItems => 'Acciones';

  @override
  String get commandPaletteShowAllInSearch => 'Ver todos en Buscar';

  @override
  String get commandPaletteStartReview => 'Empezar revisión semanal';

  @override
  String get commandPaletteSelectedItem => 'Elemento seleccionado';

  @override
  String get commandPaletteSetDueDate => 'Fijar vencimiento';

  @override
  String get searchMinChars => 'Escribe al menos dos caracteres';

  @override
  String get clearFilters => 'Borrar filtros';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String searchNoResults(String query) {
    return 'Sin resultados para «$query»';
  }

  @override
  String get searchNoMatchTitle => 'Nada coincide';

  @override
  String get searchNoMatchMessage =>
      'Nada coincide con los filtros actuales. Prueba a ampliarlos o quítalos.';

  @override
  String get filterAllProjects => 'Todos los proyectos';

  @override
  String get filterCompleted => 'Completados';

  @override
  String get statusInbox => 'Bandeja';

  @override
  String get statusNext => 'Siguiente';

  @override
  String get statusWaiting => 'Espera';

  @override
  String get statusSomeday => 'Algún día';

  @override
  String get statusReference => 'Referencia';

  @override
  String get appearanceSection => 'Apariencia';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeFollowSystem => 'Predeterminado del sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get hapticFeedback => 'Respuesta háptica';

  @override
  String get homeScreenWidgetsSection => 'Widgets de la pantalla de inicio';

  @override
  String get widgetAuto => 'Auto';

  @override
  String get widgetBackground => 'Fondo';

  @override
  String get widgetOpacity => 'Opacidad del fondo';

  @override
  String get widgetForeground => 'Texto e iconos';

  @override
  String get widgetTransparent => 'Transparente';

  @override
  String get widgetSolid => 'Opaco';

  @override
  String get widgetResetColors => 'Restablecer colores';

  @override
  String get widgetContrastOverride =>
      'Con una opacidad del 75 % o más, el texto y los iconos se ajustan para contrastar con el fondo.';

  @override
  String get widgetContrastHint =>
      'Elige texto claro u oscuro que contraste con el fondo de pantalla.';

  @override
  String get widgetClockLabel => 'Mostrar hora y fecha';

  @override
  String get widgetTextLabel => 'Texto de los widgets';

  @override
  String get widgetTextStandard => 'Estándar';

  @override
  String get widgetTextCompact => 'Compacto';

  @override
  String get widgetTextDescription =>
      'El modo compacto muestra más tareas. Los widgets siguen usando el tamaño de texto de tu teléfono.';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageFollowSystem => 'Predeterminado del sistema';

  @override
  String get firstWeekdayLabel => 'Primer día de la semana';

  @override
  String get firstWeekdaySystem => 'Automático';

  @override
  String firstWeekdaySystemDetail(String day) {
    return '$day, según la región del dispositivo';
  }

  @override
  String get contextsLabel => 'Contextos';

  @override
  String get areasOfFocusLabel => 'Áreas de enfoque';

  @override
  String get sidebarActiveProjects => 'Proyectos activos';

  @override
  String get widenSidebar => 'Ampliar la barra lateral';

  @override
  String get narrowSidebar => 'Estrechar la barra lateral';

  @override
  String get sidebarWidth => 'Ancho de la barra lateral';

  @override
  String get calendarSyncLabel => 'Sincronización de calendario';

  @override
  String get remindersSection => 'Recordatorios';

  @override
  String get weeklyReviewNudge => 'Recordatorio de revisión semanal';

  @override
  String get weeklyReviewNudgeDescription =>
      'Un recordatorio sutil cada viernes a las 16:00.';

  @override
  String get remindBeforeDue => 'Avisarme antes del vencimiento';

  @override
  String get remindBeforeDueOff => 'Desactivado · solo alerta al vencer';

  @override
  String get deferSurfaceLabel => 'Aviso de tareas sin hora a las';

  @override
  String get deferSurfaceDescription =>
      'para fechas de inicio, vencimientos y tareas de todo el día';

  @override
  String get checkingNotificationStatus => 'Comprobando notificaciones…';

  @override
  String exportBackupError(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String get weeklyBackupReminder => 'Recordatorio semanal de copia';

  @override
  String get weeklyBackupReminderDescription =>
      'Recuérdame cada domingo exportar la copia.';

  @override
  String notificationDueTitle(String title) {
    return 'Vence: $title';
  }

  @override
  String notificationSoonTitle(String title) {
    return 'Pronto: $title';
  }

  @override
  String notificationReadyTitle(String title) {
    return 'Disponible: $title';
  }

  @override
  String get notificationReadyBody => 'Tu tarea diferida ya está disponible.';

  @override
  String get notificationWeeklyReviewTitle => 'Hora de la revisión semanal';

  @override
  String get notificationWeeklyReviewBody =>
      'Repasa tu bandeja, tus listas y tus proyectos para que tu sistema siga siendo fiable.';

  @override
  String get notificationBackupTitle =>
      'Haz una copia de tus datos de Trayzero';

  @override
  String notificationBackupBody(String more, String backup) {
    return 'Abre $more → $backup para guardar una copia fuera de este dispositivo.';
  }

  @override
  String get notificationActionSnooze => 'Posponer 1 día';

  @override
  String get notificationActionSnooze10Minutes => 'Posponer 10 minutos';

  @override
  String get notificationActionSnooze1Hour => 'Posponer 1 hora';

  @override
  String get notificationActionSnoozeTomorrow => 'Posponer hasta mañana';

  @override
  String get notificationActionDoneShort => 'Hecho';

  @override
  String get notificationActionSnooze1HourShort => 'En 1 hora';

  @override
  String get notificationActionSnoozeTomorrowShort => 'Mañana';

  @override
  String get snoozeRemindsAgain => 'Volverá a avisarte';

  @override
  String get snoozeCancel => 'Cancelar aplazamiento';

  @override
  String get notificationActionDone => 'Marcar como completada';

  @override
  String get notificationActionMoveToNextActions =>
      'Mover a Siguientes acciones';

  @override
  String get notificationActionStartReview => 'Empezar revisión';

  @override
  String get notificationActionBackUpNow => 'Guardar copia ahora';

  @override
  String get notificationChannelName => 'Recordatorios';

  @override
  String get notificationChannelDescription =>
      'Recordatorios de Trayzero para tareas y revisiones';

  @override
  String get importConfirmTitle => '¿Importar esta copia?';

  @override
  String importConfirmBody(String sections) {
    return 'Se añadirán o actualizarán $sections.\n\nLas entradas con el mismo ID se sobrescribirán. No se puede deshacer.';
  }

  @override
  String get importButton => 'Importar';

  @override
  String get importFromPasteTitle => 'Pegar JSON';

  @override
  String get importFromPasteDescription =>
      'Pega el texto de la copia directamente.';

  @override
  String get pasteBackupHint => 'Pega aquí el JSON…';

  @override
  String get crashReports => 'Enviar informes de fallos';

  @override
  String get crashReportsDescription =>
      'Informes anónimos vía Sentry. Sin datos personales. Desactivado por defecto.';

  @override
  String get crashReportsEnabled => 'Se enviarán en el próximo arranque';

  @override
  String get crashReportsDisabled => 'Informes desactivados';

  @override
  String get showOnboardingAgain => 'Ver introducción de nuevo';

  @override
  String get versionLabel => 'Versión';

  @override
  String get settingsFooter =>
      'Local primero. Tus datos se guardan en este dispositivo. Inspirado en el método GTD de David Allen.';

  @override
  String get editTitle => 'Editar';

  @override
  String get saveError =>
      'No se pudieron guardar los cambios. Inténtalo de nuevo.';

  @override
  String get itemDeletedWhileEditing =>
      'Este elemento se eliminó, así que tus últimos cambios no se guardaron.';

  @override
  String get savedIndicator => 'Guardado';

  @override
  String get inspectorSaving => 'Guardando…';

  @override
  String get inspectorNotSaved => 'Sin guardar';

  @override
  String get titleLabel => 'Título';

  @override
  String get titleRequired => 'Escribe un título';

  @override
  String titleRequiredKeepsPrevious(String title) {
    return 'El título es obligatorio. Si sales, se mantiene “$title”.';
  }

  @override
  String get notesLabel => 'Notas';

  @override
  String get statusSection => 'Estado';

  @override
  String get contextSection => 'Contexto';

  @override
  String get energySection => 'Energía';

  @override
  String get timeEstimateSection => 'Tiempo estimado';

  @override
  String get waitingOnSection => 'En espera de';

  @override
  String get waitingOnHint => '¿A quién o qué esperas?';

  @override
  String get projectSection => 'Proyecto';

  @override
  String get datesSection => 'Fechas';

  @override
  String get dueLabel => 'Vencimiento';

  @override
  String get dueByLabel => 'Vence el';

  @override
  String dueByDate(String date) {
    return 'Vence el $date';
  }

  @override
  String get deadlineBeforeStart =>
      'La fecha límite debe ser igual o posterior a la fecha de inicio.';

  @override
  String get deferUntilLabel => 'Diferir hasta';

  @override
  String get repeatSection => 'Repetición';

  @override
  String get recurrenceNeedsDeferHint =>
      'Añade una fecha para \'Diferir hasta\' para activar la repetición.';

  @override
  String get recurrenceNeedsDueDateHint =>
      'Añade una fecha para activar la repetición.';

  @override
  String get recurrenceExplanation =>
      'Al completar la tarea, aparecerá la siguiente repetición.';

  @override
  String get recurrenceNoDateNextActionError =>
      'La repetición requiere fecha de inicio (\'Diferir hasta\').';

  @override
  String get recurrenceNoDateError => 'La repetición requiere una fecha.';

  @override
  String get attachmentsSection => 'Adjuntos';

  @override
  String get markComplete => 'Terminar';

  @override
  String get inspectorMove => 'Mover…';

  @override
  String get moreDetails => 'Más detalles';

  @override
  String get reopen => 'Reabrir';

  @override
  String get deleteItemConfirmTitle => '¿Eliminar elemento?';

  @override
  String get deleteItemConfirmBody => 'No se puede deshacer.';

  @override
  String get completeError => 'Error al terminar.';

  @override
  String get reopenError => 'Error al reabrir.';

  @override
  String get remindersBlockedWarning =>
      'Recordatorios bloqueados en el sistema.';

  @override
  String get remindersOffWarning => 'Recordatorios desactivados.';

  @override
  String get preciseReminderOffWarning =>
      'Precisión de recordatorios desactivada.';

  @override
  String get allowExactAlarms => 'Permitir alarmas exactas';

  @override
  String get noContextsAvailable => 'Sin contextos — añade algunos en Ajustes.';

  @override
  String get noActiveProjects => 'Sin proyectos activos.';

  @override
  String get attachmentPhoto => 'Foto';

  @override
  String get attachmentCamera => 'Cámara';

  @override
  String get attachmentVoiceMemo => 'Nota de voz';

  @override
  String get attachmentStop => 'Parar';

  @override
  String get remove => 'Quitar';

  @override
  String get imageViewerClose => 'Cerrar';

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
      other: '$count archivos',
      one: '$count archivo',
    );
    return '$_temp0';
  }

  @override
  String get areaOfFocus => 'Área de enfoque';

  @override
  String get useProjectArea => 'Usar el área del proyecto';

  @override
  String projectAreaName(String name) {
    return '$name (del proyecto)';
  }

  @override
  String get filterNoArea => 'Sin área';

  @override
  String get filterAllAreas => 'Todas las áreas';

  @override
  String get areasUsage =>
      'Asigna áreas en los detalles de las tareas y los proyectos. Usa el filtro de áreas en Próximas acciones para cambiar de área.';

  @override
  String get areasTitle => 'Áreas de enfoque';

  @override
  String get newArea => 'Nueva área';

  @override
  String get renameArea => 'Renombrar área';

  @override
  String get areasEmptyMessage =>
      'Crea un área, como Casa, Estudios o Personal, para agrupar tareas y proyectos.';

  @override
  String get areaNameHint => 'p. ej., Salud, Carrera, Familia';

  @override
  String deleteAreaConfirmTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteAreaWarning =>
      'Se conservarán las tareas y los proyectos. Se eliminarán las asignaciones a esta área.';

  @override
  String get contextsTitle => 'Contextos';

  @override
  String get newContext => 'Nuevo contexto';

  @override
  String get editContext => 'Editar contexto';

  @override
  String get contextsEmptyMessage =>
      'Sin contextos. Los contextos indican dónde o con qué puedes actuar (@teléfono, @casa).';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get iconLabel => 'Icono';

  @override
  String get colorLabel => 'Color';

  @override
  String deleteContextConfirmTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get deleteContextWarning => 'Las tareas perderán este contexto.';

  @override
  String get contextNameTaken => 'Ya existe un contexto con ese nombre.';

  @override
  String get calendarSyncTitle => 'Sincronización';

  @override
  String get calendarSyncIntro =>
      'Refleja tareas con fecha en tu calendario y trae eventos «#gtd» a tu bandeja.';

  @override
  String get enableCalendarSync => 'Activar sincronización';

  @override
  String get targetCalendar => 'Calendario de destino';

  @override
  String get calendarAccessDenied => 'Acceso denegado.';

  @override
  String get grantCalendarAccess => 'Permitir acceso';

  @override
  String get noCalendarsAvailable => 'Sin calendarios disponibles.';

  @override
  String get mirrorOutAction => 'Tareas → Calendario';

  @override
  String get importInAction => 'Eventos «#gtd» → Bandeja';

  @override
  String mirrorOutSuccess(int written) {
    return '$written tareas reflejadas';
  }

  @override
  String mirrorOutSuccessWithStale(int written, int removed) {
    return '$written tareas reflejadas, $removed obsoletas quitadas';
  }

  @override
  String importInSuccess(int count) {
    return '$count eventos importados';
  }

  @override
  String get mirroringProgress => 'Sincronizando…';

  @override
  String get importingProgress => 'Importando…';

  @override
  String get calendarSyncTip =>
      'Consejo: escribe «#gtd» en el título de un evento para importarlo automáticamente.';

  @override
  String get gtdDiagramTitle => 'Flujo GTD';

  @override
  String get gtdDiagramSubtitle =>
      'Cinco pasos para vaciar tu cabeza en un sistema fiable. Toca una lista para ir allí.';

  @override
  String get gtdDiagramSubtitleDesktop =>
      'Cinco pasos para vaciar tu cabeza en un sistema fiable. Haz clic en una lista para ir allí.';

  @override
  String get gtdAttribution => 'Método de David Allen · gettingthingsdone.com';

  @override
  String get youAreHere => 'Estás aquí';

  @override
  String get gtdStage1Body =>
      'Vuelca todo en la bandeja —tareas, ideas, preocupaciones. No filtres ni organices todavía.';

  @override
  String get captureHomeScreenTitle => 'Captura desde la pantalla de inicio';

  @override
  String get captureAndroidWidgetHelp =>
      'Añade el widget de la bandeja para capturar una idea y volver a la pantalla de inicio. Para ver también los títulos, elige Lista de la bandeja en la galería de widgets.';

  @override
  String get captureWidgetManual =>
      'Mantén pulsada la pantalla de inicio y elige Widgets → Trayzero → Bandeja de Trayzero.';

  @override
  String get captureAddWidget => 'Añadir widget de bandeja';

  @override
  String get captureIosWidgetHelp =>
      'Mantén pulsada la pantalla de inicio, toca Editar → Añadir widget, busca Trayzero y elige el widget de la bandeja. Para ver también los títulos, elige Lista de la bandeja en la galería de widgets.';

  @override
  String get capturePinShortcutHelp =>
      'Para acceder con un toque, crea un atajo con la acción «Añadir a la bandeja» de Trayzero. En Texto, elige «Preguntar cada vez» y, en el menú del atajo, «Añadir a pantalla de inicio».';

  @override
  String get captureShortcutsHelp =>
      'Busca Trayzero en Atajos y ejecuta «Añadir a la bandeja» para capturar texto sin abrir Trayzero.';

  @override
  String get captureOpenShortcuts => 'Abrir Atajos';

  @override
  String get gtdStage2Body =>
      'Toma un elemento a la vez y decide qué es. Sigue este flujo de decisión:';

  @override
  String get gtdStage3Body =>
      'El resultado va a la lista correcta. Nada se queda en tu cabeza.';

  @override
  String get gtdStage3Footnote =>
      'Espera / Calendario / Algún día / Referencia están en Revisar.';

  @override
  String get gtdStage4Body =>
      'Revisa tus listas regularmente —sobre todo en la Revisión Semanal.';

  @override
  String get gtdStage5Body =>
      'Simplemente hazlo —elige tareas por contexto, tiempo y energía.';

  @override
  String get decisionNotActionableQ => '¿No requiere acción?';

  @override
  String get decisionNotActionableA =>
      'Eliminar, Algún día/Tal vez o Referencia';

  @override
  String get decisionTwoMinQ => '¿Lleva menos de 2 minutos?';

  @override
  String get decisionTwoMinA => 'Hazlo ya mismo';

  @override
  String get decisionDelegateQ => '¿Debe hacerlo otro?';

  @override
  String get decisionDelegateA => 'Delegar → En espera';

  @override
  String get decisionMultiStepQ => '¿Requiere más de un paso?';

  @override
  String get decisionMultiStepA => 'Crea un Proyecto';

  @override
  String get decisionOtherwiseQ => 'De lo contrario';

  @override
  String get decisionOtherwiseA => 'Define la siguiente acción';

  @override
  String get supportTitle => 'Apoya a Trayzero';

  @override
  String get supportIntro =>
      'Trayzero es gratis, con todas las funciones desbloqueadas. Si te resulta útil, puedes contribuir: así la app sigue siendo independiente y sin anuncios.';

  @override
  String get supportUnavailable =>
      'Las opciones de apoyo no están disponibles en este momento.';

  @override
  String get supportTipHeader => 'Deja una propina';

  @override
  String get supportTipSmall => 'Propina pequeña';

  @override
  String get supportTipLarge => 'Propina grande';

  @override
  String get supportSupporterYearly => 'Colaborador — anual';

  @override
  String supportSupporterYearlySubtitle(String price) {
    return '$price / año · mejor precio · apoya el desarrollo';
  }

  @override
  String get supportSupporterMonthly => 'Colaborador — mensual';

  @override
  String supportSupporterMonthlySubtitle(String price) {
    return '$price / mes · cancela cuando quieras';
  }

  @override
  String supportOpeningStore(String store) {
    return 'Abriendo $store…';
  }

  @override
  String get supportRestoring => 'Restaurando compras…';

  @override
  String get supportRestore => 'Restaurar compras';

  @override
  String get supportRestoreSubtitle =>
      '¿Ya eres colaborador? Restáuralas en este dispositivo.';

  @override
  String get supportAutoRenewNote =>
      'Las suscripciones se renuevan automáticamente hasta que las canceles en Ajustes.';

  @override
  String get legalPrivacyPolicy => 'Política de privacidad';

  @override
  String get legalTermsOfUse => 'Términos de uso';

  @override
  String get supportThanksTip => '¡Muchas gracias! 💙';

  @override
  String get supportThanksSupporter => 'Ya eres colaborador, ¡gracias! 💙';

  @override
  String get supportRestored => 'Compras restauradas. ¡Bienvenido de nuevo! 💙';

  @override
  String get supportRestoreNone => 'No se encontraron compras anteriores.';

  @override
  String get supportBadgeYearly => 'Colaborador · anual';

  @override
  String get supportBadgeMonthly => 'Colaborador · mensual';

  @override
  String get supportBadgeGeneric => 'Colaborador';

  @override
  String get supportBadgeSubtitle =>
      'Gracias por mantener a Trayzero independiente.';

  @override
  String get calendarLookupFailed =>
      'No se pudieron cargar los calendarios. Comprueba la sincronización de tu cuenta en la app Calendario y vuelve a intentarlo.';

  @override
  String get calendarPermissionHelp =>
      'Si no aparece la solicitud de permiso, permite el acceso al calendario en los ajustes de la app y vuelve aquí.';

  @override
  String get calendarOpenSettings => 'Abrir ajustes de la app';

  @override
  String get calendarSettingsFailed =>
      'Abre los ajustes del dispositivo y permite a Trayzero acceder al calendario.';

  @override
  String get calendarSelectionUnavailable =>
      'El calendario seleccionado ya no está disponible. Elige otro calendario.';

  @override
  String get dockIconAmber => 'Ámbar';

  @override
  String get dockIconSystem => 'Sistema';

  @override
  String get dockIcon => 'Icono del Dock';

  @override
  String get dockIconDescription =>
      'Elige el icono de Trayzero en el Dock mientras la app está abierta. Se conserva en este Mac tras las actualizaciones.';

  @override
  String get finderIcon => 'Usar este icono en Finder y en las búsquedas';

  @override
  String get finderIconInstructions =>
      'Copia el icono y abre Finder. Con Trayzero seleccionado, pulsa ⌘I, haz clic en el icono pequeño de arriba a la izquierda y pulsa ⌘V. Puede que debas repetirlo tras una actualización.';

  @override
  String get finderIconCopyFailed =>
      'No se pudo copiar el icono. Inténtalo de nuevo.';

  @override
  String get copyIconAndOpenFinder => 'Copiar icono y abrir Finder';

  @override
  String get appIcon => 'Icono de la app';

  @override
  String get appIconAndroidDescription =>
      'Elige un icono de inicio independiente del color de la app. El lanzador puede tardar un momento en actualizarlo o aplicar su propio tinte.';

  @override
  String get appIconDescription =>
      'Elige un icono independiente del color de la app. El dispositivo puede aplicar su propio tinte. iOS muestra un aviso al cambiar el icono.';

  @override
  String get appIconChangeFailed =>
      'No se pudo cambiar el icono. Inténtalo de nuevo con Trayzero abierto.';

  @override
  String get textSizeLabel => 'Tamaño del texto';

  @override
  String textSizeDescription(String bigger, String smaller) {
    return 'Agranda o reduce el texto y los iconos en este ordenador. También puedes pulsar $bigger y $smaller.';
  }

  @override
  String get textSizeBigger => 'Texto más grande';

  @override
  String get textSizeSmaller => 'Texto más pequeño';

  @override
  String get textSizeDefault => 'Tamaño de texto predeterminado';

  @override
  String get textSizeReset => 'Restablecer';

  @override
  String get textSizeSearchTerms =>
      'zoom, ampliar, reducir, tamaño de letra, fuente';

  @override
  String get appColor => 'Color de la app';

  @override
  String get appColorDescription =>
      'Funciona en modo claro y oscuro. Los colores de las listas GTD conservan su significado.';

  @override
  String get paletteAmber => 'Ámbar Trayzero — Predeterminado';

  @override
  String get paletteBlue => 'Azul';

  @override
  String get paletteCyan => 'Cian';

  @override
  String get paletteTeal => 'Verde azulado';

  @override
  String get paletteGreen => 'Verde';

  @override
  String get paletteViolet => 'Violeta';

  @override
  String get paletteRose => 'Rosa';

  @override
  String get appIconNotificationNote =>
      'Los avisos de Android usan el color del icono de la app seleccionado al programar recordatorios. Las notificaciones existentes se actualizan al reprogramarse. Algunos dispositivos pueden mostrar el icono original de la app.';

  @override
  String get appearanceSaveFailed =>
      'No se pudo guardar la apariencia. Se ha restaurado el ajuste anterior.';

  @override
  String mirrorOutPendingCleanup(int count) {
    return 'Quedan $count eventos de calendario por eliminar. Sincroniza de nuevo.';
  }

  @override
  String get weeklyReviewResume => 'Continuar revisión semanal';

  @override
  String get weeklyReviewStartOver => 'Empezar de nuevo';

  @override
  String get weeklyReviewStartOverTitle =>
      '¿Empezar de nuevo la revisión semanal?';

  @override
  String get weeklyReviewStartOverBody =>
      'Se borrará tu progreso en esta revisión y empezarás de nuevo desde el primer paso. Los cambios que ya hiciste en elementos y proyectos se conservan.';

  @override
  String get weeklyReviewProgressSaved => 'Tu progreso se guarda al salir.';

  @override
  String get weeklyReviewSaveError =>
      'No se pudo guardar tu progreso. Inténtalo de nuevo.';

  @override
  String get weeklyReviewActionError =>
      'No se pudo guardar este cambio. Inténtalo de nuevo.';

  @override
  String get weeklyReviewListEmpty => 'No hay nada que revisar aquí.';

  @override
  String get weeklyReviewProjectAwaiting =>
      'El trabajo pendiente o programado hace avanzar este proyecto.';

  @override
  String get weeklyReviewProjectMoving => 'Próxima acción definida';

  @override
  String get weeklyReviewOpenProject => 'Abrir proyecto';

  @override
  String get processTwoMinNo => 'No — seguir aclarando';

  @override
  String get twoMinRule =>
      'La regla de los dos minutos: si tardas menos en hacerlo que en registrarlo, hazlo ahora.';

  @override
  String get delegateYes => 'Sí — delegar y esperar su respuesta';

  @override
  String get delegateNo => 'No — me corresponde a mí';

  @override
  String get singleStepQuestion => '¿Es una sola acción concreta?';

  @override
  String get singleStepYes => 'Sí — una única siguiente acción';

  @override
  String get singleStepProject => 'No — es un proyecto';

  @override
  String get processCreateAndSetUpProject => 'Crear y configurar el proyecto';

  @override
  String get processCreateProjectAndContinue => 'Crear y continuar';

  @override
  String get processBackToInbox => 'Volver a procesar la bandeja de entrada';

  @override
  String get projectOriginalCapture => 'Captura original';

  @override
  String get projectRule =>
      'Un proyecto es un resultado que requiere más de una acción y puede completarse en un año.';

  @override
  String get deferQuestion => '¿Cuándo puedes hacerlo?';

  @override
  String get deferAsap => 'Disponible ahora';

  @override
  String get deferCalendar => 'En un día u hora concretos';

  @override
  String get deferChooseDate => 'Posponer hasta una fecha';

  @override
  String get processDetailsTitle => 'Añadir detalles';

  @override
  String get processFileNextAction => 'Guardar como siguiente acción';

  @override
  String get processFileCalendar => 'Guardar en el calendario';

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
    return 'Pospuesto hasta $date';
  }

  @override
  String get recurrenceDaily => 'Diariamente';

  @override
  String get recurrenceWeekly => 'Semanalmente';

  @override
  String get recurrenceMonthly => 'Mensualmente';

  @override
  String get recurrenceYearly => 'Anualmente';

  @override
  String get createProject => 'Crear';

  @override
  String get projectPickerTitle => 'Mover a un proyecto';

  @override
  String get projectMoved => 'Movido a un proyecto.';

  @override
  String get projectDetached => 'Retirado del proyecto.';

  @override
  String get noProject => 'Sin proyecto';

  @override
  String repeatNumberRangeError(int minimum) {
    return 'Introduce un número del $minimum al 999.';
  }

  @override
  String get decreaseRepeatInterval => 'Reducir el intervalo de repetición';

  @override
  String get increaseRepeatInterval => 'Aumentar el intervalo de repetición';

  @override
  String get decreaseRepeatCount => 'Reducir el número de repeticiones';

  @override
  String get increaseRepeatCount => 'Aumentar el número de repeticiones';

  @override
  String get repeatOn => 'Repetir los';

  @override
  String get repeatMonthlyOn => 'El';

  @override
  String get repeatDayOfMonth => 'Día del mes';

  @override
  String repeatOnDayNumber(int day) {
    return 'El día $day';
  }

  @override
  String get repeatLastDay => 'Último día';

  @override
  String repeatDatesPreview(String dates) {
    return 'Fechas: $dates';
  }

  @override
  String get repeatDayOfWeek => 'Día de la semana';

  @override
  String get repeatFirst => 'Primer';

  @override
  String get repeatSecond => 'Segundo';

  @override
  String get repeatThird => 'Tercer';

  @override
  String get repeatFourth => 'Cuarto';

  @override
  String get repeatFifth => 'Quinto';

  @override
  String get repeatLast => 'Último';

  @override
  String get repeatEnds => 'Finaliza';

  @override
  String get repeatNever => 'Nunca';

  @override
  String get repeatOnDate => 'En una fecha';

  @override
  String get repeatAfterCount => 'Tras un número de veces';

  @override
  String get weekdayListSeparator => ', ';

  @override
  String get dueToday => 'Vence hoy';

  @override
  String get reschedule => 'Reprogramar';

  @override
  String get complete => 'Completar';

  @override
  String get drop => 'Descartar';

  @override
  String get trash => 'Papelera';

  @override
  String itemEnergyLabel(String energy) {
    return 'Energía: $energy';
  }

  @override
  String waitingOnPerson(String person) {
    return 'Esperando a $person';
  }

  @override
  String dueOverdueDays(int days) {
    return 'Vencido · $days d';
  }

  @override
  String dueTodayAt(String time) {
    return 'Vence hoy, $time';
  }

  @override
  String get itemRowToday => 'Hoy';

  @override
  String get itemRowTomorrow => 'Mañana';

  @override
  String itemRowDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String itemRowAllDay(String day) {
    return '$day, todo el día';
  }

  @override
  String get itemRowOpenProject => 'Abrir proyecto';

  @override
  String selectItem(String title) {
    return 'Seleccionar $title';
  }

  @override
  String markItemDone(String title) {
    return 'Marcar $title como completado';
  }

  @override
  String repeatLastOnDate(String date) {
    return 'Última vez el $date';
  }

  @override
  String repeatAfterOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Después de $count repeticiones',
      one: 'Después de $count repetición',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUntilSummary(String pattern, String date) {
    return '$pattern · hasta el $date';
  }

  @override
  String recurrenceCountSummary(String pattern, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$pattern · $count repeticiones',
      one: '$pattern · $count repetición',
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
      'first': 'primer',
      'second': 'segundo',
      'third': 'tercer',
      'fourth': 'cuarto',
      'fifth': 'quinto',
      'other': 'último',
    });
    return '$cadence, el $_temp0 $weekday';
  }

  @override
  String recurrenceOnLastDay(String cadence) {
    return '$cadence, el último día';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count días',
      one: 'Cada día',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count semanas',
      one: 'Cada semana',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count meses',
      one: 'Cada mes',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count años',
      one: 'Cada año',
    );
    return '$_temp0';
  }

  @override
  String get captureAddContinue => 'Añadir y seguir';

  @override
  String captureAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos añadidos a la bandeja',
      one: '$count elemento añadido a la bandeja',
    );
    return '$_temp0';
  }

  @override
  String get folderBackupChoose => 'Elegir carpeta de copias';

  @override
  String get folderBackupSaving => 'Guardando copia…';

  @override
  String get folderBackupOff => 'Las copias automáticas están desactivadas.';

  @override
  String get folderBackupNever => 'Aún no se ha guardado ninguna copia.';

  @override
  String folderBackupLastSuccess(String date) {
    return 'Última copia: $date';
  }

  @override
  String get folderBackupFailed =>
      'No se pudo guardar la copia. Comprueba el acceso a la carpeta y el espacio libre e inténtalo de nuevo.';

  @override
  String get folderBackupHistoryWarning =>
      'Copia guardada, pero no se pudieron eliminar las copias antiguas.';

  @override
  String get folderBackupNow => 'Guardar copia ahora';

  @override
  String get doViewToday => 'Hoy';

  @override
  String get doViewNextActions => 'Próximas acciones';

  @override
  String get todayPlanCardTitle => 'Planifica tu día';

  @override
  String get todayPlanCardBody =>
      'Elige en qué te centrarás hoy. Lleva unos dos minutos.';

  @override
  String get todayPlanAction => 'Planificar hoy';

  @override
  String todayCarryOverLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos de antes necesitan una decisión',
      one: '$count elemento de antes necesita una decisión',
    );
    return '$_temp0';
  }

  @override
  String get todayFocusHeader => 'Enfoque';

  @override
  String todayDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hechos hoy',
      one: '$count hecho hoy',
    );
    return '$_temp0';
  }

  @override
  String todayEstimateTotal(String duration) {
    return 'Estimación: aprox. $duration';
  }

  @override
  String todayWithoutEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin estimación',
      one: '$count sin estimación',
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
  String get todayEmptyTitle => 'Aún no hay nada destacado';

  @override
  String get todayEmptyMessage =>
      'Marca con una estrella las próximas acciones para comprometerte con ellas hoy, o planifica tu día.';

  @override
  String get focusAddTooltip => 'Añadir a Hoy';

  @override
  String get focusRemoveTooltip => 'Quitar de Hoy';

  @override
  String focusAddItem(String title) {
    return 'Añadir $title a Hoy';
  }

  @override
  String focusRemoveItem(String title) {
    return 'Quitar $title de Hoy';
  }

  @override
  String get focusError => 'No se pudo actualizar Hoy. Inténtalo de nuevo.';

  @override
  String get planTodayIntro =>
      'Marca con una estrella aquello con lo que te comprometes hoy. Que sea breve: todo lo demás sigue en tus listas.';

  @override
  String get planSectionCarryOver => 'De antes';

  @override
  String get planCarryOverHint =>
      'Los elementos que no conserves vuelven a sus listas cuando empieces tu día.';

  @override
  String get planKeepAll => 'Conservar todos';

  @override
  String get planSectionCalendar => 'Calendario';

  @override
  String get planOnToday => 'En Hoy';

  @override
  String get planSectionWaiting => 'Seguimientos pendientes';

  @override
  String get planSectionAvailable => 'Disponibles desde hoy';

  @override
  String get planEmpty =>
      'Aún no hay nada que planificar. Procesa tu bandeja de entrada para crear próximas acciones.';

  @override
  String planFocusedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count destacados para hoy',
      one: '$count destacado para hoy',
      zero: 'Aún no hay nada destacado',
    );
    return '$_temp0';
  }

  @override
  String get planStartDay => 'Empezar mi día';

  @override
  String get planDoneSnackbar => 'El día está planificado';

  @override
  String planClearedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Día planificado · $count elementos volvieron a sus listas',
      one: 'Día planificado · $count elemento volvió a su lista',
    );
    return '$_temp0';
  }

  @override
  String get planSaveError => 'No se pudo guardar tu plan. Inténtalo de nuevo.';

  @override
  String get captureTipDates =>
      'Consejo: añade @contexto, #proyecto, +etiqueta o una fecha como «mañana» o «para el viernes».';

  @override
  String get captureTipSigils =>
      'Consejo: añade @contexto, #proyecto o +etiqueta.';

  @override
  String startsOnDate(String date) {
    return 'Empieza $date';
  }

  @override
  String dueOnDate(String date) {
    return 'Vence $date';
  }

  @override
  String captureChipProject(String name) {
    return 'Proyecto: $name';
  }

  @override
  String get captureKeepAsText => 'Mantener como texto';

  @override
  String get captureRecognized => 'Detalles reconocidos';

  @override
  String deferUseStartDate(String date) {
    return 'Empezar el $date';
  }

  @override
  String weeklyReviewProjectInactive(int days) {
    return 'Sin actividad en $days+ días';
  }

  @override
  String get weeklyReviewMarkReviewed => 'Marcar como revisado';

  @override
  String get weeklyReviewReviewed => 'Revisado';

  @override
  String weeklyReviewLastReviewed(String date) {
    return 'Revisado por última vez el $date';
  }

  @override
  String get weeklyReviewNeverReviewed => 'Aún sin revisar';

  @override
  String get weeklyReviewLastFinishedToday => 'Completada por última vez hoy';

  @override
  String get weeklyReviewLastFinishedYesterday =>
      'Completada por última vez ayer';

  @override
  String weeklyReviewLastFinishedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '$days día',
    );
    return 'Completada por última vez hace $_temp0';
  }

  @override
  String weeklyReviewReviewedProgress(int done, int total) {
    return 'Revisados $done de $total';
  }

  @override
  String get importFromApp => 'Importar de otra app';

  @override
  String get importSourcePlainText => 'Texto sin formato / TaskPaper';

  @override
  String get importHintTodoist =>
      'Menú del proyecto › Exportar como plantilla › CSV, o un ZIP de copia desde Ajustes › Copias de seguridad.';

  @override
  String get importHintTickTick =>
      'En el sitio web de TickTick: Ajustes › Cuenta › Copia de seguridad e importación › Generar copia (CSV).';

  @override
  String get importHintNirvana =>
      'En la app web de Nirvana, exporta tus datos como CSV o JSON.';

  @override
  String get importHintOmniFocus =>
      'Selecciona proyectos y luego Edición › Copiar como TaskPaper. Pégalo aquí o guárdalo como archivo.';

  @override
  String get importHintPlainText =>
      'Things: copia las tareas y pégalas aquí, una por línea. Solo texto básico; no se admiten exportaciones de la base de datos de Things.';

  @override
  String get importChooseFile => 'Elegir archivo';

  @override
  String get importPasteText => 'Pegar texto';

  @override
  String get importPasteTitle => 'Pegar tareas';

  @override
  String get importPasteHint =>
      'Una tarea por línea. Sangra tareas bajo una línea que termine en «:» para crear un proyecto.';

  @override
  String get importPasteContinue => 'Vista previa';

  @override
  String get importPreviewNothingYet => 'Todavía no se ha añadido nada.';

  @override
  String get importPreviewProjects => 'Proyectos';

  @override
  String get importProjectNew => 'Nuevo';

  @override
  String get importProjectExisting => 'Se añade al existente';

  @override
  String importProjectActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones',
      one: '$count acción',
    );
    return '$_temp0';
  }

  @override
  String importContextsNew(String names) {
    return 'Nuevos: $names';
  }

  @override
  String importContextsExisting(String names) {
    return 'Ya los tienes: $names';
  }

  @override
  String get importGoodToKnow => 'Conviene saber';

  @override
  String importWarnCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas completadas o descartadas omitidas',
      one: '$count tarea completada o descartada omitida',
    );
    return '$_temp0';
  }

  @override
  String importWarnCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones con fecha límite van al Calendario',
      one: '$count acción con fecha límite va al Calendario',
    );
    return '$_temp0';
  }

  @override
  String importWarnDates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fechas ilegibles se guardan en las notas',
      one: '$count fecha ilegible se guarda en las notas',
    );
    return '$_temp0';
  }

  @override
  String importWarnRepeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reglas de repetición se guardan en las notas',
      one: '$count regla de repetición se guarda en las notas',
    );
    return '$_temp0';
  }

  @override
  String importWarnSubtasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subtareas pasan a ser acciones aparte',
      one: '$count subtarea pasa a ser una acción aparte',
    );
    return '$_temp0';
  }

  @override
  String importWarnSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas anotan su sección en las notas',
      one: '$count tarea anota su sección en las notas',
    );
    return '$_temp0';
  }

  @override
  String importWarnNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tareas tenían prioridad, marca o responsable que no se importa',
      one:
          '$count tarea tenía prioridad, marca o responsable que no se importa',
    );
    return '$_temp0';
  }

  @override
  String importWarnUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas sin título omitidas',
      one: '$count fila sin título omitida',
    );
    return '$_temp0';
  }

  @override
  String importWarnSectionFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'En $count proyectos que mezclaban secciones secuenciales y paralelas, ahora todas las secciones van en orden',
      one:
          'En $count proyecto que mezclaba secciones secuenciales y paralelas, ahora todas las secciones van en orden',
    );
    return '$_temp0';
  }

  @override
  String importDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas añadidas',
      one: '$count tarea añadida',
    );
    return '$_temp0';
  }

  @override
  String get importLastImport => 'Última importación';

  @override
  String get importUndoConfirmTitle => '¿Deshacer esta importación?';

  @override
  String get importUndoHint =>
      'Al deshacer la importación, se eliminan las tareas que siguen igual. Se conservan las que hayas modificado.';

  @override
  String importUndoKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se han conservado $count tareas que modificaste.',
      one: 'Se ha conservado $count tarea que modificaste.',
    );
    return '$_temp0';
  }

  @override
  String get importDoneBody =>
      '¿Has cambiado de idea? Deshacer elimina exactamente lo que añadió esta importación y nada más.';

  @override
  String get importPrioritiesTurnedOn =>
      'Las prioridades de acciones están activadas para que se vean las importadas. Puedes desactivarlas en Más › Flujo de trabajo.';

  @override
  String get importUndo => 'Deshacer importación';

  @override
  String get importFinish => 'Listo';

  @override
  String get importUndoneTitle => 'Importación deshecha';

  @override
  String get importUndoneBody =>
      'Se ha eliminado todo lo que añadió esta importación.';

  @override
  String get importRemindersBlockedBody =>
      'Activa las notificaciones para recibir recordatorios de las tareas importadas.';

  @override
  String get importRemindersFailed =>
      'Algunos recordatorios aún no se pudieron programar. Se configurarán la próxima vez que abras la app.';

  @override
  String importErrorUnrecognized(String source) {
    return 'Esto no parece una exportación de $source. Revisa los pasos e inténtalo de nuevo.';
  }

  @override
  String get importErrorNoTasks => 'No hay tareas abiertas para importar.';

  @override
  String get importErrorUnreadable =>
      'No se puede leer este archivo. Elige una exportación de texto, CSV o ZIP.';

  @override
  String get importErrorInvalidJson =>
      'Este archivo de Mindwtr está dañado o incompleto. Vuelve a exportar la copia de seguridad e inténtalo de nuevo.';

  @override
  String get importErrorEncrypted =>
      'Este archivo de Mindwtr está cifrado, así que Trayzero no puede leerlo. En Mindwtr, elige Ajustes → Datos → Exportar copia de seguridad (JSON) en lugar del archivo de sincronización.';

  @override
  String get importErrorWrite => 'La importación falló. No se añadió nada.';

  @override
  String get importErrorUndo =>
      'No se pudo deshacer la importación. Inténtalo de nuevo.';

  @override
  String get tagsAndPeopleLabel => 'Etiquetas y personas';

  @override
  String get tagsEmptyMessage =>
      'Las etiquetas marcan elementos en todas las listas. Marca una etiqueta como persona para llevar una agenda de temas que hablar con ella. Consejo: escribe +etiqueta al capturar.';

  @override
  String get newTag => 'Nueva etiqueta';

  @override
  String get editTag => 'Editar etiqueta';

  @override
  String get tagPersonSwitch => 'Persona';

  @override
  String get tagPersonSwitchHint => 'Lleva una agenda de temas que hablar';

  @override
  String tagOpenItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos abiertos',
      one: '$count elemento abierto',
      zero: 'Ningún elemento abierto',
    );
    return '$_temp0';
  }

  @override
  String deleteTagConfirmTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String deleteTagConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count elementos abiertos la usan. Se conservan; solo se quita la etiqueta.',
      one:
          '$count elemento abierto la usa. Se conserva; solo se quita la etiqueta.',
      zero: 'Ningún elemento abierto la usa.',
    );
    return '$_temp0';
  }

  @override
  String get tagMergeTitle => '¿Combinar etiquetas?';

  @override
  String tagMergeBody(String source, String target) {
    return '«$target» ya existe. ¿Combinar «$source» con ella?';
  }

  @override
  String get tagMergeAction => 'Combinar';

  @override
  String get addTag => 'Añadir etiqueta';

  @override
  String get tagPickerHint => 'Busca o crea una etiqueta';

  @override
  String tagCreate(String name) {
    return 'Crear «$name»';
  }

  @override
  String tagCreatePerson(String name) {
    return 'Crear persona «$name»';
  }

  @override
  String get tagsSection => 'Etiquetas';

  @override
  String tagChipSemantics(String name) {
    return 'Etiqueta: $name';
  }

  @override
  String personChipSemantics(String name) {
    return 'Persona: $name';
  }

  @override
  String removeTagTooltip(String name) {
    return 'Quitar $name';
  }

  @override
  String moreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiquetas más',
      one: '$count etiqueta más',
    );
    return '$_temp0';
  }

  @override
  String get filterTag => 'Etiqueta';

  @override
  String get filterAnyTag => 'Cualquier etiqueta';

  @override
  String get agendasTitle => 'Agendas';

  @override
  String agendasPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String agendaAddHint(String name) {
    return 'Añade algo que hablar con $name';
  }

  @override
  String get agendaAddTooltip => 'Añadir a la agenda';

  @override
  String agendaEmpty(String name) {
    return 'Aún no hay nada que hablar con $name.';
  }

  @override
  String get agendaNotFound => 'Esta persona ya no existe.';

  @override
  String captureChipNewTag(String name) {
    return 'Nueva etiqueta: $name';
  }

  @override
  String get importHintGoogleTasks =>
      'Google Takeout › selecciona Tasks › exporta JSON. Descomprime la descarga y elige Tasks.json. Las listas quedan en las notas; las tareas completadas van a Hecho.';

  @override
  String get importDuplicateWarning =>
      'Esta misma entrada ya se importó en este dispositivo. Importarla de nuevo duplicará las tareas. Cancela si no quieres otra copia.';

  @override
  String get importHintThings =>
      'Elige main.sqlite o un ZIP de la carpeta de la base exportada de Things 3. iPhone/iPad: Ajustes › General › Diagnóstico › Introducir código › 491348 › Enviar base de datos. Guarda en Archivos, descomprime .aar y comprime la carpeta como ZIP. Mac: cierra Things antes de copiar. Reconfigura repeticiones y recordatorios.';

  @override
  String importWarnDetailsInNotes(int count) {
    return '$count tareas conservan detalles adicionales en las notas';
  }

  @override
  String get importWarnThingsRecurrence =>
      'No se importan las repeticiones de Things. Se omiten las plantillas; configura de nuevo las repeticiones de las tareas importadas.';

  @override
  String importWarnSourceReminders(int count) {
    return 'No se importan $count ajustes de recordatorios de origen';
  }

  @override
  String get importAppleHint =>
      'Elige listas de recordatorios de este dispositivo. Solo se importan los pendientes.';

  @override
  String get importAppleChooseLists => 'Elegir listas';

  @override
  String get importAppleReloadLists => 'Recargar listas';

  @override
  String get importAppleNoLists =>
      'No hay listas de recordatorios disponibles en este dispositivo.';

  @override
  String get importAppleDenied =>
      'El acceso a Recordatorios está desactivado. Permite el acceso a Trayzero en Ajustes de iOS y vuelve a intentarlo.';

  @override
  String get importAppleUnavailable =>
      'No se pudo leer Recordatorios de Apple. Vuelve a intentarlo.';

  @override
  String get importAppleListsChanged =>
      'Una lista seleccionada ya no está disponible. Recarga las listas y vuelve a seleccionar.';

  @override
  String get importAppleLimits =>
      'Tus recordatorios de Apple no cambian. No se copian las etiquetas de Apple, indicadores, archivos adjuntos, estructura de subtareas, prioridades ni avisos originales. Volver a importar puede duplicar tareas.';

  @override
  String get importHintMicrosoftTodo =>
      'Inicia sesión para copiar listas y tareas pendientes. Revisa antes de importar; repetir la importación puede crear duplicados.';

  @override
  String get importMicrosoftUnavailable =>
      'La importación de Microsoft To Do no está disponible en esta versión.';

  @override
  String get importMicrosoftSignInError =>
      'El inicio de sesión en Microsoft falló o caducó. Vuelve a iniciar sesión.';

  @override
  String get importMicrosoftPermissionError =>
      'Microsoft no permitió acceder a tus tareas. Revisa los permisos o contacta con tu organización.';

  @override
  String get importMicrosoftNetworkError =>
      'No se pudieron leer todas las tareas de Microsoft. No se importó nada. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String importWarnSourceDetails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tareas tienen archivos adjuntos, ajustes de recordatorio o estados que no se importan',
      one:
          '$count tarea tiene archivos adjuntos, ajustes de recordatorio o un estado que no se importan',
    );
    return '$_temp0';
  }

  @override
  String get moreGroupOrganize => 'Organizar';

  @override
  String get moreGroupPreferences => 'Preferencias';

  @override
  String get skipDelegationTitle => 'Omitir la delegación al aclarar';

  @override
  String get skipDelegationDescription =>
      'Pasa directamente a la pregunta sobre la acción única después del paso de los dos minutos.';

  @override
  String get todaySettingTitle => 'Hoy y planificación diaria';

  @override
  String get todaySettingDescription =>
      'Añade una vista Hoy en Hacer: marca con una estrella en qué te centrarás y planifica cada mañana. Opcional: GTD funciona sin ella.';

  @override
  String get moreGroupData => 'Datos';

  @override
  String get moreGroupWorkflow => 'Flujo de trabajo';

  @override
  String moreRemindersSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordatorios activados',
      one: '$count recordatorio activado',
      zero: 'Todos desactivados',
    );
    return '$_temp0';
  }

  @override
  String get moreOn => 'Sí';

  @override
  String get moreOff => 'No';

  @override
  String moreAppearanceSummary(String theme, String palette) {
    return '$theme · $palette';
  }

  @override
  String get moreRemindersBlockedTitle => 'Los recordatorios están bloqueados';

  @override
  String get moreRemindersBlockedBody =>
      'Las notificaciones están desactivadas, así que los recordatorios no pueden avisarte.';

  @override
  String get moreBackupFailedTitle => 'Falló la copia de seguridad';

  @override
  String get moreBackupFailedBody =>
      'La copia automática no se pudo guardar. Revisa la carpeta y el espacio libre.';

  @override
  String get moreFix => 'Arreglar';

  @override
  String get moreBackupRestore => 'Copia y restauración';

  @override
  String get moreBackupSubtitleOff => 'La copia automática está desactivada';

  @override
  String get moreBackupSubtitleFailed => 'Falló la copia de seguridad';

  @override
  String get moreImportSources => 'Todoist, TickTick, OmniFocus y más';

  @override
  String get moreSupportTrailing => 'Opcional';

  @override
  String get moreSupportTrailingSupporter => 'Colaborador';

  @override
  String get moreAboutPrivacy => 'Acerca de y privacidad';

  @override
  String get moreHowGtdWorks => 'Cómo funciona GTD';

  @override
  String get moreNudgesGroup => 'Avisos';

  @override
  String get moreTimingGroup => 'Horarios';

  @override
  String get moreLeadOff => 'Desactivado';

  @override
  String get moreLead10 => '10 minutos antes';

  @override
  String get moreLead30 => '30 minutos antes';

  @override
  String get moreLead60 => '1 hora antes';

  @override
  String get moreLead1440 => '1 día antes';

  @override
  String moreLeadOther(int minutes) {
    return '$minutes minutos antes';
  }

  @override
  String moreRestoredEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'restauraron $count entradas',
      one: 'restauró $count entrada',
    );
    return 'Se $_temp0.';
  }

  @override
  String get moreBackupEmpty => 'Esta copia no tiene entradas que restaurar.';

  @override
  String get moreCouldntOpenLink => 'No se pudo abrir el enlace';

  @override
  String moreVersionBuild(String version, String build) {
    return '$version (compilación $build)';
  }

  @override
  String get supportBestValue => 'Mejor valor';

  @override
  String get importListIntro =>
      'Elige dónde están ahora tus tareas. Verás una vista previa antes de añadir nada.';

  @override
  String get importGroupDirect => 'Conectar directamente';

  @override
  String get importGroupFile => 'Desde un archivo de exportación';

  @override
  String get importGroupOther => 'Cualquier otra cosa';

  @override
  String get importSubGoogleTasks => 'Takeout · ZIP, JSON';

  @override
  String get importSubTodoist => 'Plantilla CSV o ZIP de copia';

  @override
  String get importSubThings => 'ZIP de la base de datos o main.sqlite';

  @override
  String get importSubTickTick => 'CSV de copia de seguridad';

  @override
  String importMindwtrRepeatedRows(int count) {
    return 'Filas duplicadas omitidas en este archivo: $count.';
  }

  @override
  String importMindwtrAlreadyImported(int count) {
    return 'Ya importadas: $count. Se omitirán estas tareas.';
  }

  @override
  String importMindwtrTotal(int imported, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total tareas',
      one: '$total tarea',
    );
    return 'Se importarán $imported de $_temp0';
  }

  @override
  String importArchivedTask(String title) {
    return 'Se omitirá «$title» porque está archivada.';
  }

  @override
  String importArchivedTasks(int count) {
    return 'Se omitirán $count tareas archivadas';
  }

  @override
  String importCancelledTask(String title) {
    return 'Se omitirá «$title» porque está cancelada.';
  }

  @override
  String importCancelledTasks(int count) {
    return 'Se omitirán $count tareas canceladas';
  }

  @override
  String importOneTimeTask(String title) {
    return '«$title» se importará sin repetición.';
  }

  @override
  String importOneTimeTasks(int count) {
    return '$count tareas se importarán sin repetición';
  }

  @override
  String get importStepMindwtr =>
      'En Mindwtr, abre Ajustes → Datos → Exportar copia de seguridad (JSON). La exportación CSV también funciona.';

  @override
  String get importNoteMindwtr =>
      'El primer contexto se asigna a la tarea. Los demás se guardan como etiquetas.';

  @override
  String get importSubNirvana => 'Exportación CSV o JSON';

  @override
  String get importSubOmniFocus => 'Archivo TaskPaper o pegar';

  @override
  String get importSubPlainText => 'Pega una lista, una tarea por línea';

  @override
  String get importSubApple => 'Elige listas en este dispositivo';

  @override
  String get importSubMicrosoft => 'Listas y tareas abiertas';

  @override
  String get importChipOnDevice => 'En el dispositivo';

  @override
  String get importChipSignIn => 'Iniciar sesión';

  @override
  String get importBackupFooter => '¿Restauras una copia de Trayzero?';

  @override
  String get importBackupFooterLink => 'Copia y restauración';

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
      'Abre Google Takeout y selecciona solo Tasks.';

  @override
  String get importStepGoogleTasks2 =>
      'Expórtalo y descarga el ZIP cuando Google te envíe el correo.';

  @override
  String get importStepGoogleTasks3 =>
      'Elige el ZIP abajo. No hace falta descomprimirlo.';

  @override
  String get importOpenTakeout => 'Abrir Google Takeout';

  @override
  String importOpenLinkFailed(String host) {
    return 'No se pudo abrir la página. Ve a $host en tu navegador.';
  }

  @override
  String get importSubSplendo => 'A través de Google Tasks';

  @override
  String get importStepSplendo1 =>
      'En SplenDO, activa la sincronización con Google Tasks y espera a que termine.';

  @override
  String get importNoteSplendo =>
      'Es posible que las horas y las repeticiones no se transfieran. Revisa esas tareas después de importar. Las listas se guardan en las notas; las tareas completadas van a Hecho.';

  @override
  String get importNoteGoogleTasks =>
      'Las listas se guardan en las notas; las tareas completadas van a Hecho.';

  @override
  String get importStepTodoist1 =>
      'Abre el menú de un proyecto y elige Exportar como plantilla (CSV).';

  @override
  String get importStepTodoist2 =>
      'O guarda un ZIP de copia desde Ajustes › Copias de seguridad.';

  @override
  String get importStepTodoist3 => 'Elige el archivo abajo.';

  @override
  String get importStepTickTick1 =>
      'En el sitio web de TickTick, abre Ajustes › Cuenta.';

  @override
  String get importStepTickTick2 =>
      'Abre Copia e importación y pulsa Generar copia (CSV).';

  @override
  String get importStepTickTick3 => 'Elige el CSV abajo.';

  @override
  String get importStepNirvana1 =>
      'En la app web de Nirvana, exporta tus datos como CSV o JSON.';

  @override
  String get importStepNirvana2 => 'Elige el archivo abajo.';

  @override
  String get importStepOmniFocus1 => 'En OmniFocus, selecciona tus proyectos.';

  @override
  String get importStepOmniFocus2 => 'Elige Edición › Copiar como TaskPaper.';

  @override
  String get importStepOmniFocus3 =>
      'Pega el texto abajo, o guárdalo como archivo y elígelo.';

  @override
  String get importStepPlainText1 =>
      'Copia tus tareas desde cualquier app, una tarea por línea.';

  @override
  String get importStepPlainText2 => 'Pulsa Pegar texto abajo y pégalas.';

  @override
  String get importStepPlainText2Desktop =>
      'Haz clic en Pegar texto abajo y pégalas.';

  @override
  String get importNotePlainText =>
      'Solo importación de texto básico. No se admiten exportaciones de bases de datos de otras apps.';

  @override
  String get importStepApple1 => 'Pulsa Elegir listas abajo.';

  @override
  String get importStepApple2 =>
      'Permite el acceso a Recordatorios cuando se te pida.';

  @override
  String get importStepApple3 => 'Marca las listas que quieras importar.';

  @override
  String get importNoteApple =>
      'Solo se importan los recordatorios abiertos. Tus recordatorios de Apple no cambian.';

  @override
  String get importStepMicrosoft1 =>
      'Pulsa Conectar e inicia sesión en Microsoft.';

  @override
  String get importStepMicrosoft2 =>
      'Trayzero copia tus listas y tareas abiertas.';

  @override
  String get importStepMicrosoft3 =>
      'Revisa la vista previa antes de importar.';

  @override
  String get importNoteMicrosoft => 'Importar de nuevo puede crear duplicados.';

  @override
  String get importStepThingsIos1 =>
      'En Things, abre Ajustes › General › Diagnóstico › Introducir código e introduce:';

  @override
  String get importStepThingsIos2 =>
      'Pulsa Enviar base de datos de Things y guárdala en Archivos.';

  @override
  String get importStepThingsIos3 =>
      'En Archivos, descomprime el .aar y luego comprime la carpeta de la base de datos en ZIP.';

  @override
  String get importStepThingsIos4 => 'Elige ese ZIP abajo.';

  @override
  String get importStepThingsMac1 => 'Cierra Things en tu Mac.';

  @override
  String get importStepThingsMac2 =>
      'Copia Things Database.thingsdatabase de la carpeta de Things y comprime la copia en ZIP.';

  @override
  String get importStepThingsMac3 =>
      'Pasa el ZIP (o su main.sqlite) a este dispositivo y elígelo abajo.';

  @override
  String get importNoteThings =>
      'Las repeticiones y los recordatorios no se transfieren. Vuelve a crearlos tras importar.';

  @override
  String get importReviewTitle => 'Revisar importación';

  @override
  String importFromSource(String source) {
    return 'Desde $source';
  }

  @override
  String importTotalTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '$count tarea',
    );
    return '$_temp0';
  }

  @override
  String importActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count tareas',
      one: 'Importar $count tarea',
    );
    return '$_temp0';
  }

  @override
  String importNewExistingSummary(int newCount, int existingCount) {
    return '$newCount nuevos · $existingCount existentes';
  }

  @override
  String importShowAll(int count) {
    return 'Ver los $count';
  }

  @override
  String get importChooseTitle => 'Elige qué importar';

  @override
  String importChooseAllTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las $count tareas marcadas',
      one: '$count tarea marcada',
    );
    return '$_temp0';
  }

  @override
  String importChooseLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas omitidas',
      one: '$count tarea omitida',
    );
    return '$_temp0';
  }

  @override
  String get importSelectAll => 'Marcar todo';

  @override
  String get importClearAll => 'Desmarcar todo';

  @override
  String importGroupCount(int chosen, int total) {
    return '$chosen de $total';
  }

  @override
  String importActionCountOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Importar $count de $total tareas',
      one: 'Importar $count de $total tarea',
    );
    return '$_temp0';
  }

  @override
  String get importNothingChosen => 'Nada seleccionado';

  @override
  String get importContextsAndTags => 'Contextos y etiquetas';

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
  String get notificationStatusOnTitle => 'Recordatorios activados';

  @override
  String get notificationStatusOnBody =>
      'Los recordatorios te avisarán en este dispositivo.';

  @override
  String get notificationStatusOffTitle => 'Recordatorios desactivados';

  @override
  String get notificationStatusOffBody =>
      'Los recordatorios están programados, pero no te avisarán hasta que permitas las notificaciones.';

  @override
  String get notificationStatusBlockedTitle => 'Recordatorios bloqueados';

  @override
  String get notificationStatusBlockedBody =>
      'Las notificaciones de Trayzero están desactivadas en los ajustes del sistema. Los recordatorios no te avisarán hasta que las vuelvas a activar allí.';

  @override
  String get notificationActionEnable => 'Activar notificaciones';

  @override
  String get notificationActionTurnOn => 'Activar';

  @override
  String get notificationActionOpenSettings => 'Abrir Ajustes';

  @override
  String get notificationPrimerTitle => '¿Activar los recordatorios?';

  @override
  String get notificationPrimerBody =>
      'Trayzero te recuerda las fechas de vencimiento y tu revisión semanal mostrando una notificación en este dispositivo. No se envía nada a ningún servidor: los recordatorios se programan localmente.\n\nAhora tu dispositivo te pedirá permiso para mostrar notificaciones.';

  @override
  String get notificationPrimerNotNow => 'Ahora no';

  @override
  String get notificationPrimerContinue => 'Continuar';

  @override
  String get notificationPromptFailed =>
      'No se pudo abrir el aviso de notificaciones.';

  @override
  String get notificationAlreadyOn => 'Los recordatorios ya están activados.';

  @override
  String get notificationOpenedSettings =>
      'Se abrieron los ajustes del sistema: activa las notificaciones de Trayzero.';

  @override
  String get notificationStayOff =>
      'Los recordatorios siguen desactivados. Puedes activarlos cuando quieras en Más → Recordatorios.';

  @override
  String get notificationNowOn => 'Los recordatorios están activados.';

  @override
  String get notificationBlocked =>
      'Las notificaciones están bloqueadas para Trayzero.';

  @override
  String get exactAlarmSettingsFailed =>
      'No se pudieron abrir los ajustes de alarmas exactas.';

  @override
  String get exactAlarmAlreadyOn =>
      'La sincronización precisa de recordatorios ya está activada.';

  @override
  String get exactAlarmNowOn =>
      'La sincronización precisa de recordatorios está activada.';

  @override
  String get exactAlarmStaysOff =>
      'La sincronización precisa de recordatorios sigue desactivada. Los recordatorios cortos pueden retrasarse.';

  @override
  String get attachmentRemoved => 'Adjunto eliminado.';

  @override
  String get discardCaptureTitle => '¿Descartar esta captura?';

  @override
  String get discardCaptureBody => 'Se perderá lo que escribiste.';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get discard => 'Descartar';

  @override
  String get processFiledSnackbar => 'Archivado.';

  @override
  String get errorLoadTitle => 'No se pudo cargar';

  @override
  String get errorLoadBody => 'Tus datos están a salvo. Inténtalo de nuevo.';

  @override
  String sharedAddedToInbox(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos añadidos a la bandeja de entrada',
      one: '$count elemento añadido a la bandeja de entrada',
    );
    return '$_temp0';
  }

  @override
  String get filterByProject => 'Filtrar por proyecto';

  @override
  String get projectStatusActive => 'Activo';

  @override
  String get projectStatusOnHold => 'En pausa';

  @override
  String get projectStatusSomeday => 'Algún día';

  @override
  String get projectStatusDone => 'Hecho';

  @override
  String get projectStatusDropped => 'Descartado';

  @override
  String get projectChangeStatus => 'Cambiar estado';

  @override
  String get projectShare => 'Compartir una copia…';

  @override
  String get projectShareTitle => 'Compartir una copia';

  @override
  String projectShareActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones abiertas',
      one: '$count acción abierta',
    );
    return '$_temp0';
  }

  @override
  String projectShareSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secciones',
      one: '$count sección',
    );
    return '$_temp0';
  }

  @override
  String get projectShareIncludeNotes => 'Incluir notas';

  @override
  String get projectShareIncludeCompleted => 'Incluir completadas';

  @override
  String get projectShareCopyNote =>
      'Envía una copia. Los cambios posteriores no se sincronizan.';

  @override
  String get projectShareAction => 'Compartir';

  @override
  String get projectShareCopy => 'Copiar texto';

  @override
  String projectShareOpenLink(String link) {
    return 'Abrir en Trayzero: $link';
  }

  @override
  String get projectShareCopied => 'Copiado. Pégalo en cualquier mensaje.';

  @override
  String get projectShareFailed =>
      'No se pudo abrir el menú para compartir. Usa Copiar texto.';

  @override
  String get importSharedProjectNotice =>
      'Este texto compartido es un proyecto de Trayzero. Impórtalo como copia o guarda el texto como un elemento de la bandeja de entrada.';

  @override
  String get importSharedAddToInbox =>
      'Añadir como 1 elemento a la bandeja de entrada';

  @override
  String get projectInactiveBanner =>
      'Sus acciones no aparecen en Hacer hasta que el proyecto vuelva a estar activo.';

  @override
  String get projectMakeActive => 'Activar';

  @override
  String projectStatusChanged(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'active': 'El proyecto vuelve a estar activo',
      'onHold': 'Proyecto en pausa',
      'someday': 'Proyecto movido a Algún día',
      'done': 'Proyecto marcado como hecho',
      'dropped': 'Proyecto descartado',
      'other': 'Estado del proyecto cambiado',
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
      'Termina cada sección antes de empezar la siguiente. Las acciones sin sección son independientes.';

  @override
  String get projectAllAtOnce => 'Todas a la vez';

  @override
  String get projectOneAtATime => 'Una a la vez';

  @override
  String get projectModeParallel => 'En paralelo';

  @override
  String get projectModeSequential => 'Secuencial';

  @override
  String get projectSequentialHint =>
      'Solo el primer paso abierto aparece en Hacer. Arrastra para cambiar el orden.';

  @override
  String get projectStepNext => 'Siguiente';

  @override
  String get projectStepQueued => 'En cola';

  @override
  String get projectStepsSection => 'Pasos';

  @override
  String projectProgressDone(int done, int total) {
    return '$done de $total completadas';
  }

  @override
  String projectDueOn(String date) {
    return 'Vence $date';
  }

  @override
  String get projectStepWaiting => 'En espera';

  @override
  String get projectNextActionPrompt => '¿Cuál es el siguiente paso físico?';

  @override
  String get projectReferenceNote => 'Nota';

  @override
  String get projectAddSection => 'Añadir sección';

  @override
  String get projectSectionNewTitle => 'Nueva sección';

  @override
  String get projectSectionRename => 'Cambiar nombre';

  @override
  String get projectSectionRenameTitle => 'Cambiar nombre de sección';

  @override
  String get projectSectionNameHint => 'Nombre de la sección';

  @override
  String get projectSectionMoveUp => 'Subir';

  @override
  String get projectSectionMoveDown => 'Bajar';

  @override
  String get projectSectionDelete => 'Eliminar sección';

  @override
  String projectSectionDeleted(String name) {
    return 'Sección «$name» eliminada';
  }

  @override
  String projectSectionAddAction(String name) {
    return 'Añadir acción a «$name»';
  }

  @override
  String get projectSectionOptions => 'Opciones de sección';

  @override
  String get projectSequentialSectionsHint =>
      'Cada sección muestra su primer paso abierto en Hacer. Arrastra para cambiar el orden o la sección.';

  @override
  String get itemProjectSection => 'Sección';

  @override
  String get itemProjectSectionNone => 'Sin sección';

  @override
  String get projectAwaitingTooltip =>
      'En espera: avanza mediante elementos en espera o programados';

  @override
  String get projectStalledTooltip =>
      'Estancado: sin próxima acción, elemento en espera ni programado';

  @override
  String get projectStalledBanner =>
      'Estancado: no hay próxima acción, elemento en espera ni programado. Añade una próxima acción para ponerlo en marcha.';

  @override
  String get projectAwaitingBanner =>
      'Este proyecto avanza solo mediante elementos en espera o programados. Considera añadir una próxima acción de seguimiento para que no se estanque cuando se resuelvan.';

  @override
  String projectNextActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count próximas acciones',
      one: '$count próxima acción',
    );
    return '$_temp0';
  }

  @override
  String projectWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en espera',
      one: '$count en espera',
    );
    return '$_temp0';
  }

  @override
  String projectsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activos',
      one: '$count activo',
    );
    return '$_temp0';
  }

  @override
  String get projectsFilterLabel => 'Filtrar proyectos';

  @override
  String get projectsFilterAll => 'Todos';

  @override
  String get projectsFilterNoNextAction => 'Sin siguiente acción';

  @override
  String get projectsAllMovingTitle => 'Todos los proyectos activos avanzan';

  @override
  String get projectsAllMovingMessage =>
      'Cada uno tiene una siguiente acción o está esperando algo.';

  @override
  String get projectsShowAll => 'Mostrar todos los proyectos';

  @override
  String get projectRowNextActionHint => '¿Cuál es la siguiente acción?';

  @override
  String projectAddNextActionFor(String project) {
    return 'Añadir siguiente acción a «$project»';
  }

  @override
  String get projectEditorOr => 'O';

  @override
  String get projectPutOnHold => 'Poner en pausa';

  @override
  String get projectMarkDone => 'Marcar como hecho';

  @override
  String get projectNextActionSaveHint =>
      'Guardar e ir al siguiente proyecto sin siguiente acción';

  @override
  String projectWaitingOnItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esperando $count elementos',
      one: 'Esperando $count elemento',
    );
    return '$_temp0';
  }

  @override
  String get projectScheduledStep => 'Hay un paso programado en el calendario';

  @override
  String projectMoreSteps(int count) {
    return '$count más';
  }

  @override
  String get projectNextActionLater => 'La siguiente acción empieza más tarde';

  @override
  String engageHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count próximas acciones están ocultas por tus filtros',
      one: '$count próxima acción está oculta por tus filtros',
    );
    return '$_temp0';
  }

  @override
  String statusBarHiddenByFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ocultas por filtros',
      one: '$count oculta por filtros',
    );
    return '$_temp0';
  }

  @override
  String engageQueuedStepsHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos de proyecto en cola ocultos',
      one: '$count paso de proyecto en cola oculto',
    );
    return '$_temp0';
  }

  @override
  String completedNextUp(String title) {
    return 'Completado. Siguiente: $title';
  }

  @override
  String get filterReset => 'Restablecer';

  @override
  String onboardingSeedExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ya tienes $count proyectos.',
      one: 'Ya tienes $count proyecto.',
    );
    return '$_temp0';
  }

  @override
  String get purchaseErrUnavailable =>
      'Las compras no están disponibles en este momento.';

  @override
  String get purchaseErrProducts =>
      'No se pudieron cargar los productos. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get purchaseErrOption =>
      'Esa opción no está disponible en este momento.';

  @override
  String get purchaseErrNetwork =>
      'Error de red. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get purchaseErrNotAllowed =>
      'No se permiten compras en este dispositivo.';

  @override
  String get purchaseErrPending => 'Tu compra está pendiente de aprobación.';

  @override
  String get purchaseErrAlreadyOwned =>
      'Ya lo tienes: prueba a restaurar compras.';

  @override
  String get purchaseErrStore =>
      'La tienda tiene problemas. Inténtalo de nuevo más tarde.';

  @override
  String get purchaseErrUnknown =>
      'Algo salió mal con la compra. Inténtalo de nuevo.';

  @override
  String get backupErrEmpty =>
      'La copia de seguridad está vacía: no hay nada que importar.';

  @override
  String get backupErrInvalidJson =>
      'Esto no es un JSON válido. Asegúrate de seleccionar un archivo de copia de seguridad de Trayzero completo y sin editar.';

  @override
  String get backupErrNotBackup =>
      'Este archivo no es una copia de seguridad de Trayzero.';

  @override
  String get backupErrNewerVersion =>
      'Esta copia de seguridad se creó con una versión más reciente de la app. Actualiza Trayzero e inténtalo de nuevo.';

  @override
  String get backupErrUnrecognized =>
      'Este archivo no parece una copia de seguridad de Trayzero.';

  @override
  String get backupErrInvalidData =>
      'Esta copia de seguridad contiene datos no válidos y no se puede importar.';

  @override
  String get backupErrReminders =>
      'Tus datos se restauraron, pero no se pudieron actualizar algunos recordatorios. Repite la importación para actualizarlos.';

  @override
  String get backupErrRestoreFailed =>
      'Algo salió mal al restaurar. Tus datos existentes no se modificaron con este intento.';

  @override
  String backupCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '$count elemento',
    );
    return '$_temp0';
  }

  @override
  String backupCountProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proyectos',
      one: '$count proyecto',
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
      other: '$count adjuntos',
      one: '$count adjunto',
    );
    return '$_temp0';
  }

  @override
  String backupCountReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count revisiones',
      one: '$count revisión',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderTitle => 'Restaurar desde la carpeta de copias';

  @override
  String get restoreFolderIntro =>
      'Elige la carpeta donde Trayzero guarda las copias, por ejemplo una gestionada por iCloud Drive, Google Drive o Syncthing. Al restaurar, la copia se combina con los datos de este dispositivo; no se elimina nada de lo que ya hay.';

  @override
  String get restoreFolderChoose => 'Elegir carpeta de copias';

  @override
  String get restoreFolderChange => 'Elegir otra carpeta';

  @override
  String restoreFolderFrom(String name) {
    return 'Carpeta: $name';
  }

  @override
  String get restoreFolderEmpty =>
      'No se encontraron copias de Trayzero en esta carpeta.';

  @override
  String get restoreFolderFailed =>
      'No se pudo abrir esta carpeta. Comprueba que sigue disponible o elígela de nuevo.';

  @override
  String restoreFolderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '$count elemento',
    );
    return '$_temp0';
  }

  @override
  String get restoreFolderUnreadable => 'No se puede leer este archivo';

  @override
  String get restoreFolderReading => 'Leyendo…';

  @override
  String get onboardingRestoreAction =>
      'Restaurar una copia de seguridad de Trayzero';

  @override
  String folderBackupStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '$days día',
    );
    return 'Sin copia reciente desde hace $_temp0.';
  }

  @override
  String get folderBackupRepairHint =>
      'Elige la carpeta de nuevo si las copias han dejado de funcionar.';

  @override
  String moreBackupSubtitleStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '$days día',
    );
    return 'Sin copia reciente desde hace $_temp0 · toca para reparar';
  }

  @override
  String get backupPromptTitle => 'Copia tus tareas automáticamente';

  @override
  String get backupPromptBody =>
      'Ya has capturado mucho. Elige una carpeta de tu propia nube o app de sincronización y Trayzero guardará allí las últimas 10 copias. Es copia de seguridad, no sincronización.';

  @override
  String get backupPromptAction => 'Elegir carpeta';

  @override
  String get backupPromptDismiss => 'No, gracias';

  @override
  String backupCardHealthy(String date) {
    return 'Copia guardada $date';
  }

  @override
  String get backupCardOffBody =>
      'Actívalo para guardar una copia en una carpeta tras cada cambio.';

  @override
  String get backupCardTurnOn => 'Activar';

  @override
  String get backupCardChooseAgain => 'Elegir carpeta de nuevo';

  @override
  String get backupCardTryAgain => 'Reintentar';

  @override
  String get backupGroupBackUp => 'Copia de seguridad';

  @override
  String get backupGroupRestore => 'Restaurar';

  @override
  String get backupAutoTitle => 'Copia automática';

  @override
  String get backupAutoSubtitle => 'Después de cada cambio';

  @override
  String get backupFolderTitle => 'Carpeta de copias';

  @override
  String get backupDesktopSave => 'Guardar copia de seguridad…';

  @override
  String get backupDesktopSaveSubtitle =>
      'Transfiere tus datos con un archivo de copia';

  @override
  String get backupDesktopOpen => 'Abrir copia de seguridad…';

  @override
  String get backupDesktopFootnote =>
      'Para transferir tus datos, guarda una copia de seguridad en un dispositivo y ábrela en el otro.';

  @override
  String get backupDesktopReading => 'Abriendo copia de seguridad…';

  @override
  String get backupDesktopSaving => 'Guardando copia de seguridad…';

  @override
  String get backupDesktopSaved => 'Copia de seguridad guardada.';

  @override
  String get backupDesktopOpenError =>
      'No se pudo leer el archivo de copia. Comprueba que esté disponible y vuelve a intentarlo.';

  @override
  String get backupDesktopSaveError =>
      'No se pudo guardar el archivo de copia. Vuelve a intentarlo o elige otra ubicación.';

  @override
  String get backupDesktopNeverSaved => 'Nunca guardada';

  @override
  String get backupDesktopLastSavedToday => 'Guardada por última vez hoy';

  @override
  String get backupDesktopLastSavedYesterday => 'Guardada por última vez ayer';

  @override
  String backupDesktopLastSavedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '$days día',
    );
    return 'Guardada por última vez hace $_temp0';
  }

  @override
  String get backupDesktopPromptTitle => 'Guarda una copia de tus tareas';

  @override
  String get backupDesktopPromptBody =>
      'Tus tareas solo están guardadas en este ordenador. Guarda un archivo de copia en un lugar seguro, como una carpeta en la nube o un disco externo.';

  @override
  String get backupDesktopPromptDismiss => 'Ahora no';

  @override
  String get backupExportTitle => 'Exportar una copia';

  @override
  String get backupExportSubtitle => 'Comparte un archivo de copia una vez';

  @override
  String get backupRestoreTitle => 'Restaurar una copia';

  @override
  String get backupRestoreRowSubtitle => 'Desde tu carpeta o un archivo';

  @override
  String get backupRestoreSheetBody =>
      'Elige dónde está tu copia. Verás qué contiene antes de que cambie nada.';

  @override
  String get backupRestoreFromFolder => 'Desde la carpeta de copias';

  @override
  String get backupRestoreFromFolderHint =>
      'Recomendado: elige una copia guardada';

  @override
  String get backupRestoreFromFile => 'Desde un archivo';

  @override
  String get backupRestoreFromFileHint => 'Una copia de Trayzero (.json)';

  @override
  String get backupRestorePaste => 'Pegar texto de la copia';

  @override
  String get backupFootnote =>
      'Es una copia, no sincronización: tu nube o app de sincronización lleva la carpeta entre dispositivos.';

  @override
  String get backupCardJustNow => 'Copia guardada ahora mismo';

  @override
  String backupCardMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '$minutes minuto',
    );
    return 'Copia guardada hace $_temp0';
  }

  @override
  String backupCardHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '$hours hora',
    );
    return 'Copia guardada hace $_temp0';
  }

  @override
  String get backupCardYesterday => 'Copia guardada ayer';

  @override
  String get backupHowItWorks => 'Cómo funciona';

  @override
  String get backupHowTitle => 'Cómo funcionan las copias';

  @override
  String get backupHowSaves =>
      'Tras cada cambio, Trayzero guarda una copia JSON de tus datos en la carpeta que elijas y conserva las últimas 10 copias.';

  @override
  String get backupHowSync =>
      'Tu nube o app de sincronización (por ejemplo iCloud Drive, Google Drive o Syncthing) lleva esa carpeta a tus otros dispositivos. Trayzero en sí nunca sube ni sincroniza nada.';

  @override
  String get backupHowMove =>
      'Para pasar a otro dispositivo, elige «Restaurar una copia» y luego «Desde la carpeta de copias».';

  @override
  String get microphoneAccessDenied =>
      'El acceso al micrófono está desactivado. Actívalo en Ajustes para grabar una nota de voz.';

  @override
  String get filterTimeEnergy => 'Tiempo y energía';

  @override
  String get clearDate => 'Borrar fecha';

  @override
  String get reorderHandle => 'Arrastra para reordenar';

  @override
  String get todayReorderPriorityOff =>
      '«Mayor prioridad primero» está desactivado para mantener tu orden.';

  @override
  String get calendarConnectionTitle => 'Conexión de calendario';

  @override
  String get calendarTogether => 'Tus planes, juntos.';

  @override
  String get calendarConnectionIntro =>
      'Ve tus compromisos de Trayzero junto al resto de tu día.';

  @override
  String get calendarConnect => 'Conectar calendario';

  @override
  String get calendarScope =>
      'Solo se publican los elementos programados del Calendario de Trayzero. Los plazos de tareas normales permanecen en Trayzero.';

  @override
  String get calendarAutomatic => 'Actualizaciones automáticas';

  @override
  String get calendarAutomaticHelp =>
      'Se actualiza al usar Trayzero y al volver a abrirlo.';

  @override
  String get calendarPaused => 'En pausa';

  @override
  String get calendarConnected => 'Conectado';

  @override
  String get calendarNeedsAttention => 'Requiere atención';

  @override
  String get calendarPauseHelp =>
      'Los eventos existentes se conservan. Los cambios esperarán hasta que reanudes las actualizaciones o elijas Actualizar ahora.';

  @override
  String calendarLinkedCount(int count) {
    return '$count eventos vinculados';
  }

  @override
  String calendarLastUpdated(String when) {
    return 'Última actualización: $when';
  }

  @override
  String get calendarChangesWaiting => 'Cambios pendientes de actualizar';

  @override
  String get calendarUpdateNow => 'Actualizar ahora';

  @override
  String get calendarManage => 'Gestionar conexión';

  @override
  String get calendarWorking => 'Actualizando conexión de calendario…';

  @override
  String get calendarRestoreAccess => 'Restaurar acceso';

  @override
  String get calendarUpdateFailed =>
      'No se pudieron aplicar algunos cambios. Arriba se muestra la última actualización correcta. Vuelve a intentarlo.';

  @override
  String get calendarRemovalPending => 'Eliminación pendiente';

  @override
  String calendarRemoveFailed(int count) {
    return 'No se pudieron eliminar $count eventos. Las actualizaciones automáticas están detenidas. Reintenta eliminarlos o desconecta y conserva los eventos restantes.';
  }

  @override
  String get calendarSaveFailed =>
      'No se pudo guardar este cambio. Revisa la configuración de la conexión e inténtalo de nuevo.';

  @override
  String get calendarNoWritable =>
      'No hay calendarios editables. Añade uno en los ajustes de calendario del dispositivo e inténtalo de nuevo.';

  @override
  String get calendarChangeDestination => 'Cambiar destino';

  @override
  String get calendarChooseDestination => 'Elige tu calendario';

  @override
  String get calendarMoveHelp =>
      'Los eventos vinculados se moverán al nuevo calendario. Los demás permanecerán en su lugar. Se conservará tu configuración actual de actualizaciones automáticas.';

  @override
  String calendarSetupCount(int count) {
    return 'Se publicarán $count elementos programados. Se reutilizarán los vínculos existentes cuando sea posible.';
  }

  @override
  String get calendarMoveEvents => 'Mover eventos vinculados';

  @override
  String get calendarConnectAndAdd => 'Conectar y añadir eventos';

  @override
  String get calendarDisconnect => 'Desconectar calendario';

  @override
  String get calendarDisconnectQuestion => '¿Desconectar calendario?';

  @override
  String get calendarDisconnectHelp =>
      'Elige qué hacer con los eventos vinculados. Tus elementos de Trayzero y otros eventos del calendario se conservarán.';

  @override
  String get calendarKeepEvents => 'Conservar eventos en mi calendario';

  @override
  String get calendarKeepHelp =>
      'Detener las actualizaciones y conservar los eventos. Al reconectar se pueden reutilizar estos vínculos.';

  @override
  String calendarRemoveEvents(int count) {
    return 'Eliminar $count eventos vinculados';
  }

  @override
  String get calendarRemoveHelp =>
      'Eliminar solo los eventos vinculados a esta conexión. Las eliminaciones fallidas se pueden reintentar.';

  @override
  String get calendarHowItWorks => 'Cómo funcionan los eventos vinculados';

  @override
  String get calendarRules =>
      'Trayzero publica los elementos programados del Calendario en el calendario elegido del dispositivo. Los plazos de tareas normales quedan excluidos.\n\nEdita títulos, notas, horas y repeticiones en Trayzero. Al actualizar se pueden sobrescribir cambios de tu app de calendario. Los eventos duran actualmente una hora.\n\nCompletar, enviar a la papelera o sacar un elemento del Calendario elimina su evento en la siguiente actualización. Las series recurrentes avanzan a la siguiente aparición.\n\nPausar conserva eventos y vínculos. Al desconectar puedes conservar o eliminar eventos vinculados. Nunca se eliminan elementos de Trayzero al desconectar.\n\nLos elementos marcados como «Solo asistir» conservan su evento una vez que han tenido lugar.';

  @override
  String get calendarBringEvents => 'Traer eventos a Trayzero';

  @override
  String get calendarImportCopies =>
      'Elige eventos para copiar a tu Bandeja de entrada o Calendario. Las copias no reflejan cambios posteriores de los originales. Los originales no cambian.';

  @override
  String get calendarChooseEvents => 'Elegir eventos';

  @override
  String get calendarImportSource => 'Elegir calendario de origen';

  @override
  String get calendarImportDestination => 'Añadir eventos seleccionados a';

  @override
  String calendarAddSelected(int count) {
    return 'Añadir $count eventos';
  }

  @override
  String get calendarNoImportEvents =>
      'No hay eventos nuevos para importar. Se excluyen los ya añadidos o vinculados a Trayzero. El intervalo abarca los últimos 7 días y el próximo año.';

  @override
  String get calendarImportFailed =>
      'No se pudieron importar los eventos. Comprueba el acceso al calendario e inténtalo de nuevo.';

  @override
  String get calendarDeviceHelp =>
      'Usa el calendario del dispositivo. No necesitas cuenta de Trayzero. Otras personas con acceso a un calendario compartido pueden ver sus eventos.';

  @override
  String planFollowUpOnDate(String date) {
    return 'Hacer seguimiento el $date';
  }

  @override
  String planScheduledOnDate(String date) {
    return 'Programado para el $date';
  }

  @override
  String get rateTrayzero => 'Valorar Trayzero';

  @override
  String get sendFeedback => 'Enviar comentarios';

  @override
  String get feedbackEmailSubject => 'Comentarios sobre Trayzero';

  @override
  String get referenceBrowse => 'Ver todas';

  @override
  String referenceBrowseCount(int count) {
    return 'Ver las $count referencias';
  }

  @override
  String get referenceNewSection => 'Nueva sección';

  @override
  String get referenceFile => 'Elegir sección';

  @override
  String get referenceSectionLabel => 'Sección';

  @override
  String get referenceAll => 'Todas las referencias';

  @override
  String get referenceUnfiled => 'Sin clasificar';

  @override
  String get referenceLoadError => 'No se pudieron cargar las referencias.';

  @override
  String backupReferenceSections(int count) {
    return 'Secciones de referencia ($count)';
  }

  @override
  String get somedayNoSection => 'Sin sección';

  @override
  String get somedayMoveToSection => 'Mover a una sección';

  @override
  String get somedayMoveToSectionAction => 'Mover a una sección…';

  @override
  String get somedayOpenList => 'Abrir Algún día / Tal vez';

  @override
  String somedaySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secciones',
      one: '$count sección',
    );
    return '$_temp0';
  }

  @override
  String somedayRemoveSectionBody(int count) {
    return 'Elementos que quedarán sin sección: $count.';
  }

  @override
  String get somedaySectionLabel => 'Sección de Algún día';

  @override
  String backupSomedaySections(int count) {
    return 'Secciones de Algún día ($count)';
  }

  @override
  String get prioritySection => 'Prioridad';

  @override
  String get actionPriorities => 'Usar prioridades de acciones';

  @override
  String get actionPrioritiesDescription =>
      'Asigna prioridades al aclarar y ordena las próximas acciones por importancia.';

  @override
  String get highestPriorityFirst => 'Mayor prioridad primero';

  @override
  String get usualOrder => 'Orden habitual';

  @override
  String get priorityLow => 'Baja';

  @override
  String get priorityMedium => 'Media';

  @override
  String get priorityHigh => 'Alta';

  @override
  String priorityLabel(String level) {
    return 'Prioridad: $level';
  }

  @override
  String nextStepPromptTitle(String project) {
    return '¿Qué sigue en $project?';
  }

  @override
  String get nextStepPromptMessage =>
      'Ese era el último paso abierto de este proyecto. Añade la siguiente acción para que siga avanzando.';

  @override
  String get nextStepPromptCompleteProject => 'Marcar proyecto como completado';

  @override
  String get nextStepPromptNotNow => 'Ahora no';

  @override
  String get projectAddReference => 'Añadir referencia';

  @override
  String projectReferenceCount(int count) {
    return 'Referencia ($count)';
  }

  @override
  String projectShowAllReferences(int count) {
    return 'Mostrar todas las referencias ($count)';
  }

  @override
  String get projectShowFewerReferences => 'Mostrar menos referencias';

  @override
  String get projectRemoveReference => 'Quitar del proyecto';

  @override
  String get projectReferenceRemoved =>
      'Se quitó del proyecto y se conservó en Referencia.';

  @override
  String get projectDeleteReference => 'Eliminar referencia';

  @override
  String get projectDeleteReferenceTitle => '¿Eliminar la referencia?';

  @override
  String get projectDeleteReferenceBody =>
      'Esto elimina permanentemente la referencia y todos sus archivos adjuntos.';

  @override
  String get trayzeroHelp => 'Ayuda de Trayzero';

  @override
  String get appointmentSwitch => 'Solo asistir';

  @override
  String get appointmentSwitchHelp => 'Se completa sola cuando termina';

  @override
  String get clarifyAppointmentDoor => 'Cita o evento al que asistir';

  @override
  String get clarifyAppointmentQuestion =>
      '¿Es una cita o un evento al que asistir?';

  @override
  String get clarifyAppointment => 'Cita';

  @override
  String get calendarLengthOther => 'Otra';

  @override
  String get calendarLengthOtherTitle => 'Duración en minutos';

  @override
  String calendarLengthOtherError(int max) {
    return 'Introduce de 1 a $max minutos';
  }

  @override
  String get allDaySwitch => 'Todo el día';

  @override
  String get allDaySwitchHelp => 'Para un día, no una hora';

  @override
  String get unscheduleTooltip => 'Quitar del calendario';

  @override
  String get unscheduledSnackbar =>
      'Quitado del calendario. Movido a Siguientes acciones.';

  @override
  String get calendarLengthHint =>
      'También fija cuánto dura. 1 hora si no se indica.';

  @override
  String get reviewCalendarLookBack => 'Últimos 7 días: ¿algo que retomar?';

  @override
  String get reviewCalendarAhead => 'Pendiente y próximo';

  @override
  String get shareLinkBroken =>
      'Este enlace de lista compartida está incompleto o requiere una versión más reciente de Trayzero.';

  @override
  String datePickerDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos programados o con vencimiento',
      one: '$count elemento programado o con vencimiento',
    );
    return '$_temp0';
  }

  @override
  String datePickerShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count más',
      one: 'Mostrar $count más',
    );
    return '$_temp0';
  }

  @override
  String get datePickerShowLess => 'Mostrar menos';

  @override
  String get datePickerAddTime => 'Añadir una hora';

  @override
  String datePickerNoTimeHelp(String time) {
    return 'Sin hora, el aviso llega a las $time';
  }

  @override
  String get datePickerRemoveTime => 'Quitar la hora';

  @override
  String get projectSetupFirstActionHint =>
      'Añade la primera próxima acción. Cada paso puede tener su propia fecha de vencimiento.';

  @override
  String get syncTitle => 'Sincronizar dispositivos';

  @override
  String get syncRowOn => 'Activada';

  @override
  String get syncNeedsAttention => 'Requiere atención';

  @override
  String get syncIntro =>
      'Mantén Trayzero igual en tu teléfono, tablet y ordenador. Los cambios viajan por una carpeta que elijas, por ejemplo una que Syncthing mantenga al día, cifrados para que solo tus dispositivos puedan leerlos. Nada pasa por los servidores de Trayzero.';

  @override
  String get syncDeviceNameLabel => 'Nombre de este dispositivo';

  @override
  String get syncChooseFolder => 'Elegir carpeta de sincronización';

  @override
  String get syncChooseFolderHelp =>
      'Elige una carpeta vacía para empezar, o la carpeta con la que ya se sincronizan tus otros dispositivos.';

  @override
  String get syncCreateTitle => '¿Empezar a sincronizar aquí?';

  @override
  String syncCreateBody(String folder) {
    return 'Trayzero preparará «$folder» para sincronizar y añadirá a ella las listas de este dispositivo. Añade tus otros dispositivos eligiendo la misma carpeta en ellos.';
  }

  @override
  String get syncCreateAction => 'Empezar a sincronizar';

  @override
  String get syncKeySavePrompt =>
      'La sincronización está activada. Guarda tu clave de sincronización en un lugar seguro: permite que un dispositivo se una cuando no hay otro a mano.';

  @override
  String get syncJoinTitle => 'Une tus dispositivos';

  @override
  String get syncJoinWaiting =>
      'Abre Trayzero en uno de tus otros dispositivos y ve a Más → Sincronizar dispositivos. Te preguntará si quieres dejar entrar a este dispositivo.';

  @override
  String get syncJoinCompareCode =>
      'Comprueba que tu otro dispositivo muestre este mismo código y aprueba allí.';

  @override
  String get syncJoinDeclined =>
      'Tu otro dispositivo lo rechazó. Puedes intentarlo de nuevo.';

  @override
  String get syncJoined => 'Este dispositivo ya se sincroniza con los demás.';

  @override
  String get syncJoinWithKey => 'Usar una clave de sincronización';

  @override
  String get syncKeyFieldLabel => 'Clave de sincronización';

  @override
  String get syncKeyInvalid =>
      'Esa no es una clave de sincronización de Trayzero. Revisa si hay algún error al escribirla.';

  @override
  String get syncKeyWrong =>
      'Esa clave no abre la sincronización de esta carpeta.';

  @override
  String get syncJoinAction => 'Unirse';

  @override
  String get syncNewerFormat =>
      'Otro dispositivo usa una versión más reciente de Trayzero. Actualiza primero Trayzero en este dispositivo.';

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String syncLastSynced(String time) {
    return 'Última sincronización: $time';
  }

  @override
  String get syncNotYet => 'Aún sin sincronizar';

  @override
  String get syncSyncedJustNow => 'Sincronizado ahora mismo';

  @override
  String syncSyncedMinutesAgo(int minutes) {
    return 'Sincronizado hace $minutes min';
  }

  @override
  String syncSyncedHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '$hours hora',
    );
    return 'Sincronizado hace $_temp0';
  }

  @override
  String get syncSidebarNeedsAttention => 'La sincronización requiere atención';

  @override
  String syncSidebarDeviceLastSynced(String device, String date) {
    return '«$device» se sincronizó por última vez el $date';
  }

  @override
  String syncSidebarDevicesSilent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivos llevan tiempo sin sincronizarse',
      one: '$count dispositivo lleva tiempo sin sincronizarse',
    );
    return '$_temp0';
  }

  @override
  String syncMissingChanges(String device, String date) {
    return 'Podrían faltar cambios de «$device» desde el $date.';
  }

  @override
  String syncMissingChangesDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Podrían faltar cambios recientes de $count dispositivos.',
      one: 'Podrían faltar cambios recientes de $count dispositivo.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncFolderLabel => 'Carpeta';

  @override
  String get syncChooseFolderAgain => 'Elegir carpeta de nuevo';

  @override
  String get syncDevices => 'Dispositivos';

  @override
  String get syncThisDevice => 'Este dispositivo';

  @override
  String syncLastSeen(String time) {
    return 'Visto por última vez: $time';
  }

  @override
  String syncRequestTitle(String name) {
    return '«$name» quiere unirse';
  }

  @override
  String get syncRequestReview => 'Revisar';

  @override
  String syncApproveTitle(String name) {
    return '¿Dejar entrar a «$name»?';
  }

  @override
  String syncApproveWaiting(String name) {
    return 'Esperando a que «$name» muestre su código…';
  }

  @override
  String syncApproveCompare(String name) {
    return 'Aprueba solo si «$name» muestra este mismo código.';
  }

  @override
  String get syncApprove => 'Aprobar';

  @override
  String get syncDecline => 'Rechazar';

  @override
  String get syncApproveElsewhere => 'Otro de tus dispositivos ya respondió.';

  @override
  String syncApproveWithdrawn(String name) {
    return '«$name» dejó de solicitarlo.';
  }

  @override
  String syncApproved(String name) {
    return '«$name» ya puede sincronizar.';
  }

  @override
  String get syncShowKey => 'Mostrar clave de sincronización';

  @override
  String get syncKeyExplain =>
      'Con esta clave, un dispositivo puede unirse aunque no haya otro a mano. Mantenla en privado: quien la tenga junto con la carpeta puede leer tus listas.';

  @override
  String get syncCopyKey => 'Copiar clave';

  @override
  String get syncKeyCopied => 'Clave de sincronización copiada';

  @override
  String get syncLeave => 'Dejar de sincronizar en este dispositivo';

  @override
  String get syncLeaveBody =>
      'Tus listas se quedan en este dispositivo, y tus otros dispositivos siguen sincronizándose sin él. Para volver a sincronizar, únete de nuevo.';

  @override
  String get syncLeaveAction => 'Dejar de sincronizar';

  @override
  String get syncReidentified =>
      'Este dispositivo se restauró desde una copia, así que ahora se sincroniza como un dispositivo nuevo.';

  @override
  String get syncIssueLocation =>
      'Trayzero no puede acceder a la carpeta de sincronización. Puede que se haya movido o que se haya retirado el acceso.';

  @override
  String get syncIssueMissingKey =>
      'Este dispositivo ya no tiene la clave de sincronización, por ejemplo tras una restauración. Deja de sincronizar aquí y vuelve a unirte.';

  @override
  String get syncIssueDifferentSpace =>
      'La carpeta contiene ahora otra sincronización. Elige de nuevo tu carpeta de sincronización.';

  @override
  String get syncIssueDamaged =>
      'Todavía no se puede leer un archivo de la carpeta de sincronización. Si la carpeta aún se está copiando, se resolverá solo.';

  @override
  String get syncIssueFailed =>
      'La última sincronización no terminó. Trayzero lo intentará de nuevo.';

  @override
  String get syncActionFailed => 'No ha funcionado. Inténtalo de nuevo.';

  @override
  String get syncWrongFolder => 'Esa carpeta contiene otra sincronización.';

  @override
  String get syncDeviceNameAndroid => 'Teléfono Android';

  @override
  String get syncDeviceNameIos => 'iPhone';

  @override
  String get syncDeviceNameMac => 'Mac';

  @override
  String get syncDeviceNameWindows => 'PC con Windows';

  @override
  String get syncDeviceNameLinux => 'Ordenador Linux';

  @override
  String get syncRenameTitle => 'Cambiar el nombre de este dispositivo';

  @override
  String get syncKeyQrHint =>
      'Un dispositivo que se une puede escanear este código en lugar de escribir la clave.';

  @override
  String get syncKeyQrLabel => 'Código QR de tu clave de sincronización';

  @override
  String get syncScanKey => 'Escanear código QR';

  @override
  String get syncScanTitle => 'Escanear la clave de sincronización';

  @override
  String get syncScanHint =>
      'Apunta la cámara al código QR que muestra «Mostrar clave de sincronización» en un dispositivo que ya sincroniza.';

  @override
  String get syncScanNotKey =>
      'Ese código QR no es una clave de sincronización de Trayzero.';

  @override
  String get syncScanDenied =>
      'Trayzero necesita acceso a la cámara para escanear el código. Permítelo en los ajustes del dispositivo o escribe la clave.';

  @override
  String get syncScanUnavailable =>
      'La cámara no está disponible. Escribe la clave.';

  @override
  String get syncScanType => 'Escribir la clave';

  @override
  String get syncJoinHasData =>
      'Este dispositivo ya tiene listas propias. ¿Qué debe pasar con ellas al unirse a tus otros dispositivos?';

  @override
  String get syncJoinMerge => 'Combinar';

  @override
  String get syncJoinMergeHelp =>
      'Añade lo que hay aquí a las listas de tus otros dispositivos. Si ya tienen el mismo elemento, se conserva su versión. Los elementos que creaste por separado en cada dispositivo siguen separados. Antes se guarda una copia de seguridad.';

  @override
  String get syncJoinReplace => 'Reemplazar los datos de este dispositivo';

  @override
  String get syncJoinReplaceHelp =>
      'Elimina lo que hay en este dispositivo y usa en su lugar las listas de tus otros dispositivos. Antes se guarda una copia de seguridad.';

  @override
  String get syncReplaceTitle => '¿Reemplazar los datos de este dispositivo?';

  @override
  String get syncReplaceBody =>
      'Todo lo que hay en Trayzero en este dispositivo (elementos, proyectos, contextos, etiquetas y archivos adjuntos) se eliminará y se reemplazará por las listas de tus otros dispositivos. Los ajustes, las preferencias de recordatorios y las opciones de calendario de este dispositivo se conservan.';

  @override
  String syncReplaceBackupFolder(String folder) {
    return 'Antes de eliminar nada, Trayzero guarda una copia de seguridad de este dispositivo en tu carpeta de copias «$folder».';
  }

  @override
  String get syncReplaceBackupShare =>
      'Antes de eliminar nada, Trayzero abre el menú de compartir para que guardes una copia de seguridad de este dispositivo en un lugar seguro. Si lo cierras sin guardar, no se cambia nada.';

  @override
  String get syncReplaceBackupFile =>
      'Antes de eliminar nada, Trayzero te pregunta dónde guardar una copia de seguridad de este dispositivo. Si cancelas, no se cambia nada.';

  @override
  String get syncReplaceAction => 'Hacer copia y reemplazar';

  @override
  String syncReplacedInFolder(String folder) {
    return 'Este dispositivo ya tiene las listas de tus otros dispositivos. Sus datos anteriores están en la copia de tu carpeta de copias «$folder». Más → Copia y restauración puede recuperarlos.';
  }

  @override
  String get syncReplacedSaved =>
      'Este dispositivo ya tiene las listas de tus otros dispositivos. Conserva la copia que acabas de guardar: Más → Copia y restauración puede recuperar los datos anteriores.';

  @override
  String get syncReplaceNothing =>
      'Tus otros dispositivos aún no han sincronizado ninguna lista, así que no hay nada con lo que reemplazar los datos de este dispositivo. Deja que uno de ellos sincronice primero o elige Combinar.';

  @override
  String get syncReplaceNotReady =>
      'Tus otros dispositivos aún están preparando sus datos. No se cambió nada. Inténtalo de nuevo en unos minutos.';

  @override
  String get syncReplaceNoBackup =>
      'La copia de seguridad no se guardó, así que no se cambió nada.';

  @override
  String get syncReplaceSavedTitle => '¿Se guardó la copia?';

  @override
  String get syncReplaceSavedBody =>
      'El menú de compartir no puede saber si el archivo se guardó. Reemplazar elimina los datos de este dispositivo, así que continúa solo si guardaste la copia y puedes abrirla de nuevo.';

  @override
  String get syncReplaceSavedNo => 'No guardada';

  @override
  String get syncReplaceSavedYes => 'Sí, está guardada';

  @override
  String get syncReplaceChanged =>
      'Algo se editó en este dispositivo después de hacer la copia, así que no se cambió nada. Inténtalo de nuevo para hacer una copia nueva.';

  @override
  String syncSafetyBackupFolder(String folder) {
    return 'La copia de seguridad se guarda en tu carpeta de copias «$folder».';
  }

  @override
  String get syncSafetyBackupShare =>
      'Trayzero abre el menú de compartir para que guardes la copia de seguridad en un lugar seguro. Si lo cierras sin guardar, no se cambia nada.';

  @override
  String get syncSafetyBackupStillGood =>
      'La copia que acabas de guardar sigue al día, así que no necesitas otra.';

  @override
  String get syncSafetyBackupFile =>
      'Trayzero te pregunta dónde guardar la copia de seguridad. Si cancelas, no se cambia nada.';

  @override
  String get syncSafetyBackupSavedBody =>
      'El menú de compartir no puede saber si el archivo se guardó. Continúa solo si guardaste la copia y puedes abrirla de nuevo.';

  @override
  String syncMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se añadieron $count elementos de este dispositivo a las listas de tus otros dispositivos.',
      one:
          'Se añadió $count elemento de este dispositivo a las listas de tus otros dispositivos.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count elementos de aquí eran distintos en tus otros dispositivos, así que ahora tienen su versión.',
      one:
          '$count elemento de aquí era distinto en tus otros dispositivos, así que ahora tiene su versión.',
    );
    return '$_temp0';
  }

  @override
  String syncMergeBackupInFolder(String folder) {
    return 'Hay una copia de antes de unirte en tu carpeta de copias «$folder». Más → Copia y restauración puede recuperarla.';
  }

  @override
  String get syncMergeBackupSaved =>
      'Conserva la copia que guardaste antes de unirte: Más → Copia y restauración puede recuperarla.';

  @override
  String get syncRestoreAllDevices =>
      'La sincronización está activada, así que esta restauración llega a todos tus dispositivos sincronizados: la versión de cada elemento en la copia reemplaza la suya. Antes se guarda una copia de seguridad de este dispositivo.';

  @override
  String get syncSetupIntro =>
      'Mantén sincronizadas tus listas de Trayzero en tus dispositivos. Elige cómo se conectarán.';

  @override
  String get syncSharedFolder => 'Carpeta compartida';

  @override
  String get syncLanTitle => 'Wi-Fi local';

  @override
  String get syncBluetoothFallback => 'Bluetooth como alternativa';

  @override
  String get syncBluetoothHostHelp =>
      'Usa Bluetooth cuando los dispositivos cercanos no puedan llegar a este Mac por Wi-Fi.';

  @override
  String get syncBluetoothHostFailed =>
      'Activa Bluetooth y permite Trayzero en los Ajustes del Sistema del Mac; luego vuelve a intentarlo.';

  @override
  String get syncBluetoothPermissionHelp =>
      'Permite el acceso a Bluetooth para que Trayzero se sincronice con tu Mac, o conecta ambos dispositivos a la misma red Wi-Fi.';

  @override
  String get syncBluetoothOffHelp =>
      'Activa Bluetooth en ambos dispositivos o vuelve a conectarlos a la misma red Wi-Fi.';

  @override
  String get syncBluetoothIdentityMismatch =>
      'Trayzero no pudo verificar la identidad de este Mac. Comprueba que te conectas al Mac que vinculaste.';

  @override
  String get syncBluetoothQrHelp =>
      'No hay Wi-Fi. Mantén el dispositivo móvil cerca de este Mac con Bluetooth activado.';

  @override
  String get syncBluetoothRunning => 'Sincronizando por Bluetooth';

  @override
  String get syncBluetoothSynced => 'Sincronizado por Bluetooth';

  @override
  String get syncLanHost => 'Alojar la sincronización en este Mac';

  @override
  String get syncLanHostHelp =>
      'Vincula un dispositivo móvil en la misma red Wi-Fi.';

  @override
  String get syncLanScan => 'Escanear código QR de vinculación';

  @override
  String get syncLanScanHint =>
      'En la misma red Wi-Fi, escanea el código de vinculación que muestra Trayzero en tu Mac.';

  @override
  String get syncLanScanInvalid =>
      'Ese código QR no es un código de vinculación por Wi-Fi de Trayzero.';

  @override
  String get syncLanCameraDenied =>
      'Permite que Trayzero acceda a la cámara en los ajustes del dispositivo para escanear el código de vinculación.';

  @override
  String get syncLanCameraUnavailable =>
      'Trayzero no pudo abrir la cámara. Cierra las otras aplicaciones que la estén usando e inténtalo de nuevo.';

  @override
  String get syncLanPairDevice => 'Vincular un dispositivo móvil';

  @override
  String get syncLanQrHint =>
      'Escanea el código con la cámara de Android o con WeChat. También puedes abrir Sincronizar dispositivos en Trayzero y tocar Conectar con un Mac.';

  @override
  String get syncLanQrLegacy =>
      'Mostrar código para versiones anteriores de Trayzero';

  @override
  String get syncLanQrLegacyHint =>
      'En tu dispositivo móvil, abre Sincronizar dispositivos en Trayzero y toca Conectar con un Mac para escanear este código.';

  @override
  String get syncLanQrLabel => 'Código QR de vinculación de Trayzero por Wi-Fi';

  @override
  String get syncLanNewCode => 'Nuevo código';

  @override
  String get syncLanJoinTitle =>
      '¿Unirte al espacio de sincronización del Mac?';

  @override
  String get syncLanJoinFailed =>
      'No se pudo establecer la conexión con el Mac. Deja Trayzero abierto en el Mac, comprueba que ambos dispositivos estén en la misma red Wi-Fi y prueba con un código nuevo.';

  @override
  String get syncLanHostStatus =>
      'Mantén este Mac activo y Trayzero abierto mientras se sincronizan tus dispositivos.';

  @override
  String get syncLanHostUnavailable =>
      'No se pudo iniciar la sincronización por Wi-Fi en este Mac. Comprueba la conexión y permite el acceso de Trayzero a la red local en Ajustes del Sistema.';

  @override
  String get syncLanAccessRevoked =>
      'Este dispositivo Android ya no tiene acceso. Detén la sincronización aquí y escanea un código de vinculación nuevo desde tu Mac.';

  @override
  String get syncLanRetryWifi => 'Reintentar por Wi-Fi';

  @override
  String get syncLanReconnect => 'Reconectar con un código QR';

  @override
  String get syncLanReconnectFailed =>
      'No se pudo restablecer la conexión. Usa un código de vinculación nuevo del Mac original y comprueba que ambos dispositivos estén en la misma red Wi-Fi.';

  @override
  String get syncLanNoPeers => 'Todavía no hay dispositivos móviles vinculados';

  @override
  String syncLanRemove(String device) {
    return 'Eliminar «$device»';
  }

  @override
  String get syncLanRemoveHelp =>
      'Este dispositivo perderá el acceso a la sincronización por Wi-Fi de este Mac. Conservará las listas que ya tiene.';

  @override
  String get syncLanStopHostingHelp =>
      'Los dispositivos móviles dejarán de sincronizarse con este Mac. Cada dispositivo conservará las listas que ya tiene.';

  @override
  String get syncLanDevicesHeading =>
      'Sincronizar con tus dispositivos móviles';

  @override
  String get syncLanMacHeading => 'Sincronizar con tu Mac';

  @override
  String get syncLanConnectMac => 'Conectar con un Mac';

  @override
  String get syncLanRequirements =>
      'Mantén tu Mac despierto y Trayzero abierto. Usa la misma red Wi-Fi o quédate cerca con Bluetooth activado.';

  @override
  String get syncLanLinuxRequirements =>
      'Mantén este ordenador activo y Trayzero abierto. Usa la misma red Wi-Fi o local. Si hay un cortafuegos activado, permite el puerto TCP 43871.';

  @override
  String get syncLanLinuxHostStatus =>
      'Mantén este ordenador activo y Trayzero abierto mientras se sincronizan tus dispositivos.';

  @override
  String get syncLanLinuxHostUnavailable =>
      'No se pudo iniciar la sincronización por Wi-Fi en este ordenador. Comprueba la conexión de red e inténtalo de nuevo.';

  @override
  String get syncLanLinuxRemoveHelp =>
      'Este dispositivo perderá el acceso a la sincronización por Wi-Fi de este ordenador. Conservará las listas que ya tiene.';

  @override
  String get syncLanPhoneSetupHint =>
      'En tu Mac, abre Trayzero → Ajustes → Datos → Sincronizar dispositivos y elige Vincular un dispositivo móvil o Añadir dispositivo.';

  @override
  String get syncLanScanMac => 'Escanea el código en tu Mac';

  @override
  String get syncLanScanWithDevice => 'Escanea con tu dispositivo móvil';

  @override
  String get syncLanConnecting => 'Conectando con tu Mac…';

  @override
  String get syncLanFirstSync => 'Primera sincronización';

  @override
  String get syncLanFirstSyncHelp =>
      'Mantén Trayzero abierto mientras tu dispositivo móvil y tu Mac intercambian sus listas.';

  @override
  String get syncLanMergeHelp =>
      'Conserva las listas de ambos dispositivos y sincronízalas juntas. Si ambos tienen el mismo elemento, se conserva la versión del otro dispositivo. Los elementos creados por separado siguen separados. Antes se guarda una copia de seguridad de este dispositivo.';

  @override
  String get syncMergeKeepsAwayChanges =>
      'Los cambios hechos aquí desde que este dispositivo dejó de sincronizar se conservan cuando son más recientes.';

  @override
  String get syncLanPairAndSync => 'Vincular y sincronizar';

  @override
  String get syncLanPairIssue => 'No se pudo conectar con el Mac';

  @override
  String get syncLanScanAgain => 'Escanear un código nuevo';

  @override
  String get syncLanOpenSettings => 'Abrir ajustes de la app';

  @override
  String get syncLanCodeExpired => 'El código de vinculación caducó';

  @override
  String get syncLanCodeExpiredHelp =>
      'En el Mac, renueva el código de vinculación y escanea aquí el nuevo.';

  @override
  String get syncLanHostExpiredHelp =>
      'Renueva el código para dar a tu dispositivo móvil una nueva invitación.';

  @override
  String syncLanCodeCountdown(String time) {
    return 'El código caduca en $time';
  }

  @override
  String syncLanPeerPaired(String device) {
    return '«$device» vinculado';
  }

  @override
  String syncLanPeerSynced(String device) {
    return '«$device» terminó su primera sincronización';
  }

  @override
  String get syncLanPairMoreHelp =>
      'Puedes cerrar esta ventana o añadir otro dispositivo.';

  @override
  String get syncProgressConnected => 'Conectado';

  @override
  String get syncProgressSending => 'Enviando tus listas';

  @override
  String get syncProgressReceiving => 'Recibiendo cambios';

  @override
  String get syncProgressFiles => 'Adjuntos';

  @override
  String syncProgressUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actualizaciones',
      one: '$count actualización',
    );
    return '$_temp0';
  }

  @override
  String syncProgressFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '$count archivo',
    );
    return '$_temp0';
  }

  @override
  String get syncProgressStalled =>
      'Hace un rato que no llega nada del otro dispositivo. Comprueba que Trayzero sigue abierto en él y que la pantalla está encendida.';

  @override
  String syncProgressTook(String duration) {
    return 'Tardó $duration';
  }

  @override
  String get syncProgressDoneTitle => 'Tus listas están sincronizadas';

  @override
  String get syncLanAddDevice => 'Añadir dispositivo';

  @override
  String get syncLanReady => 'Listo para sincronizar';

  @override
  String syncLanWaitingForMac(String device) {
    return 'Esperando a «$device»';
  }

  @override
  String syncLanSyncedWith(String device) {
    return 'Listas sincronizadas con «$device»';
  }

  @override
  String get syncLanWaitingHelp =>
      'Mantén tu Mac despierto con Trayzero abierto. Conéctate a la misma red Wi-Fi o acerca ambos dispositivos con Bluetooth activado.';

  @override
  String syncLanAccessTitle(String device) {
    return 'Permite el acceso para sincronizar con «$device»';
  }

  @override
  String get syncLanAccessTitleAny => 'Permite el acceso para sincronizar';

  @override
  String syncLanAccessHelp(String device) {
    return 'Android necesita tu permiso para que Trayzero pueda conectar con «$device» por Wi-Fi.';
  }

  @override
  String get syncLanAccessHostHelp =>
      'Android necesita tu permiso para que tus otros dispositivos puedan conectar con este por Wi-Fi.';

  @override
  String get syncLanAccessBlockedHelp =>
      'Activa Dispositivos cercanos para Trayzero en Ajustes.';

  @override
  String get syncLanAllowAccess => 'Permitir acceso';

  @override
  String get syncLanAccessHintMac =>
      'Android te preguntará por los dispositivos cercanos. Trayzero usa este permiso para conectar con tu Mac por Wi-Fi.';

  @override
  String get syncLanAccessHintDevice =>
      'Android te preguntará por los dispositivos cercanos. Trayzero usa este permiso para conectar con el otro dispositivo por Wi-Fi.';

  @override
  String get syncLanNeedsAccess => 'Necesita acceso';

  @override
  String get syncLanNoWifiTitle => 'Conéctate a una red Wi-Fi para sincronizar';

  @override
  String syncLanNoWifiHelp(String device) {
    return 'Usa la misma red Wi-Fi que «$device». La sincronización empieza sola en cuanto te conectes.';
  }

  @override
  String get syncLanNoWifiHostHelp =>
      'Conéctate a una red Wi-Fi o activa el punto de acceso de este dispositivo y conecta a él tus otros dispositivos. La sincronización empezará sola después.';

  @override
  String get syncLanNoWifiHostStartHelp =>
      'Conéctate a una red Wi-Fi o activa el punto de acceso de este dispositivo y conecta a él el otro dispositivo.';

  @override
  String get syncLanNoWifiPairHelp =>
      'Usa la misma red Wi-Fi que el dispositivo que muestra el código.';

  @override
  String get syncLanOpenWifiSettings => 'Abrir ajustes de Wi-Fi';

  @override
  String syncLanNotFound(String device) {
    return 'No se encuentra «$device»';
  }

  @override
  String get syncLanNotFoundHelp =>
      'Abre Trayzero allí y comprueba que esté en la misma red Wi-Fi. Este dispositivo seguirá buscando mientras Trayzero esté abierto.';

  @override
  String syncLanLookingFor(String device) {
    return 'Buscando «$device»…';
  }

  @override
  String get syncLanTryAgain => 'Reintentar';

  @override
  String get syncLanBluetoothAllowHelp =>
      'También puedes permitir el acceso a Bluetooth para sincronizar sin Wi-Fi.';

  @override
  String get syncLanBluetoothOffHelp =>
      'También puedes activar Bluetooth en ambos dispositivos para sincronizar sin Wi-Fi.';

  @override
  String get syncLanOpenBluetoothSettings => 'Abrir ajustes de Bluetooth';

  @override
  String syncLanRemovedTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Este teléfono se ha desconectado',
      'other': 'Este dispositivo se ha desconectado',
    });
    return '$_temp0';
  }

  @override
  String syncLanRemovedHelp(String device, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'phone': 'Tus listas siguen en este teléfono.',
      'other': 'Tus listas siguen en este dispositivo.',
    });
    return 'Se eliminó en «$device». $_temp0';
  }

  @override
  String get syncLanWrongCodeTitle => 'Ese código es de otro dispositivo';

  @override
  String syncLanWrongCodeHelp(String device) {
    return 'Escanea el código que muestra «$device».';
  }

  @override
  String get syncLanScanSameAgain => 'Escanear de nuevo';

  @override
  String get syncLanChangesSaved =>
      'Tus cambios están guardados en este dispositivo.';

  @override
  String get syncLanDisconnected => 'Desconectado del Mac';

  @override
  String get syncLanPairAgain => 'Volver a vincular';

  @override
  String get syncLanPairAgainHelp =>
      'Tus listas se quedan en este dispositivo. Abre la configuración para escanear un código nuevo de tu Mac.';

  @override
  String get syncLanReturnToSetup => 'Abrir configuración';

  @override
  String syncLanManagePeer(String device) {
    return 'Gestionar «$device»';
  }

  @override
  String get syncLanNoPeerReport => 'Aún no hay confirmación de sincronización';

  @override
  String get syncSetUp => 'Configurar';

  @override
  String get assistantsTitle => 'Asistentes de IA';

  @override
  String get assistantsRowOn => 'Activado';

  @override
  String get assistantsIntro =>
      'Deja que Claude Code, Codex, Claude Desktop y otras apps de IA de este ordenador lean tus listas, capturen en tu Bandeja de entrada y, si lo permites, cambien elementos.';

  @override
  String get assistantsSwitch => 'Usar asistentes de IA';

  @override
  String get assistantsCardLocalTitle => 'Funciona en este ordenador';

  @override
  String get assistantsCardLocalBody =>
      'Los asistentes se conectan a Trayzero aquí, no a un servidor. Sin cuenta de Trayzero y sin enviar nada a Trayzero.';

  @override
  String get assistantsCardProviderTitle =>
      'El proveedor de tu asistente ve lo que lee';

  @override
  String get assistantsCardProviderBody =>
      'Las tareas que lee un asistente llegan a su servicio de IA, como Anthropic u OpenAI.';

  @override
  String get assistantsCardApproveTitle => 'Tú apruebas cada app';

  @override
  String get assistantsCardApproveBody =>
      'Cada app pide acceso una vez y recibe su propio nivel. Puedes desconectarla cuando quieras.';

  @override
  String get assistantsCanDoHeading => 'Qué puede hacer un asistente';

  @override
  String get assistantsCanRead => 'Leer';

  @override
  String get assistantsCanReadBody =>
      'Bandeja de entrada, próximas acciones, Hoy, proyectos, En espera, Algún día, búsqueda y un resumen de revisión.';

  @override
  String get assistantsCanCapture => 'Capturar';

  @override
  String get assistantsCanCaptureBody =>
      'Añadir elementos a tu Bandeja de entrada y a ningún otro sitio. Tú sigues aclarándolos.';

  @override
  String get assistantsNever =>
      'Los asistentes nunca borran nada y nunca ven tus copias de seguridad ni tu clave de sincronización.';

  @override
  String get assistantsUnavailable =>
      'Los asistentes de IA no se pueden activar en esta versión de Trayzero.';

  @override
  String get assistantsReasonNotOfficial =>
      'Esta copia de Trayzero no es una versión oficial. Instala la oficial para usar asistentes de IA.';

  @override
  String get assistantsReasonIncomplete =>
      'Falta una parte de Trayzero. Vuelve a instalar Trayzero para usar asistentes de IA.';

  @override
  String get assistantsReasonMoveApp =>
      'Mueve Trayzero a la carpeta Aplicaciones y ábrelo de nuevo para usar asistentes de IA.';

  @override
  String get assistantsReasonPathTooLong =>
      'La ruta de tu carpeta de inicio es demasiado larga para la conexión local que usan los asistentes de IA.';

  @override
  String get assistantsReasonPackage =>
      'Otras aplicaciones no pueden conectarse a Trayzero cuando está instalado como Flatpak, Snap o AppImage. Instala el paquete .deb para usar asistentes de IA.';

  @override
  String get assistantsNotOnThisDesktop =>
      'Los asistentes de IA aún no están disponibles en este ordenador.';

  @override
  String get assistantsStartFailed =>
      'Trayzero no pudo empezar a escuchar a los asistentes. Desactiva y vuelve a activar los asistentes de IA.';

  @override
  String get assistantsConnectHeading => 'Conectar una app';

  @override
  String get assistantsConnectIntro =>
      'Elige la app que usas. Pedirá acceso a Trayzero la primera vez que se conecte.';

  @override
  String get assistantsOtherApp => 'Otra app';

  @override
  String get assistantsStepRunInTerminal => 'Ejecuta esto en tu terminal';

  @override
  String get assistantsStepAddConfig =>
      'Añade esto a los ajustes MCP de la app';

  @override
  String get assistantsHintClaudeCode =>
      '--scope user hace que Trayzero esté disponible en todos los proyectos.';

  @override
  String get assistantsHintCodex =>
      'Funciona en Codex CLI, la extensión de Codex para IDE y la app de escritorio de ChatGPT, que comparten estos ajustes.';

  @override
  String get assistantsHintClaudeDesktop =>
      'En Claude Desktop, abre Ajustes, Desarrollador, Editar configuración. Añade esto a claude_desktop_config.json y reinicia Claude Desktop.';

  @override
  String get assistantsHintCursor => 'Añade esto a ~/.cursor/mcp.json.';

  @override
  String get assistantsHintOther =>
      'Cualquier app que ejecute servidores MCP locales. ChatGPT y Claude en la web y en el teléfono no pueden.';

  @override
  String get assistantsCopy => 'Copiar';

  @override
  String get assistantsCopied => 'Copiado';

  @override
  String get assistantsStepAsk => 'Pregúntale algo';

  @override
  String get assistantsStepAskBody =>
      'Por ejemplo: \"¿Qué hay en mi Bandeja de entrada de Trayzero?\" o \"Añade \'renovar pasaporte\' a mi Bandeja de entrada.\"';

  @override
  String get assistantsStepApprove => 'Apruébala aquí';

  @override
  String get assistantsStepApproveBody =>
      'Trayzero muestra qué app lo pide y te deja elegir su acceso.';

  @override
  String get assistantsNoHelper =>
      'No se encontró el ayudante trayzero-mcp en esta versión, así que aún no hay nada que copiar.';

  @override
  String assistantsSetupAdd(String app) {
    return 'Añadir Trayzero a $app';
  }

  @override
  String get assistantsInstallClaudeDesktop => 'Instalar en Claude Desktop';

  @override
  String get assistantsInstallClaudeDesktopHint =>
      'Elige dónde guardar el archivo de configuración. Claude Desktop lo abre y te pide que lo instales.';

  @override
  String get assistantsAddToCursor => 'Añadir a Cursor';

  @override
  String get assistantsAddToCursorHint =>
      'Cursor se abre y te pide confirmación. Las versiones nuevas de Cursor se llaman Grok Build.';

  @override
  String assistantsSetupFinish(String app) {
    return 'Se está abriendo $app. Confirma allí para terminar.';
  }

  @override
  String assistantsSetupNotFound(String app) {
    return 'No se encontró $app en este ordenador. Instala la app e inténtalo de nuevo, o configúrala a mano.';
  }

  @override
  String get assistantsSetupNotSaved =>
      'No se pudo guardar el archivo de configuración. Prueba con otra carpeta o configura la app a mano.';

  @override
  String get assistantsSetupNotOpened =>
      'El archivo de configuración está guardado, pero Claude Desktop no pudo abrirlo. Arrástralo a la página Extensiones de los ajustes de Claude Desktop o configura la app a mano.';

  @override
  String get assistantsSetupByHand => 'Configurar a mano';

  @override
  String get assistantsSetupMoved =>
      'Si mueves Trayzero a otra carpeta, vuelve a configurar tus apps.';

  @override
  String get assistantsSetupHelp =>
      'Ayuda de configuración y solución de problemas';

  @override
  String get assistantsConnectedHeading => 'Apps conectadas';

  @override
  String get assistantsNoApps =>
      'Aún no hay apps. Cada app aparece aquí cuando la permites.';

  @override
  String get assistantsAccessRead => 'Solo lectura';

  @override
  String get assistantsAccessReadBody => 'Ver tus listas y buscar en ellas.';

  @override
  String get assistantsAccessCapture => 'Leer y capturar';

  @override
  String get assistantsAccessCaptureBody =>
      'También añadir elementos a tu Bandeja de entrada. Recomendado.';

  @override
  String get assistantsConnectedNow => 'Conectada ahora';

  @override
  String assistantsLastUsed(String when) {
    return 'Último uso: $when';
  }

  @override
  String get assistantsNeverUsed => 'Aún sin usar';

  @override
  String get assistantsDisconnect => 'Desconectar';

  @override
  String assistantsDisconnected(String app) {
    return '$app está desconectada. Volverá a preguntar la próxima vez que se conecte.';
  }

  @override
  String assistantsAccessFor(String app) {
    return 'Acceso de $app';
  }

  @override
  String assistantsApproveTitle(String app) {
    return '$app quiere usar Trayzero';
  }

  @override
  String assistantsApproveFrom(String path) {
    return 'Iniciada por $path';
  }

  @override
  String get assistantsApproveQuestion => '¿Qué puede hacer?';

  @override
  String get assistantsApproveWarning =>
      'Permite solo apps que acabas de configurar. Una solicitud inesperada puede venir de otro programa de este ordenador.';

  @override
  String get assistantsAllow => 'Permitir';

  @override
  String get assistantsDontAllow => 'No permitir';

  @override
  String get assistantsPhoneHeadline =>
      'Habla con tus listas desde Claude o Codex';

  @override
  String get assistantsPhoneLead =>
      'Pregunta qué tienes pendiente o captura tareas desde un chat. Las apps de IA se conectan a Trayzero en tu ordenador, y lo que añaden se sincroniza con este teléfono.';

  @override
  String get assistantsPhoneStepsHeading => 'Configúralo en tres pasos';

  @override
  String get assistantsPhoneStepInstall => 'Instala Trayzero en tu ordenador';

  @override
  String get assistantsPhoneStepInstallBody =>
      'Mac o Linux, como versión preliminar gratuita.';

  @override
  String get assistantsPhoneStepTurnOn => 'Activa allí los asistentes de IA';

  @override
  String get assistantsPhoneStepTurnOnBody =>
      'Abre Ajustes y luego Asistentes de IA. Trayzero muestra los pasos para tu app.';

  @override
  String get assistantsPhoneStepSync => 'Sincroniza con este teléfono';

  @override
  String get assistantsPhoneStepSyncBody =>
      'Para que lo que añada un asistente llegue aquí.';

  @override
  String assistantsPhoneSyncingWith(String device) {
    return 'Sincronizando con $device';
  }

  @override
  String get assistantsPhoneSyncOn => 'La sincronización está activada';

  @override
  String get assistantsPhoneSetUpSync => 'Configurar sincronización';

  @override
  String get assistantsPhoneSendLink => 'Enviar el enlace a mi ordenador';

  @override
  String assistantsPhoneShareText(String url) {
    return 'Configura los asistentes de IA para Trayzero: $url';
  }

  @override
  String get assistantsPhoneShareSubject =>
      'Configurar asistentes de IA en Trayzero';

  @override
  String get assistantsPhoneOpenGuide => 'Abrir la guía';

  @override
  String get assistantsPhoneShareFailed =>
      'No se pudo compartir el enlace. Abre la guía.';

  @override
  String get assistantsPhoneLabel =>
      'Los elementos que añadió un asistente muestran su nombre hasta que los aclaras.';

  @override
  String addedByLabel(String app) {
    return 'Añadido por $app';
  }

  @override
  String get assistantsAccessChange => 'Leer y cambiar';

  @override
  String get assistantsAccessChangeBody =>
      'También cambiar elementos y añadir proyectos. Tú revisas antes cada cambio.';

  @override
  String get assistantsCanChange => 'Cambiar';

  @override
  String get assistantsCanChangeBody =>
      'Completar, mover, fechar y editar elementos, y añadir proyectos, si lo permites. Tú revisas antes cada cambio, salvo que lo desactives.';

  @override
  String assistantsReviewTitle(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app quiere hacer $count cambios',
      one: '$app quiere hacer $count cambio',
    );
    return '$_temp0';
  }

  @override
  String assistantsReviewSays(String app) {
    return '$app dice';
  }

  @override
  String get assistantsReviewHint =>
      'Nada cambia hasta que lo apliques. Sin respuesta en 2 minutos, los cambios se rechazan.';

  @override
  String assistantsReviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aplicar $count cambios',
      one: 'Aplicar $count cambio',
    );
    return '$_temp0';
  }

  @override
  String get assistantsReviewDecline => 'Rechazar todo';

  @override
  String assistantsReviewFromTo(String field, String from, String to) {
    return '$field: de $from a $to';
  }

  @override
  String get assistantsReviewShowAll => 'Ver todo';

  @override
  String get assistantsReviewShowLess => 'Ver menos';

  @override
  String assistantsChangesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios aplicados.',
      one: '$count cambio aplicado.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesNotApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron aplicar $count cambios.',
      one: 'No se pudo aplicar $count cambio.',
    );
    return '$_temp0';
  }

  @override
  String assistantsChangesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios se mantuvieron: los has editado después.',
      one: '$count cambio se mantuvo: lo has editado después.',
    );
    return '$_temp0';
  }

  @override
  String assistantsMenuInUse(String apps) {
    return 'Trayzero · en uso por $apps';
  }

  @override
  String get assistantsMenuOpen => 'Abrir Trayzero';

  @override
  String get assistantsMenuQuit => 'Salir de Trayzero';

  @override
  String get quickCaptureSettingsGroup => 'Capturar desde cualquier lugar';

  @override
  String get showInMenuBar => 'Mostrar en la barra de menús';

  @override
  String get showInMenuBarDescription =>
      'Captura desde el icono de la barra de menús. Al cerrar la ventana, Trayzero sigue abierto allí.';

  @override
  String get captureShortcut => 'Atajo de captura';

  @override
  String captureShortcutDescription(String shortcut) {
    return '$shortcut abre el cuadro de captura desde cualquier app';
  }

  @override
  String captureShortcutUnavailable(String shortcut) {
    return 'Otra app usa $shortcut. Elige otro atajo.';
  }

  @override
  String get changeCaptureShortcut => 'Cambiar atajo…';

  @override
  String get recordShortcutTitle => 'Nuevo atajo de captura';

  @override
  String get recordShortcutBody =>
      'Pulsa el nuevo atajo, con ⌘, ⌥ o ⌃. Esc cancela.';

  @override
  String get useDefaultShortcut => 'Usar el predeterminado';

  @override
  String get quickCaptureAdded => 'Añadido a la bandeja de entrada';

  @override
  String get openTrayzero => 'Abrir Trayzero';

  @override
  String get quitTrayzero => 'Salir de Trayzero';

  @override
  String get batchSetContext => 'Definir contexto…';

  @override
  String get batchMoveToSomeday => 'Mover a Algún día / Tal vez';

  @override
  String get batchMoveToNextActions => 'Mover a Próximas acciones';

  @override
  String get batchClearSelection => 'Borrar selección';

  @override
  String get batchDeleteConfirmBody =>
      'Se mueven a la papelera. Puedes deshacerlo justo después.';

  @override
  String batchDetachedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se quitaron $count elementos de sus proyectos.',
      one: 'Se quitó $count elemento de su proyecto.',
    );
    return '$_temp0';
  }

  @override
  String batchContextSetSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Contexto definido para $count elementos.',
      one: 'Contexto definido para $count elemento.',
    );
    return '$_temp0';
  }

  @override
  String batchDeferredSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos diferidos.',
      one: '$count elemento diferido.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos movidos al $date.',
      one: '$count elemento movido al $date.',
    );
    return '$_temp0';
  }

  @override
  String batchRescheduledTimesKeptSnackbar(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos movidos al $date. Se mantienen las horas.',
      one: '$count elemento movido al $date. Se mantiene la hora.',
    );
    return '$_temp0';
  }

  @override
  String batchActionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Acciones para $count elementos seleccionados',
      one: 'Acciones para $count elemento seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get menuCheckForUpdates => 'Buscar actualizaciones…';

  @override
  String get menuFile => 'Archivo';

  @override
  String get menuEdit => 'Edición';

  @override
  String get menuView => 'Visualización';

  @override
  String get menuGo => 'Ir';

  @override
  String get menuWindow => 'Ventana';

  @override
  String get menuHelp => 'Ayuda';

  @override
  String get menuSpeech => 'Voz';

  @override
  String get menuCloseWindow => 'Cerrar ventana';

  @override
  String get menuRedo => 'Rehacer';

  @override
  String get menuCut => 'Cortar';

  @override
  String get menuCopy => 'Copiar';

  @override
  String get menuPaste => 'Pegar';

  @override
  String get menuSelectAll => 'Seleccionar todo';

  @override
  String get syncLanNearby => 'Sincronizar con dispositivos cercanos';

  @override
  String get syncLanNearbyHelp =>
      'Conecta tus teléfonos o un Mac en la misma red Wi-Fi. Mantén Trayzero abierto en ambos dispositivos mientras se sincronizan.';

  @override
  String get syncLanShowQr => 'Mostrar un código QR';

  @override
  String get syncLanShowQrHelp =>
      'Empieza en el teléfono que mantendrás abierto para sincronizar.';

  @override
  String get syncLanScanQr => 'Escanear un código QR';

  @override
  String get syncLanUseSharedFolder => 'Usar una carpeta compartida';

  @override
  String get syncLanNearbyScanHint =>
      'Apunta la cámara al código de vinculación que muestra Trayzero en el otro dispositivo.';

  @override
  String get syncLanNearbyConnecting => 'Conectando con el otro dispositivo…';

  @override
  String get syncLanSavingBackup => 'Guardando primero una copia de seguridad…';

  @override
  String get syncLanNearbyConnectHelp =>
      'Mantén Trayzero abierto en el dispositivo que muestra el código.';

  @override
  String get syncLanNearbyFirstSyncHelp =>
      'Mantén Trayzero abierto en ambos dispositivos mientras intercambian sus listas.';

  @override
  String get syncLanNearbyExpiredHelp =>
      'Renueva el código en el dispositivo que lo muestra y escanea el código nuevo.';

  @override
  String get syncLanNearbyJoinFailed =>
      'Mantén Trayzero abierto en el dispositivo que muestra el código y comprueba que ambos dispositivos están en la misma red Wi-Fi. Permite el acceso a la red local si se solicita y prueba con un código nuevo.';

  @override
  String get syncLanNearbyPairIssue =>
      'No se pudo conectar con el otro dispositivo';

  @override
  String get syncLanPhoneQrHint =>
      'En el otro teléfono, abre Trayzero → Sincronizar dispositivos y toca Escanear un código QR. Mantén Trayzero abierto aquí siempre que tus dispositivos necesiten sincronizarse.';

  @override
  String get syncLanMacQrHint =>
      'En el otro dispositivo, abre Trayzero → Sincronizar dispositivos y toca Escanear un código QR o Conectar con un Mac. En Android también puedes escanear con la cámara.';

  @override
  String get syncLanPhoneHostUnavailable =>
      'No se pudo iniciar la sincronización por Wi-Fi en este teléfono. Conéctate a una red Wi-Fi y permite que Trayzero use la red local en los ajustes de la app.';

  @override
  String get syncLanPhoneHostStatus =>
      'Mantén Trayzero abierto en este teléfono siempre que tus dispositivos necesiten sincronizarse.';

  @override
  String get syncLanOtherPhone =>
      'teléfono que muestra el código de vinculación';

  @override
  String get syncLanPhoneRemoveHelp =>
      'Este dispositivo dejará de sincronizarse a través de este teléfono. Conserva las listas que ya tiene.';

  @override
  String get syncLanNearbyPairAgainHelp =>
      'Tus listas se quedan en este dispositivo. Abre la configuración para escanear un código nuevo del dispositivo con el que quieres sincronizar.';

  @override
  String get syncLanNearbyStopHostingHelp =>
      'Los demás dispositivos dejarán de sincronizarse a través de este. Cada dispositivo conserva sus listas.';

  @override
  String get syncLanNearbyReconnectFailed =>
      'Usa un código de vinculación nuevo del dispositivo con el que vinculaste al principio y comprueba que ambos están en la misma red Wi-Fi.';

  @override
  String get assistantsLimitsHeading => 'Límites para todas las apps';

  @override
  String get assistantsHiddenAreas => 'Áreas ocultas';

  @override
  String get assistantsHiddenAreasNone =>
      'Ninguna. Las apps de IA ven todas las áreas.';

  @override
  String assistantsHiddenAreasSome(String areas) {
    return 'Ocultas para las apps de IA: $areas';
  }

  @override
  String get assistantsHiddenAreasNoAreas => 'Aún no tienes áreas.';

  @override
  String get assistantsHiddenAreasBody =>
      'Las apps de IA no ven nada de las áreas que marques aquí: ni elementos, ni proyectos, ni notas, ni Referencia. Los elementos y proyectos sin área siguen visibles.';

  @override
  String assistantsHiddenAreaLost(String area) {
    return 'El área oculta «$area» se borró o se sustituyó, así que puede que lo que contenía ya no tenga área. Para que siga siendo privado, las apps de IA no ven nada que no tenga su propia área.';
  }

  @override
  String get assistantsHiddenAreaLostShow => 'Mostrar lo que no tiene área';

  @override
  String get assistantsHiddenAreaDelete =>
      'Esta área está oculta para las apps de IA. Cuando la borres, no verán nada que no tenga su propia área hasta que lo cambies en Asistentes de IA.';

  @override
  String get assistantsAskFirst => 'Preguntar antes de los cambios';

  @override
  String get assistantsAskFirstOn =>
      'Revisas los cambios antes de que se hagan.';

  @override
  String assistantsAskFirstSome(String apps) {
    return 'Revisas los cambios antes de que se hagan, salvo los de $apps.';
  }

  @override
  String get assistantsAskFirstOff =>
      'Los cambios se hacen al momento. Puedes deshacerlos en Actividad reciente.';

  @override
  String get assistantsAskFirstNoApps =>
      'Revisas los cambios antes de que se hagan. Ahora ninguna app conectada puede cambiar elementos.';

  @override
  String assistantsAskFirstApp(String app) {
    return 'Preguntar antes de los cambios de $app';
  }

  @override
  String get assistantsAskOffTitle => '¿Hacer cambios sin preguntar?';

  @override
  String assistantsAskOffTitleApp(String app) {
    return '¿Dejar que $app haga cambios sin preguntar?';
  }

  @override
  String get assistantsAskOffBody =>
      'Los elementos se cambian y los proyectos se añaden al momento, sin que lo veas antes. Si el asistente se equivoca, o sigue instrucciones ocultas en un texto que leyó, te enterarás después. Todo aparece en Actividad reciente, donde puedes deshacerlo durante 30 días. Las apps de IA siguen sin poder borrar nada, y una app que conectes más adelante preguntará primero.';

  @override
  String get assistantsAskOffConfirm => 'No preguntar';

  @override
  String assistantsDontAskAgain(String app) {
    return 'No volver a preguntar por $app';
  }

  @override
  String get assistantsDontAskAgainBody =>
      'Desde ahora sus cambios se hacen al momento, sin que los veas antes. Puedes deshacerlos en Actividad reciente y volver a activar la pregunta en Asistentes de IA.';

  @override
  String get assistantsIncludeNotes => 'Incluir notas';

  @override
  String get assistantsIncludeNotesOn =>
      'Las apps de IA pueden leer y buscar notas, resultados de proyectos y nombres de adjuntos.';

  @override
  String get assistantsIncludeNotesOff =>
      'Las apps de IA reciben títulos, fechas, contextos y proyectos, pero no notas, resultados de proyectos ni nombres de adjuntos.';

  @override
  String assistantsApproveHidden(String areas) {
    return 'No verá estas áreas ocultas: $areas.';
  }

  @override
  String get assistantsApproveNoneHidden =>
      'No hay áreas ocultas. Puedes ocultar algunas en Ajustes, en Asistentes de IA.';

  @override
  String assistantsNotice(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app hizo $count cambios.',
      one: '$app hizo $count cambio.',
    );
    return '$_temp0';
  }

  @override
  String get assistantsActivity => 'Actividad reciente';

  @override
  String get assistantsActivityBody =>
      'Lo que las apps de IA leyeron y cambiaron. Se guarda 30 días, solo en este ordenador.';

  @override
  String get assistantsActivityEmpty => 'Nada todavía.';

  @override
  String get assistantsActivityAll => 'Mostrar toda la actividad';

  @override
  String get assistantsActivityClear => 'Borrar actividad';

  @override
  String get assistantsActivityClearTitle => '¿Borrar la actividad?';

  @override
  String get assistantsActivityClearBody =>
      'Esto vacía la lista. Tus elementos quedan como están, y los cambios de las apps de IA ya no se podrán deshacer desde aquí.';

  @override
  String assistantsActivityRead(String list) {
    return 'Leyó: $list';
  }

  @override
  String get assistantsActivityReviewSummary => 'Resumen de revisión';

  @override
  String assistantsActivitySearch(String query) {
    return 'Buscó «$query»';
  }

  @override
  String assistantsActivitySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count búsquedas',
      one: '$count búsqueda',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '$count elemento',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityReadProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proyectos',
      one: '$count proyecto',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityCaptured(String title) {
    return 'Capturó «$title»';
  }

  @override
  String assistantsActivityCapturedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Capturó $count elementos',
      one: 'Capturó $count elemento',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityChanged(String title) {
    return 'Cambió «$title»';
  }

  @override
  String assistantsActivityChangedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hizo $count cambios',
      one: 'Hizo $count cambio',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityProject(String title) {
    return 'Añadió el proyecto «$title»';
  }

  @override
  String assistantsActivityWanted(String title) {
    return 'Quiso cambiar «$title»';
  }

  @override
  String assistantsActivityWantedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quiso hacer $count cambios',
      one: 'Quiso hacer $count cambio',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityWantedProject(String title) {
    return 'Quiso añadir el proyecto «$title»';
  }

  @override
  String get assistantsActivityDeclined => 'Lo rechazaste';

  @override
  String get assistantsActivityTimedOut =>
      'Sin respuesta a tiempo, nada cambió';

  @override
  String get assistantsActivityWithdrawn =>
      'Retirado antes de que respondieras, nada cambió';

  @override
  String get assistantsActivityNotApplied => 'No se pudo aplicar';

  @override
  String assistantsActivityApplied(int applied, int total) {
    return '$applied de $total aplicados';
  }

  @override
  String get assistantsActivityUndone => 'Deshecho';

  @override
  String assistantsActivityPartlyUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deshecho en parte: $count se mantuvieron, editados después',
      one: 'Deshecho en parte: $count se mantuvo, editado después',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces',
      one: '$count vez',
    );
    return '$_temp0';
  }

  @override
  String assistantsActivityUndoFor(String what) {
    return 'Deshacer: $what';
  }

  @override
  String get assistantsActivityCantUndo => 'Esto ya no se puede deshacer.';

  @override
  String get projectsFindHint => 'Buscar un proyecto';

  @override
  String projectNextShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones',
      one: '$count acción',
    );
    return '$_temp0';
  }

  @override
  String get projectPickerRecent => 'Recientes';

  @override
  String projectPickerCreateNamed(String name) {
    return 'Crear el proyecto «$name»';
  }

  @override
  String get projectPickerNotActive => 'No activos';

  @override
  String get projectPickerNotActiveHint =>
      'Activa un proyecto para mover elementos a él.';

  @override
  String dayLineMoreChip(int count, String start, String end) {
    return '+$count · $start–$end';
  }

  @override
  String dayLineMoreLabel(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos más, de $start a $end',
      one: '$count elemento más, de $start a $end',
    );
    return '$_temp0';
  }

  @override
  String dayLineClusterTitle(int count, String start, String end) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos · $start–$end',
      one: '$count elemento · $start–$end',
    );
    return '$_temp0';
  }

  @override
  String get dayLineOpenCalendar => 'Abrir en Calendario';

  @override
  String dayLineNotDone(String time) {
    return '$time · sin hacer';
  }

  @override
  String get doDueGroupTitle => 'Vencimientos';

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
      other: '$count días de retraso',
      one: '$count día de retraso',
    );
    return '$_temp0';
  }

  @override
  String dueMissedSince(String date) {
    return 'Sin hacer desde el $date';
  }

  @override
  String get dueSinceYesterday => 'desde ayer';

  @override
  String dueSinceTime(String time) {
    return 'desde $time';
  }

  @override
  String get doPinnedNow => 'Ahora';

  @override
  String doPinnedNowUntil(String time) {
    return 'Ahora, hasta $time';
  }

  @override
  String doPinnedNextIn(String duration) {
    return 'en $duration';
  }

  @override
  String doHeaderActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones',
      one: '$count acción',
      zero: 'Sin acciones',
    );
    return '$_temp0';
  }

  @override
  String doHeaderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vencen',
      one: '$count vence',
    );
    return '$_temp0';
  }

  @override
  String get updatesAutomaticTitle => 'Buscar actualizaciones automáticamente';

  @override
  String get updatesAutomaticSubtitle =>
      'Una vez al día, Trayzero consulta a trayzero.app cuál es la última versión. No se envía nada sobre ti ni sobre tus listas.';

  @override
  String get updatesCheckNow => 'Buscar actualizaciones';

  @override
  String get updatesChecking => 'Comprobando…';

  @override
  String get updatesUpToDate => 'Tienes la última versión';

  @override
  String get updatesCheckFailed =>
      'No se pudieron buscar actualizaciones. Inténtalo más tarde.';

  @override
  String updateAvailableTitle(String version) {
    return 'Trayzero $version está disponible';
  }

  @override
  String get updateAvailableBody =>
      'Descarga la nueva versión y ábrela para instalarla.';

  @override
  String get updateCriticalBody =>
      'Esta actualización corrige un problema importante. Instálala pronto.';

  @override
  String get updateDownload => 'Descargar';

  @override
  String get updateSkipVersion => 'Omitir esta versión';

  @override
  String get updateLater => 'Más tarde';

  @override
  String get updateReleaseNotes => 'Notas de la versión';

  @override
  String get filterContextAll => 'Todos';

  @override
  String get filterClearContext => 'Quitar filtro de contexto';

  @override
  String get filterArea => 'Área';

  @override
  String get filterAreaAll => 'Todas';

  @override
  String filterShownOfTotal(int shown, int total) {
    return 'Mostrando $shown de $total';
  }

  @override
  String get filterAddedBy => 'Añadido por';

  @override
  String filterAddedByValue(String who) {
    return 'Añadido por: $who';
  }

  @override
  String get filterAddedByAnyone => 'Cualquiera';

  @override
  String get filterAddedByMe => 'Mí';

  @override
  String get filterAddedByAssistants => 'Asistentes';

  @override
  String get filterShowAll => 'Mostrar todo';

  @override
  String get filterNothingAddedByYou => 'No has añadido nada aquí';

  @override
  String get inboxSelectThese => 'Seleccionar estos';

  @override
  String engageUpcomingStarts(String date) {
    return 'empieza el $date';
  }

  @override
  String get itemRowNoEstimate => 'Sin estimación de tiempo';

  @override
  String get projectsSortTooltip => 'Ordenar proyectos';

  @override
  String projectsSortButton(String order) {
    return 'Ordenar: $order';
  }

  @override
  String get projectsSortName => 'Nombre';

  @override
  String get projectsSortRecent => 'Modificados recientemente';

  @override
  String get checklistTitle => 'Lista de comprobación';

  @override
  String checklistProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get checklistAdd => 'Añadir lista de comprobación';

  @override
  String get checklistAddItem => 'Añadir elemento';

  @override
  String get checklistNewItem => 'Nuevo elemento';

  @override
  String get checklistRemoveItem => 'Quitar elemento';

  @override
  String get checklistItemRemoved => 'Elemento quitado.';

  @override
  String get checklistUntickAll => 'Desmarcar todo';

  @override
  String get checklistDelete => 'Eliminar lista';

  @override
  String get checklistDeleted => 'Lista eliminada.';

  @override
  String get checklistTurnIntoProject => 'Convertir en proyecto';

  @override
  String checklistBecameProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Convertido en un proyecto con $count acciones.',
      one: 'Convertido en un proyecto con $count acción.',
    );
    return '$_temp0';
  }

  @override
  String checklistFromNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Convertir $count líneas en una lista',
      one: 'Convertir $count línea en una lista',
    );
    return '$_temp0';
  }

  @override
  String get checklistFromNotesDone => 'Pasado de las notas a la lista.';

  @override
  String get checklistAllTicked => 'Todo marcado.';

  @override
  String get checklistShow => 'Mostrar lista';

  @override
  String get checklistHide => 'Ocultar lista';
}
