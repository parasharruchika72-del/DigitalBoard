import 'package:digital_notice_client/digital_notice_client.dart';
import 'package:flutter/material.dart';

import '../client.dart';
import '../widgets/notice_card.dart';
import 'notice_details_screen.dart';
import 'notice_form_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _loading = true;
  String? _error;
  Map<String, int> _stats = {};
  List<Notice> _notices = [];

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
      final results = await Future.wait([
        client.notice.getDashboardStats(),
        client.notice.getNotices(pinnedOnly: false, includeUnpublished: true),
      ]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as Map<String, int>;
        _notices = results[1] as List<Notice>;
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

  Future<void> _createCategoryDialog() async {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Category Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await client.notice.createCategory(
                  name: nameController.text,
                  description: descController.text.isEmpty ? null : descController.text,
                );
                if (ctx.mounted) Navigator.pop(ctx, true);
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(formatError(e))),
                  );
                }
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    nameController.dispose();
    descController.dispose();
    if (created == true) _load();
  }

  Future<void> _togglePublish(Notice notice) async {
    try {
      await client.notice.togglePublish(notice.id!, !notice.isPublished);
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(formatError(e))));
      }
    }
  }

  Future<void> _togglePin(Notice notice) async {
    try {
      await client.notice.togglePin(notice.id!, !notice.isPinned);
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(formatError(e))));
      }
    }
  }

  Future<void> _deleteNotice(Notice notice) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Notice'),
        content: Text('Delete "${notice.title}"?'),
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
    if (ok != true) return;
    try {
      await client.notice.deleteNotice(notice.id!);
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(formatError(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!authState.isAdmin) {
      return const Center(child: Text('Admin access required.'));
    }
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Admin Dashboard',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _createCategoryDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('New Category'),
                    ),
                    FilledButton.icon(
                      onPressed: () async {
                        final saved = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => const NoticeFormScreen(),
                          ),
                        );
                        if (saved == true) _load();
                      },
                      icon: const Icon(Icons.post_add),
                      label: const Text('Create Notice'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                Chip(label: Text('Published: ${_stats['totalPublished'] ?? 0}')),
                Chip(label: Text('Pinned: ${_stats['pinnedCount'] ?? 0}')),
                Chip(label: Text('Drafts: ${_stats['draftCount'] ?? 0}')),
                Chip(label: Text('Categories: ${_stats['categoryCount'] ?? 0}')),
              ],
            ),
            const SizedBox(height: 16),
            if (_notices.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No notices created yet. Tap "Create Notice" to add one.'),
                ),
              )
            else
              ..._notices.map(
                (n) => NoticeCard(
                  notice: n,
                  showStatusBadge: true,
                  onTap: () async {
                    final changed = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => NoticeDetailsScreen(noticeId: n.id!),
                      ),
                    );
                    if (changed == true) _load();
                  },
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) async {
                      switch (action) {
                        case 'edit':
                          final saved = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => NoticeFormScreen(existing: n),
                            ),
                          );
                          if (saved == true) _load();
                        case 'publish':
                          await _togglePublish(n);
                        case 'pin':
                          await _togglePin(n);
                        case 'delete':
                          await _deleteNotice(n);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'publish',
                        child: Text(n.isPublished ? 'Unpublish' : 'Publish'),
                      ),
                      PopupMenuItem(
                        value: 'pin',
                        child: Text(n.isPinned ? 'Unpin' : 'Pin'),
                      ),
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
