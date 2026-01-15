import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/note.dart';
import '../services/local_auth_service.dart';
import '../services/note_storage_service.dart';
import '../widgets/note_card.dart';

import 'login_screen.dart';
import 'note_form_screen.dart';
import 'note_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NoteStorageService _storage = NoteStorageService();
  final LocalAuthService _auth = LocalAuthService();

  List<Note> _notes = [];
  bool _loading = true;
  String _query = '';

  Timer? _snackTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _snackTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final notes = await _storage.loadNotes();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  Future<void> _saveAll() async => _storage.saveNotes(_notes);

  List<Note> get _filtered {
    if (_query.trim().isEmpty) return _notes;
    final q = _query.toLowerCase();
    return _notes.where((n) {
      final tags = n.tags.join(' ').toLowerCase();
      return n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q) ||
          tags.contains(q);
    }).toList();
  }

  List<Note> get _recentNotes => _filtered.take(4).toList();
  List<Note> get _allNotes => _filtered;

  Future<void> _addNote() async {
    final created = await Navigator.of(context).push<Note>(
      MaterialPageRoute(builder: (_) => const NoteFormScreen()),
    );
    if (created != null) {
      setState(() => _notes = [created, ..._notes]);
      await _saveAll();
    }
  }

  Future<void> _editNote(Note note) async {
    final updated = await Navigator.of(context).push<Note>(
      MaterialPageRoute(builder: (_) => NoteFormScreen(note: note)),
    );
    if (updated != null) {
      setState(() {
        final idx = _notes.indexWhere((n) => n.id == updated.id);
        if (idx != -1) _notes[idx] = updated;
        _notes.sort((a, b) => b.date.compareTo(a.date));
      });
      await _saveAll();
    }
  }

  // ✅ SnackBar: fixed di bawah + dipaksa hilang
  Future<void> _deleteNote(Note note) async {
    setState(() => _notes.removeWhere((n) => n.id == note.id));
    await _saveAll();

    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    // bersihkan snackbar lama
    _snackTimer?.cancel();
    messenger.clearSnackBars();

    messenger.showSnackBar(
      SnackBar(
        // ✅ ini bikin posisinya benar-benar di paling bawah
        behavior: SnackBarBehavior.fixed,
        duration: const Duration(seconds: 3),
        content: const Text('Catatan dihapus'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            messenger.clearSnackBars();
            setState(() {
              _notes = [note, ..._notes]..sort((a, b) => b.date.compareTo(a.date));
            });
            await _saveAll();
          },
        ),
      ),
    );

    // ✅ paksa hilang setelah 3 detik (antis "nempel" di web)
    _snackTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    });
  }

  Future<void> _logout() async {
    // bersihin snackbar sebelum pindah screen
    _snackTimer?.cancel();
    ScaffoldMessenger.of(context).clearSnackBars();

    await _auth.logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _openDetail(Note note) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final today = DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 96),
                children: [
                  // HEADER
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: LinearGradient(
                        colors: [cs.primaryContainer, cs.surface],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hello 👋',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    today,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: cs.outline),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: _logout,
                              tooltip: 'Logout',
                              icon: const Icon(Icons.logout),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          onChanged: (v) => setState(() => _query = v),
                          decoration: const InputDecoration(
                            hintText: 'Search notes…',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // RECENT
                  Text(
                    'Recent Notes',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 150,
                    child: _recentNotes.isEmpty
                        ? const _Empty(text: 'No recent notes')
                        : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _recentNotes.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 12),
                            itemBuilder: (context, i) {
                              final n = _recentNotes[i];
                              return SizedBox(
                                width: 230,
                                child: NoteCard(
                                  title: n.title,
                                  content: n.content,
                                  dateText: DateFormat('dd MMM').format(n.date),
                                  accentColor: Color(n.colorValue),
                                  tags: n.tags,
                                  onTap: () => _openDetail(n),
                                  onEdit: () => _editNote(n),
                                  onDelete: () => _deleteNote(n),
                                ),
                              );
                            },
                          ),
                  ),

                  const SizedBox(height: 24),

                  // ALL
                  Text(
                    'All Notes',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),

                  if (_allNotes.isEmpty)
                    const _Empty(text: 'No notes available')
                  else
                    ..._allNotes.map((n) {
                      return Dismissible(
                        key: ValueKey(n.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.only(right: 18),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: cs.errorContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.delete_outline, color: cs.onErrorContainer),
                        ),
                        onDismissed: (_) => _deleteNote(n),
                        child: NoteCard(
                          title: n.title,
                          content: n.content,
                          dateText: DateFormat('EEE, dd MMM').format(n.date),
                          accentColor: Color(n.colorValue),
                          tags: n.tags,
                          onTap: () => _openDetail(n),
                          onEdit: () => _editNote(n),
                          onDelete: () => _deleteNote(n),
                        ),
                      );
                    }),
                ],
              ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final String text;
  const _Empty({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.6),
      ),
      child: Text(text),
    );
  }
}
