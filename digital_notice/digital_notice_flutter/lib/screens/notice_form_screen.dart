import 'package:digital_notice_client/digital_notice_client.dart';
import 'package:flutter/material.dart';

import '../client.dart';
import '../widgets/notice_card.dart';

class NoticeFormScreen extends StatefulWidget {
  const NoticeFormScreen({super.key, this.existing});

  final Notice? existing;

  @override
  State<NoticeFormScreen> createState() => _NoticeFormScreenState();
}

class _NoticeFormScreenState extends State<NoticeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;

  List<NoticeCategory> _categories = [];
  int? _categoryId;
  late DateTime _publishedAt;
  DateTime? _expiresAt;
  late bool _isPublished;
  late bool _isPinned;
  bool _loadingCategories = true;
  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _descController = TextEditingController(text: e?.description ?? '');
    _categoryId = e?.categoryId;
    _publishedAt = e?.publishedAt.toLocal() ?? DateTime.now();
    _expiresAt = e?.expiresAt?.toLocal();
    _isPublished = e?.isPublished ?? true;
    _isPinned = e?.isPinned ?? false;
    _loadCategories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await client.notice.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = cats;
        _categoryId ??= cats.isNotEmpty ? cats.first.id : null;
        _loadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = formatError(e);
        _loadingCategories = false;
      });
    }
  }

  Future<void> _pickDate({required bool isExpiry}) async {
    final initial = isExpiry ? (_expiresAt ?? _publishedAt) : _publishedAt;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (isExpiry) {
        _expiresAt = DateTime(picked.year, picked.month, picked.day, 23, 59);
      } else {
        _publishedAt = DateTime(picked.year, picked.month, picked.day, 9, 0);
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_isEditing) {
        await client.notice.updateNotice(
          id: widget.existing!.id!,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          categoryId: _categoryId!,
          publishedAt: _publishedAt,
          expiresAt: _expiresAt,
          isPublished: _isPublished,
          isPinned: _isPinned,
        );
      } else {
        await client.notice.createNotice(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          categoryId: _categoryId!,
          publishedAt: _publishedAt,
          expiresAt: _expiresAt,
          isPublished: _isPublished,
          isPinned: _isPinned,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = formatError(e);
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Notice' : 'Create Notice')),
      body: _loadingCategories
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_error != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(_error!),
                          ),
                          const SizedBox(height: 16),
                        ],
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Notice Title',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Title is required'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<int>(
                          initialValue: _categoryId,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(),
                          ),
                          items: _categories
                              .map(
                                (c) => DropdownMenuItem<int>(
                                  value: c.id,
                                  child: Text(c.name),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _categoryId = v),
                          validator: (v) =>
                              v == null ? 'Select a category' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _descController,
                          maxLines: 6,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            alignLabelWithHint: true,
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Description is required'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickDate(isExpiry: false),
                                icon: const Icon(Icons.calendar_today_outlined),
                                label: Text('Publish: ${formatShortDate(_publishedAt)}'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickDate(isExpiry: true),
                                icon: const Icon(Icons.event_busy_outlined),
                                label: Text(
                                  _expiresAt == null
                                      ? 'Expiry: None'
                                      : 'Expiry: ${formatShortDate(_expiresAt!)}',
                                ),
                              ),
                            ),
                            if (_expiresAt != null)
                              IconButton(
                                tooltip: 'Clear expiry date',
                                icon: const Icon(Icons.clear),
                                onPressed: () => setState(() => _expiresAt = null),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          title: const Text('Publish immediately'),
                          value: _isPublished,
                          onChanged: (v) => setState(() => _isPublished = v),
                        ),
                        SwitchListTile(
                          title: const Text('Pin to top'),
                          value: _isPinned,
                          onChanged: (v) => setState(() => _isPinned = v),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _saving ? null : _save,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: _saving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(_isEditing ? 'Save Changes' : 'Create Notice'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
