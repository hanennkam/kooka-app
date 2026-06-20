// lib/screens/teacher_quiz_setup_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/quiz_question.dart';

class TeacherQuizSetupScreen extends StatefulWidget {
  const TeacherQuizSetupScreen({super.key});

  @override
  State<TeacherQuizSetupScreen> createState() => _TeacherQuizSetupScreenState();
}

class _TeacherQuizSetupScreenState extends State<TeacherQuizSetupScreen> {
  final _titleCtrl = TextEditingController(text: 'Kuiz Baru');
  final _subjectCtrl = TextEditingController(text: 'LITERASI — BAHASA MALAYSIA');

  final List<_QuestionDraft> _drafts = [];
  bool _saved = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subjectCtrl.dispose();
    super.dispose();
  }

  void _addQuestion() {
    _openQuestionEditor(null, _drafts.length);
  }

  void _editQuestion(int index) {
    _openQuestionEditor(_drafts[index], index);
  }

  void _deleteQuestion(int index) {
    setState(() => _drafts.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Soalan #${index + 1} dipadam', style: GoogleFonts.poppins(fontSize: 15)),
        backgroundColor: KookaColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openQuestionEditor(_QuestionDraft? draft, int index) {
    final subjectCtrl = TextEditingController(text: draft?.subject ?? 'NUMERASI — MATEMATIK');
    final textCtrl = TextEditingController(text: draft?.text ?? '');
    final opt1Ctrl = TextEditingController(text: draft?.options.isNotEmpty == true ? draft!.options[0] : '');
    final opt2Ctrl = TextEditingController(text: draft?.options.length == 4 ? draft!.options[1] : '');
    final opt3Ctrl = TextEditingController(text: draft?.options.length == 4 ? draft!.options[2] : '');
    final opt4Ctrl = TextEditingController(text: draft?.options.length == 4 ? draft!.options[3] : '');
    final hintCtrl = TextEditingController(text: draft?.hint ?? '💡 ');
    int correctIdx = draft?.correctAnswerIndex ?? 0;
    double diff = (draft?.difficulty ?? 1).toDouble();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return GestureDetector(
              onTap: () => FocusScope.of(ctx).unfocus(),
              child: Container(
                height: MediaQuery.of(ctx).size.height * 0.88,
                decoration: const BoxDecoration(
                  color: KookaColors.offWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    // Handle bar
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: KookaColors.grayLight, borderRadius: BorderRadius.circular(4)),
                    ),
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              draft == null ? 'Tambah Soalan' : 'Edit Soalan',
                              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: KookaColors.charcoal),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text('Batal', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: KookaColors.gray)),
                          ),
                        ],
                      ),
                    ),
                    // Form body
                    Expanded(
                      child: Form(
                        key: formKey,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                          children: [
                            _fieldLabel('Subjek'),
                            const SizedBox(height: 4),
                            TextFormField(
                              controller: subjectCtrl,
                              style: GoogleFonts.poppins(fontSize: 16, color: KookaColors.charcoal),
                              decoration: _inputDec('Cth: NUMERASI — MATEMATIK'),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Sila isi subjek' : null,
                            ),
                            const SizedBox(height: 14),
                            _fieldLabel('Soalan'),
                            const SizedBox(height: 4),
                            TextFormField(
                              controller: textCtrl,
                              maxLines: 3,
                              style: GoogleFonts.poppins(fontSize: 16, color: KookaColors.charcoal),
                              decoration: _inputDec('Tulis soalan di sini...'),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Sila isi soalan' : null,
                            ),
                            const SizedBox(height: 14),
                            _fieldLabel('Pilihan Jawapan (A–D)'),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                _optionLetter('A'),
                                const SizedBox(width: 8),
                                Expanded(child: TextFormField(controller: opt1Ctrl, style: GoogleFonts.poppins(fontSize: 16, color: KookaColors.charcoal), decoration: _inputDec('Pilihan A'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Perlu' : null)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _optionLetter('B'),
                                const SizedBox(width: 8),
                                Expanded(child: TextFormField(controller: opt2Ctrl, style: GoogleFonts.poppins(fontSize: 16, color: KookaColors.charcoal), decoration: _inputDec('Pilihan B'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Perlu' : null)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _optionLetter('C'),
                                const SizedBox(width: 8),
                                Expanded(child: TextFormField(controller: opt3Ctrl, style: GoogleFonts.poppins(fontSize: 16, color: KookaColors.charcoal), decoration: _inputDec('Pilihan C'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Perlu' : null)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _optionLetter('D'),
                                const SizedBox(width: 8),
                                Expanded(child: TextFormField(controller: opt4Ctrl, style: GoogleFonts.poppins(fontSize: 16, color: KookaColors.charcoal), decoration: _inputDec('Pilihan D'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Perlu' : null)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('Jawapan Betul'),
                            const SizedBox(height: 4),
                            Row(
                              children: List.generate(4, (i) {
                                final labels = ['A', 'B', 'C', 'D'];
                                final selected = i == correctIdx;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(left: i == 0 ? 0 : 6, right: i == 3 ? 0 : 6),
                                    child: GestureDetector(
                                      onTap: () => setSheetState(() => correctIdx = i),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        decoration: BoxDecoration(
                                          color: selected ? KookaColors.successBg : KookaColors.grayLight,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: selected ? KookaColors.success : Colors.transparent, width: 2),
                                        ),
                                        child: Center(
                                          child: Text(
                                            labels[i],
                                            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: selected ? KookaColors.success : KookaColors.gray),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('Tahap Kesukaran: ${diff.toInt()}'),
                            const SizedBox(height: 4),
                            SliderTheme(
                              data: SliderThemeData(
                                activeTrackColor: KookaColors.teal,
                                thumbColor: KookaColors.teal,
                                inactiveTrackColor: KookaColors.grayLight,
                                overlayColor: KookaColors.teal.withOpacity(0.15),
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                              ),
                              child: Slider(
                                value: diff,
                                min: 1,
                                max: 3,
                                divisions: 2,
                                label: '${diff.toInt()}',
                                onChanged: (v) => setSheetState(() => diff = v),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('1 — Mudah', style: GoogleFonts.poppins(fontSize: 13, color: KookaColors.gray)),
                                Text('2 — Sederhana', style: GoogleFonts.poppins(fontSize: 13, color: KookaColors.gray)),
                                Text('3 — Sukar', style: GoogleFonts.poppins(fontSize: 13, color: KookaColors.gray)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _fieldLabel('Petunjuk (Hint)'),
                            const SizedBox(height: 4),
                            TextFormField(
                              controller: hintCtrl,
                              style: GoogleFonts.poppins(fontSize: 16, color: KookaColors.charcoal),
                              decoration: _inputDec('💡 Cuba kira satu persatu...'),
                            ),
                            const SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  if (!formKey.currentState!.validate()) return;
                                  final q = _QuestionDraft(
                                    subject: subjectCtrl.text.trim(),
                                    text: textCtrl.text.trim(),
                                    options: [opt1Ctrl.text.trim(), opt2Ctrl.text.trim(), opt3Ctrl.text.trim(), opt4Ctrl.text.trim()],
                                    correctAnswerIndex: correctIdx,
                                    difficulty: diff.toInt(),
                                    hint: hintCtrl.text.trim(),
                                  );
                                  Navigator.pop(ctx, q);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: KookaColors.teal,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  padding: const EdgeInsets.symmetric(vertical: 18),
                                ),
                                child: Text(
                                  draft == null ? 'Tambah Soalan' : 'Simpan Perubahan',
                                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).then((result) {
      if (result is _QuestionDraft) {
        setState(() {
          if (draft == null) {
            _drafts.add(result);
          } else {
            _drafts[index] = result;
          }
        });
      }
    });
  }

  Widget _fieldLabel(String text) {
    return Text(text, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: KookaColors.gray, letterSpacing: 0.8));
  }

  InputDecoration _inputDec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(fontSize: 16, color: KookaColors.gray.withOpacity(0.6)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      filled: true,
      fillColor: KookaColors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: KookaColors.grayLight)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: KookaColors.grayLight)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: KookaColors.teal, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: KookaColors.error)),
    );
  }

  Widget _optionLetter(String letter) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(color: KookaColors.grayLight, borderRadius: BorderRadius.circular(8)),
      child: Center(child: Text(letter, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: KookaColors.gray))),
    );
  }

  void _saveQuizSet() {
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Set kuiz "${_titleCtrl.text}" disimpan! ✅', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
        backgroundColor: KookaColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String get _difficultyLabel {
    if (_drafts.isEmpty) return '-';
    final avg = _drafts.map((d) => d.difficulty).reduce((a, b) => a + b) / _drafts.length;
    if (avg < 1.7) return 'Mudah';
    if (avg < 2.3) return 'Sederhana';
    return 'Sukar';
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _drafts.length >= 2;
    return Scaffold(
      backgroundColor: KookaColors.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  _buildMetaCard(),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('SENARAI SOALAN', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: KookaColors.gray, letterSpacing: 1.2)),
                      Text('${_drafts.length} soalan', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: KookaColors.teal)),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (_drafts.isEmpty) _buildEmptyState(),

                  ...List.generate(_drafts.length, (i) => _buildQuestionCard(i)),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _addQuestion,
                      icon: const Icon(Icons.add_circle_outline, size: 24),
                      label: Text('Tambah Soalan', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: KookaColors.teal,
                        side: BorderSide(color: KookaColors.teal.withOpacity(0.4), width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: canSave && !_saved ? _saveQuizSet : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: KookaColors.orange,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: KookaColors.grayLight,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_saved ? Icons.check_circle : Icons.save_outlined, size: 24),
                          const SizedBox(width: 10),
                          Text(
                            _saved ? 'Telah Disimpan ✅' : 'Simpan Set Kuiz',
                            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!canSave)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Minimum 2 soalan diperlukan',
                        style: GoogleFonts.poppins(fontSize: 14, color: KookaColors.gray),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(gradient: KookaGradients.dashboard),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
              child: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Cipta Set Kuiz',
              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
          Text(
            '📚 Cikgu',
            style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KookaColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KookaColors.grayLight, width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Tajuk Set Kuiz'),
          const SizedBox(height: 4),
          TextFormField(
            controller: _titleCtrl,
            style: GoogleFonts.poppins(fontSize: 19, fontWeight: FontWeight.w700, color: KookaColors.charcoal),
            decoration: _inputDec('Cth: Kuiz Matematik Minggu 1'),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Label Subjek'),
          const SizedBox(height: 4),
          TextFormField(
            controller: _subjectCtrl,
            style: GoogleFonts.poppins(fontSize: 16, color: KookaColors.charcoal),
            decoration: _inputDec('Cth: LITERASI — BAHASA MALAYSIA'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _metaChip('📝 ${_drafts.length} soalan', KookaColors.tealLight, KookaColors.teal),
              const SizedBox(width: 8),
              _metaChip('🎯 $_difficultyLabel', KookaColors.orangeLight, KookaColors.orange),
              const SizedBox(width: 8),
              _metaChip('🔢 Tahap 1-3', KookaColors.amberLight, KookaColors.amber),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaChip(String label, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(30)),
      child: Text(label, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      decoration: BoxDecoration(
        color: KookaColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KookaColors.grayLight, width: 1.5),
      ),
      child: Column(
        children: [
          const Text('📋', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 14),
          Text('Belum ada soalan', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: KookaColors.charcoal)),
          Text('Tekan butang di bawah untuk tambah soalan', style: GoogleFonts.poppins(fontSize: 15, color: KookaColors.gray)),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(int index) {
    final d = _drafts[index];
    final diffEmoji = d.difficulty == 1 ? '🟢' : d.difficulty == 2 ? '🟡' : '🔴';
    final labels = ['A', 'B', 'C', 'D'];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: KookaColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KookaColors.grayLight, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: KookaColors.tealLight, borderRadius: BorderRadius.circular(6)),
                    child: Text('Soalan #${index + 1}', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: KookaColors.teal)),
                  ),
                  const SizedBox(width: 10),
                  Text(diffEmoji, style: const TextStyle(fontSize: 16)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _editQuestion(index),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: KookaColors.grayLight, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.edit_outlined, size: 20, color: KookaColors.teal),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _deleteQuestion(index),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: KookaColors.errorBg, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.delete_outline, size: 20, color: KookaColors.error),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(d.subject, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: KookaColors.gray, letterSpacing: 0.5)),
              const SizedBox(height: 6),
              Text(d.text, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: KookaColors.charcoal, height: 1.3)),
              const SizedBox(height: 10),
              ...List.generate(4, (i) {
                final isCorrect = i == d.correctAnswerIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isCorrect ? KookaColors.successBg : KookaColors.grayLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Center(
                          child: Text(labels[i], style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: isCorrect ? KookaColors.success : KookaColors.gray)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          d.options.length > i ? d.options[i] : '',
                          style: GoogleFonts.poppins(fontSize: 14, color: isCorrect ? KookaColors.success : KookaColors.charcoal, fontWeight: isCorrect ? FontWeight.w700 : FontWeight.w400),
                        ),
                      ),
                      if (isCorrect) const Text(' ✅', style: TextStyle(fontSize: 14)),
                    ],
                  ),
                );
              }),
              if (d.hint.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(d.hint, style: GoogleFonts.poppins(fontSize: 13, fontStyle: FontStyle.italic, color: KookaColors.amber)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionDraft {
  final String subject;
  final String text;
  final List<String> options;
  final int correctAnswerIndex;
  final int difficulty;
  final String hint;

  const _QuestionDraft({
    required this.subject,
    required this.text,
    required this.options,
    required this.correctAnswerIndex,
    required this.difficulty,
    required this.hint,
  });

  QuizQuestion toQuizQuestion({String? overrideSubject}) => QuizQuestion(
        subject: overrideSubject ?? subject,
        text: text,
        options: options,
        correctAnswerIndex: correctAnswerIndex,
        difficulty: difficulty,
        hint: hint,
      );
}