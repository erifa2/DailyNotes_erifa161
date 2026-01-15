import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';

class NoteFormScreen extends StatefulWidget {
  final Note? note;
  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _contentC = TextEditingController();
  final _tagsC = TextEditingController();

  DateTime _date = DateTime.now();
  int _colorValue = 0xFF4F46E5;

  bool get _isEdit => widget.note != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _titleC.text = widget.note!.title;
      _contentC.text = widget.note!.content;
      _date = widget.note!.date;
      _colorValue = widget.note!.colorValue;
      _tagsC.text = widget.note!.tags.join(', ');
    }
  }

  @override
  void dispose() {
    _titleC.dispose();
    _contentC.dispose();
    _tagsC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day));
    }
  }

  void _pickColor(int value) {
    setState(() => _colorValue = value);
  }

  List<String> _parseTags(String raw) {
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final result = Note(
      id: _isEdit ? widget.note!.id : '${now.microsecondsSinceEpoch}',
      title: _titleC.text.trim(),
      content: _contentC.text.trim(),
      date: DateTime(_date.year, _date.month, _date.day, now.hour, now.minute),
      tags: _parseTags(_tagsC.text),
      colorValue: _colorValue,
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd MMM yyyy', 'id_ID');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Catatan' : 'Tambah Catatan'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _titleC,
                            decoration: const InputDecoration(
                              labelText: 'Judul',
                              prefixIcon: Icon(Icons.title),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _contentC,
                            minLines: 5,
                            maxLines: 10,
                            decoration: const InputDecoration(
                              labelText: 'Isi catatan',
                              alignLabelWithHint: true,
                              prefixIcon: Icon(Icons.notes_outlined),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Isi catatan wajib diisi' : null,
                          ),
                          const SizedBox(height: 12),

                          // Tags
                          TextFormField(
                            controller: _tagsC,
                            decoration: const InputDecoration(
                              labelText: 'Tags (pisahkan dengan koma)',
                              hintText: 'contoh: kuliah, tugas, ide',
                              prefixIcon: Icon(Icons.local_offer_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Tanggal
                          Row(
                            children: [
                              Expanded(
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Tanggal',
                                    prefixIcon: Icon(Icons.calendar_today_outlined),
                                  ),
                                  child: Text(df.format(_date)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              FilledButton.tonalIcon(
                                onPressed: _pickDate,
                                icon: const Icon(Icons.edit_calendar_outlined),
                                label: const Text('Pilih'),
                              )
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Color picker sederhana
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Aksen warna',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _ColorDot(
                                value: 0xFF4F46E5,
                                selected: _colorValue == 0xFF4F46E5,
                                onTap: () => _pickColor(0xFF4F46E5),
                              ),
                              _ColorDot(
                                value: 0xFF0EA5E9,
                                selected: _colorValue == 0xFF0EA5E9,
                                onTap: () => _pickColor(0xFF0EA5E9),
                              ),
                              _ColorDot(
                                value: 0xFF10B981,
                                selected: _colorValue == 0xFF10B981,
                                onTap: () => _pickColor(0xFF10B981),
                              ),
                              _ColorDot(
                                value: 0xFFF97316,
                                selected: _colorValue == 0xFFF97316,
                                onTap: () => _pickColor(0xFFF97316),
                              ),
                              _ColorDot(
                                value: 0xFFEF4444,
                                selected: _colorValue == 0xFFEF4444,
                                onTap: () => _pickColor(0xFFEF4444),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton.icon(
                              onPressed: _submit,
                              icon: Icon(_isEdit ? Icons.save_outlined : Icons.add),
                              label: Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Catatan'),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  final int value;
  final bool selected;
  final VoidCallback onTap;

  const _ColorDot({
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Color(value),
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? cs.onSurface : cs.outlineVariant,
            width: selected ? 2.2 : 1,
          ),
        ),
        child: selected
            ? Icon(Icons.check, size: 18, color: cs.onPrimary)
            : const SizedBox.shrink(),
      ),
    );
  }
}
