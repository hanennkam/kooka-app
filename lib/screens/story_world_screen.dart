// lib/screens/story_world_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/tts_service.dart';

class StoryWorldScreen extends StatefulWidget {
  const StoryWorldScreen({super.key});
  @override
  State<StoryWorldScreen> createState() => _StoryWorldScreenState();
}

class _StoryWorldScreenState extends State<StoryWorldScreen>
    with TickerProviderStateMixin {

  // ── Story data ─────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _pages = [
    {
      'emoji': '🌳🦉🌳',
      'sceneBg': const LinearGradient(colors: [Color(0xFF0F5C4A), Color(0xFF2DB896)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      'chapter': 'Bab 1 · Hutan Nombor',
      'bm': 'Kooka berjalan masuk ke dalam Hutan Nombor yang ajaib. Dia terjumpa {dua} batang pokok yang besar!',
      'en': 'Kooka walks into the magical Forest of Numbers. He finds {two} big trees!',
      'highlights': {'dua': 'two = dua', 'two': 'two = dua'},
    },
    {
      'emoji': '🐿️🍎🌿',
      'sceneBg': const LinearGradient(colors: [Color(0xFF1A5276), Color(0xFF2E86C1)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      'chapter': 'Bab 2 · Si Tupai',
      'bm': 'Tiba-tiba, seekor tupai {comel} melompat dan menjatuhkan {tiga} biji buah epal. Mari kita tolong Kooka mengira!',
      'en': 'Suddenly, a {cute} squirrel jumps and drops {three} apples. Let\'s help Kooka count them!',
      'highlights': {'comel': 'comel = cute', 'tiga': 'tiga = three', 'cute': 'cute = comel', 'three': 'three = tiga'},
    },
    {
      'emoji': '🔢⭐🌟',
      'sceneBg': const LinearGradient(colors: [Color(0xFF6C3483), Color(0xFF9B59B6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      'chapter': 'Bab 3 · Mengira Bersama',
      'bm': 'Kooka mengira bersama tupai: {satu}, {dua}, {tiga}! "Kita boleh buat ini bersama-sama!" kata Kooka.',
      'en': 'Kooka counts with the squirrel: {one}, {two}, {three}! "We can do this together!" says Kooka.',
      'highlights': {'satu': 'satu = one', 'dua': 'dua = two', 'tiga': 'tiga = three', 'one': 'one = satu', 'two': 'two = dua', 'three': 'three = tiga'},
    },
    {
      'emoji': '🏅🦉✨',
      'sceneBg': const LinearGradient(colors: [Color(0xFFB7950B), Color(0xFFF5A623)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      'chapter': 'Bab 4 · Tamat',
      'bm': 'Kooka tersenyum {gembira}. Mengira adalah {kemahiran} yang hebat! Kamu pun boleh seperti Kooka!',
      'en': 'Kooka smiles {happily}. Counting is an amazing {skill}! You can do it too!',
      'highlights': {'gembira': 'gembira = happy', 'kemahiran': 'kemahiran = skill', 'happily': 'happily = dengan gembira', 'skill': 'skill = kemahiran'},
    },
  ];

  final List<Map<String, dynamic>> _compQs = [
    {
      'q': 'Berapakah batang pokok besar yang dijumpai oleh Kooka?',
      'opts': ['1 Batang Pokok', '2 Batang Pokok', '3 Batang Pokok'],
      'ans': 1,
    },
    {
      'q': 'Apakah yang dijatuhkan oleh tupai?',
      'opts': ['Biji Epal', 'Biji Oren', 'Biji Mangga'],
      'ans': 0,
    },
    {
      'q': 'Apakah yang Kooka belajar dalam cerita ini?',
      'opts': ['Berlari', 'Mengira', 'Berenang'],
      'ans': 1,
    },
  ];

  int _currentPage = 0;
  bool _showComp = false;
  String? _tooltipText;
  Offset _tooltipPos = Offset.zero;

  // Comprehension state
  final List<int?> _compAnswers = [null, null, null];
  bool _compSubmitted = false;
  bool _badgeShown = false;

  // ── Narration state ────────────────────────────────────────────────────────
  bool _narrationEnabled = false;
  String _narrationLang = 'bm'; // 'bm' or 'en'

  late AnimationController _sceneCtrl;
  late Animation<double> _sceneFade;
  late TtsService _ttsService;

  @override
  void initState() {
    super.initState();
    _sceneCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _sceneFade = CurvedAnimation(parent: _sceneCtrl, curve: Curves.easeIn);
    _sceneCtrl.forward();
    _ttsService = TtsService();
  }

  @override
  void dispose() {
    _sceneCtrl.dispose();
    _ttsService.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _sceneCtrl.reset();
      setState(() { _currentPage++; _tooltipText = null; });
      _sceneCtrl.forward();
      _narrateCurrentPage();
    } else {
      setState(() { _showComp = true; });
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _sceneCtrl.reset();
      setState(() { _currentPage--; _tooltipText = null; });
      _sceneCtrl.forward();
      _narrateCurrentPage();
    }
  }

  /// Reads the current page aloud if narration is enabled.
  void _narrateCurrentPage() {
    if (!_narrationEnabled) return;
    final page = _pages[_currentPage];
    final text = _narrationLang == 'bm'
        ? page['bm'] as String
        : page['en'] as String;
    _ttsService.speak(text, language: _narrationLang);
  }

  void _showTooltip(String word, String meaning, TapDownDetails details) {
    setState(() {
      _tooltipText = meaning;
      _tooltipPos = details.globalPosition;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _tooltipText = null);
    });
  }

  void _submitComp() {
    setState(() { _compSubmitted = true; });
    final correct = _compAnswers.asMap().entries.where((e) => e.value == _compQs[e.key]['ans']).length;
    if (correct == _compQs.length) setState(() => _badgeShown = true);
  }

  // Build highlighted text as RichText
  Widget _buildHighlightedText(String raw, Map<String, dynamic> highlights, {bool isEnglish = false}) {
    final parts = <InlineSpan>[];
    final regex = RegExp(r'\{(\w+)\}');
    int last = 0;
    final style = GoogleFonts.poppins(fontSize: isEnglish ? 15 : 17, fontWeight: isEnglish ? FontWeight.w400 : FontWeight.w600, color: isEnglish ? KookaColors.gray : KookaColors.charcoal, fontStyle: isEnglish ? FontStyle.italic : FontStyle.normal, height: 1.6);
    final hlStyle = style.copyWith(color: KookaColors.orange, fontWeight: FontWeight.w700, decoration: TextDecoration.underline, decorationColor: KookaColors.orange, decorationStyle: TextDecorationStyle.dotted);

    for (final match in regex.allMatches(raw)) {
      if (match.start > last) parts.add(TextSpan(text: raw.substring(last, match.start), style: style));
      final word = match.group(1)!;
      final meaning = highlights[word] ?? word;
      parts.add(WidgetSpan(
        child: GestureDetector(
          onTapDown: (d) => _showTooltip(word, meaning, d),
          child: Text(word, style: hlStyle),
        ),
      ));
      last = match.end;
    }
    if (last < raw.length) parts.add(TextSpan(text: raw.substring(last), style: style));
    return RichText(text: TextSpan(children: parts));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KookaColors.offWhite,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(child: _showComp ? _buildComp() : _buildStory()),
              ],
            ),
          ),
          // Tooltip overlay
          if (_tooltipText != null)
            Positioned(
              left: (_tooltipPos.dx - 80).clamp(8, MediaQuery.of(context).size.width - 180),
              top: (_tooltipPos.dy - 60).clamp(8, double.infinity),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: KookaColors.charcoal, borderRadius: BorderRadius.circular(8)),
                  child: Text(_tooltipText!, style: GoogleFonts.poppins(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the narration toggle buttons: BM | EN | Off.
  Widget _buildNarrationControls() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // BM button
        GestureDetector(
          onTap: () {
            setState(() {
              if (_narrationEnabled && _narrationLang == 'bm') {
                _narrationEnabled = false;
                _ttsService.stop();
              } else {
                _narrationEnabled = true;
                _narrationLang = 'bm';
                _narrateCurrentPage();
              }
            });
          },
          child: Container(
            margin: const EdgeInsets.only(right: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: _narrationEnabled && _narrationLang == 'bm'
                  ? Colors.white
                  : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'BM 🔊',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _narrationEnabled && _narrationLang == 'bm'
                    ? KookaColors.orange
                    : Colors.white,
              ),
            ),
          ),
        ),
        // EN button
        GestureDetector(
          onTap: () {
            setState(() {
              if (_narrationEnabled && _narrationLang == 'en') {
                _narrationEnabled = false;
                _ttsService.stop();
              } else {
                _narrationEnabled = true;
                _narrationLang = 'en';
                _narrateCurrentPage();
              }
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: _narrationEnabled && _narrationLang == 'en'
                  ? Colors.white
                  : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'EN 🔊',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _narrationEnabled && _narrationLang == 'en'
                    ? KookaColors.orange
                    : Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(gradient: KookaGradients.story),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: const Icon(Icons.chevron_left, color: Colors.white, size: 26)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Dunia Cerita Interaktif 📖', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
          // ── Narration toggle buttons ──────────────────────────────────────
          _buildNarrationControls(),
        ],
      ),
    );
  }

  Widget _buildStory() {
    final page = _pages[_currentPage];
    final highlights = Map<String, dynamic>.from(page['highlights'] as Map);
    final isLast = _currentPage == _pages.length - 1;

    return Column(
      children: [
        // Scene panel (Scene 6/8 style)
        FadeTransition(
          opacity: _sceneFade,
          child: Container(
            width: double.infinity,
            height: 220,
            decoration: BoxDecoration(gradient: page['sceneBg'] as LinearGradient),
            child: Stack(
              children: [
                Center(child: Text(page['emoji'] as String, style: const TextStyle(fontSize: 72))),
                Positioned(
                  bottom: 12, left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.35), borderRadius: BorderRadius.circular(30)),
                    child: Text(page['chapter'] as String, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Narration card
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: KookaColors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 3))]),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Center(child: _buildHighlightedText(page['bm'] as String, highlights)),
                      const Divider(height: 20, color: Color(0xFFF1EFE8)),
                      Center(child: _buildHighlightedText(page['en'] as String, highlights, isEnglish: true)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('👆', style: TextStyle(fontSize: 15)),
                          const SizedBox(width: 4),
                          Text('Ketuk perkataan berwarna oren untuk terjemahan!', style: GoogleFonts.poppins(fontSize: 12, color: KookaColors.teal, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Navigation bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(color: KookaColors.white, border: Border(top: BorderSide(color: Color(0xFFF1EFE8)))),
          child: Row(
            children: [
              // Back pill
              GestureDetector(
                onTap: _currentPage > 0 ? _prevPage : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: _currentPage > 0 ? KookaColors.grayLight : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text('◀ Balik', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: _currentPage > 0 ? KookaColors.gray : Colors.transparent)),
                ),
              ),
              // Page counter
              Expanded(
                child: Text('Halaman ${_currentPage + 1} / ${_pages.length}', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: KookaColors.gray)),
              ),
              // Next pill
              GestureDetector(
                onTap: _nextPage,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(color: KookaColors.orange, borderRadius: BorderRadius.circular(30)),
                  child: Text(isLast ? 'Kuiz ✅' : 'Seterusnya ▶', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildComp() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: KookaGradients.story, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                const Text('✅', style: TextStyle(fontSize: 42)),
                const SizedBox(height: 8),
                Text('Semak Pemahaman!', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('Jawab soalan berdasarkan cerita tadi', style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Questions
          ..._compQs.asMap().entries.map((entry) {
            final qi = entry.key;
            final q = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: KookaColors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('S${qi + 1}. ${q['q']}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: KookaColors.charcoal)),
                  const SizedBox(height: 12),
                  ...(q['opts'] as List<String>).asMap().entries.map((oe) {
                    final oi = oe.key;
                    final opt = oe.value;
                    Color bg = KookaColors.grayLight;
                    Color border = Colors.transparent;
                    Color textColor = KookaColors.charcoal;

                    if (_compSubmitted) {
                      if (oi == q['ans']) { bg = KookaColors.successBg; border = KookaColors.success; textColor = KookaColors.success; }
                      else if (oi == _compAnswers[qi]) { bg = KookaColors.errorBg; border = KookaColors.error; textColor = KookaColors.error; }
                    } else if (_compAnswers[qi] == oi) {
                      bg = KookaColors.tealLight; border = KookaColors.teal; textColor = KookaColors.teal;
                    }

                    return GestureDetector(
                      onTap: _compSubmitted ? null : () => setState(() => _compAnswers[qi] = oi),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: border, width: 2)),
                        child: Text(opt, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: textColor)),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),

          // Badge earned
          if (_badgeShown)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: KookaColors.teal, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  const Text('🏅', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  Text('Lencana Diperoleh!', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                  Text('Penjelajah Hutan Nombor', style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70)),
                ],
              ),
            ),

          // Submit / Back button
          if (!_compSubmitted)
            ElevatedButton(
              onPressed: _compAnswers.any((a) => a == null) ? null : _submitComp,
              style: ElevatedButton.styleFrom(backgroundColor: KookaColors.orange, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: const StadiumBorder()),
              child: Text('Hantar Jawapan ✅', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700)),
            ),

          if (_compSubmitted) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: const StadiumBorder(), side: const BorderSide(color: KookaColors.teal, width: 2), foregroundColor: KookaColors.teal),
              child: Text('Kembali ke Utama', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ],

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}