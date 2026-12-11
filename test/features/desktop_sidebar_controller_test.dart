import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/project_next_step.dart';
import 'package:cleartray/features/engage/today_controller.dart';
import 'package:cleartray/features/projects/projects_controller.dart';
import 'package:cleartray/features/shell/desktop_sidebar_controller.dart';
import 'package:cleartray/features/shell/shell_destinations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  final t = DateTime(2026, 5, 14, 9);
  Project project(String id, {String? areaId, ProjectStatus? status}) =>
      Project(
        id: id,
        title: id,
        status: status ?? ProjectStatus.active,
        areaId: areaId,
        createdAt: t,
        updatedAt: t,
      );

  test('context rows keep the user order and count available actions', () {
    const calls = GtdContext(
      id: 'calls',
      name: '@calls',
      icon: 'phone',
      color: 0,
    );
    const home = GtdContext(id: 'home', name: '@home', icon: 'home', color: 0);
    final rows = sidebarContexts(
      [home, calls],
      [
        anItem(status: ItemStatus.nextAction, contextId: 'calls'),
        anItem(status: ItemStatus.nextAction, contextId: 'calls'),
        anItem(status: ItemStatus.nextAction),
      ],
    );
    expect(
      [for (final r in rows) (r.context.id, r.count)],
      [('home', 0), ('calls', 2)],
    );
  });

  test('active projects group by area with open items and the stall check', () {
    const work = Area(id: 'work', name: 'Work');
    final groups = sidebarProjectGroups(
      [
        project('site', areaId: 'work'),
        project('taxes'),
        project('later', areaId: 'work', status: ProjectStatus.someday),
      ],
      [work],
      {
        'site': {ItemStatus.nextAction: 2, ItemStatus.waiting: 1},
        'taxes': {ItemStatus.project: 1},
      },
      {
        'site': const ProjectNextSummary(state: ProjectNextState.action),
        'taxes': const ProjectNextSummary(state: ProjectNextState.stalled),
      },
    );
    expect(groups, hasLength(2));
    expect(groups[0].areaName, 'Work');
    expect(groups[0].projects.single.project.id, 'site');
    expect(groups[0].projects.single.openItems, 3);
    expect(groups[0].projects.single.needsNextAction, isFalse);
    expect(groups[1].unfiled, isTrue);
    expect(groups[1].projects.single.openItems, 0);
    expect(groups[1].projects.single.needsNextAction, isTrue);

    // Without areas there is one plain group.
    final plain = sidebarProjectGroups([project('taxes')], const [], {}, {});
    expect(plain.single.areaName, isNull);
    expect(plain.single.unfiled, isFalse);
    expect(plain.single.foldKey, isNull);
    expect(groups.map((g) => g.foldKey), ['work', unfiledFoldKey]);
  });

  test('project rows follow the sort order', () {
    final list = [project('b'), project('c'), project('a')];
    List<String> ids(ProjectSortOrder sort) => [
      for (final p in sidebarProjectGroups(
        list,
        const [],
        {},
        {},
        sort: sort,
      ).single.projects)
        p.project.id,
    ];
    expect(ids(ProjectSortOrder.name), ['a', 'b', 'c']);
    expect(ids(ProjectSortOrder.recentlyChanged), ['b', 'c', 'a']);
  });

  group('sidebar area folds', () {
    const work = Area(id: 'work', name: 'Work');
    const home = Area(id: 'home', name: 'Home');
    List<SidebarProjectGroup> groupsOf(int perArea) => sidebarProjectGroups(
      [
        for (var i = 0; i < perArea; i++) ...[
          project('w$i', areaId: 'work'),
          project('h$i', areaId: 'home'),
          project('u$i'),
        ],
      ],
      [work, home],
      {},
      {},
    );

    test('open by default up to 12 active projects, folded past it', () {
      final small = groupsOf(4); // 12 projects
      expect(sidebarDefaultFoldedAreas(small), isEmpty);
      expect(sidebarFoldedAreas(small), isEmpty);
      final large = groupsOf(5); // 15 projects
      expect(sidebarDefaultFoldedAreas(large), {
        'work',
        'home',
        unfiledFoldKey,
      });
      expect(sidebarFoldedAreas(large), {'work', 'home', unfiledFoldKey});
    });

    test('the selected project\'s area shows open', () {
      final large = groupsOf(5);
      expect(sidebarFoldedAreas(large, revealProjectId: 'h2'), {
        'work',
        unfiledFoldKey,
      });
      expect(
        sidebarFoldedAreas(large, saved: {'home'}, revealProjectId: 'h2'),
        isEmpty,
      );
    });

    test('a saved choice wins over the default', () {
      final large = groupsOf(5);
      expect(sidebarFoldedAreas(large, saved: const {}), isEmpty);
      expect(sidebarFoldedAreas(groupsOf(1), saved: {'work'}), {'work'});
      // A saved key for an area that is gone is ignored.
      expect(sidebarFoldedAreas(large, saved: {'gone'}), isEmpty);
    });

    test('a single list without areas never folds', () {
      final plain = sidebarProjectGroups(
        [for (var i = 0; i < 20; i++) project('p$i')],
        const [],
        {},
        {},
      );
      expect(sidebarDefaultFoldedAreas(plain), isEmpty);
      expect(sidebarFoldedAreas(plain, saved: {unfiledFoldKey}), isEmpty);
    });
  });

  test('days since the last review count calendar days', () {
    final now = DateTime(2026, 5, 14, 9);
    expect(calendarDaysSince(DateTime(2026, 5, 14, 0, 5), now), 0);
    expect(calendarDaysSince(DateTime(2026, 5, 13, 23, 50), now), 1);
    expect(calendarDaysSince(DateTime(2026, 5, 8, 10), now), 6);
  });

  test('section numbers do not depend on the Today setting', () {
    expect(sectionShortcutLists, [
      SidebarList.inbox,
      SidebarList.nextActions,
      SidebarList.calendar,
      SidebarList.waiting,
      SidebarList.projects,
      SidebarList.today,
      SidebarList.someday,
      SidebarList.reference,
    ]);
    expect(sectionNumber(SidebarList.projects), 5);
    expect(sectionNumber(SidebarList.today), 6);
    expect(sectionShortcutLists.toSet(), SidebarList.values.toSet());
  });

  test('the selected row follows the location and Do state', () {
    SidebarSelection at(
      String location, {
      DoView view = DoView.nextActions,
      String? context,
      String? project,
    }) => sidebarSelection(
      location,
      doView: view,
      contextFilter: context,
      projectId: project,
    );

    expect(at('/inbox'), const SidebarSelection.list(SidebarList.inbox));
    expect(at('/do'), const SidebarSelection.list(SidebarList.nextActions));
    expect(
      at('/do', view: DoView.today),
      const SidebarSelection.list(SidebarList.today),
    );
    expect(
      at('/do', context: 'calls'),
      const SidebarSelection.context('calls'),
    );
    expect(at('/waiting'), const SidebarSelection.list(SidebarList.waiting));
    expect(
      at('/reference/list'),
      const SidebarSelection.list(SidebarList.reference),
    );
    expect(at('/projects'), const SidebarSelection.list(SidebarList.projects));
    expect(
      at('/projects', project: 'site'),
      const SidebarSelection.project('site'),
    );
    expect(at('/review'), const SidebarSelection.review());
    expect(at('/settings'), const SidebarSelection.settings());
    expect(at('/search'), const SidebarSelection.none());
  });

  group('shellPlace', () {
    ShellPlace over(String section, {String? project}) =>
        ShellPlace(section, projectId: project, overSection: true);

    test("a section's own pages are the section", () {
      for (final section in [
        '/inbox',
        '/do',
        '/calendar',
        '/waiting',
        '/projects',
        '/someday',
        '/reference',
        '/review',
        '/settings',
      ]) {
        expect(shellPlace(section), ShellPlace(section), reason: section);
      }
      expect(shellPlace('/inbox/capture'), const ShellPlace('/inbox'));
      expect(
        shellPlace('/inbox/capture?text=Milk'),
        const ShellPlace('/inbox'),
      );
      expect(
        shellPlace('/reference/list?section=s1'),
        const ShellPlace('/reference'),
      );
    });

    test('an item belongs to the list it opened beside', () {
      for (final list in [
        'inbox',
        'do',
        'calendar',
        'waiting',
        'someday',
        'reference',
      ]) {
        expect(
          shellPlace('/item/a?workspace=$list'),
          over('/$list'),
          reason: list,
        );
      }
      expect(
        shellPlace('/item/a?workspace=reference&section=s1'),
        over('/reference'),
      );
      expect(shellPlace('/item/a?workspace=search'), over('/search'));
      // A project's item belongs to the project, whatever else it says.
      expect(
        shellPlace('/item/a?project=site&workspace=project'),
        over('/projects', project: 'site'),
      );
      expect(
        shellPlace('/item/a?project=site'),
        over('/projects', project: 'site'),
      );
      expect(shellPlace('/item/a?review=weekly'), over('/review/weekly'));
      // A lone item, as a notification opens it, belongs to no list.
      expect(shellPlace('/item/a'), over('/item/a'));
      expect(shellPlace('/item/a?project='), over('/item/a'));
      expect(shellPlace('/item/a?workspace=unknown'), over('/item/a'));
      expect(shellPlace('/item/a?referenceProject=site'), over('/item/a'));
    });

    test('projects, Clarify, the plan and Review pages', () {
      expect(shellPlace('/project/site'), over('/projects', project: 'site'));
      expect(shellPlace('/process'), over('/process'));
      expect(shellPlace('/process/project/new'), over('/process/project/new'));
      expect(shellPlace('/today/plan'), over('/today'));
      expect(shellPlace('/review/weekly'), over('/review/weekly'));
      expect(shellPlace('/review/reference'), over('/reference'));
      expect(shellPlace('/review/reference/list'), over('/reference'));
      expect(shellPlace('/agenda/tag1'), over('/agenda/tag1'));
      expect(shellPlace('/organize'), over('/organize'));
      expect(shellPlace('/search'), over('/search'));
      expect(shellPlace('/settings/contexts'), over('/settings/contexts'));
      expect(
        shellPlace('/settings/import/things'),
        over('/settings/import/things'),
      );
    });

    test('onboarding and the import begun from it keep the window', () {
      const full = ShellPlace(
        '/onboarding',
        overSection: true,
        fullWindow: true,
      );
      expect(shellPlace('/onboarding'), full);
      expect(
        shellPlace('/settings/import?onboarding=1'),
        const ShellPlace(
          '/settings/import',
          overSection: true,
          fullWindow: true,
        ),
      );
      expect(
        shellPlace('/settings/import/things?onboarding=1').fullWindow,
        isTrue,
      );
      expect(shellPlace('/settings/import').fullWindow, isFalse);
    });

    test('the sidebar row each place selects', () {
      SidebarSelection selected(String location) {
        final place = shellPlace(location);
        return sidebarSelection(
          place.section,
          doView: DoView.nextActions,
          projectId: place.projectId,
        );
      }

      expect(
        selected('/item/a?workspace=inbox'),
        const SidebarSelection.list(SidebarList.inbox),
      );
      expect(
        selected('/item/a?workspace=waiting'),
        const SidebarSelection.list(SidebarList.waiting),
      );
      expect(
        selected('/item/a?workspace=do'),
        const SidebarSelection.list(SidebarList.nextActions),
      );
      expect(
        selected('/item/a?project=site&workspace=project'),
        const SidebarSelection.project('site'),
      );
      expect(selected('/project/site'), const SidebarSelection.project('site'));
      expect(
        selected('/organize'),
        const SidebarSelection.list(SidebarList.projects),
      );
      expect(
        selected('/process'),
        const SidebarSelection.list(SidebarList.inbox),
      );
      expect(
        selected('/today/plan'),
        const SidebarSelection.list(SidebarList.today),
      );
      expect(selected('/review/weekly'), const SidebarSelection.review());
      expect(
        selected('/review/reference'),
        const SidebarSelection.list(SidebarList.reference),
      );
      expect(selected('/settings/contexts'), const SidebarSelection.settings());
      expect(selected('/item/a'), const SidebarSelection.none());
      expect(
        selected('/item/a?workspace=search'),
        const SidebarSelection.none(),
      );
      expect(selected('/agenda/tag1'), const SidebarSelection.none());
    });
  });

  test('locations round-trip through the Do query', () {
    expect(sidebarListLocation(SidebarList.today), '/do?view=today');
    expect(sidebarListLocation(SidebarList.nextActions), '/do?view=next');
    expect(contextLocation('a b'), '/do?context=a+b');
  });
}
