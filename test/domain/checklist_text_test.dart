import 'package:cleartray/domain/checklist_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('takes [ ] and [x] lines out of notes and leaves the rest', () {
    final split = splitChecklistNotes(
      'Before the trip\n\n[ ] Passport\n- [x] Tickets\n* [X]  Adapter \n\n'
      'Call Sam [ ] maybe\n[]not one\n[ ]\n',
    );
    expect(split.lines, [
      (title: 'Passport', done: false),
      (title: 'Tickets', done: true),
      (title: 'Adapter', done: true),
    ]);
    expect(split.rest, 'Before the trip\n\nCall Sam [ ] maybe\n[]not one\n[ ]');
    expect(splitChecklistNotes('[ ] One').rest, isNull);
  });

  test('leaves ordinary notes exactly as they are', () {
    const notes = '- milk\n\n\n\n- eggs  ';
    final split = splitChecklistNotes(notes);
    expect(split.lines, isEmpty);
    expect(split.rest, notes);
    expect(splitChecklistNotes(null).rest, isNull);
  });

  test('pasted lines lose their markers and keep their state', () {
    expect(
      parseChecklistLines(
        '- Milk\r\n\r\n• Eggs\n[x] Bread\n☑ Tea\n☐ Jam\nRice',
      ),
      [
        (title: 'Milk', done: false),
        (title: 'Eggs', done: false),
        (title: 'Bread', done: true),
        (title: 'Tea', done: true),
        (title: 'Jam', done: false),
        (title: 'Rice', done: false),
      ],
    );
    expect(parseChecklistLines('1. Wash\n2) Dry').map((l) => l.title), [
      'Wash',
      'Dry',
    ]);
    // Not a numbered list.
    expect(
      parseChecklistLines('12. December\nParty').first.title,
      '12. December',
    );
    expect(parseChecklistLines(' \n '), isEmpty);
  });
}
