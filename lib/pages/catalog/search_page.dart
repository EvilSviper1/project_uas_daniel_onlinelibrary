import 'package:flutter/material.dart';

import '../../models/library_title.dart';
import '../../services/api_service.dart';
import './title_detail_page.dart';

class SearchPage extends StatefulWidget {
  final int? userId;

  const SearchPage({super.key, required this.userId});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  String _selectedCategory = 'All';
  List<LibraryTitle> _results = [];
  bool _searched = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String keyword) async {
    setState(() {
      _searched = true;
      _loading = true;
      _error = null;
    });
    try {
      final results = await ApiService.getTitles(
        search: keyword,
        category: _selectedCategory,
      );
      if (!mounted) return;
      setState(() {
        _results = results;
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

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;
    return Padding(
      padding: EdgeInsets.all(isDesktop ? 32 : 16),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: SearchBar(
                controller: _controller,
                hintText: 'Search titles or authors',
                leading: const Icon(Icons.search),
                onSubmitted: _search,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final category in const [
                      'All',
                      'Books',
                      'Manga',
                      'Audiobooks',
                      'Visual Novels',
                      'Games',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          selectedColor: const Color(0xFFF1EDF8),
                          onSelected: (_) {
                            setState(() => _selectedCategory = category);
                            if (_controller.text.trim().isNotEmpty) {
                              _search(_controller.text);
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(child: Text(_error!))
                : _searched && _results.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 64),
                        SizedBox(height: 16),
                        Text(
                          'No search results',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('Try a different title or author.'),
                      ],
                    ),
                  )
                : _results.isEmpty
                ? const Center(child: Text('Enter a title or author to search'))
                : ListView(
                    children: [
                      for (final title in _results)
                        Card(
                          child: ListTile(
                            title: Text(title.title),
                            subtitle: Text(title.author),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TitleDetailPage(
                                  userId: widget.userId,
                                  title: title,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
