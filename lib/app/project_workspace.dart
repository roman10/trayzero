import 'package:material_ui/material_ui.dart';

import '../core/platform_capabilities.dart';
import '../features/common/adaptive_workspace.dart';
import '../features/projects/project_detail_screen.dart';
import '../features/projects/projects_screen.dart';
import '../features/shell/desktop_toolbar.dart' show DesktopShellScope;

/// The room a project needs beside the Projects list (see
/// [AdaptiveWorkspace]).
const projectWorkspaceWidth = 560.0;

/// A project's page. Beside the desktop sidebar the project has the page to
/// itself, its outline taking the room: the sidebar already lists the
/// projects, and Back or the sidebar's Projects row return to their table.
/// Elsewhere it opens beside the Projects list when the window has room.
/// Its outline saves its outcome before the window leaves it (see
/// `readyToLeavePage`).
class ProjectWorkspace extends StatefulWidget {
  const ProjectWorkspace({
    required this.projectId,
    required this.initialScrollOffset,
    super.key,
  });

  final String projectId;
  final double initialScrollOffset;

  @override
  State<ProjectWorkspace> createState() => _ProjectWorkspaceState();
}

class _ProjectWorkspaceState extends State<ProjectWorkspace> {
  /// Keeps the project, and what is being typed in it, when a resize moves
  /// it between the page alone and the page beside the Projects list.
  final _detail = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final detail = KeyedSubtree(
      key: _detail,
      child: ProjectDetailScreen(
        key: ValueKey(widget.projectId),
        projectId: widget.projectId,
      ),
    );
    if (isDesktop && DesktopShellScope.isActive(context)) return detail;
    return AdaptiveWorkspace(
      primary: ProjectsScreen(
        selectedProjectId: widget.projectId,
        showBackButton: false,
        initialScrollOffset: widget.initialScrollOffset,
      ),
      detail: detail,
    );
  }
}
