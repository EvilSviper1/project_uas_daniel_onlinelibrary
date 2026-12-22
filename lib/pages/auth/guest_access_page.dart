import 'package:flutter/material.dart';

import './login_page.dart';
import './registration_page.dart';
import '../shared/wireframe_shell.dart';

class GuestAccessPage extends StatelessWidget {
  final String action;

  const GuestAccessPage({super.key, required this.action});

  Future<void> _signIn(BuildContext context) async {
    final userId = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage(returnUserId: true)),
    );
    if (!context.mounted || userId == null) return;
    Navigator.pop(context, userId);
  }

  Future<void> _register(BuildContext context) async {
    final result = await Navigator.push<RegistrationResult>(
      context,
      MaterialPageRoute(builder: (_) => const RegistrationPage()),
    );
    if (!context.mounted || result == null) return;
    await _signIn(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 760;
    final content = WireframeCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.lock_outline, size: 64, color: Color(0xFF7257A5)),
          const SizedBox(height: 16),
          Text(
            'Sign in to $action',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'You can browse the library as a guest. Create an account or sign in to borrow titles, open media, and manage loans.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => _signIn(context),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: const Text('Sign in'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _register(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: const Text('Create account'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue browsing'),
          ),
        ],
      ),
    );

    return WireframePage(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(isDesktop ? 32 : 16),
          child: SizedBox(width: 460, child: content),
        ),
      ),
    );
  }
}
