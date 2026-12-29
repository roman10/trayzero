import 'package:material_ui/material_ui.dart';

import '../../core/platform_capabilities.dart';

/// Widest a desktop sheet dialog grows; matches a comfortable reading column.
const double adaptiveSheetDialogMaxWidth = 520;

/// Tallest a desktop sheet dialog grows, so long lists scroll inside it.
const double adaptiveSheetDialogMaxHeight = 720;

/// Shows [builder]'s content as a modal bottom sheet on phones and tablets
/// and as a centered dialog on native desktop.
///
/// The choice follows the platform ([isDesktop]), never the window size, so
/// a tablet keeps exactly the bottom sheet it had. On mobile every argument
/// goes to [showModalBottomSheet] unchanged, with the same defaults.
///
/// On desktop the sheet-only options ([isScrollControlled], [enableDrag],
/// [showDragHandle], [useSafeArea]) do not apply: the dialog has no drag
/// handle, is bounded by [adaptiveSheetDialogMaxWidth] and
/// [adaptiveSheetDialogMaxHeight], and closes on Esc or a barrier tap when
/// [isDismissible]. `Navigator.pop(context, value)` from inside the content
/// completes the returned future in both forms.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  bool isScrollControlled = false,
  bool useRootNavigator = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool? showDragHandle,
  bool useSafeArea = false,
  RouteSettings? routeSettings,
  bool? requestFocus,
}) {
  if (!isDesktop) {
    return showModalBottomSheet<T>(
      context: context,
      builder: builder,
      backgroundColor: backgroundColor,
      isScrollControlled: isScrollControlled,
      useRootNavigator: useRootNavigator,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      showDragHandle: showDragHandle,
      useSafeArea: useSafeArea,
      routeSettings: routeSettings,
      requestFocus: requestFocus,
    );
  }
  return showDialog<T>(
    context: context,
    barrierDismissible: isDismissible,
    // Same navigator as the sheet would use, so content that pops through an
    // outer context still closes this route.
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    requestFocus: requestFocus,
    builder: (dialogContext) => AdaptiveSheetDialog(
      backgroundColor: backgroundColor,
      child: Builder(builder: builder),
    ),
  );
}

/// The desktop frame for sheet content: a rounded, bounded [Dialog].
class AdaptiveSheetDialog extends StatelessWidget {
  const AdaptiveSheetDialog({
    required this.child,
    this.backgroundColor,
    super.key,
  });

  final Widget child;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: backgroundColor,
    clipBehavior: Clip.antiAlias,
    insetPadding: const EdgeInsets.all(24),
    constraints: const BoxConstraints(
      minWidth: 280,
      maxWidth: adaptiveSheetDialogMaxWidth,
      maxHeight: adaptiveSheetDialogMaxHeight,
    ),
    child: Padding(
      // Sheet content assumes a drag handle above it; keep that breathing
      // room without drawing a handle nobody can drag.
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: child,
    ),
  );
}
