import 'package:digital_notice_client/digital_notice_client.dart';
import 'package:flutter/material.dart';

import '../client.dart';
import '../widgets/notice_card.dart';
import 'notice_details_screen.dart';

class AllNoticesScreen extends StatefulWidget {
  const AllNoticesScreen({super.key, this.initialCategoryId});

  final int? initialCategoryId;

  @override
  State<AllNoticesScreen> createState() => _AllNoticesScreenState();
}

class _AllNoticesScreenState extends State<AllNoticesScreen> {
  final _searchController = TextEditingController();
  bool _loading = true;
  String? _error;
  List<NoticeCategory> _categories = [];
  List<Notice> _notices = [];
  int? _selectedCategoryId;
  bool _pinnedOnly = false;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
    _load();
  }

  @override
  void didUpdateWidget(covariant AllNoticesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategoryId != oldWidget.initialCategoryId &&
        widget.initialCategoryId != null) {
      _selectedCategoryId = widget.initialCategoryId;
      _loadNotices();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cats = await client.notice.getCategories();
      final notices = await client.notice.getNotices(
        search: _searchController.text,
        categoryId: _selectedCategoryId,
        pinnedOnly: _pinnedOnly,
        includeUnpublished: false,
      );
      if (!mounted) return;
      setState(() {
        _categories = cats;
        _notices = notices;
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

  Future<void> _loadNotices() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final notices = await client.notice.getNotices(
        search: _searchController.text,
        categoryId: _selectedCategoryId,
        pinnedOnly: _pinnedOnly,
        includeUnpublished: false,
      );
      if (!mounted) return;
      setState(() {
        _notices = notices;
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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onSubmitted: (_) => _loadNotices(),
                  decoration: InputDecoration(
                    hintText: 'Search notices...',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _loadNotices();
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Pinned'),
                selected: _pinnedOnly,
                onSelected: (v) {
                  setState(() => _pinnedOnly = v);
                  _loadNotices();
                },
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedCategoryId == null,
                  onSelected: (_) {
                    setState(() => _selectedCategoryId = null);
                    _loadNotices();
                  },
                ),
              ),
              ..._categories.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c.name),
                    selected: _selectedCategoryId == c.id,
                    onSelected: (_) {
                      setState(() => _selectedCategoryId = c.id);
                      _loadNotices();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : _notices.isEmpty
                      ? const Center(child: Text('No matching notices found.'))
                      : RefreshIndicator(
                          onRefresh: _loadNotices,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _notices.length,
                            itemBuilder: (context, index) {
                              final notice = _notices[index];
                              return NoticeCard(
                                notice: notice,
                                onTap: () async {
                                  final changed = await Navigator.of(context).push<bool>(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          NoticeDetailsScreen(noticeId: notice.id!),
                                    ),
                                  );
                                  if (changed == true) _loadNotices();
                                },
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }
}
