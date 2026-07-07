import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../database/database_helper.dart';
import '../models/note.dart';
import 'login_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _addController = TextEditingController();
  final List<Note> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
    );
  }

  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);
    try {
      final notes = await DatabaseHelper.instance.getNotes();
      if (!mounted) return;
      setState(() {
        _notes
          ..clear()
          ..addAll(notes);
      });
    } catch (e) {
      if (!mounted) return;
      _showError('Impossible de charger les notes.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _addNote() async {
    final content = _addController.text.trim();
    if (content.isEmpty) {
      _showError('Veuillez saisir une note avant d\'ajouter.');
      return;
    }

    try {
      final id = await DatabaseHelper.instance.insertNote(content);
      if (!mounted) return;
      setState(() {
        _notes.add(Note(id: id, content: content));
        _addController.clear();
      });
    } catch (e) {
      if (!mounted) return;
      _showError('Impossible d\'ajouter la note.');
    }
  }

  Future<void> _deleteNote(Note note) async {
    try {
      await DatabaseHelper.instance.deleteNote(note.id!);
      if (!mounted) return;
      setState(() => _notes.removeWhere((n) => n.id == note.id));
    } catch (e) {
      if (!mounted) return;
      _showError('Impossible de supprimer la note.');
    }
  }

  Future<void> _editNote(Note note) async {
    final newContent = await showDialog<String>(
      context: context,
      builder: (context) => _EditNoteDialog(initialContent: note.content),
    );

    if (newContent == null || !mounted) return;

    if (newContent.isEmpty) {
      _showError('La note ne peut pas être vide.');
      return;
    }

    try {
      final updatedNote = note.copyWith(content: newContent);
      await DatabaseHelper.instance.updateNote(updatedNote);
      if (!mounted) return;
      setState(() {
        final index = _notes.indexWhere((n) => n.id == note.id);
        if (index != -1) {
          _notes[index] = updatedNote;
        }
      });
    } catch (e) {
      if (!mounted) return;
      _showError('Impossible de modifier la note.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des notes'),
        backgroundColor: AppColors.midnightBlue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _addController,
                    decoration: const InputDecoration(
                      hintText: 'Ajouter une note',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addNote(),
                  ),
                ),
                IconButton(
                  onPressed: _addNote,
                  icon: const Icon(
                    Icons.add_circle,
                    color: AppColors.midnightBlue,
                  ),
                  iconSize: 36,
                  tooltip: 'Ajouter',
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notes.isEmpty
                ? const Center(
                    child: Text(
                      'Aucune note pour le moment.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    itemCount: _notes.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final note = _notes[index];
                      return ListTile(
                        title: Text(note.content),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.grey),
                              tooltip: 'Modifier',
                              onPressed: () => _editNote(note),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.grey,
                              ),
                              tooltip: 'Supprimer',
                              onPressed: () => _deleteNote(note),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EditNoteDialog extends StatefulWidget {
  const _EditNoteDialog({required this.initialContent});

  final String initialContent;

  @override
  State<_EditNoteDialog> createState() => _EditNoteDialogState();
}

class _EditNoteDialogState extends State<_EditNoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialContent);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final content = _controller.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La note ne peut pas être vide.')),
      );
      return;
    }
    Navigator.pop(context, content);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifier la note'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: 'Entrez la nouvelle note',
          border: OutlineInputBorder(),
        ),
        maxLines: 3,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        TextButton(onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}
