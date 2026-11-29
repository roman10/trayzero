import 'package:cleartray/app/router.dart';
import 'package:flutter_test/flutter_test.dart';

/// Routes such as Capture include their parent tab in the match. Standalone
/// detail routes need an explicit tab underneath them.
void main() {
  group('isShellLocation', () {
    test('the five bottom-nav tabs are self-contained', () {
      for (final p in ['/inbox', '/do', '/projects', '/review', '/settings']) {
        expect(isShellLocation(p), isTrue, reason: p);
      }
    });

    test('detail routes are not shell tabs', () {
      for (final p in [
        '/item/abc',
        '/capture',
        '/process',
        '/project/p1',
        '/settings/contexts',
        '/settings/areas',
        '/settings/calendar-sync',
      ]) {
        expect(isShellLocation(p), isFalse, reason: p);
      }
    });

    test('a query string does not change the answer', () {
      expect(isShellLocation('/inbox?from=widget'), isTrue);
      expect(isShellLocation('/capture?text=hi%20there'), isFalse);
    });
  });

  group('deepLinkPlan', () {
    test('a shell tab is opened directly, with no anchor', () {
      expect(deepLinkPlan('/inbox'), [const DeepLinkStep.go('/inbox')]);
      expect(deepLinkPlan('/review'), [const DeepLinkStep.go('/review')]);
      expect(deepLinkPlan('/settings'), [const DeepLinkStep.go('/settings')]);
    });

    test('an item detail route is pushed onto the Inbox tab', () {
      expect(deepLinkPlan('/item/abc'), const [
        DeepLinkStep.go('/inbox'),
        DeepLinkStep.push('/item/abc'),
      ]);
    });

    test('the capture route opens with its Inbox parent in one navigation', () {
      for (final location in ['/capture', '/inbox/capture']) {
        expect(deepLinkPlan(location), [DeepLinkStep.go(location)]);
      }
    });

    test('other non-shell routes are anchored too', () {
      for (final p in ['/process', '/project/p1']) {
        expect(deepLinkPlan(p), [
          const DeepLinkStep.go('/inbox'),
          DeepLinkStep.push(p),
        ], reason: p);
      }
    });

    test('a More subpage returns to More unless anchored elsewhere', () {
      for (final p in ['/settings/backup', '/settings/contexts']) {
        expect(deepLinkPlan(p), [
          const DeepLinkStep.go('/settings'),
          DeepLinkStep.push(p),
        ], reason: p);
      }
      expect(deepLinkPlan('/settings/backup', anchor: '/inbox'), const [
        DeepLinkStep.go('/inbox'),
        DeepLinkStep.push('/settings/backup'),
      ]);
    });

    test('the weekly review wizard returns to the Review tab', () {
      expect(deepLinkPlan('/review/weekly'), const [
        DeepLinkStep.go('/review'),
        DeepLinkStep.push('/review/weekly'),
      ]);
    });

    test('the capture location retains prefilled text', () {
      expect(deepLinkPlan('/capture?text=hi%20there'), const [
        DeepLinkStep.go('/capture?text=hi%20there'),
      ]);
    });
  });
}
