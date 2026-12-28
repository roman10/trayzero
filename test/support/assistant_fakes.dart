import 'dart:async';
import 'dart:convert';

import 'package:cleartray/application/assistant/assistant_activity_log.dart';
import 'package:cleartray/application/assistant/assistant_changes.dart';
import 'package:cleartray/application/assistant/assistant_library.dart';
import 'package:cleartray/application/assistant/assistant_reviews.dart';
import 'package:cleartray/application/assistant/assistant_tools.dart';
import 'package:cleartray/application/assistant/assistant_writes.dart';
import 'package:cleartray/application/capture_item.dart';
import 'package:cleartray/application/complete_item.dart';
import 'package:cleartray/application/create_project.dart';
import 'package:cleartray/application/delete_item.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/application/set_today_focus.dart';
import 'package:cleartray/application/trash_item.dart';
import 'package:cleartray/core/assistant_platform.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/assistant_activity_repository.dart';
import 'package:cleartray/data/repositories/assistant_limits_repository.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:dart_mcp/client.dart';
import 'package:dart_mcp/stdio.dart';
import 'package:stream_channel/stream_channel.dart';

import 'fakes.dart';

/// [AssistantLibrary] over [db], as the app wires it.
AssistantLibrary assistantLibraryFor(AppDatabase db, Clock clock) =>
    AssistantLibrary(
      database: db,
      items: ItemRepository(db, clock),
      projects: ProjectRepository(db),
      contexts: ContextRepository(db),
      areas: AreaRepository(db),
      tags: TagRepository(db),
      checklists: ChecklistRepository(db, FixedIdGenerator()),
      sections: ProjectSectionRepository(db),
      attachments: AttachmentRepository(db, clock, FixedIdGenerator()),
      reviews: ReviewRepository(db),
      limits: AssistantLimitsRepository(db),
    );

/// [AssistantTools] over [db], as the app wires them.
AssistantTools assistantToolsFor(
  AppDatabase db,
  Clock clock, {
  bool todayEnabled = false,
  IdGenerator? ids,
}) => AssistantTools(
  library: assistantLibraryFor(db, clock),
  captureItem: CaptureItem(
    items: ItemRepository(db, clock),
    clock: clock,
    ids: ids ?? FixedIdGenerator(),
  ),
  clock: clock,
  todayEnabled: () => todayEnabled,
);

/// [AssistantActivityLog] over [db]. It saves at once unless told otherwise.
AssistantActivityLog assistantLogFor(
  AppDatabase db,
  Clock clock, {
  Duration saveEvery = Duration.zero,
}) => AssistantActivityLog(
  activity: AssistantActivityRepository(db),
  clock: clock,
  saveEvery: saveEvery,
);

/// [AssistantWrites] over [db], as the app wires them.
AssistantWrites assistantWritesFor(
  AppDatabase db,
  Clock clock, {
  required AssistantChanges changes,
  AssistantActivityLog? log,
}) => AssistantWrites(
  database: db,
  activity: AssistantActivityRepository(db),
  log: log ?? assistantLogFor(db, clock),
  changes: () => changes,
  clock: clock,
);

/// [AssistantReviews] whose answers go through [writes], as in the app.
AssistantReviews assistantReviewsFor(
  AssistantWrites writes, {
  Duration timeout = const Duration(minutes: 2),
}) => AssistantReviews(
  apply: writes.applyReviewed,
  closed: (call, state) => unawaited(writes.closed(call, state)),
  timeout: timeout,
);

/// [AssistantChanges] over [db], as the app wires them.
AssistantChanges assistantChangesFor(
  AppDatabase db,
  Clock clock, {
  bool Function()? todayEnabled,
  FakeNotificationScheduler? scheduler,
  IdGenerator? idGenerator,
}) {
  final items = ItemRepository(db, clock);
  final projects = ProjectRepository(db);
  final reminders = scheduler ?? FakeNotificationScheduler();
  final ids = idGenerator ?? FixedIdGenerator();
  final save = SaveItem(items: items, scheduler: reminders, clock: clock);
  return AssistantChanges(
    database: db,
    items: items,
    projects: projects,
    sections: ProjectSectionRepository(db),
    contexts: ContextRepository(db),
    areas: AreaRepository(db),
    saveItem: save,
    completeItem: CompleteItem(
      items: items,
      scheduler: reminders,
      clock: clock,
      saveItem: save,
    ),
    undoComplete: UndoComplete(
      items: items,
      saveItem: save,
    ),
    setTodayFocus: SetTodayFocus(items: items, clock: clock),
    createProject: CreateProject(
      database: db,
      projects: projects,
      saveItem: save,
      clock: clock,
      ids: ids,
    ),
    trashItem: TrashItem(items: items, scheduler: reminders, clock: clock),
    library: assistantLibraryFor(db, clock),
    deleteItem: DeleteItem(
      items: items,
      attachments: AttachmentRepository(db, clock, ids),
      scheduler: reminders,
    ),
    clock: clock,
    todayEnabled: todayEnabled ?? () => true,
  );
}

/// The `app.trayzero/assistant` channel, in memory.
final class FakeAssistantPlatform implements AssistantPlatform {
  FakeAssistantPlatform({
    this.state = const AssistantPlatformState(
      enabled: false,
      socketPath: '/tmp/trayzero-test.sock',
      helperPath: '/Applications/Trayzero.app/Contents/Helpers/trayzero-mcp',
      available: true,
    ),
  });

  AssistantPlatformState state;
  final connections = <({int count, List<String> clients})>[];
  final labels = <Map<String, String>>[];
  var windowShown = 0;

  @override
  bool get supported => true;

  @override
  Future<AssistantPlatformState> getState() async => state;

  @override
  Future<AssistantPlatformState> setEnabled(bool enabled) async =>
      state = AssistantPlatformState(
        enabled: enabled,
        backgroundLaunch: state.backgroundLaunch,
        socketPath: state.socketPath,
        helperPath: state.helperPath,
        available: state.available,
        unavailableReason: state.unavailableReason,
      );

  @override
  Future<void> setConnections(int count, List<String> clients) async =>
      connections.add((count: count, clients: clients));

  @override
  Future<void> showWindow() async => windowShown++;

  @override
  Future<void> setStatusLabels({
    required String inUse,
    required String open,
    required String quit,
  }) async => labels.add({'inUse': inUse, 'open': open, 'quit': quit});
}

/// A transport whose connections are made by the test.
final class FakeAssistantTransport implements AssistantTransport {
  final bound = <String>[];
  _FakeEndpoint? _endpoint;

  @override
  Future<AssistantEndpoint> bind(String address) async {
    bound.add(address);
    return _endpoint = _FakeEndpoint();
  }

  bool get listening => _endpoint != null && !_endpoint!.closed;

  /// Connects like the helper: an optional hello line, then MCP.
  ServerConnection connect(
    MCPClient client, {
    String? parentPath,
    bool hello = true,
  }) => client.connectServer(open(parentPath: parentPath, hello: hello));

  /// The client's end of a new connection.
  StreamChannel<String> open({String? parentPath, bool hello = true}) {
    final toServer = StreamController<List<int>>();
    final toClient = StreamController<List<int>>();
    if (hello) {
      toServer.add(
        utf8.encode(
          '${jsonEncode({'trayzeroHelper': 1, 'parentPath': ?parentPath})}\n',
        ),
      );
    }
    _endpoint!._connections.add(
      _FakeConnection(toServer.stream, toClient.sink),
    );
    return stdioChannel(input: toClient.stream, output: toServer.sink);
  }
}

final class _FakeEndpoint implements AssistantEndpoint {
  final _connections = StreamController<AssistantConnection>();
  var closed = false;

  @override
  Stream<AssistantConnection> get connections => _connections.stream;

  @override
  Future<void> close() async {
    closed = true;
    await _connections.close();
  }
}

final class _FakeConnection implements AssistantConnection {
  _FakeConnection(this.input, this.output);
  @override
  final Stream<List<int>> input;
  @override
  final StreamSink<List<int>> output;
}

/// Initializes [connection] as the app named [name].
Future<InitializeResult> initializeAs(
  ServerConnection connection,
  String name,
) async {
  final result = await connection.initialize(
    InitializeRequest(
      protocolVersion: ProtocolVersion.latestSupported,
      capabilities: ClientCapabilities(),
      clientInfo: Implementation(name: name, version: '1.0'),
    ),
  );
  connection.notifyInitialized();
  return result;
}

/// Calls [tool] and decodes its JSON text, or returns the error text.
Future<Object?> callJson(
  ServerConnection connection,
  String tool, [
  Map<String, Object?> arguments = const {},
]) async {
  final result = await connection.callTool(
    CallToolRequest(name: tool, arguments: arguments),
  );
  final text = (result.content.single as TextContent).text;
  if (result.isError == true) return ('error', text);
  return jsonDecode(text);
}
