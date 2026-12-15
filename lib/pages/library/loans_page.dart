import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../media/hold_ready_page.dart';
import '../shared/wireframe_shell.dart';
import '../auth/guest_access_page.dart';

class LoansPage extends StatefulWidget {
  final int? userId;

  const LoansPage({super.key, required this.userId});

  @override
  State<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<LoansPage> {
  List<Map<String, dynamic>> _loans = [];
  List<Map<String, dynamic>> _holds = [];
  bool _loading = true;
  String? _error;
  String _selectedTab = 'All items';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.userId == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final loans = await ApiService.getLoans(widget.userId!);
      final holds = await ApiService.getHolds(widget.userId!);
      if (!mounted) return;
      setState(() {
        _loans = loans;
        _holds = holds;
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

  List<Map<String, dynamic>> get _activeLoans => _loans.where((loan) {
    return loan['status'] == 'active' && loan['returned_at'] == null;
  }).toList();

  List<Map<String, dynamic>> get _completedLoans => _loans.where((loan) {
    return loan['status'] == 'returned' || loan['returned_at'] != null;
  }).toList();

  @override
  Widget build(BuildContext context) {
    if (widget.userId == null) {
      return const GuestAccessPage(action: 'open My Library');
    }
    final isDesktop = MediaQuery.sizeOf(context).width >= 760;
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          const Text(
            'My library',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Your saved titles, progress, and loans — together in one place.',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          else
            _libraryContent(context, isDesktop),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _libraryContent(BuildContext context, bool isDesktop) {
    final tabs = [
      'All items',
      'In progress (${_activeLoans.length})',
      'Saved (${_holds.length})',
      'Holds (${_holds.length})',
      'Completed (${_completedLoans.length})',
      'Learn (2)',
    ];

    return WireframeCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE9E6EF))),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tab in tabs)
                  ChoiceChip(
                    label: Text(tab),
                    selected: _tabName(tab) == _tabName(_selectedTab),
                    selectedColor: const Color(0xFF7257A5),
                    labelStyle: TextStyle(
                      color: _tabName(tab) == _tabName(_selectedTab)
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedTab = tab);
                    },
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: _visibleContent(context, isDesktop),
          ),
        ],
      ),
    );
  }

  String _tabName(String tab) => tab.split(' (').first;

  Widget _visibleContent(BuildContext context, bool isDesktop) {
    final selected = _tabName(_selectedTab);
    if (selected == 'All items') {
      if (_activeLoans.isEmpty && _holds.isEmpty && _completedLoans.isEmpty) {
        return _emptyLibrary();
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final hold in _holds) _holdCard(context, hold),
          for (final loan in _activeLoans) _loanCard(context, loan),
          for (final loan in _completedLoans.take(3))
            _completedCard(context, loan),
        ],
      );
    }
    if (selected == 'In progress') {
      if (_activeLoans.isEmpty) return _emptySection('No titles in progress');
      return Column(
        children: [for (final loan in _activeLoans) _loanCard(context, loan)],
      );
    }
    if (selected == 'Holds' || selected == 'Saved') {
      if (_holds.isEmpty) return _emptySection('No saved titles or holds');
      return Column(
        children: [for (final hold in _holds) _holdCard(context, hold)],
      );
    }
    if (selected == 'Completed') {
      if (_completedLoans.isEmpty) return _emptySection('No completed loans');
      return Column(
        children: [
          for (final loan in _completedLoans) _completedCard(context, loan),
        ],
      );
    }
    return _emptySection('No library guides added yet');
  }

  Widget _emptyLibrary() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.menu_book_outlined, size: 56),
          const SizedBox(height: 14),
          const Text(
            'Your library is empty',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Borrow a title or join a hold to add it here.',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptySection(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _holdCard(BuildContext context, Map<String, dynamic> hold) {
    final ready = hold['status'] == 'ready';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(4),
        color: ready
            ? Theme.of(context).colorScheme.secondaryContainer
            : Theme.of(context).cardTheme.color,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hold['title']?.toString() ?? 'Unknown title',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ready
                      ? 'Hold ready — available to borrow'
                      : 'Waitlist joined',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: ready
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HoldReadyPage(
                        title: hold['title']?.toString() ?? 'Title',
                        userId: widget.userId!,
                        titleId: int.tryParse(
                          hold['title_id']?.toString() ?? '',
                        ),
                      ),
                    ),
                  )
                : null,
            child: Text(ready ? 'Borrow' : 'Waiting'),
          ),
        ],
      ),
    );
  }

  Widget _loanCard(BuildContext context, Map<String, dynamic> loan) {
    final loanId = int.tryParse(loan['id']?.toString() ?? '');
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E1EA)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loan['title']?.toString() ?? 'Unknown title',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Due ${loan['due_at']?.toString() ?? '-'}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: loanId == null
                ? null
                : () => _renewLoan(context, loanId),
            child: const Text('Renew'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: loanId == null
                ? null
                : () => _returnLoan(context, loanId),
            child: const Text('Return'),
          ),
        ],
      ),
    );
  }

  Widget _completedCard(BuildContext context, Map<String, dynamic> loan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E1EA)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              loan['title']?.toString() ?? 'Unknown title',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            'Returned',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _renewLoan(BuildContext context, int loanId) async {
    try {
      await ApiService.renewLoan(widget.userId!, loanId);
      await _load();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Loan renewed')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _returnLoan(BuildContext context, int loanId) async {
    try {
      await ApiService.returnLoan(widget.userId!, loanId);
      await _load();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Title returned')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}
