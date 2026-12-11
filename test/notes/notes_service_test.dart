// B005: NotesService offline CRUD via shared_preferences (HistoryService
// pattern): round-trip, upsert-by-id, delete, search, newest-first sort,
// corrupt-row tolerance, cap.
import 'dart:convert';

import 'package:calculus_system/notes/note_model.dart';
import 'package:calculus_system/notes/notes_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Note _note(String id, String title, String body, DateTime at) =>
    Note(id: id, title: title, body: body, updatedAt: at);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(const {});
  });

  const service = NotesService();
  final t0 = DateTime(2026, 1, 1, 10);

  group('NotesService', () {
    test('upsert then get round-trips through storage', () async {
      await service.upsertNote(_note('1', 'Limits', 'by factoring', t0));
      final notes = await service.getNotes();
      expect(notes, hasLength(1));
      expect(notes.single.title, 'Limits');
      expect(notes.single.body, 'by factoring');
    });

    test('upsert with same id replaces instead of duplicating', () async {
      await service.upsertNote(_note('1', 'Old', 'x', t0));
      await service.upsertNote(
        _note('1', 'New', 'y', t0.add(const Duration(hours: 1))),
      );
      final notes = await service.getNotes();
      expect(notes, hasLength(1));
      expect(notes.single.title, 'New');
    });

    test('getNotes is newest-first', () async {
      await service.upsertNote(_note('a', 'A', '', t0));
      await service.upsertNote(
        _note('b', 'B', '', t0.add(const Duration(days: 2))),
      );
      await service.upsertNote(
        _note('c', 'C', '', t0.add(const Duration(days: 1))),
      );
      final ids = (await service.getNotes()).map((n) => n.id).toList();
      expect(ids, ['b', 'c', 'a']);
    });

    test('deleteNote removes only that note', () async {
      await service.upsertNote(_note('1', 'Keep', '', t0));
      await service.upsertNote(_note('2', 'Drop', '', t0));
      await service.deleteNote('2');
      final notes = await service.getNotes();
      expect(notes.map((n) => n.id), ['1']);
    });

    test('search matches title and body case-insensitively', () async {
      await service.upsertNote(_note('1', 'Limits', 'use LCD', t0));
      await service.upsertNote(_note('2', 'Circles', 'center radius', t0));
      expect((await service.searchNotes('lcd')).single.id, '1');
      expect((await service.searchNotes('CIRCLE')).single.id, '2');
      expect(await service.searchNotes('zzz'), isEmpty);
      expect(await service.searchNotes('  '), hasLength(2));
    });

    test('corrupt stored rows are skipped, valid ones survive', () async {
      SharedPreferences.setMockInitialValues({
        NotesService.notesKey: [
          'not json',
          jsonEncode({'id': '', 'title': 'x', 'body': 'y', 'updatedAt': 'bad'}),
          jsonEncode(_note('ok', 'Good', 'body', t0).toJson()),
        ],
      });
      final notes = await service.getNotes();
      expect(notes.map((n) => n.id), ['ok']);
    });

    test('caps at maxNotes, keeping the newest', () async {
      for (var i = 0; i < NotesService.maxNotes + 5; i++) {
        await service.upsertNote(
          _note('n$i', 'T$i', '', t0.add(Duration(minutes: i))),
        );
      }
      final notes = await service.getNotes();
      expect(notes, hasLength(NotesService.maxNotes));
      expect(notes.first.id, 'n${NotesService.maxNotes + 4}');
    });
  });

  group('Note model', () {
    test('displayTitle falls back to first body line, then Untitled', () {
      expect(_note('1', 'T', 'body', t0).displayTitle, 'T');
      expect(
        _note('1', '', 'first line\nsecond', t0).displayTitle,
        'first line',
      );
      expect(_note('1', ' ', '  ', t0).displayTitle, 'Untitled note');
    });

    test('json round-trip preserves fields', () {
      final note = _note('7', 'Derivatives', 'power rule', t0);
      final back = Note.fromJson(note.toJson());
      expect(back?.id, '7');
      expect(back?.title, 'Derivatives');
      expect(back?.body, 'power rule');
      expect(back?.updatedAt, t0);
    });

    test('formatNoteDate renders day month year', () {
      expect(formatNoteDate(DateTime(2026, 12, 12)), '12 Dec 2026');
      expect(formatNoteDate(DateTime(2026, 1, 3)), '3 Jan 2026');
    });
  });
}
