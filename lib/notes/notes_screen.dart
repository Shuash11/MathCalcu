import 'package:calculus_system/notes/note_editor_screen.dart';
import 'package:calculus_system/notes/note_model.dart';
import 'package:calculus_system/notes/notes_service.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Notes: offline create/search/edit/delete, persisted on-device via
/// [NotesService] (shared_preferences). Replaces the former stub card.
class NotesScreen extends StatefulWidget {
  final NotesService service;

  const NotesScreen({super.key, this.service = const NotesService()});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Note> _notes = const [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final notes = _query.trim().isEmpty
        ? await widget.service.getNotes()
        : await widget.service.searchNotes(_query);
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  Future<void> _openEditor({Note? note}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            NoteEditorScreen(existing: note, service: widget.service),
      ),
    );
    if (changed == true) await _reload();
  }

  Future<void> _delete(Note note) async {
    final theme = context.read<ThemeProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: theme.card,
        title: Text('Delete note?', style: TextStyle(color: theme.textPrimary)),
        content: Text(
          '"${note.displayTitle}" will be permanently deleted.',
          style: TextStyle(color: theme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Delete', style: TextStyle(color: theme.errorColor)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.service.deleteNote(note.id);
      await _reload();
    }
  }

  Widget _noteTile(ThemeProvider theme, Note note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: theme.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: theme.textPrimary.withValues(alpha: 0.12)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openEditor(note: note),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        note.preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatNoteDate(note.updatedAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete note',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.textSecondary,
                  ),
                  onPressed: () => _delete(note),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState(ThemeProvider theme) {
    final searching = _query.trim().isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: theme.accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.note_alt_rounded,
                color: theme.accentColor,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              searching ? 'No matching notes' : 'No notes yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              searching ? 'Try a different keyword.' : 'Save formulas, worked steps and reminders here — they stay on this device.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: theme.textSecondary,
              ),
            ),
            if (searching) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() => _query = '');
                  _reload();
                },
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('Clear search'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: theme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Notes',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: theme.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Browse topics',
            icon: Icon(Icons.arrow_forward_rounded, color: theme.textPrimary),
            onPressed: () => context.push('/topics'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        backgroundColor: theme.accentColor,
        foregroundColor: theme.surface,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New note'),
      ),
      body: Column(
        children: [
          if ((!_loading && _notes.isNotEmpty) || _query.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: TextField(
                controller: _searchCtrl,
                style: TextStyle(color: theme.textPrimary, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search notes',
                  hintStyle: TextStyle(color: theme.textSecondary),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: theme.textSecondary,
                  ),
                  filled: true,
                  fillColor: theme.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: theme.textPrimary.withValues(alpha: 0.15),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: theme.textPrimary.withValues(alpha: 0.15),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: theme.accentColor),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
                onChanged: (value) {
                  setState(() => _query = value);
                  _reload();
                },
              ),
            ),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(color: theme.accentColor),
                  )
                : _notes.isEmpty
                ? SingleChildScrollView(child: _emptyState(theme))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                    children: _notes.map((n) => _noteTile(theme, n)).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
