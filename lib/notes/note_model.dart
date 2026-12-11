/// One user note: free-form title/body with a last-edited timestamp.
/// Persisted offline by NotesService (mirrors SolvedHistoryEntry).
class Note {
  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;

  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  /// Display title: explicit title, else first non-empty body line,
  /// else a generic label. Never empty.
  String get displayTitle {
    final t = title.trim();
    if (t.isNotEmpty) return t;
    for (final line in body.split('\n')) {
      final l = line.trim();
      if (l.isNotEmpty) return l;
    }
    return 'Untitled note';
  }

  /// One-line body preview for list tiles.
  String get preview {
    final b = body.trim();
    if (b.isEmpty) return 'No content';
    return b.split('\n').first.trim();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
  };

  /// Tolerant decode (HistoryService pattern): returns null for corrupt
  /// rows instead of throwing, so one bad entry never loses all notes.
  static Note? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final body = json['body'];
    final updated = json['updatedAt'];
    if (id is! String || id.isEmpty) return null;
    if (title is! String || body is! String || updated is! String) return null;
    final parsed = DateTime.tryParse(updated);
    if (parsed == null) return null;
    return Note(id: id, title: title, body: body, updatedAt: parsed);
  }
}

/// `12 Dec 2026` style label without an intl dependency.
String formatNoteDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
