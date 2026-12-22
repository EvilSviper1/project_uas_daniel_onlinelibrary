import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../shared/wireframe_shell.dart';

class AdminConsolePage extends StatefulWidget {
  final VoidCallback? onManageCatalog;

  const AdminConsolePage({super.key, this.onManageCatalog});

  @override
  State<AdminConsolePage> createState() => _AdminConsolePageState();
}

class _AdminConsolePageState extends State<AdminConsolePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  List<Map<String, dynamic>> _librarians = [];
  bool _loading = true;
  bool _creating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLibrarians();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadLibrarians() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final librarians = await ApiService.getLibrarians();
      if (!mounted) return;
      setState(() {
        _librarians = librarians;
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

  Future<void> _createLibrarian() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _creating = true);
    try {
      await ApiService.createLibrarian(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      await _loadLibrarians();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Librarian account created.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create account: $error')),
      );
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WireframePage(
      onBrowse: () => Navigator.pop(context),
      onAccount: () => Navigator.pop(context),
      accountLabel: 'Back to library',
      scroll: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ADMIN / LIBRARIANS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Admin console',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Create librarian accounts and view existing staff access.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (widget.onManageCatalog != null) ...[
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: widget.onManageCatalog,
                          icon: const Icon(Icons.library_books_outlined),
                          label: const Text('Manage catalog'),
                        ),
                      ],
                      const SizedBox(height: 20),
                      WireframeCard(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Create librarian account',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _nameController,
                                maxLength: 120,
                                decoration: const InputDecoration(
                                  labelText: 'Full name',
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Enter a full name.'
                                    : null,
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                ),
                                validator: (value) {
                                  final email = value?.trim() ?? '';
                                  if (!email.contains('@') ||
                                      email.endsWith('@') ||
                                      email.startsWith('@')) {
                                    return 'Enter a valid email address.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Temporary password',
                                  helperText: 'At least 8 characters.',
                                ),
                                validator: (value) => (value?.length ?? 0) < 8
                                    ? 'Use at least 8 characters.'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: _creating ? null : _createLibrarian,
                                child: Text(
                                  _creating
                                      ? 'Creating account...'
                                      : 'Create librarian',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Librarian accounts',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              ..._librarianSlivers(context),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _librarianSlivers(BuildContext context) {
    if (_loading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (_error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _loadLibrarians,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      ];
    }
    if (_librarians.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No librarian accounts yet.')),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            if (index.isOdd) return const SizedBox(height: 8);
            final librarianIndex = index ~/ 2;
            if (librarianIndex >= _librarians.length) return null;
            final librarian = _librarians[librarianIndex];
            return _librarianTile(librarian);
          }, childCount: _librarians.length * 2 - 1),
        ),
      ),
    ];
  }

  Widget _librarianTile(Map<String, dynamic> librarian) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
        title: Text(librarian['full_name']?.toString() ?? 'Librarian'),
        subtitle: Text(librarian['email']?.toString() ?? ''),
        trailing: const Chip(label: Text('Librarian')),
      ),
    );
  }
}
