// lib/screens/creative_challenges_screen.dart
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ─── Drawing point model ──────────────────────────────────────────────────────
class DrawingPoint {
  final Offset offset;
  final Paint paint;
  DrawingPoint({required this.offset, required this.paint});
}

// ─── Main screen ──────────────────────────────────────────────────────────────
class CreativeChallengesScreen extends StatefulWidget {
  const CreativeChallengesScreen({super.key});

  @override
  State<CreativeChallengesScreen> createState() => _CreativeChallengesScreenState();
}

class _CreativeChallengesScreenState extends State<CreativeChallengesScreen> {
  // ── Tab state ──────────────────────────────────────────────────────────────
  int _activeTab = 0; // 0=Draw, 1=Puzzle, 2=Feelings

  // ── Drawing state ──────────────────────────────────────────────────────────
  final List<DrawingPoint?> _points = [];
  Color _selectedColor = KookaColors.teal;
  double _strokeWidth = 5.0;
  bool _saved = false;
  int _selectedRefIndex = 0;

  // ── Drawing references (10 simple objects for kids) ─────────────────────────
  final List<Map<String, String>> _references = [
    {'emoji': '🍎', 'label': 'Epal'},
    {'emoji': '🌞', 'label': 'Matahari'},
    {'emoji': '🏠', 'label': 'Rumah'},
    {'emoji': '🌳', 'label': 'Pokok'},
    {'emoji': '🐱', 'label': 'Kucing'},
    {'emoji': '🚗', 'label': 'Kereta'},
    {'emoji': '⭐', 'label': 'Bintang'},
    {'emoji': '🌸', 'label': 'Bunga'},
    {'emoji': '🐟', 'label': 'Ikan'},
    {'emoji': '⛄', 'label': 'Snowman'},
  ];

  final List<Color> _palette = [
    KookaColors.teal,
    KookaColors.orange,
    KookaColors.amber,
    const Color(0xFF8E44AD),
    const Color(0xFF2980B9),
    KookaColors.error,
    KookaColors.charcoal,
  ];

  // ── Puzzle state ───────────────────────────────────────────────────────────
  final List<String> _solution = ['🌞', '🌤️', '🌧️', '🌈', '⭐', '🌙'];
  late List<String> _puzzleTiles;
  bool _puzzleSolved = false;

  // ── Feelings state ─────────────────────────────────────────────────────────
  int? _selectedEmotion;
  bool _feelingsDone = false;

  final List<Map<String, String>> _emotions = [
    {'emoji': '😊', 'label': 'Gembira', 'msg': 'Bagus! Rasa gembira itu indah. Kongsi kegembiraan kamu dengan rakan-rakan!'},
    {'emoji': '😢', 'label': 'Sedih', 'msg': 'Tidak mengapa untuk rasa sedih. Cakap dengan seseorang yang kamu percaya — mereka akan membantu!'},
    {'emoji': '😠', 'label': 'Marah', 'msg': 'Bila rasa marah, tarik nafas dalam-dalam 3 kali. Kamu boleh kawal perasaan kamu!'},
    {'emoji': '😨', 'label': 'Takut', 'msg': 'Rasa takut adalah normal. Cerita kepada ibu bapa atau guru — kamu tidak keseorangan!'},
    {'emoji': '😴', 'label': 'Mengantuk', 'msg': 'Rehat yang cukup penting! Cuba tidur awal malam ini supaya kamu segar esok.'},
    {'emoji': '🤩', 'label': 'Teruja', 'msg': 'Wah, kamu teruja! Semangat yang baik untuk belajar. Teruskan!'},
  ];

  @override
  void initState() {
    super.initState();
    _shufflePuzzle();
  }

  void _shufflePuzzle() {
    _puzzleTiles = List.from(_solution)..shuffle();
    _puzzleSolved = false;
  }

  void _checkPuzzle() {
    setState(() {
      _puzzleSolved = _puzzleTiles.join() == _solution.join();
    });
  }

  void _saveDrawing() {
    setState(() => _saved = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  // ── Build ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KookaColors.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabs(),
            Expanded(child: _buildTabContent()),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(gradient: KookaGradients.creative),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
              child: const Icon(Icons.chevron_left, color: Colors.white, size: 26),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cabaran Kreatif! 🎨', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('Lukis, Teka-teki & Perasaan', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab bar ────────────────────────────────────────────────────────────────
  Widget _buildTabs() {
    final tabs = [
      {'emoji': '✏️', 'label': 'Lukis'},
      {'emoji': '🧩', 'label': 'Teka-teki'},
      {'emoji': '💛', 'label': 'Perasaan'},
    ];
    return Container(
      color: KookaColors.white,
      child: Row(
        children: tabs.asMap().entries.map((e) {
          final isActive = _activeTab == e.key;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeTab = e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(
                    color: isActive ? KookaColors.orange : Colors.transparent,
                    width: 3,
                  )),
                ),
                child: Text(
                  '${e.value['emoji']} ${e.value['label']}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isActive ? KookaColors.orange : KookaColors.gray,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Tab content router ──────────────────────────────────────────────────────
  Widget _buildTabContent() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: switch (_activeTab) {
        0 => _buildDrawTab(),
        1 => _buildPuzzleTab(),
        _ => _buildFeelingsTab(),
      },
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // TAB 1 — DRAW
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildDrawTab() {
    return Column(
      key: const ValueKey('draw'),
      children: [
        // Challenge prompt
        Container(
          margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: KookaColors.orangeLight,
            borderRadius: BorderRadius.circular(12),
            border: const Border(left: BorderSide(color: KookaColors.orange, width: 4)),
          ),
          child: Text(
            '🎯 Cabaran Hari Ini: Lukiskan ${_references[_selectedRefIndex]['label']!} ${_references[_selectedRefIndex]['emoji']!} di dalam kanvas!',
            style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: KookaColors.orange),
            textAlign: TextAlign.center,
          ),
        ),

        // Reference picker
        Container(
          color: KookaColors.white,
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pilih objek untuk dilukis:', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: KookaColors.gray)),
              const SizedBox(height: 6),
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _references.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    final ref = _references[i];
                    final isSelected = _selectedRefIndex == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedRefIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? KookaColors.orangeLight : KookaColors.grayLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? KookaColors.orange : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(ref['emoji']!, style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 4),
                            Text(ref['label']!, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: KookaColors.charcoal)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // Canvas
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Container(
              decoration: BoxDecoration(
                color: KookaColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: KookaColors.orangeLight, width: 2.5),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: GestureDetector(
                  onPanUpdate: (details) {
                    setState(() {
                      _points.add(DrawingPoint(
                        offset: details.localPosition,
                        paint: Paint()
                          ..color = _selectedColor
                          ..strokeCap = StrokeCap.round
                          ..strokeJoin = StrokeJoin.round
                          ..strokeWidth = _strokeWidth
                          ..style = PaintingStyle.stroke,
                      ));
                    });
                  },
                  onPanEnd: (_) => _points.add(null),
                  child: CustomPaint(
                    painter: _CanvasPainter(points: _points, referenceEmoji: _references[_selectedRefIndex]['emoji']!),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),

        // Colour palette
        Container(
          color: KookaColors.white,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ..._palette.map((c) => GestureDetector(
                onTap: () => setState(() => _selectedColor = c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 8),
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _selectedColor == c ? KookaColors.charcoal : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
              )),
            ],
          ),
        ),

        // Brush size
        Container(
          color: KookaColors.white,
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Saiz:', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: KookaColors.gray)),
              const SizedBox(width: 8),
              ...[4.0, 9.0, 16.0].map((s) => GestureDetector(
                onTap: () => setState(() => _strokeWidth = s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 10),
                  width: s + 8, height: s + 8,
                  decoration: BoxDecoration(
                    color: _strokeWidth == s ? KookaColors.teal : KookaColors.charcoal,
                    shape: BoxShape.circle,
                  ),
                ),
              )),
            ],
          ),
        ),

        // Save confirm
        if (_saved)
          Container(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: KookaColors.tealLight, borderRadius: BorderRadius.circular(12)),
            child: Text('🎉 Lukisan disimpan ke galeri kamu!', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: KookaColors.tealDark)),
          ),

        // Action buttons
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _points.clear()),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: const BorderSide(color: KookaColors.gray, width: 1.5),
                    foregroundColor: KookaColors.gray,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: Text('Padam', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _saveDrawing,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KookaColors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.cloud_upload_outlined, size: 20),
                  label: Text('Simpan Lukisan', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // TAB 2 — PUZZLE
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildPuzzleTab() {
    return SingleChildScrollView(
      key: const ValueKey('puzzle'),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: KookaColors.tealLight, borderRadius: BorderRadius.circular(14)),
            child: Text(
              '🧩 Susun emoji mengikut urutan yang betul!\nDrag & drop untuk menukar kedudukan.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: KookaColors.tealDark),
            ),
          ),
          const SizedBox(height: 16),

          // Solution hint
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: KookaColors.grayLight, borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                Text('Urutan betul:', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: KookaColors.gray)),
                const SizedBox(height: 6),
                Text(_solution.join(' '), style: const TextStyle(fontSize: 28)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Draggable grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.3),
            itemCount: _puzzleTiles.length,
            itemBuilder: (_, i) {
              final isCorrect = _puzzleSolved || _puzzleTiles[i] == _solution[i];
              return DragTarget<int>(
                onAcceptWithDetails: (details) {
                  setState(() {
                    final from = details.data;
                    final temp = _puzzleTiles[from];
                    _puzzleTiles[from] = _puzzleTiles[i];
                    _puzzleTiles[i] = temp;
                  });
                  _checkPuzzle();
                },
                builder: (_, candidateData, __) {
                  final isHovered = candidateData.isNotEmpty;
                  return Draggable<int>(
                    data: i,
                    feedback: Material(
                      color: Colors.transparent,
                      child: Container(
                        width: 70, height: 54,
                        decoration: BoxDecoration(color: KookaColors.tealLight, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: KookaColors.teal.withOpacity(0.4), blurRadius: 12)]),
                        child: Center(child: Text(_puzzleTiles[i], style: const TextStyle(fontSize: 34))),
                      ),
                    ),
                    childWhenDragging: Container(
                      decoration: BoxDecoration(color: KookaColors.grayLight, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0), width: 2)),
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isCorrect ? KookaColors.teal : isHovered ? KookaColors.tealLight : KookaColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isCorrect ? KookaColors.tealDark : isHovered ? KookaColors.teal : const Color(0xFFE0E0E0), width: 2),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
                      ),
                      child: Center(child: Text(_puzzleTiles[i], style: const TextStyle(fontSize: 32))),
                    ),
                  );
                },
              );
            },
          ),

          const SizedBox(height: 20),

          if (_puzzleSolved)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: KookaColors.teal, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  const Text('🏅', style: TextStyle(fontSize: 42)),
                  const SizedBox(height: 6),
                  Text('Teka-teki diselesaikan! Hebat!', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
                ],
              ),
            ),

          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => setState(() => _shufflePuzzle()),
            style: ElevatedButton.styleFrom(backgroundColor: KookaColors.orange, foregroundColor: Colors.white, shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14)),
            icon: const Icon(Icons.refresh, size: 20),
            label: Text('Teka-teki Baru', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // TAB 3 — FEELINGS
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildFeelingsTab() {
    return SingleChildScrollView(
      key: const ValueKey('feelings'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Prompt card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KookaColors.white,
              borderRadius: BorderRadius.circular(16),
              border: const Border(left: BorderSide(color: KookaColors.amber, width: 4)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('🦉 Kooka bertanya:', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: KookaColors.charcoal)),
                const SizedBox(height: 6),
                Text('Kooka nampak rakannya menangis seorang diri. Bagaimana perasaan rakannya? Pilih dan Kooka akan bantu kamu memahaminya!', style: GoogleFonts.poppins(fontSize: 15, color: KookaColors.gray, height: 1.5), textAlign: TextAlign.center),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Emotion grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.1),
            itemCount: _emotions.length,
            itemBuilder: (_, i) {
              final e = _emotions[i];
              final isSelected = _selectedEmotion == i;
              return GestureDetector(
                onTap: () => setState(() { _selectedEmotion = i; _feelingsDone = false; }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected ? KookaColors.amberLight : KookaColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isSelected ? KookaColors.amber : const Color(0xFFE0E0E0), width: 2.5),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(e['emoji']!, style: const TextStyle(fontSize: 34)),
                      const SizedBox(height: 4),
                      Text(e['label']!, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: KookaColors.charcoal)),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Confirm button
          if (_selectedEmotion != null && !_feelingsDone)
            ElevatedButton(
              onPressed: () => setState(() => _feelingsDone = true),
              style: ElevatedButton.styleFrom(backgroundColor: KookaColors.amber, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: const StadiumBorder()),
              child: Text('Kooka, bantu saya! 🦉', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
            ),

          // Feedback card
          if (_feelingsDone && _selectedEmotion != null)
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: KookaColors.amberLight,
                borderRadius: BorderRadius.circular(16),
                border: const Border(left: BorderSide(color: KookaColors.amber, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_emotions[_selectedEmotion!]['emoji']!, style: const TextStyle(fontSize: 32)),
                      const SizedBox(width: 10),
                      Text('Kooka berkata:', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF85530B))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(_emotions[_selectedEmotion!]['msg']!, style: GoogleFonts.poppins(fontSize: 15, color: const Color(0xFF633806), height: 1.6), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  // Breathing exercise
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: KookaColors.white, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🌬️', style: TextStyle(fontSize: 26)),
                        const SizedBox(width: 10),
                        Expanded(child: Text('Cuba tarik nafas dalam-dalam 3 kali bersama Kooka sekarang!', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: KookaColors.charcoal), textAlign: TextAlign.center)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ─── Canvas painter ───────────────────────────────────────────────────────────
class _CanvasPainter extends CustomPainter {
  final List<DrawingPoint?> points;
  final String referenceEmoji;
  const _CanvasPainter({required this.points, required this.referenceEmoji});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw faint reference emoji in centre of canvas
    if (referenceEmoji.isNotEmpty) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: referenceEmoji,
          style: TextStyle(fontSize: min(size.width, size.height) * 0.35, color: const Color(0x22000000)),
        ),
        textDirection: ui.TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      ));
    }

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!.offset, points[i + 1]!.offset, points[i]!.paint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawCircle(points[i]!.offset, points[i]!.paint.strokeWidth / 2, points[i]!.paint);
      }
    }
  }

  @override
  bool shouldRepaint(_CanvasPainter old) => old.referenceEmoji != referenceEmoji || true;
}