import 'package:flutter/material.dart';

import '../../models/library_title.dart';
import '../../services/api_service.dart';
import '../shared/wireframe_shell.dart';

class EditTitleAvailabilityPage extends StatefulWidget {
  final LibraryTitle title;

  const EditTitleAvailabilityPage({super.key, required this.title});

  @override
  State<EditTitleAvailabilityPage> createState() =>
      _EditTitleAvailabilityPageState();
}

class _EditTitleAvailabilityPageState extends State<EditTitleAvailabilityPage> {
  late bool _borrowingEnabled = widget.title.borrowingEnabled;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ApiService.setTitleBorrowingEnabled(
        widget.title.id,
        _borrowingEnabled,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save availability: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _borrowingEnabled
        ? 'Borrowing available'
        : 'Borrowing paused';
    return WireframePage(
      active: 'Staff catalog',
      onBrowse: () => Navigator.pop(context),
      onAccount: () => Navigator.pop(context),
      accountLabel: 'View public catalog',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'STAFF / CATALOG / EDIT TITLE',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Edit title availability',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(widget.title.title),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final details = _titleDetails(context);
                    final preview = _publicPreview(context, status);
                    if (constraints.maxWidth < 680) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          details,
                          const SizedBox(height: 16),
                          preview,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: details),
                        const SizedBox(width: 20),
                        Expanded(child: preview),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  children: [
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Saving...' : 'Save changes'),
                    ),
                    OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      child: const Text('Cancel'),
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

  Widget _titleDetails(BuildContext context) {
    return WireframeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Catalog details',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text('Title: ${widget.title.title}'),
          const SizedBox(height: 8),
          Text('Creator: ${widget.title.author}'),
          const SizedBox(height: 8),
          Text('Format: ${widget.title.category}'),
          const Divider(height: 28),
          const Text(
            'Borrowing availability',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<bool>(
            initialValue: _borrowingEnabled,
            decoration: const InputDecoration(labelText: 'New loans'),
            items: const [
              DropdownMenuItem(value: true, child: Text('Available')),
              DropdownMenuItem(value: false, child: Text('Paused')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _borrowingEnabled = value);
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Pausing new loans does not affect active loans.',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _publicPreview(BuildContext context, String status) {
    return WireframeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PUBLIC CATALOG PREVIEW',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text(status, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            _borrowingEnabled
                ? 'Members can borrow this title when copies are available.'
                : 'Members can still view the title. New loans are paused.',
          ),
          const Divider(height: 24),
          Text('${widget.title.availableCopies} available copies'),
        ],
      ),
    );
  }
}
