// lib/screens/quiz_entry_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import 'adaptive_quiz_screen.dart';

class QuizEntryScreen extends StatelessWidget {
  final MockFirebaseService firebaseService;
  final String studentUid;

  const QuizEntryScreen({
    super.key,
    required this.firebaseService,
    required this.studentUid,
  });

  void _startQuiz(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _QuizSessionHost(firebaseService: firebaseService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KookaColors.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            // ── Teal header ────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
              decoration: const BoxDecoration(
                gradient: KookaGradients.header,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.chevron_left,
                          color: Colors.white, size: 28),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Enjin Kuiz Adaptif 📝',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: KookaColors.white,
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ───────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Owl mascot
                    const Text('🦉', style: TextStyle(fontSize: 100)),
                    const SizedBox(height: 24),

                    // Title
                    Text(
                      'Sedia untuk Belajar?',
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: KookaColors.tealDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Kuiz ini akan menyesuaikan tahap\nkesukaran mengikut prestasi kamu!',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        color: KookaColors.gray,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 36),

                    // Info cards
                    _InfoCard(
                      emoji: '🎯',
                      title: '3 Soalan Adaptif',
                      subtitle: 'Tahap kesukaran berubah mengikut jawapan kamu',
                      color: KookaColors.tealLight,
                    ),
                    const SizedBox(height: 12),
                    _InfoCard(
                      emoji: '⏱️',
                      title: '15 Saat Per Soalan',
                      subtitle: 'Fokus dan jawab sebelum masa tamat',
                      color: KookaColors.orangeLight,
                    ),
                    const SizedBox(height: 12),
                    _InfoCard(
                      emoji: '⭐',
                      title: '120 Mata Per Jawapan',
                      subtitle: 'Kumpul mata dan tingkatkan pencapaian kamu',
                      color: KookaColors.amberLight,
                    ),
                    const SizedBox(height: 40),

                    // Start button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _startQuiz(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KookaColors.orange,
                          foregroundColor: KookaColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 22),
                          shape: const StadiumBorder(),
                          textStyle: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Mula Kuiz! 🚀'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Student ID info
                    Text(
                      'ID Pelajar: $studentUid',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: KookaColors.gray,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Info card widget ─────────────────────────────────────────────────────────
class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: KookaColors.charcoal,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: KookaColors.gray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Quiz Session Host ────────────────────────────────────────────────────────
// Ini wrapper yang handle navigation antara quiz dan result
// supaya "Kuiz Seterusnya" dan "Kembali ke Utama" berfungsi betul
class _QuizSessionHost extends StatefulWidget {
  final MockFirebaseService firebaseService;
  const _QuizSessionHost({required this.firebaseService});

  @override
  State<_QuizSessionHost> createState() => _QuizSessionHostState();
}

class _QuizSessionHostState extends State<_QuizSessionHost> {
  // Key untuk force rebuild AdaptiveQuizScreen bila restart
  Key _quizKey = UniqueKey();
  bool _showingQuiz = true;

  void _onQuizComplete() {
    // Quiz dah habis — result screen akan handle navigation
  }

  void _restartQuiz() {
    setState(() {
      _quizKey = UniqueKey(); // Force new instance
      _showingQuiz = true;
    });
  }

  void _goHome() {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveQuizScreen(
      key: _quizKey,
      firebaseService: widget.firebaseService,
      onQuizComplete: (score, total, points, weakTopics, finalLevel) {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, anim, __) => _ResultWrapper(
              score: score,
              total: total,
              points: points,
              weakTopics: weakTopics,
              finalLevel: finalLevel,
              onNextQuiz: () {
                Navigator.pop(context); // tutup result
                _restartQuiz();        // restart quiz baru
              },
              onHome: _goHome,
            ),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      },
    );
  }
}

// ─── Result wrapper (pass data dari quiz ke result screen) ────────────────────
class _ResultWrapper extends StatefulWidget {
  const _ResultWrapper({
    required this.score,
    required this.total,
    required this.points,
    required this.weakTopics,
    required this.finalLevel,
    required this.onNextQuiz,
    required this.onHome,
  });

  final int score, total, points, finalLevel;
  final List<String> weakTopics;
  final VoidCallback onNextQuiz;
  final VoidCallback onHome;

  @override
  State<_ResultWrapper> createState() => _ResultWrapperState();
}

class _ResultWrapperState extends State<_ResultWrapper>
    with TickerProviderStateMixin {
  late final List<AnimationController> _starCtrls;
  late final AnimationController _cardCtrl;
  late final Animation<Offset> _cardSlide;

  int get _stars {
    final ratio = widget.score / widget.total;
    if (ratio >= 0.8) return 3;
    if (ratio >= 0.5) return 2;
    return 1;
  }

  @override
  void initState() {
    super.initState();
    _cardCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _cardSlide =
        Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(
            CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOutCubic));
    _cardCtrl.forward();

    _starCtrls = List.generate(
        3,
        (_) => AnimationController(
            vsync: this, duration: const Duration(milliseconds: 450)));

    for (int i = 0; i < _stars; i++) {
      Future.delayed(Duration(milliseconds: 600 + i * 350), () {
        if (mounted) _starCtrls[i].forward();
      });
    }
  }

  @override
  void dispose() {
    _cardCtrl.dispose();
    for (final c in _starCtrls) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KookaColors.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration:
                  const BoxDecoration(gradient: KookaGradients.header),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onHome,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.chevron_left,
                          color: Colors.white, size: 28),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Kuiz Selesai! 🎉',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: KookaColors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Result card
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: SlideTransition(
                  position: _cardSlide,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    decoration: BoxDecoration(
                      color: KookaColors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Hebat, Ahmad Suhaib! 🦉',
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: KookaColors.tealDark,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),

                        // Stars
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (i) {
                            final earned = i < _stars;
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              child: earned
                                  ? ScaleTransition(
                                      scale: CurvedAnimation(
                                        parent: _starCtrls[i],
                                        curve: Curves.elasticOut,
                                      ),
                                      child: const Text('⭐',
                                          style: TextStyle(fontSize: 52)),
                                    )
                                  : Text('☆',
                                      style: TextStyle(
                                          fontSize: 52,
                                          color: KookaColors.gray
                                              .withOpacity(0.35))),
                            );
                          }),
                        ),
                        const SizedBox(height: 24),

                        // Score
                        Container(
                          padding:
                              const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: KookaColors.tealLight,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                crossAxisAlignment:
                                    CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text('${widget.score}',
                                      style: GoogleFonts.poppins(
                                          fontSize: 52,
                                          fontWeight: FontWeight.w800,
                                          color: KookaColors.teal)),
                                  Text(' / ${widget.total}',
                                      style: GoogleFonts.poppins(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w600,
                                          color: KookaColors.gray)),
                                ],
                              ),
                              Text('Jawapan betul',
                                  style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      color: KookaColors.teal)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Points
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: KookaColors.orangeLight,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              '+${widget.points} mata diperoleh!',
                              style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: KookaColors.orange),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Adaptive level
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 16),
                          decoration: BoxDecoration(
                            color: KookaColors.tealLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('🎯',
                                  style: TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Text(
                                'Laluan Adaptif → Tahap ${widget.finalLevel}',
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: KookaColors.tealDark),
                              ),
                            ],
                          ),
                        ),

                        // Weak topics
                        if (widget.weakTopics.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: KookaColors.orangeLight,
                              borderRadius: BorderRadius.circular(12),
                              border: const Border(
                                left: BorderSide(
                                    color: KookaColors.orange, width: 4),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text('📌',
                                    style: TextStyle(fontSize: 18)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Perlu lebih latihan:',
                                          style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: KookaColors.orange)),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${widget.weakTopics.first} · Laluan adaptif dikemaskini ✓',
                                        style: GoogleFonts.poppins(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                            color: KookaColors.charcoal),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // ── Buttons ── (ini yang fix masalah kau)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: widget.onNextQuiz,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: KookaColors.orange,
                              foregroundColor: KookaColors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16),
                              shape: const StadiumBorder(),
                            ),
                            child: Text('Kuiz Seterusnya →',
                                style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: widget.onHome,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16),
                              shape: const StadiumBorder(),
                              side: const BorderSide(
                                  color: KookaColors.teal, width: 2),
                              foregroundColor: KookaColors.teal,
                            ),
                            child: Text('Kembali ke Utama',
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
