// lib/screens/adaptive_quiz_screen.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';

class QuizQuestion {
  final String subject;
  final String text;
  final List<String> options;
  final int correctAnswerIndex;
  final int difficulty;
  final String hint;
  const QuizQuestion({required this.subject, required this.text, required this.options, required this.correctAnswerIndex, required this.difficulty, required this.hint});
}

class AdaptiveQuizScreen extends StatefulWidget {
  final MockFirebaseService firebaseService;
  final void Function(int score, int total, int points, List<String> weakTopics, int finalLevel)? onQuizComplete;
  const AdaptiveQuizScreen({super.key, required this.firebaseService, this.onQuizComplete});
  @override
  State<AdaptiveQuizScreen> createState() => _AdaptiveQuizScreenState();
}

class _AdaptiveQuizScreenState extends State<AdaptiveQuizScreen> with TickerProviderStateMixin {
  final List<QuizQuestion> _questionBank = const [
    QuizQuestion(subject: 'NUMERASI — MATEMATIK', text: 'Kira jumlah buah epal ini:\n🍎 🍎 🍎', options: ['2', '3', '4', '5'], correctAnswerIndex: 1, difficulty: 1, hint: '💡 Cuba kira satu persatu: satu, dua, tiga...'),
    QuizQuestion(subject: 'LITERASI — BAHASA MALAYSIA', text: 'Pilih perkataan yang bermula dengan huruf "B":', options: ['Ayam', 'Cawan', 'Bola', 'Dadu'], correctAnswerIndex: 2, difficulty: 1, hint: '💡 Huruf "B" berbunyi "beh". Cari perkataan yang bunyinya bermula dengan "beh"!'),
    QuizQuestion(subject: 'NUMERASI — MATEMATIK', text: 'Berapakah hasil tambah:\n5 + 4 = ?', options: ['7', '8', '9', '10'], correctAnswerIndex: 2, difficulty: 2, hint: '💡 Mula dari 5, kemudian kira ke atas 4 kali: 6, 7, 8, 9!'),
    QuizQuestion(subject: 'LITERASI — BAHASA MALAYSIA', text: 'Lengkapkan suku kata ini:\n___ + ju = ?', options: ['ba', 'ca', 'da', 'ga'], correctAnswerIndex: 0, difficulty: 2, hint: '💡 Cuba sebut setiap pilihan dengan "ju": ba-ju, ca-ju... mana yang menjadi perkataan?'),
    QuizQuestion(subject: 'NUMERASI — MATEMATIK', text: 'Selesaikan:\n12 − 5 = ?', options: ['5', '6', '7', '8'], correctAnswerIndex: 2, difficulty: 3, hint: '💡 Mula dari 12, kira ke bawah 5 kali: 11, 10, 9, 8, 7.'),
    QuizQuestion(subject: 'LITERASI — BAHASA MALAYSIA', text: 'Susun huruf menjadi perkataan yang betul:\nK - U - A - T', options: ['KUTA', 'KUAT', 'TAKU', 'UTAK'], correctAnswerIndex: 1, difficulty: 3, hint: '💡 Susun mengikut urutan asal: K dulu, kemudian U, A, dan akhir sekali T.'),
  ];

  int _currentLevel = 1;
  int _questionCount = 1;
  final int _totalQuestions = 3;
  int _score = 0;
  int _totalPoints = 0;
  late QuizQuestion _currentQuestion;
  int? _selectedIndex;
  bool _answered = false;
  final List<String> _weakTopics = [];
  int _timeLeft = 15;
  Timer? _timer;
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: 0.0), weight: 1),
    ]).animate(_shakeCtrl);
    _loadAdaptiveQuestion();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeCtrl.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = 15;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_timeLeft <= 1) { _timer?.cancel(); _handleTimeout(); }
      else { setState(() => _timeLeft--); }
    });
  }

  void _handleTimeout() {
    if (_answered) return;
    setState(() {
      _answered = true;
      _selectedIndex = -1;
      if (!_weakTopics.contains(_currentQuestion.subject)) _weakTopics.add(_currentQuestion.subject);
      if (_currentLevel > 1) _currentLevel--;
    });
    Future.delayed(const Duration(milliseconds: 1800), _advance);
  }

  void _loadAdaptiveQuestion() {
    final filtered = _questionBank.where((q) => q.difficulty == _currentLevel).toList()..shuffle();
    _currentQuestion = filtered.isEmpty ? _questionBank[math.Random().nextInt(_questionBank.length)] : filtered.first;
  }

  void _submitAnswer(int index) {
    if (_answered) return;
    _timer?.cancel();
    final isCorrect = index == _currentQuestion.correctAnswerIndex;
    if (!isCorrect) {
      _shakeCtrl.forward(from: 0);
      if (!_weakTopics.contains(_currentQuestion.subject)) _weakTopics.add(_currentQuestion.subject);
    }
    setState(() {
      _answered = true;
      _selectedIndex = index;
      if (isCorrect) { _score++; _totalPoints += 120; if (_currentLevel < 3) _currentLevel++; }
      else { if (_currentLevel > 1) _currentLevel--; }
    });
    Future.delayed(const Duration(milliseconds: 1800), _advance);
  }

  void _advance() {
    if (!mounted) return;
    if (_questionCount >= _totalQuestions) {
      widget.firebaseService.saveQuizResult(_score, _currentLevel);
      // Guna callback — ini fix masalah button
      if (widget.onQuizComplete != null) {
        widget.onQuizComplete!(_score, _totalQuestions, _totalPoints, _weakTopics, _currentLevel);
      }
    } else {
      setState(() {
        _questionCount++;
        _answered = false;
        _selectedIndex = null;
        _loadAdaptiveQuestion();
      });
      _startTimer();
    }
  }

  String get _mascotMessage {
    if (_answered) {
      return _selectedIndex == _currentQuestion.correctAnswerIndex ? 'Betul! Hebat sekali! 🎉 +120 mata!' : 'Hampir betul! Baca petunjuk di bawah 💡';
    }
    final msgs = ['Ambil masa kamu, boleh buat ni! 😊', 'Fikir dengan teliti! 🧠', 'Hampir sampai! 💪'];
    return msgs[(_questionCount - 1).clamp(0, msgs.length - 1)];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KookaColors.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildProgressBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildMascot(),
                    const SizedBox(height: 14),
                    _buildQuestionCard(),
                    const SizedBox(height: 16),
                    AnimatedBuilder(
                      animation: _shakeAnim,
                      builder: (_, child) => Transform.translate(offset: Offset(_shakeAnim.value, 0), child: child),
                      child: _buildAnswerGrid(),
                    ),
                    if (_answered && _selectedIndex != _currentQuestion.correctAnswerIndex) _buildHintCard(),
                    const SizedBox(height: 14),
                    _buildScoreRow(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(gradient: KookaGradients.header),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: const Icon(Icons.chevron_left, color: Colors.white, size: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text('Kuiz! — ${_currentQuestion.subject.split('—').last.trim()}', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: KookaColors.white), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 12),
          _TimerRing(timeLeft: _timeLeft, totalSeconds: 15),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('S $_questionCount daripada $_totalQuestions', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: KookaColors.gray)),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2), decoration: BoxDecoration(color: KookaColors.tealLight, borderRadius: BorderRadius.circular(30)), child: Text('Tahap $_currentLevel', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: KookaColors.teal))),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(height: 7, decoration: BoxDecoration(color: const Color(0xFFE0E0E0), borderRadius: BorderRadius.circular(30))),
              AnimatedFractionallySizedBox(
                alignment: Alignment.centerLeft,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                widthFactor: _questionCount / _totalQuestions,
                child: Container(height: 7, decoration: BoxDecoration(gradient: const LinearGradient(colors: [KookaColors.teal, KookaColors.tealMid]), borderRadius: BorderRadius.circular(30))),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMascot() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text('🦉', style: TextStyle(fontSize: 36)),
        const SizedBox(width: 10),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey(_mascotMessage),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: KookaColors.white, borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(14), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(14)), border: Border.all(color: KookaColors.tealLight, width: 2)),
              child: Text(_mascotMessage, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: KookaColors.charcoal)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Container(
        key: ValueKey(_currentQuestion.text),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: KookaColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: KookaColors.tealLight, width: 2), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 14, offset: const Offset(0, 4))]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_currentQuestion.subject, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: KookaColors.teal, letterSpacing: 1.0)),
            const SizedBox(height: 10),
            Text(_currentQuestion.text, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: KookaColors.charcoal, height: 1.4)),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 2.2),
      itemCount: _currentQuestion.options.length,
      itemBuilder: (_, i) {
        Color bg = KookaColors.white;
        Color border = const Color(0xFFE0E0E0);
        Color textColor = KookaColors.charcoal;
        if (_answered) {
          if (i == _currentQuestion.correctAnswerIndex) { bg = KookaColors.successBg; border = KookaColors.success; textColor = KookaColors.success; }
          else if (i == _selectedIndex) { bg = KookaColors.errorBg; border = KookaColors.error; textColor = KookaColors.error; }
          else { bg = KookaColors.grayLight; textColor = KookaColors.gray; }
        }
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border, width: 2.5)),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: _answered ? null : () => _submitAnswer(i),
              borderRadius: BorderRadius.circular(14),
              child: Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16), child: Text(_currentQuestion.options[i], textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: textColor)))),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHintCard() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: KookaColors.amberLight, borderRadius: BorderRadius.circular(12), border: const Border(left: BorderSide(color: KookaColors.amber, width: 4))),
      child: Text(_currentQuestion.hint, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: const Color(0xFF85530B), height: 1.5)),
    );
  }

  Widget _buildScoreRow() {
    return Row(
      children: [
        Text('Mata: ', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600, color: KookaColors.gray)),
        AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: Text('$_totalPoints', key: ValueKey(_totalPoints), style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: KookaColors.teal))),
        const SizedBox(width: 4),
        const Text('⭐', style: TextStyle(fontSize: 14)),
      ],
    );
  }
}

class _TimerRing extends StatelessWidget {
  const _TimerRing({required this.timeLeft, required this.totalSeconds});
  final int timeLeft;
  final int totalSeconds;

  @override
  Widget build(BuildContext context) {
    final fraction = timeLeft / totalSeconds;
    final isUrgent = timeLeft <= 5;
    return SizedBox(
      width: 48, height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(size: const Size(48, 48), painter: _RingPainter(fraction: fraction, trackColor: Colors.white.withOpacity(0.2), arcColor: isUrgent ? KookaColors.orange : Colors.white)),
          Text('$timeLeft', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w800, color: isUrgent ? KookaColors.orange : Colors.white)),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.fraction, required this.trackColor, required this.arcColor});
  final double fraction;
  final Color trackColor;
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.5;
    final cx = size.width / 2; final cy = size.height / 2;
    final radius = (size.width - strokeWidth) / 2;
    canvas.drawCircle(Offset(cx, cy), radius, Paint()..color = trackColor..strokeWidth = strokeWidth..style = PaintingStyle.stroke);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: radius), -math.pi / 2, 2 * math.pi * fraction, false, Paint()..color = arcColor..strokeWidth = strokeWidth..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction || old.arcColor != arcColor;
}
