import 'package:flutter/material.dart';

import '../../models/library_title.dart';
import '../../services/api_service.dart';
import './title_detail_page.dart';
import '../shared/wireframe_shell.dart';

class LibraryPage extends StatefulWidget {
  final int? userId;

  const LibraryPage({super.key, required this.userId});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  List<LibraryTitle> _titles = [];
  String _selectedCategory = 'All titles';
  String _genre = 'All genres';
  final Set<int> _savedTitleIds = {};
  bool _loading = true;
  String? _error;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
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
      final category = _selectedCategory == 'All titles'
          ? 'All'
          : _normalizeCategory(_selectedCategory);
      final titles = await ApiService.getTitles(
        search: _searchController.text,
        category: category,
      );
      if (!mounted) return;
      setState(() {
        _titles = titles;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  IconData _categoryIcon(String category) => switch (category) {
    'Manga' => Icons.auto_stories_outlined,
    'Audiobooks' => Icons.headphones_outlined,
    'Visual Novels' => Icons.menu_book_outlined,
    'Games' => Icons.sports_esports_outlined,
    _ => Icons.menu_book_rounded,
  };

  String _normalizeCategory(String category) => switch (category) {
    'Visual novels' => 'Visual Novels',
    'All titles' => 'All',
    _ => category,
  };

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 760;
    final content = Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          const Text(
            'Read. Play. Listen. Watch.',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Books, visual novels, games, audiobooks, manga and movies.',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search titles, creators, or words',
                    isDense: true,
                  ),
                  onSubmitted: (_) => _load(),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _load,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text('Search Library'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final category in const [
                  'All titles',
                  'Books',
                  'Visual Novels',
                  'Games',
                  'Audiobooks',
                  'Movies',
                  'Manga',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      selectedColor: const Color(0xFF7257A5),
                      labelStyle: TextStyle(
                        color: _selectedCategory == category
                            ? Colors.white
                            : const Color(0xFF66616F),
                        fontSize: 11,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                        _load();
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            )
          else if (_titles.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.search_off, size: 72),
                    const SizedBox(height: 16),
                    const Text(
                      'No results found',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Nothing matches the current search or filters.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategory = 'All titles';
                          _genre = 'All genres';
                          _searchController.clear();
                        });
                        _load();
                      },
                      child: const Text('Clear search and filters'),
                    ),
                  ],
                ),
              ),
            )
          else
            isDesktop ? _desktopResults(context) : _mobileResults(context),
          const SizedBox(height: 32),
        ],
      ),
    );
    return SingleChildScrollView(child: content);
  }

  Widget _desktopResults(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 220,
          child: WireframeCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FILTERS',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                _filterSelect('Medium', _selectedCategory),
                _filterSelect('Genre', _genre),
                _filterSelect('Language', 'All languages'),
                _filterSelect('Availability', 'Available now'),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _selectedCategory = 'All titles';
                        _genre = 'All genres';
                        _searchController.clear();
                      });
                      _load();
                    },
                    child: const Text('Reset filters'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Continue exploring',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 300,
                  mainAxisExtent: 232,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _titles.isEmpty ? 6 : _titles.length,
                itemBuilder: (context, index) {
                  if (_titles.isEmpty &&
                      _selectedCategory == 'All titles' &&
                      _searchController.text.trim().isEmpty) {
                    return const _EmptyTitleCard();
                  }
                  return _titleCard(context, _titles[index]);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mobileResults(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Continue exploring',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        for (final title in _titles) _titleCard(context, title),
      ],
    );
  }

  Widget _filterSelect(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFE1DEE8)),
            ),
            alignment: Alignment.centerLeft,
            child: Text(value, style: const TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _titleCard(BuildContext context, LibraryTitle title) {
    return WireframeCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: const Color(0xFFF1EDF8),
              alignment: Alignment.center,
              child: Icon(
                _categoryIcon(title.category),
                size: 44,
                color: const Color(0xFF7257A5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            title.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            !title.borrowingEnabled
                ? 'Borrowing paused'
                : title.availableCopies > 0
                ? '${title.availableCopies} available'
                : 'Unavailable',
            style: TextStyle(
              fontSize: 10,
              color: !title.borrowingEnabled
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TitleDetailPage(userId: widget.userId, title: title),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(38),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text('Read'),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: _savedTitleIds.contains(title.id)
                    ? 'Remove from saved'
                    : 'Save for later',
                child: IconButton(
                  onPressed: () {
                    setState(() {
                      if (_savedTitleIds.contains(title.id)) {
                        _savedTitleIds.remove(title.id);
                      } else {
                        _savedTitleIds.add(title.id);
                      }
                    });
                  },
                  icon: Icon(
                    _savedTitleIds.contains(title.id)
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                  ),
                  color: const Color(0xFF7257A5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyTitleCard extends StatelessWidget {
  const _EmptyTitleCard();

  @override
  Widget build(BuildContext context) {
    return WireframeCard(
      padding: const EdgeInsets.all(12),
      child: Center(
        child: Text(
          'NO COVER ART',
          style: TextStyle(
            fontSize: 9,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
