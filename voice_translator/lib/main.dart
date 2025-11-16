import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Voice Translator',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5A62FF),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.transparent,
        fontFamily: 'Roboto',
      ),
      home: const TranslatorAppShell(),
    );
  }
}

class TranslatorAppShell extends StatefulWidget {
  const TranslatorAppShell({super.key});

  @override
  State<TranslatorAppShell> createState() => _TranslatorAppShellState();
}

class _TranslatorAppShellState extends State<TranslatorAppShell>
    with TickerProviderStateMixin {
  int _index = 0;

  final List<Widget> _pages = const [
    RealTimePage(),
    ConversationPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Real-Time Translate',
      'Conversation Mode',
      'Settings',
    ];

    return Stack(
      children: [
        const _DynamicGradientBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(
              titles[_index],
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent,
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _pages[_index],
          ),
          bottomNavigationBar: NavigationBar(
            height: 70,
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.flash_on_outlined),
                selectedIcon: Icon(Icons.flash_on),
                label: 'Real-time',
              ),
              NavigationDestination(
                icon: Icon(Icons.forum_outlined),
                selectedIcon: Icon(Icons.forum),
                label: 'Conversation',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DynamicGradientBackground extends StatefulWidget {
  const _DynamicGradientBackground();

  @override
  State<_DynamicGradientBackground> createState() =>
      _DynamicGradientBackgroundState();
}

class _DynamicGradientBackgroundState
    extends State<_DynamicGradientBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 12))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final c1 = HSLColor.fromAHSL(1, 230 + 10 * math.sin(t * math.pi), 0.72, 0.56)
            .toColor();
        final c2 = HSLColor.fromAHSL(1, 195 + 10 * math.cos(t * math.pi), 0.70, 0.60)
            .toColor();
        final c3 = HSLColor.fromAHSL(1, 265 + 20 * math.sin(t * 2 * math.pi), 0.75, 0.52)
            .toColor();
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c1, c2, c3],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 40 + 10 * math.sin(t * 2 * math.pi),
                top: 100 + 20 * t,
                child: _GlassBlob(size: 160, color: Colors.white.withOpacity(0.08)),
              ),
              Positioned(
                right: 24,
                bottom: 120 + 10 * math.cos(t * math.pi),
                child: _GlassBlob(size: 120, color: Colors.white.withOpacity(0.07)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GlassBlob extends StatelessWidget {
  final double size;
  final Color color;
  const _GlassBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
        ),
      ),
    );
  }
}

class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withOpacity(0.18)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class LanguageSelector extends StatelessWidget {
  final String source;
  final String target;
  final ValueChanged<String> onSourceChanged;
  final ValueChanged<String> onTargetChanged;
  const LanguageSelector({
    super.key,
    required this.source,
    required this.target,
    required this.onSourceChanged,
    required this.onTargetChanged,
  });

  static const langs = {
    'English': 'en',
    'Spanish': 'es',
    'French': 'fr',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _LangDrop(
            label: 'Source',
            value: source,
            onChanged: onSourceChanged,
          ),
        ),
        const SizedBox(width: 12),
        const Icon(Icons.arrow_forward, color: Colors.white),
        const SizedBox(width: 12),
        Expanded(
          child: _LangDrop(
            label: 'Target',
            value: target,
            onChanged: onTargetChanged,
          ),
        ),
      ],
    );
  }
}

class _LangDrop extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  const _LangDrop({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(14),
              iconEnabledColor: Colors.white,
              items: LanguageSelector.langs.entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.value,
                      child: Text(
                        e.key,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class EqualizerBars extends StatefulWidget {
  final bool active;
  const EqualizerBars({super.key, required this.active});

  @override
  State<EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<EqualizerBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = widget.active ? _controller.value : 0.0;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(16, (i) {
              final phase = (i / 16) * 2 * math.pi;
              final h = 8 + 28 * (0.5 + 0.5 * math.sin(2 * math.pi * t + phase));
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Container(
                  width: 6,
                  height: h,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

class RealTimePage extends StatefulWidget {
  const RealTimePage({super.key});

  @override
  State<RealTimePage> createState() => _RealTimePageState();
}

class _RealTimePageState extends State<RealTimePage> {
  String source = 'en';
  String target = 'es';
  bool listening = false;
  String transcript = '';
  String translation = '';

  void _startListening() {
    setState(() {
      listening = true;
      transcript = 'Listening…';
      translation = '';
    });
    Future.delayed(const Duration(seconds: 1), () {
      setState(() => transcript = 'Transcribing…');
    });
  }

  void _stopListening() async {
    await Future.delayed(const Duration(milliseconds: 600));
    final sample = switch (source) {
      'en' => 'Hello, how are you today?',
      'es' => 'Hola, ¿cómo estás hoy?',
      'fr' => 'Bonjour, comment ça va aujourd’hui ?',
      _ => 'Hello, how are you today?',
    };
    setState(() {
      listening = false;
      transcript = sample;
      translation = _fakeTranslate(sample, source, target);
    });
  }

  String _fakeTranslate(String text, String src, String tgt) {
    // Simple playful mock: rotate characters and append lang tags
    final rotated = text.split('').reversed.join();
    final tag = {
      'en': 'EN',
      'es': 'ES',
      'fr': 'FR',
    }[tgt];
    return '$rotated  [$tag]';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          LanguageSelector(
            source: source,
            target: target,
            onSourceChanged: (v) => setState(() => source = v),
            onTargetChanged: (v) => setState(() => target = v),
          ),
          const SizedBox(height: 16),
          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Live Transcript',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(minHeight: 64),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.16)),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    transcript.isEmpty ? '—' : transcript,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Translated Speech',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(minHeight: 64),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.16)),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    translation.isEmpty ? '—' : translation,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 16),
                EqualizerBars(active: listening),
                const SizedBox(height: 8),
                GestureDetector(
                  onLongPressStart: (_) => _startListening(),
                  onLongPressEnd: (_) => _stopListening(),
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 76,
                      width: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: listening
                              ? [
                                  const Color(0xFFFF6E6E),
                                  const Color(0xFFFF9A8B),
                                ]
                              : [
                                  const Color(0xFF6E8BFF),
                                  const Color(0xFF88D1FF),
                                ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          )
                        ],
                      ),
                      child: const Icon(Icons.mic, color: Colors.white, size: 34),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  listening
                      ? 'Hold to capture speech…'
                      : 'Hold the mic to start real-time translation',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key});

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  bool yourTurn = true;
  String source = 'en';
  String target = 'es';
  final List<_ChatMessage> messages = [];
  bool listening = false;

  void _start() {
    setState(() {
      listening = true;
    });
  }

  void _stop() {
    setState(() {
      listening = false;
      final text = yourTurn
          ? 'It’s great to meet you!'
          : '¡Encantado de conocerte!';
      final tr = yourTurn
          ? '¡Encantado de conocerte! [ES]'
          : 'It’s great to meet you! [EN]';
      messages.add(_ChatMessage(
        fromYou: yourTurn,
        text: text,
        translation: tr,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          LanguageSelector(
            source: source,
            target: target,
            onSourceChanged: (v) => setState(() => source = v),
            onTargetChanged: (v) => setState(() => target = v),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: messages.length,
              itemBuilder: (context, i) {
                final m = messages[i];
                return Align(
                  alignment: m.fromYou
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: GlassContainer(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                m.fromYou ? 'You' : 'Partner',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Icon(
                                m.fromYou ? Icons.person : Icons.person_outline,
                                color: Colors.white70,
                                size: 18,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            m.text,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              m.translation,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          EqualizerBars(active: listening),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => setState(() => yourTurn = !yourTurn),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(yourTurn ? Icons.arrow_back : Icons.arrow_forward),
                      const SizedBox(width: 8),
                      Text(yourTurn ? 'Your Turn' : 'Partner Turn'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onLongPressStart: (_) => _start(),
                onLongPressEnd: (_) => _stop(),
                child: Container(
                  height: 52,
                  width: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF6E8BFF), Color(0xFF88D1FF)],
                    ),
                  ),
                  child: const Icon(Icons.mic, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final bool fromYou;
  final String text;
  final String translation;
  _ChatMessage({required this.fromYou, required this.text, required this.translation});
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool offlineEnabled = true;
  bool modelsDownloaded = false;
  double progress = 0;
  bool quantization = true;
  bool pruning = true;

  Future<void> _simulateDownload() async {
    setState(() {
      modelsDownloaded = false;
      progress = 0;
    });
    for (int i = 0; i <= 20; i++) {
      await Future.delayed(const Duration(milliseconds: 120));
      setState(() => progress = i / 20);
    }
    setState(() => modelsDownloaded = true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.offline_bolt, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'Offline Mode',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Switch(
                      value: offlineEnabled,
                      onChanged: (v) => setState(() => offlineEnabled = v),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Run compressed models locally: Whisper.cpp for STT, MarianMT/M2M100 for translation, and Coqui TTS for speech synthesis.',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.download_for_offline, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'Models',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (!modelsDownloaded)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LinearProgressIndicator(value: progress),
                      const SizedBox(height: 6),
                      Text(
                        'Downloading compressed models… ${(progress * 100).round()}%',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _simulateDownload,
                        child: const Text('Download'),
                      ),
                    ],
                  )
                else
                  Row(
                    children: const [
                      Icon(Icons.check_circle, color: Colors.lightGreenAccent),
                      SizedBox(width: 8),
                      Text('Models ready (compressed)', style: TextStyle(color: Colors.white)),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.tune, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'Optimization',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  value: quantization,
                  onChanged: (v) => setState(() => quantization = v),
                  title: const Text('Quantization', style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Reduce precision for faster inference',
                      style: TextStyle(color: Colors.white70)),
                ),
                SwitchListTile(
                  value: pruning,
                  onChanged: (v) => setState(() => pruning = v),
                  title: const Text('Pruning', style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Remove redundant weights to shrink models',
                      style: TextStyle(color: Colors.white70)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
