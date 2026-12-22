import 'package:flutter/material.dart';

import '../auth/auth_choice_page.dart';

class WireframeHeader extends StatelessWidget {
  final String active;
  final VoidCallback? onBrowse;
  final VoidCallback? onLibrary;
  final VoidCallback? onAbout;
  final VoidCallback? onAccount;
  final VoidCallback? onStaffCatalog;
  final VoidCallback? onAdminConsole;
  final String accountLabel;

  const WireframeHeader({
    super.key,
    this.active = 'Browse',
    this.onBrowse,
    this.onLibrary,
    this.onAbout,
    this.onAccount,
    this.onStaffCatalog,
    this.onAdminConsole,
    this.accountLabel = 'Sign in',
  });

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 980;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: desktop ? 80 : 68,
          width: double.infinity,
          color: Theme.of(context).colorScheme.surface,
          padding: EdgeInsets.symmetric(horizontal: desktop ? 48 : 16),
          child: Row(
            children: [
              Text(
                'GENESIS ARCHIVES',
                style: TextStyle(
                  fontSize: desktop ? 15 : 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (desktop) ...[
                const SizedBox(width: 96),
                _navLink(context, 'Browse', active == 'Browse', onBrowse),
                const SizedBox(width: 28),
                _navLink(
                  context,
                  'My library',
                  active == 'My library',
                  onLibrary,
                ),
                const SizedBox(width: 28),
                _navLink(context, 'About', active == 'About', onAbout),
              ],
              if (onStaffCatalog != null) ...[
                const Spacer(),
                OutlinedButton(
                  onPressed: onStaffCatalog,
                  child: const Text('Staff workspace'),
                ),
              ],
              if (onAdminConsole != null) ...[
                const Spacer(),
                OutlinedButton(
                  onPressed: onAdminConsole,
                  child: const Text('Admin console'),
                ),
              ],
              if (onStaffCatalog == null && onAdminConsole == null)
                const Spacer(),
              OutlinedButton(
                onPressed:
                    onAccount ??
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthChoicePage()),
                    ),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(desktop ? 86 : 72, 38),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: Text(accountLabel),
              ),
            ],
          ),
        ),
        Container(
          height: 3,
          width: double.infinity,
          color: const Color(0xFF7257A5),
        ),
      ],
    );
  }

  Widget _navLink(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback? callback,
  ) {
    return TextButton(
      onPressed: callback,
      style: TextButton.styleFrom(
        foregroundColor: selected
            ? const Color(0xFF7257A5)
            : Theme.of(context).colorScheme.onSurfaceVariant,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        textStyle: TextStyle(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      child: Text(label),
    );
  }
}

class WireframeFooter extends StatelessWidget {
  const WireframeFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 760;
    return Container(
      height: desktop ? 72 : 88,
      width: double.infinity,
      color: Theme.of(context).colorScheme.surface,
      padding: EdgeInsets.symmetric(horizontal: desktop ? 48 : 16),
      child: Row(
        children: [
          const Text(
            'GENESIS ARCHIVES',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 28),
          Expanded(
            child: Text(
              'Stories and experiences, all in one place.',
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Text('Help', style: TextStyle(fontSize: 10)),
          const SizedBox(width: 20),
          const Text('Contact', style: TextStyle(fontSize: 10)),
          const SizedBox(width: 20),
          const Text('Privacy', style: TextStyle(fontSize: 10)),
        ],
      ),
    );
  }
}

class WireframePage extends StatelessWidget {
  final String active;
  final Widget child;
  final VoidCallback? onBrowse;
  final VoidCallback? onLibrary;
  final VoidCallback? onAbout;
  final VoidCallback? onAccount;
  final VoidCallback? onStaffCatalog;
  final VoidCallback? onAdminConsole;
  final String accountLabel;
  final bool scroll;

  const WireframePage({
    super.key,
    required this.child,
    this.active = 'Browse',
    this.onBrowse,
    this.onLibrary,
    this.onAbout,
    this.onAccount,
    this.onStaffCatalog,
    this.onAdminConsole,
    this.accountLabel = 'Sign in',
    this.scroll = true,
  });

  @override
  Widget build(BuildContext context) {
    final body = Container(
      width: double.infinity,
      color: Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          WireframeHeader(
            active: active,
            onBrowse: onBrowse,
            onLibrary: onLibrary,
            onAbout: onAbout,
            onAccount: onAccount,
            onStaffCatalog: onStaffCatalog,
            onAdminConsole: onAdminConsole,
            accountLabel: accountLabel,
          ),
          Expanded(child: scroll ? SingleChildScrollView(child: body) : body),
          const WireframeFooter(),
        ],
      ),
    );
  }
}

class WireframeCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const WireframeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      padding: padding,
      child: Material(color: Colors.transparent, child: child),
    );
  }
}
