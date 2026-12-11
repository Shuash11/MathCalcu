import 'package:calculus_system/notes/note_model.dart';
import 'package:calculus_system/notes/notes_service.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Create/edit one note. Returns true when the list should reload
/// (saved or deleted). Blank notes are never persisted.
class NoteEditorScreen extends StatefulWidget {
  final Note? existing;
  final NotesService service;

  const NoteEditorScreen({super.key, this.existing, required this.service});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.existing?.body ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    if (title.isEmpty && body.isEmpty) {
      Navigator.of(context).pop(false);
      return;
    }
    final now = DateTime.now();
    final note = Note(
      id: widget.existing?.id ?? now.microsecondsSinceEpoch.toString(),
      title: title,
      body: body,
      updatedAt: now,
    );
    await widget.service.upsertNote(note);
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _confirmDelete() async {
    final theme = context.read<ThemeProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: theme.card,
        title: Text('Delete note?', style: TextStyle(color: theme.textPrimary)),
        content: Text(
          'This note will be permanently deleted.',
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
    if (confirmed == true && widget.existing != null) {
      await widget.service.deleteNote(widget.existing!.id);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  InputDecoration _decoration(String hint, ThemeProvider theme) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: theme.textSecondary),
      filled: true,
      fillColor: theme.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: theme.textPrimary.withValues(alpha: 0.15),
          width: 1.5,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: theme.textPrimary.withValues(alpha: 0.15),
          width: 1.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: theme.accentColor, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final isNew = widget.existing == null;

    return Scaffold(
      backgroundColor: theme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isNew ? 'New note' : 'Edit note',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: theme.textPrimary,
          ),
        ),
        actions: [
          if (!isNew)
            IconButton(
              tooltip: 'Delete note',
              icon: Icon(Icons.delete_outline_rounded, color: theme.errorColor),
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _titleCtrl,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: theme.textPrimary,
            ),
            decoration: _decoration('Title (optional)', theme),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyCtrl,
            style: TextStyle(
              fontSize: 16,
              color: theme.textPrimary,
              height: 1.45,
            ),
            decoration: _decoration(
              'Write formulas, steps, or reminders…',
              theme,
            ),
            keyboardType: TextInputType.multiline,
            minLines: 8,
            maxLines: null,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.accentColor,
                foregroundColor: theme.surface,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                isNew ? 'Save note' : 'Save changes',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
