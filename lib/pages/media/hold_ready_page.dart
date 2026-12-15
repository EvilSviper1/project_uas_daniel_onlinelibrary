import 'package:flutter/material.dart';

import '../../services/api_service.dart';

class HoldReadyPage extends StatelessWidget {
  final String title;
  final int userId;
  final int? titleId;

  const HoldReadyPage({
    super.key,
    required this.title,
    required this.userId,
    this.titleId,
  });

  Future<void> _borrow(BuildContext context) async {
    if (titleId == null) {
      Navigator.pop(context);
      return;
    }
    try {
      await ApiService.borrow(userId, titleId!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Title borrowed')));
      Navigator.pop(context);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hold ready')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.markunread_outlined,
                  size: 72,
                  color: Color(0xFF7257A5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Hold ready',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '"$title" is now available for you to borrow.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => _borrow(context),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Borrow now'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
