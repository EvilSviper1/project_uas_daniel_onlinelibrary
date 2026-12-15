import 'package:flutter/material.dart';

import '../shared/wireframe_shell.dart';

class AboutPage extends StatelessWidget {
  final VoidCallback? onBrowse;
  final VoidCallback? onLibrary;
  final VoidCallback? onAccount;

  const AboutPage({super.key, this.onBrowse, this.onLibrary, this.onAccount});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 760;
    return WireframePage(
      active: 'About',
      onBrowse: onBrowse,
      onLibrary: onLibrary,
      onAbout: null,
      onAccount: onAccount,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 32 : 16,
              32,
              isDesktop ? 32 : 16,
              48,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Access & borrowing',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Know what you can access, how holds and loans work, and what happens next.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                WireframeCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 118,
                        height: 118,
                        color: const Color(0xFFF1EDF8),
                        child: const Icon(Icons.menu_book_rounded, size: 48),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Letters from the Stars',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text('Author Studio · 16+ · Mine Loop'),
                            SizedBox(height: 10),
                            Text(
                              'Available now',
                              style: TextStyle(
                                color: Color(0xFF7257A5),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Sign in or open My library to borrow this title.',
                              ),
                            ),
                          );
                        },
                        child: const Text('Borrow now'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'How access works',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: isDesktop ? 3 : 1,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: isDesktop ? 1.55 : 2.4,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    _InfoCard(
                      title: 'Free access',
                      body: 'Open collections are available with or without an account.',
                    ),
                    _InfoCard(
                      title: 'Borrowing',
                      body: 'Borrow eligible titles for a limited period. Renew when available.',
                    ),
                    _InfoCard(
                      title: 'Subscription titles',
                      body: 'Membership titles may require a subscription or hold.',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String body;

  const _InfoCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return WireframeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
