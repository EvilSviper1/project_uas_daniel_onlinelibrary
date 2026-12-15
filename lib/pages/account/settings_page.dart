import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../shared/wireframe_shell.dart';
import '../../services/accessibility_settings_service.dart';

class SettingsPage extends StatefulWidget {
  final int userId;

  const SettingsPage({super.key, required this.userId});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _display = 'Light';
  String _textSize = 'Default';
  String _readingTheme = 'Light';
  String _playbackSpeed = '1x';
  bool _pageNumbers = true;
  bool _autoScroll = false;
  bool _reduceMotion = false;
  bool _captions = false;
  bool _audioDescriptions = false;
  bool _keyboardShortcuts = true;
  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  Timer? _playbackTimer;
  double _playbackPosition = 0;
  bool _previewPlaying = false;

  String _speedLabel(double speed) =>
      '${speed == speed.roundToDouble() ? speed.toInt() : speed}x';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      await AccessibilitySettingsService.load();
      if (!mounted) return;
      setState(() {
        _display = switch (AccessibilitySettingsService.themeMode.value) {
          ThemeMode.dark => 'Dark',
          ThemeMode.system => 'System',
          _ => 'Light',
        };
        _textSize = switch (AccessibilitySettingsService.textScale.value) {
          < 1 => 'Small',
          > 1 => 'Large',
          _ => 'Default',
        };
        _readingTheme = AccessibilitySettingsService.readingTheme.value;
        _playbackSpeed = _speedLabel(
          AccessibilitySettingsService.playbackSpeed.value,
        );
        _pageNumbers = AccessibilitySettingsService.pageNumbers.value;
        _autoScroll = AccessibilitySettingsService.autoScroll.value;
        _reduceMotion = AccessibilitySettingsService.reduceMotion.value;
        _captions = AccessibilitySettingsService.captions.value;
        _audioDescriptions =
            AccessibilitySettingsService.audioDescriptions.value;
        _keyboardShortcuts =
            AccessibilitySettingsService.keyboardShortcuts.value;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return WireframePage(
        active: 'Account',
        accountLabel: 'Account',
        onAccount: () => Navigator.pop(context),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return WireframePage(
        active: 'Account',
        accountLabel: 'Account',
        onAccount: () => Navigator.pop(context),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Could not load accessibility settings: $_loadError'),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _loadError = null;
                  });
                  _loadSettings();
                },
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    final isDesktop = MediaQuery.sizeOf(context).width >= 760;
    final controls = WireframeCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _settingSelect('Display & comfort', 'Theme', _display, [
            'Light',
            'Dark',
            'System',
          ], (value) => setState(() => _display = value)),
          _toggleSetting(
            'Reduce motion',
            _reduceMotion,
            (value) => setState(() => _reduceMotion = value),
          ),
          const Divider(height: 28),
          _settingSelect('Reading', 'Text size', _textSize, [
            'Small',
            'Default',
            'Large',
          ], (value) => setState(() => _textSize = value)),
          _settingSelect('Reading theme', null, _readingTheme, [
            'Light',
            'Sepia',
            'Dark',
          ], (value) => setState(() => _readingTheme = value)),
          _toggleSetting(
            'Show page numbers',
            _pageNumbers,
            (value) => setState(() => _pageNumbers = value),
            key: const ValueKey('settings-page-numbers'),
          ),
          _toggleSetting(
            'Auto-scroll preview',
            _autoScroll,
            (value) => setState(() => _autoScroll = value),
            key: const ValueKey('settings-auto-scroll'),
          ),
          _toggleSetting(
            'Keyboard shortcuts',
            _keyboardShortcuts,
            (value) => setState(() => _keyboardShortcuts = value),
            key: const ValueKey('settings-keyboard-shortcuts'),
          ),
          const Divider(height: 28),
          _settingSelect('Playback', 'Playback speed', _playbackSpeed, [
            '0.75x',
            '1x',
            '1.25x',
            '1.5x',
          ], (value) => setState(() => _playbackSpeed = value)),
          _toggleSetting(
            'Captions',
            _captions,
            (value) => setState(() => _captions = value),
            key: const ValueKey('settings-captions'),
          ),
          _toggleSetting(
            'Audio descriptions',
            _audioDescriptions,
            (value) => setState(() => _audioDescriptions = value),
            key: const ValueKey('settings-audio-descriptions'),
          ),
        ],
      ),
    );
    final previews = Column(
      children: [
        _ReadingPreview(
          textSize: _textSize,
          readingTheme: _readingTheme,
          showPageNumbers: _pageNumbers,
          autoScroll: _autoScroll,
          keyboardShortcuts: _keyboardShortcuts,
          reduceMotion: _reduceMotion,
        ),
        const SizedBox(height: 12),
        _playbackPreview(context),
      ],
    );

    return WireframePage(
      active: 'Account',
      accountLabel: 'Account',
      onAccount: () => Navigator.pop(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 32 : 16,
              28,
              isDesktop ? 32 : 16,
              40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Accessibility settings',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Make reading, listening, watching, and playing more comfortable.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: controls),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: previews),
                    ],
                  )
                else
                  Column(
                    children: [controls, const SizedBox(height: 12), previews],
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Spacer(),
                    OutlinedButton(
                      onPressed: _saving ? null : _reset,
                      child: const Text('Reset defaults'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Saving...' : 'Save settings'),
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

  Widget _settingSelect(
    String section,
    String? label,
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          if (label != null) ...[
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 10)),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: options.map((option) {
              final selected = option == value;
              return ChoiceChip(
                label: Text(option),
                selected: selected,
                selectedColor: const Color(0xFF7257A5),
                labelStyle: TextStyle(
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 10,
                ),
                onSelected: (_) => onChanged(option),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _toggleSetting(
    String label,
    bool value,
    ValueChanged<bool> onChanged, {
    Key? key,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 11))),
          Switch(key: key, value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Future<void> _reset() async {
    setState(() {
      _display = 'Light';
      _textSize = 'Default';
      _readingTheme = 'Light';
      _playbackSpeed = '1x';
      _pageNumbers = true;
      _autoScroll = false;
      _reduceMotion = false;
      _captions = false;
      _audioDescriptions = false;
      _keyboardShortcuts = true;
    });
    await _save(successMessage: 'Default settings restored');
  }

  Future<void> _save({String successMessage = 'Settings saved'}) async {
    setState(() => _saving = true);
    try {
      await AccessibilitySettingsService.save(
        display: _display,
        textSize: _textSize,
        readingTheme: _readingTheme,
        playbackSpeed: _playbackSpeed,
        pageNumbers: _pageNumbers,
        autoScroll: _autoScroll,
        reduceMotion: _reduceMotion,
        captions: _captions,
        audioDescriptions: _audioDescriptions,
        keyboardShortcuts: _keyboardShortcuts,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save settings: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _togglePlaybackPreview() {
    if (_previewPlaying) {
      _playbackTimer?.cancel();
      setState(() => _previewPlaying = false);
      return;
    }

    if (_playbackPosition >= 12) _playbackPosition = 0;
    setState(() => _previewPlaying = true);
    _playbackTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final speed = double.tryParse(_playbackSpeed.replaceAll('x', '')) ?? 1;
      final nextPosition = _playbackPosition + speed / 10;
      setState(() {
        if (nextPosition >= 12) {
          _playbackPosition = 12;
          _previewPlaying = false;
          timer.cancel();
        } else {
          _playbackPosition = nextPosition;
        }
      });
    });
  }

  String _playbackTimeLabel(double seconds) =>
      '0:${seconds.floor().toString().padLeft(2, '0')}';

  Widget _playbackPreview(BuildContext context) {
    const captions = [
      'The archive door opens.',
      'A warm light spills across the shelves.',
      'Somewhere inside, a new story begins.',
    ];
    final captionIndex = (_playbackPosition ~/ 4).clamp(0, 2).toInt();
    final speed = double.tryParse(_playbackSpeed.replaceAll('x', '')) ?? 1;
    final speedLabel = speed == speed.roundToDouble() ? speed.toInt() : speed;

    return WireframeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Playback preview',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            'Text-only sample to test the selected playback preferences.',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton.filled(
                tooltip: _previewPlaying ? 'Pause sample' : 'Play sample',
                onPressed: _togglePlaybackPreview,
                icon: Icon(_previewPlaying ? Icons.pause : Icons.play_arrow),
              ),
              const SizedBox(width: 8),
              Text('${speedLabel}x speed'),
              const Spacer(),
              Text(
                '${_playbackTimeLabel(_playbackPosition)} / '
                '${_playbackTimeLabel(12)}',
              ),
            ],
          ),
          Slider(
            min: 0,
            max: 12,
            value: _playbackPosition,
            onChanged: (value) => setState(() => _playbackPosition = value),
          ),
          if (_captions)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(captions[captionIndex]),
            )
          else
            Text(
              'Captions are off.',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          if (_audioDescriptions) ...[
            const SizedBox(height: 8),
            Text(
              'Audio description: A reader opens a book in a warmly lit archive.',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadingPreview extends StatefulWidget {
  final String textSize;
  final String readingTheme;
  final bool showPageNumbers;
  final bool autoScroll;
  final bool keyboardShortcuts;
  final bool reduceMotion;

  const _ReadingPreview({
    required this.textSize,
    required this.readingTheme,
    required this.showPageNumbers,
    required this.autoScroll,
    required this.keyboardShortcuts,
    required this.reduceMotion,
  });

  @override
  State<_ReadingPreview> createState() => _ReadingPreviewState();
}

class _ReadingPreviewState extends State<_ReadingPreview> {
  static const _pages = [
    'At dusk, the old archive opened its doors. Every shelf held a story that had been waiting for the right reader.',
    'Mira followed a trail of violet dust between the stacks, listening as the quiet room began to hum.',
    'On the final page, she found a note: the next chapter belongs to you.',
  ];

  final _pageController = PageController();
  final _focusNode = FocusNode(debugLabel: 'Reading preview');
  Timer? _autoScrollTimer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _updateAutoScroll();
  }

  @override
  void didUpdateWidget(covariant _ReadingPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoScroll != widget.autoScroll) _updateAutoScroll();
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _updateAutoScroll() {
    _autoScrollTimer?.cancel();
    if (widget.autoScroll) {
      _autoScrollTimer = Timer.periodic(
        const Duration(seconds: 4),
        (_) => _goToPage(_currentPage + 1),
      );
    }
  }

  void _goToPage(int index) {
    final page = index % _pages.length;
    if (!_pageController.hasClients) return;
    if (widget.reduceMotion) {
      _pageController.jumpToPage(page);
    } else {
      _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }

  void _onKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.keyboardShortcuts || event is! KeyDownEvent) return;
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _goToPage(_currentPage + 1);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _goToPage(_currentPage - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (widget.readingTheme) {
      'Sepia' => (const Color(0xFFFBF6E8), const Color(0xFF392F22)),
      'Dark' => (const Color(0xFF28242E), const Color(0xFFF4EFFA)),
      _ => (Colors.white, const Color(0xFF28242E)),
    };
    final scale = switch (widget.textSize) {
      'Small' => 0.9,
      'Large' => 1.15,
      _ => 1.0,
    };
    final systemScale =
        MediaQuery.textScalerOf(context).scale(1) /
        AccessibilitySettingsService.textScale.value;
    final previewMedia = MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(systemScale * scale));

    return WireframeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reading preview',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            'Focus this preview to use the left and right arrow keys.',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 190,
            child: Focus(
              focusNode: _focusNode,
              onKeyEvent: (node, event) {
                _onKeyEvent(node, event);
                return widget.keyboardShortcuts &&
                        event is KeyDownEvent &&
                        (event.logicalKey == LogicalKeyboardKey.arrowRight ||
                            event.logicalKey == LogicalKeyboardKey.arrowLeft)
                    ? KeyEventResult.handled
                    : KeyEventResult.ignored;
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _focusNode.requestFocus,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: MediaQuery(
                    data: previewMedia,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      physics: widget.reduceMotion
                          ? const NeverScrollableScrollPhysics()
                          : const PageScrollPhysics(),
                      onPageChanged: (page) =>
                          setState(() => _currentPage = page),
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            _pages[index],
                            style: TextStyle(
                              color: foreground,
                              height: 1.6,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous page',
                onPressed: () => _goToPage(_currentPage - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              if (widget.showPageNumbers)
                Text('Page ${_currentPage + 1} of ${_pages.length}'),
              const Spacer(),
              IconButton(
                tooltip: 'Next page',
                onPressed: () => _goToPage(_currentPage + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
