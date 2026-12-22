import 'package:flutter/material.dart';

import '../../models/library_title.dart';
import '../../services/api_service.dart';
import '../media/loan_limit_page.dart';
import '../media/media_error_page.dart';
import '../media/title_unavailable_page.dart';
import '../media/waitlist_page.dart';
import '../auth/guest_access_page.dart';

class TitleDetailPage extends StatefulWidget {
  final int? userId;
  final LibraryTitle title;

  const TitleDetailPage({super.key, required this.userId, required this.title});

  @override
  State<TitleDetailPage> createState() => _TitleDetailPageState();
}

class _TitleDetailPageState extends State<TitleDetailPage> {
  int? _userId;

  LibraryTitle get title => widget.title;

  @override
  void initState() {
    super.initState();
    _userId = widget.userId;
  }

  Future<void> _borrow(BuildContext context) async {
    var activeUserId = _userId;
    if (activeUserId == null) {
      activeUserId = await Navigator.push<int>(
        context,
        MaterialPageRoute<int>(
          builder: (_) => const GuestAccessPage(action: 'borrow this title'),
        ),
      );
      if (!context.mounted || activeUserId == null) return;
      setState(() => _userId = activeUserId);
    }
    try {
      final result = await ApiService.borrow(activeUserId, title.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result['message'].toString())));
    } catch (error) {
      if (!context.mounted) return;
      if (error.toString().contains('limit')) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LoanLimitPage()),
        );
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _joinWaitlist(BuildContext context) async {
    if (_userId == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const GuestAccessPage(action: 'join this waitlist'),
        ),
      );
      return;
    }
    try {
      await ApiService.joinWaitlist(_userId!, title.id);
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WaitlistJoinedPage(title: title.title),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;
    final categoryIcon = switch (title.category) {
      'Manga' => Icons.auto_stories_outlined,
      'Audiobooks' => Icons.headphones_outlined,
      'Visual Novels' => Icons.menu_book_outlined,
      'Games' => Icons.sports_esports_outlined,
      _ => Icons.menu_book_rounded,
    };
    final cover = Container(
      height: isDesktop ? 420 : 220,
      decoration: BoxDecoration(
        color: const Color(0xFFF1EDF8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Icon(categoryIcon, size: 96, color: Color(0xFF7257A5)),
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(title.author),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF1EDF8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            title.category,
            style: const TextStyle(
              color: Color(0xFF7257A5),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title.description.isEmpty
              ? 'No description available.'
              : title.description,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          !title.borrowingEnabled
              ? 'Borrowing is paused'
              : title.availableCopies > 0
              ? '${title.availableCopies} available'
              : 'Unavailable',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: !title.borrowingEnabled
              ? null
              : title.availableCopies > 0
              ? () => _borrow(context)
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TitleUnavailablePage(userId: _userId, title: title),
                  ),
                ),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(
            !title.borrowingEnabled
                ? 'Borrowing paused'
                : title.availableCopies > 0
                ? 'Borrow title'
                : 'View unavailable title',
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => _joinWaitlist(context),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          child: const Text('Join waitlist'),
        ),
        const SizedBox(height: 24),
        const Text(
          'Media preview',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                if (_userId == null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const GuestAccessPage(action: 'play this game'),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MediaErrorPage(
                        type: MediaErrorType.gameLaunch,
                        onRetry: () => Navigator.pop(context),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.sports_esports_outlined),
              label: const Text('Game launch'),
            ),
            OutlinedButton.icon(
              onPressed: () {
                if (_userId == null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const GuestAccessPage(action: 'play this media'),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MediaErrorPage(
                        type: MediaErrorType.playback,
                        onRetry: () => Navigator.pop(context),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.play_circle_outline),
              label: const Text('Playback'),
            ),
          ],
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Title details')),
      body: isDesktop
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: cover),
                      const SizedBox(width: 32),
                      Expanded(flex: 6, child: details),
                    ],
                  ),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [cover, const SizedBox(height: 20), details],
            ),
    );
  }
}
