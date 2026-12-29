import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;

extension AppFinders on CommonFinders {
  /// Finds widgets by their tooltip. Use this, not [CommonFinders.byTooltip]:
  /// that one looks for the `Tooltip` of `package:flutter/material.dart`, and
  /// misses those of `package:material_ui` that are left out of semantics.
  /// Otherwise the two find the same widgets.
  Finder tooltip(Pattern message, {bool skipOffstage = true}) {
    bool matches(String text) =>
        message is RegExp ? message.hasMatch(text) : text == message;
    return byWidgetPredicate(
      (widget) => switch (widget) {
        // Such a tooltip gives its message to no RawTooltip.
        Tooltip(:final excludeFromSemantics, :final message, :final richMessage)
            when (excludeFromSemantics ?? false) ||
                (message ?? richMessage!.toPlainText()).isEmpty =>
          matches(message ?? richMessage!.toPlainText()),
        RawTooltip(:final semanticsTooltip) => matches(semanticsTooltip ?? ''),
        _ => false,
      },
      description: 'widget with tooltip "$message"',
      skipOffstage: skipOffstage,
    );
  }
}
