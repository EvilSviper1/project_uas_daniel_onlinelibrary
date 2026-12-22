import 'package:flutter/material.dart';

import '../../models/library_title.dart';
import '../../services/api_service.dart';
import '../shared/wireframe_shell.dart';
import './edit_title_availability_page.dart';

class StaffCatalogPage extends StatefulWidget {
  const StaffCatalogPage({super.key});

  @override
  State<StaffCatalogPage> createState() => _StaffCatalogPageState();
}

class _StaffCatalogPageState extends State<StaffCatalogPage> {
  final _searchController = TextEditingController();
  List<LibraryTitle> _titles = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTitles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTitles() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final titles = await ApiService.getStaffTitles();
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

  Future<void> _editTitle(LibraryTitle title) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditTitleAvailabilityPage(title: title),
      ),
    );
    if (saved == true) await _loadTitles();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filteredTitles = _titles.where((title) {
      return title.title.toLowerCase().contains(query) ||
          title.author.toLowerCase().contains(query);
    }).toList();

    return WireframePage(
      active: 'Staff catalog',
      onBrowse: () => Navigator.pop(context),
      onAccount: () => Navigator.pop(context),
      accountLabel: 'View public catalog',
      scroll: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'STAFF / CATALOG',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Staff catalog',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Find a title and manage whether new loans are available.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search by title or creator',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Availability updates affect new loans and are shown in the public catalog.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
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
                              OutlinedButton(
                                onPressed: _loadTitles,
                                child: const Text('Try again'),
                              ),
                            ],
                          ),
                        )
                      : filteredTitles.isEmpty
                      ? const Center(child: Text('No titles found.'))
                      : ListView.separated(
                          itemCount: filteredTitles.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final title = filteredTitles[index];
                            final compact =
                                MediaQuery.sizeOf(context).width < 560;
                            return Card(
                              child: ListTile(
                                title: Text(
                                  title.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${title.author} · ${title.category} · '
                                  '${title.availableCopies} available copies',
                                ),
                                trailing: compact
                                    ? Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _availabilityLabel(context, title),
                                          OutlinedButton(
                                            onPressed: () => _editTitle(title),
                                            child: const Text('Edit'),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _availabilityLabel(context, title),
                                          const SizedBox(width: 8),
                                          OutlinedButton(
                                            onPressed: () => _editTitle(title),
                                            child: const Text('Edit'),
                                          ),
                                        ],
                                      ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _availabilityLabel(BuildContext context, LibraryTitle title) {
    return Text(
      title.borrowingEnabled ? 'Available' : 'Paused',
      style: TextStyle(
        color: title.borrowingEnabled
            ? Colors.green.shade700
            : Theme.of(context).colorScheme.error,
      ),
    );
  }
}
