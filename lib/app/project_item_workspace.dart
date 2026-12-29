import 'package:material_ui/material_ui.dart';

import '../core/platform_capabilities.dart';
import '../features/projects/project_detail_screen.dart';
import '../features/projects/project_items_pane.dart';
import 'item_workspace.dart';

/// A project's item open beside the project. On desktop the project outline
/// stays live beside the inspector, as Do does; elsewhere the pane lists the
/// project's items and only selects.
class ProjectItemWorkspace extends StatelessWidget {
  const ProjectItemWorkspace({
    required this.itemId,
    required this.projectId,
    super.key,
  });
  final String itemId;
  final String projectId;

  /// The least width of the project beside the item.
  static double get primaryWidth => isDesktop ? 440 : 240;

  @override
  Widget build(BuildContext context) => ItemWorkspace(
    itemId: itemId,
    queryParameters: {
      'project': projectId,
      if (isDesktop) 'workspace': 'project',
    },
    navigationLocation: '/projects',
    minPrimaryWidth: primaryWidth,
    primaryBuilder: (select, _) => isDesktop
        ? ProjectDetailScreen(
            projectId: projectId,
            onOpenItem: select,
            selectedItemId: itemId,
          )
        : ProjectItemsPane(
            projectId: projectId,
            selectedItemId: itemId,
            onSelected: select,
          ),
  );
}
