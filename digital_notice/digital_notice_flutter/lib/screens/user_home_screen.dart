import 'package:digital_notice_client/digital_notice_client.dart';
import 'package:flutter/material.dart';

import '../client.dart';
import '../widgets/notice_card.dart';
import 'notice_details_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({
    super.key,
    required this.onOpenCategory,
  });

  final void Function(int categoryId) onOpenCategory;

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  bool _loading = true;
  String? _error;
  Map<String, int> _stats = {};
  List<Notice> _pinned = [];
  List<Notice> _recent = [];
  List<NoticeCategory> _categories = [];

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
        client.notice.getNotices(pinnedOnly: true, includeUnpublished: false),
        client.notice.getNotices(pinnedOnly: false, includeUnpublished: false),
        client.notice.getCategories(),
      ]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as Map<String, int>;
        _pinned = results[1] as List<Notice>;
        _recent = (results[2] as List<Notice>).take(6).toList();
        _categories = results[3] as List<NoticeCategory>;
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

  Future<void> _openDetails(Notice notice) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoticeDetailsScreen(noticeId: notice.id!),
      ),
    );
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatCard(
                label: 'Published Notices',
                value: '${_stats['totalPublished'] ?? 0}',
                icon: Icons.campaign_outlined,
              ),
              _StatCard(
                label: 'Pinned Notices',
                value: '${_stats['pinnedCount'] ?? 0}',
                icon: Icons.push_pin_outlined,
              ),
              _StatCard(
                label: 'Categories',
                value: '${_stats['categoryCount'] ?? 0}',
                icon: Icons.category_outlined,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Categories',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories
                .map(
                  (c) => ActionChip(
                    label: Text(c.name),
                    onPressed: () => widget.onOpenCategory(c.id!),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Pinned Notices',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_pinned.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No pinned notices right now.'),
              ),
            )
          else
            ..._pinned.map(
              (n) => NoticeCard(notice: n, onTap: () => _openDetails(n)),
            ),
          const SizedBox(height: 20),
          Text(
            'Recent Announcements',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_recent.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No published notices yet.'),
              ),
            )
          else
            ..._recent.map(
              (n) => NoticeCard(notice: n, onTap: () => _openDetails(n)),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 190,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
