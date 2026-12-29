import 'package:material_ui/material_ui.dart';

import '../../core/platform_capabilities.dart';

/// Height of a desktop menu item at 1x text.
const desktopMenuItemHeight = 30.0;

/// A popup menu item that is the compact size desktop menus use (30px, from
/// the theme's 13px text) on macOS, Windows and Linux, and the Material 48px
/// item on phones and tablets.
///
/// Use it, with [AppMenuDivider], wherever a popup menu is built; the rest
/// of the desktop menu style (shape, padding, text) is in the app theme.
class AppMenuItem<T> extends PopupMenuItem<T> {
  AppMenuItem({
    required super.child,
    super.value,
    super.onTap,
    super.enabled,
    super.key,
  }) : super(
         height: isDesktop ? desktopMenuItemHeight : kMinInteractiveDimension,
         padding: isDesktop
             ? const EdgeInsets.symmetric(horizontal: 12)
             : const EdgeInsets.symmetric(horizontal: 16),
       );
}

/// A separator between groups of menu items.
class AppMenuDivider<T> extends PopupMenuDivider {
  AppMenuDivider({super.key}) : super(height: isDesktop ? 9 : 16);
}

/// A menu item with a check on the current choice: the compact item beside
/// a 20px check slot on desktop, Material's [CheckedPopupMenuItem] on phones
/// and tablets.
PopupMenuEntry<T> appCheckedMenuItem<T>({
  required T value,
  required bool checked,
  required Widget child,
  Key? key,
}) {
  if (!isDesktop) {
    return CheckedPopupMenuItem<T>(
      key: key,
      value: value,
      checked: checked,
      child: child,
    );
  }
  return AppMenuItem<T>(
    key: key,
    value: value,
    child: Builder(
      builder: (context) => Semantics(
        checked: checked,
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: checked
                  ? Icon(
                      Icons.check,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
            ),
            Flexible(child: child),
          ],
        ),
      ),
    ),
  );
}
