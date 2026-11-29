# Import fixture provenance

Last checked: 2026-11-04. These fixtures contain example/QA tasks, not a user's
export. Passing them does not certify the latest source app's full export schema.
See [the importer testing record](../../../../docs/mobile/importer-testing.md)
for executed tests and remaining device checks.

| Fixture | Origin and purpose |
|---|---|
| `todoist_official_template.csv` | Unmodified public Todoist CSV template, downloaded 2026-11-04 from the attachment linked by [Todoist's CSV guide](https://www.todoist.com/help/account-and-billing/security/import-or-export-a-project-as-a-csv-file-in-todoist-YC8YvN): [attachment](https://get.todoist.help/hc/article_attachments/21672045045916). SHA-256 `4bd51e7a6ae9a47101d209294aa524fdac824857db981b77d9aab02a617c2692`. Four tasks; metadata row, comment, nested tasks, natural-language dates/repeats, durations and deadlines. This is a vendor example, not an authenticated export. |
| `todoist_garage.csv` | Synthetic project CSV using documented columns; BOM, CRLF, Unicode, multiline descriptions, sections, labels, subtasks, recurrence and invalid dates. |
| `ticktick_backup.csv` | Synthetic backup with modeled preamble/header, statuses, parent IDs, notes, a kanban column, recurrence and all-day/floating flags. Checked against the [Vikunja migration implementation](https://github.com/go-vikunja/vikunja/blob/main/pkg/modules/migration/ticktick/ticktick.go) in the earlier audit; not a fresh TickTick export. TickTick's [help page](https://help.ticktick.com/articles/7055781405648748544) does not supply a downloadable schema fixture. |
| `ticktick_vikunja_export.csv`, `ticktick_vikunja_space_dates.csv` | Byte copies of `testdata_ticktick_export.csv` and `testdata_ticktick_space_dates.csv` from [go-vikunja/vikunja `pkg/modules/migration/ticktick`](https://github.com/go-vikunja/vikunja/tree/main/pkg/modules/migration/ticktick) (AGPL-3.0), retrieved 2026-11-29. They carry TickTick's real preamble (`Version: 7.1`), 24-column header, unquoted empty cells, `CHECKLIST` kind, Berlin-zone all-day dates written as `+0000` instants, and space-separated timestamps. Test content, not a user's export. |
| `mindwtr_rn_backup.json` | Byte copy of [`mindwtr-backup-2026-10-01T10-00-00-000Z.json`](https://github.com/dongdongbh/Mindwtr/blob/f9ad67d82d24f506a7027caead592c759c75571b/apps/android-native/android/app/src/test/resources/rn-exports/mindwtr-backup-2026-10-01T10-00-00-000Z.json) (AGPL-3.0), the JSON twin of `mindwtr_export.csv`: a bare `{tasks, projects, sections, areas, settings}` file as `serializeBackupData` writes it, with the same three task IDs. |
| `nirvana_export.csv`, `nirvana_export.json` | Synthetic field-model examples. [Nirvana documents export formats](https://www.nirvanahq.com/help/how-to/export-data), not their field schema. No current authenticated export verified; compatibility remains best-effort. XML is unsupported. |
| `omnifocus.taskpaper` | Synthetic outline based on [Omni's TaskPaper reference](https://support.omnigroup.com/omnifocus-taskpaper-reference/). Includes projects, folders, notes, contexts, nested action groups, dates and skipped completed/dropped tasks. Eight imported tasks; action-group headings are not separate tasks. |
| `things_schema.sql` | Synthetic inspectable SQLite schema/data; field provenance is noted in the SQL. `support/things_fixture.dart` generates temporary real SQLite and ZIP inputs. [Things documents database export](https://culturedcode.com/things/support/articles/2982272/), not a stable database schema. |
| `things_copy.txt` | Synthetic plain text with CRLF, an indented note and Unicode. Exercises the plain-text fallback, not the Things database importer. |
| `google_tasks.json` | Synthetic Takeout-shaped list/tasks with parent relationship, date-only due value and completed timestamp. [Google's task resource](https://developers.google.com/workspace/tasks/reference/rest/v1/tasks) documents due-date semantics, not a guarantee of every Takeout variant. |
| `microsoft_todo_graph.json` | Synthetic Graph response example. Gateway tests additionally use in-memory HTTP responses for pagination, checklist reads, failures, retry and cancellation. Live sign-in results are recorded separately. |
| `binary.bin` | Deliberately invalid input for rejection tests. |

`test/application/importer_matrix_test.dart` additionally generates a 1,000-task
Todoist CSV in memory with quoted commas, multiline notes, doubled quotes and
Unicode. It checks every persisted title/note and Undo; it is a correctness
check, not a device performance benchmark. CSV/ZIP and SQLite/ZIP wrappers are
generated during tests so no opaque archive needs manual upkeep.

For future real exports, record source version, export date/platform and
sanitization steps here. Keep schema/layout intact, replace personal content,
and add explicit expected values before treating the file as compatibility
evidence. Never commit OAuth tokens, account identifiers or private task data.

### Mindwtr CSV

The CSV fixtures use test data and are pinned to Mindwtr commit
`f9ad67d82d24f506a7027caead592c759c75571b`.

- `mindwtr_export.csv` is the [upstream mobile export](https://github.com/dongdongbh/Mindwtr/blob/f9ad67d82d24f506a7027caead592c759c75571b/apps/android-native/android/app/src/test/resources/rn-exports/mindwtr-backup-2026-10-01T10-00-00-000Z.csv), copied byte-for-byte. It exercises quoted Unicode, embedded newlines and an unanchored repeat.
- `mindwtr_gtd.csv` was written directly by [Mindwtr’s serializeMindwtrCsv](https://github.com/dongdongbh/Mindwtr/blob/f9ad67d82d24f506a7027caead592c759c75571b/packages/core/src/mindwtr-csv-export.ts) on 2026-11-28. The first row uses the upstream export test’s “round-trips every field” data. Four additional test tasks exercise a standalone Area with a weekly repeat, a midnight fluid repeat, a completed task and an archived task. No CSV post-processing.
- `mindwtr_renewals.csv` was written by the same Mindwtr serializer on 2026-11-28 using two Renewals projects (Work and Personal) and three test tasks with urgent, high and low priorities.
- `mindwtr_workflow.csv` was generated by the same serializer on 2026-11-28. Three project actions have a manual order different from the CSV row order. A weekly Friday report has an inclusive December 11 end date.
- `mindwtr_deferred.csv` was generated by the same serializer on 2026-11-28. Two next actions start on December 1 and 3. This is the export used in the Android Do now walkthrough.
- `mindwtr_mixed.csv` is the Mindwtr serializer output used in the mixed-action Android walkthrough on 2026-11-28. One action is ready immediately and two start on December 1 and 3.
- `mindwtr_context.csv` is the Mindwtr serializer output used in the Android context-filter walkthrough on 2026-11-28. One computer action is ready, a second starts December 1, and a phone action starts December 3.

On 2026-11-28 the Android emulator and iOS simulator both passed the import
screen flow using the bytes of `mindwtr_gtd.csv` supplied at the file-picker
boundary. Preview showed four tasks, SQLite held four after confirmation, and
Undo removed all four. The system document picker was outside this check.
