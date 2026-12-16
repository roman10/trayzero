BEGIN;

INSERT INTO areas (id, name) VALUES ('personal', 'Personal'), ('work', 'Work');
INSERT INTO contexts (id, name, icon, color, sort_order)
VALUES ('errands', 'Errands', 'shopping_cart', 4280391411, 4);

INSERT INTO projects (id, title, outcome, area_id, status, due_at, created_at,
                      updated_at, last_reviewed_at, sequential)
VALUES ('garden-trip', 'Málaga garden visit', 'Plan the visit', 'personal',
        'active', unixepoch('2026-12-23 18:00:00'), unixepoch('2026-12-04'),
        unixepoch('2026-12-11 09:00:00'), unixepoch('2026-12-11 09:00:00'), 1);

INSERT INTO project_sections (id, project_id, title, sort_order)
VALUES ('itinerary', 'garden-trip', 'Itinerary', 2);

INSERT INTO items (id, title, notes, status, project_id, section_id, area_id,
                   context_id, defer_until, priority, energy, time_estimate_minutes,
                   created_at, updated_at, sort_order, project_sort_order,
                   recurrence, recurrence_interval, recurrence_count,
                   recurrence_done_count, recurrence_by_weekdays, focused_at, search_text)
VALUES ('prepare-route', 'Confirm café route', 'Meet at the entrance.', 'nextAction',
        'garden-trip', 'itinerary', 'work', 'errands',
        unixepoch('2026-12-20 09:37:00'), 'high', 'medium', 15,
        unixepoch('2026-12-04'), unixepoch('2026-12-11 09:00:00'), 3, 1,
        'weekly', 2, 6, 2, '2,5', unixepoch('2026-12-11 09:00:00'),
        'confirm cafe route' || char(10) || 'meet at the entrance.');

INSERT INTO items (id, title, notes, status, project_id, section_id, due_at,
                   created_at, updated_at, project_sort_order, calendar_event_id,
                   is_appointment, is_all_day, search_text)
VALUES
 ('check-in', 'Garden tour check-in', 'Bring the confirmation.', 'calendar',
  'garden-trip', 'itinerary', unixepoch('2026-12-21 14:30:00'),
  unixepoch('2026-12-04'), unixepoch('2026-12-11 10:00:00'), 2, 'tour-event', 1, 0,
  'garden tour check-in' || char(10) || 'bring the confirmation.'),
 ('closure', 'Garden closed for maintenance', NULL, 'calendar',
  'garden-trip', 'itinerary', unixepoch('2026-12-22 00:00:00'),
  unixepoch('2026-12-04'), unixepoch('2026-12-11 10:00:00'), 3, 'closure-event', 0, 1,
  'garden closed for maintenance' || char(10)),
 ('cal-dentist', 'Dentist from shared calendar', NULL, 'calendar',
  NULL, NULL, unixepoch('2026-12-21 10:15:00'),
  unixepoch('2026-12-04'), unixepoch('2026-12-11 10:00:00'), 0, 'dentist-event', 1, 0,
  'dentist from shared calendar' || char(10));

INSERT INTO items (id, title, status, previous_status, created_at, updated_at,
                   completed_at, search_text)
VALUES
 ('completed-call', 'Call the garden office', 'done', 'inbox', unixepoch('2026-12-04'),
  unixepoch('2026-12-10 12:05:00'), unixepoch('2026-12-10 12:05:00'),
  'call the garden office' || char(10)),
 ('trash-draft', 'Discard the old draft', 'trashed', 'inbox', unixepoch('2026-12-04'),
  unixepoch('2026-12-10 12:05:00'), NULL, 'discard the old draft' || char(10));

INSERT INTO items (id, title, status, created_at, updated_at, search_text)
VALUES
 ('ref-permit', 'Entrada permit', 'reference',
  unixepoch('2026-12-04'), unixepoch('2026-12-10'), 'entrada permit' || char(10)),
 ('someday-bike', 'Explore by bike', 'someday',
  unixepoch('2026-12-04'), unixepoch('2026-12-10'), 'explore by bike' || char(10));

INSERT INTO attachments (id, item_id, kind, path, name, created_at)
VALUES
 ('permit-file', 'ref-permit', 'file', 'attachments/ref-permit/permit-file.txt',
  'Entrada Málaga.txt', unixepoch('2026-12-10')),
 ('route-image', 'prepare-route', 'image', 'attachments/prepare-route/route-image.png',
  'Route.png', unixepoch('2026-12-10'));

INSERT INTO calendar_mirrors (calendar_id, event_id, item_id, is_current)
VALUES ('personal-calendar', 'tour-event', 'check-in', 1),
       ('former-calendar', 'old-tour-event', 'check-in', 0),
       ('personal-calendar', 'closure-event', 'closure', 1);

INSERT INTO reviews (id, type, started_at, completed_at, notes, current_step)
VALUES ('finished', 'weekly', unixepoch('2026-12-04 09:00:00'),
        unixepoch('2026-12-04 09:25:00'), 'Inbox clear.', 'someday'),
       ('in-progress', 'weekly', unixepoch('2026-12-11 09:00:00'),
        NULL, 'Review the itinerary.', 'projects');

INSERT INTO tags (id, name, is_person, created_at)
VALUES ('ana', 'Ana', 1, unixepoch('2026-12-04')),
       ('travel', 'Travel', 0, unixepoch('2026-12-04'));
INSERT INTO item_tags (item_id, tag_id)
VALUES ('check-in', 'ana'), ('prepare-route', 'travel'), ('ref-permit', 'travel');

INSERT INTO reference_sections (id, name) VALUES ('travel documents', 'Travel documents');
INSERT INTO reference_filings (item_id, section_id) VALUES ('ref-permit', 'travel documents');

INSERT INTO import_batches (id, fingerprint)
VALUES ('local-import', 'fixture-import-fingerprint');
INSERT INTO inbox_widget_receipts (item_id, token, can_undo)
VALUES ('completed-call', 'widget-completion-token', 1);

COMMIT;
