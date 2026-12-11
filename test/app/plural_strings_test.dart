import 'dart:convert';
import 'dart:io';

import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// Issue #15: Flutter compiles `=1{...}` into Intl's `one:` argument, which the
// CLDR rules also select for 0 (fr, pt) and 21/31/101... (ru). A literal "1"
// in that branch therefore shows "1 élément" for an empty list.

int _close(String s, int open) {
  var depth = 0;
  for (var i = open; i < s.length; i++) {
    if (s[i] == '{') depth++;
    if (s[i] == '}') {
      depth--;
      if (depth == 0) return i;
    }
  }
  return -1;
}

/// Returns the offending `=1` / `one` branches of every plural in [message].
List<String> _badBranches(String message) {
  final bad = <String>[];
  for (final m in RegExp(r'\{(\w+),\s*plural,').allMatches(message)) {
    final variable = m.group(1)!;
    final end = _close(message, m.start);
    var k = m.end;
    while (k < end) {
      final sel = RegExp(r'\s*([=\w]+)\s*\{').matchAsPrefix(message, k);
      if (sel == null) break;
      final open = sel.end - 1;
      final close = _close(message, open);
      final branch = message.substring(open + 1, close);
      if ((sel.group(1) == '=1' || sel.group(1) == 'one') &&
          !branch.contains('{$variable}') &&
          RegExp(r'(?<![\d\w])1(?![\d\w])').hasMatch(branch)) {
        bad.add(branch);
      }
      k = close + 1;
    }
  }
  return bad;
}

void main() {
  group('ARB plural singular branches', () {
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => RegExp(r'app_.*\.arb$').hasMatch(f.path));

    test('found the ARB files', () => expect(files.length, greaterThan(5)));

    for (final file in files) {
      test('${file.uri.pathSegments.last} has no hardcoded 1', () {
        final data =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final offenders = <String>[];
        data.forEach((key, value) {
          if (key.startsWith('@') || value is! String) return;
          for (final b in _badBranches(value)) {
            offenders.add('$key: $b');
          }
        });
        expect(offenders, isEmpty);
      });
    }
  });

  group('plural strings use the real count', () {
    test('fr zero is not rendered as 1', () {
      final l10n = lookupAppLocalizations(const Locale('fr'));
      expect(l10n.bucketCount(0), '0 élément');
      expect(l10n.bucketCount(1), '1 élément');
      expect(l10n.bucketCount(2), '2 éléments');
    });

    test('pt zero is not rendered as 1', () {
      final l10n = lookupAppLocalizations(const Locale('pt'));
      final zero = l10n.bucketCount(0);
      expect(zero, contains('0'));
      expect(zero, isNot(contains('1')));
    });

    test('ru 21 is not rendered as 1', () {
      final l10n = lookupAppLocalizations(const Locale('ru'));
      expect(l10n.restoreFolderItemCount(21), contains('21'));
      expect(l10n.restoreFolderItemCount(101), contains('101'));
    });

    test('en singular still reads naturally', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(l10n.bucketCount(1), '1 item');
      expect(l10n.bucketCount(0), '0 items');
    });
  });
}
