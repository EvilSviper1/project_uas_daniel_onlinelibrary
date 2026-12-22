import 'package:flutter/material.dart';

import '../account/account_page.dart';
import '../catalog/library_page.dart';
import './loans_page.dart';
import '../catalog/search_page.dart';
import '../shared/wireframe_shell.dart';
import '../info/about_page.dart';
import '../auth/guest_access_page.dart';
import '../auth/auth_choice_page.dart';
import '../staff/staff_catalog_page.dart';
import '../admin/admin_console_page.dart';

class LibraryHomePage extends StatefulWidget {
  final int? userId;
  final bool isLibrarian;
  final bool isAdmin;

  const LibraryHomePage({
    super.key,
    required this.userId,
    this.isLibrarian = false,
    this.isAdmin = false,
  });

  @override
  State<LibraryHomePage> createState() => _LibraryHomePageState();
}

class _LibraryHomePageState extends State<LibraryHomePage> {
  int _selectedIndex = 0;
  int _catalogRevision = 0;

  static const _titles = ['Library', 'My loans', 'Search', 'Account'];

  Future<void> _openStaffCatalog() async {
    if (!widget.isLibrarian && !widget.isAdmin) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StaffCatalogPage()),
    );
    if (mounted) setState(() => _catalogRevision++);
  }

  Future<void> _openAdminConsole() async {
    if (!widget.isAdmin) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminConsolePage(onManageCatalog: _openStaffCatalog),
      ),
    );
    if (mounted) setState(() => _catalogRevision++);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      LibraryPage(key: ValueKey(_catalogRevision), userId: widget.userId),
      LoansPage(userId: widget.userId),
      SearchPage(userId: widget.userId),
      AccountPage(
        userId: widget.userId,
        onBrowse: () => setState(() => _selectedIndex = 0),
        onLibrary: () => setState(() => _selectedIndex = 1),
      ),
    ];

    final isDesktop = MediaQuery.sizeOf(context).width >= 900;
    if (isDesktop) {
      return Scaffold(
        body: WireframePage(
          active: _selectedIndex == 1
              ? 'My library'
              : _selectedIndex == 2
              ? 'Browse'
              : _selectedIndex == 3
              ? 'About'
              : 'Browse',
          onBrowse: () => setState(() => _selectedIndex = 0),
          onLibrary: widget.userId == null
              ? () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const GuestAccessPage(action: 'open My Library'),
                  ),
                )
              : () => setState(() => _selectedIndex = 1),
          onAbout: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AboutPage(
                onBrowse: () => Navigator.pop(context),
                onLibrary: () {
                  Navigator.pop(context);
                  if (widget.userId == null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const GuestAccessPage(action: 'open My Library'),
                      ),
                    );
                    return;
                  }
                  setState(() => _selectedIndex = 1);
                },
                onAccount: () {
                  Navigator.pop(context);
                  if (widget.userId == null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthChoicePage()),
                    );
                    return;
                  }
                  setState(() => _selectedIndex = 3);
                },
              ),
            ),
          ),
          onAccount: widget.userId == null
              ? () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthChoicePage()),
                )
              : () => setState(() => _selectedIndex = 3),
          accountLabel: widget.userId == null ? 'Sign in' : 'Account',
          onStaffCatalog: widget.isLibrarian ? _openStaffCatalog : null,
          onAdminConsole: widget.isAdmin ? _openAdminConsole : null,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: pages[_selectedIndex],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          if (widget.isLibrarian)
            IconButton(
              tooltip: 'Staff workspace',
              onPressed: _openStaffCatalog,
              icon: const Icon(Icons.admin_panel_settings_outlined),
            ),
          if (widget.isAdmin)
            IconButton(
              tooltip: 'Admin console',
              onPressed: _openAdminConsole,
              icon: const Icon(Icons.admin_panel_settings),
            ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (widget.userId == null && (index == 1 || index == 3)) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GuestAccessPage(
                  action: index == 1 ? 'open My Library' : 'open your account',
                ),
              ),
            );
            return;
          }
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_library_outlined),
            selectedIcon: Icon(Icons.local_library),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Loans',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
