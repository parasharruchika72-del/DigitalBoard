import 'package:digital_notice_client/digital_notice_client.dart';
import 'package:flutter/material.dart';

import '../client.dart';
import '../widgets/notice_card.dart';
import 'notice_form_screen.dart';

class NoticeDetailsScreen extends StatefulWidget {
  const NoticeDetailsScreen({super.key, required this.noticeId});

  final int noticeId;

  @override
  State<NoticeDetailsScreen> createState() => _NoticeDetailsScreenState();
}

class _NoticeDetailsScreenState extends State<NoticeDetailsScreen> {
  bool _loading = true;
  String? _error;
  Notice? _notice;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final notice = await client.notice.getNoticeById(widget.noticeId);
      if (!mounted) return;
      setState(() {
        _notice = notice;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = formatError(e);
        _loading = false;
      });
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Notice'),
        content: const Text('Are you sure you want to delete this notice?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await client.notice.deleteNotice(widget.noticeId);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(formatError(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notice Details'),
          actions: [
            if (authState.isAdmin && _notice != null) ...[
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final saved = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => NoticeFormScreen(existing: _notice),
                    ),
                  );
                  if (saved == true) {
                    _changed = true;
                    _load();
                  }
                },
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: _delete,
              ),
            ],
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!),
                        const SizedBox(height: 12),
                        FilledButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Chip(label: Text(_notice!.categoryName)),
                                if (_notice!.isPinned)
                                  const Chip(
                                    avatar: Icon(Icons.push_pin, size: 16),
                                    label: Text('Pinned'),
                                  ),
                                if (authState.isAdmin)
                                  Chip(
                                    label: Text(
                                      _notice!.isPublished ? 'Published' : 'Draft',
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _notice!.title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'By ${_notice!.authorName} • Published ${formatShortDate(_notice!.publishedAt)}'
                              '${_notice!.expiresAt != null ? ' • Expires ${formatShortDate(_notice!.expiresAt!)}' : ''}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const Divider(height: 28),
                            SelectableText(
                              _notice!.description,
                              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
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
