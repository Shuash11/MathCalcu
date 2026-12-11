import 'dart:convert';

import 'package:calculus_system/notes/note_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline notes store backed by shared_preferences only — same pattern as
/// HistoryService (JSON string list, corrupt-row tolerant), no new deps.
class NotesService {
  static const String notesKey = 'user_notes';
  static const int maxNotes = 200;

  const NotesService();

  /// All notes, most-recently edited first. Corrupt rows are skipped.
  Future<List<Note>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(notesKey) ?? const [];
    final notes = <Note>[];
    for (final item in raw) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          final note = Note.fromJson(decoded);
          if (note != null) notes.add(note);
        }
      } catch (_) {
        // Skip corrupt rows, keep the rest.
      }
    }
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  /// Inserts or replaces [note] by id, newest first, capped at [maxNotes].
  Future<void> upsertNote(Note note) async {
    final notes = await getNotes();
    notes.removeWhere((n) => n.id == note.id);
    notes.insert(0, note);
    await _save(notes.take(maxNotes).toList());
  }

  Future<void> deleteNote(String id) async {
    final notes = await getNotes();
    notes.removeWhere((n) => n.id == id);
    await _save(notes);
  }

  /// Case-insensitive substring match over title and body.
  Future<List<Note>> searchNotes(String query) async {
    final q = query.trim().toLowerCase();
    final notes = await getNotes();
    if (q.isEmpty) return notes;
    return notes
        .where(
          (n) =>
              n.title.toLowerCase().contains(q) ||
              n.body.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<void> _save(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      notesKey,
      notes.map((n) => jsonEncode(n.toJson())).toList(),
    );
  }
}
