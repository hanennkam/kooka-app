// lib/screens/analytics_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'teacher_quiz_setup_screen.dart';

class AnalyticsDashboardScreen extends StatefulWidget {
  const AnalyticsDashboardScreen({super.key});
  @override
  State<AnalyticsDashboardScreen> createState() => _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends State<AnalyticsDashboardScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _barCtrl;
  bool _pdfShown = false;

  final List<Map<String, dynamic>> _stats = [
    {'label': 'Literasi (Bahasa)', 'value': 0.84, 'color': KookaColors.orange, 'emoji': '📖', 'bg': KookaColors.orangeLight},
    {'label': 'Numerasi (Matematik)', 'value': 0.67, 'color': KookaColors.teal, 'emoji': '🔢', 'bg': KookaColors.tealLight},
    {'label': 'Cabaran Kreatif', 'value': 0.88, 'color': Color(0xFF8E44AD), 'emoji': '🎨', 'bg': Color(0xFFF3E5F5)},
  ];

  final List<Map<String, dynamic>> _activities = [
    {'icon': '📝', 'bg': KookaColors.tealLight, 'title': 'Kuiz: Literasi', 'sub': 'Hari ini · Skor 8/10', 'pts': '+120 mata'},
    {'icon': '📖', 'bg': KookaColors.orangeLight, 'title': 'Cerita: Hutan Nombor', 'sub': 'Hari ini · Selesai', 'pts': 'Lencana 🏅'},
    {'icon': '🎨', 'bg': Color(0xFFF3E5F5), 'title': 'Lukisan Disimpan', 'sub': 'Semalam', 'pts': '+20 mata'},
  ];

  @override
  void initState() {
    super.initState();
    _barCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _barCtrl.forward();
    });
  }

  @override
  void dispose() {
    _barCtrl.dispose();
    super.dispose();
  }

  void _generatePDF() {
    setState(() => _pdfShown = true);
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('📄', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 14),
              Text('Laporan Dijana!', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: KookaColors.tealDark), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Text(
                'Laporan prestasi mingguan Ahmad Suhaib telah berjaya dijana.\n\nLiterasi: 84% · Numerasi: 67% · Kreatif: 88%',
                style: GoogleFonts.poppins(fontSize: 15, color: KookaColors.gray, height: 1.6),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: KookaColors.teal, foregroundColor: Colors.white, shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text('Tutup', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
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
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Student profile card
                    _buildProfileCard(),
                    const SizedBox(height: 24),

                    // Stats grid
                    _buildSectionLabel('STATISTIK TERKINI'),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.3,
                      children: [
                        _buildStatChip('24', 'Kuiz Selesai', KookaColors.tealLight, KookaColors.teal),
                        _buildStatChip('78%', 'Ketepatan Keseluruhan', KookaColors.orangeLight, KookaColors.orange),
                        _buildStatChip('1,840', 'Jumlah Mata', KookaColors.amberLight, KookaColors.amber),
                        _buildStatChip('5 🔥', 'Hari Streak', KookaColors.tealLight, KookaColors.teal),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Accuracy bars
                    _buildSectionLabel('PENGUASAAN TOPIK'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: KookaColors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                      child: Column(
                        children: _stats.map((s) => _buildAccuracyBar(s)).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Recommendation
                    _buildSectionLabel('CADANGAN ADAPTIF'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [KookaColors.orangeLight, Color(0xFFFFF8F0)]),
                        borderRadius: BorderRadius.circular(16),
                        border: const Border(left: BorderSide(color: KookaColors.orange, width: 4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text('📌 Cadangan minggu ini', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: KookaColors.orange)),
                          const SizedBox(height: 8),
                          Text('Numerasi memerlukan lebih latihan — ketepatan 67%. Cuba cerita "Hutan Nombor" untuk tingkatkan kemahiran nombor! Laluan adaptif dikemaskini ✓', style: GoogleFonts.poppins(fontSize: 14, color: KookaColors.charcoal, height: 1.6), textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Recent activity
                    _buildSectionLabel('AKTIVITI TERKINI'),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(color: KookaColors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                      child: Column(
                        children: _activities.asMap().entries.map((e) {
                          final a = e.value;
                          final isLast = e.key == _activities.length - 1;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF1EFE8)))),
                            child: Row(
                              children: [
                                Container(width: 44, height: 44, decoration: BoxDecoration(color: a['bg'] as Color, borderRadius: BorderRadius.circular(10)), child: Center(child: Text(a['icon'] as String, style: const TextStyle(fontSize: 22)))),
                                const SizedBox(width: 14),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(a['title'] as String, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: KookaColors.charcoal)),
                                  Text(a['sub'] as String, style: GoogleFonts.poppins(fontSize: 13, color: KookaColors.gray)),
                                ])),
                                Text(a['pts'] as String, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: KookaColors.teal)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Teacher quiz creation button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const TeacherQuizSetupScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KookaColors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.quiz_outlined, size: 24),
                        label: Text('Cipta Set Kuiz (Cikgu)', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // PDF button
                    ElevatedButton.icon(
                      onPressed: _generatePDF,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: KookaColors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 24),
                      label: Text('Jana Laporan PDF Automatik', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700)),
                    ),

                    const SizedBox(height: 12),
                    Center(child: Text('KOOKA! · Papan Pemuka Ibu Bapa & Guru · BCM3243', style: GoogleFonts.poppins(fontSize: 12, color: KookaColors.gray))),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(gradient: KookaGradients.dashboard),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: const Icon(Icons.chevron_left, color: Colors.white, size: 26)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text('Analitik Ibu Bapa & Guru 📊', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white))),
          GestureDetector(
            onTap: _generatePDF,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withOpacity(0.4))),
              child: Row(children: [
                const Icon(Icons.picture_as_pdf_outlined, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text('PDF', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: KookaGradients.dashboard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(width: 60, height: 60, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.4), width: 2)), child: Center(child: Text('AS', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)))),
          const SizedBox(height: 10),
          Text('Ahmad Suhaib', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(30)), child: Text('Tahap 3 · Streak 5 Hari 🔥 · 78% keseluruhan', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70))),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: KookaColors.gray, letterSpacing: 1.5));
  }

  Widget _buildStatChip(String value, String label, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w800, color: textColor), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(label, style: GoogleFonts.poppins(fontSize: 13, color: KookaColors.gray, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildAccuracyBar(Map<String, dynamic> s) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Text(s['emoji'] as String, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(s['label'] as String, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: KookaColors.charcoal)),
              ]),
              Text('${((s['value'] as double) * 100).toInt()}%', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: s['color'] as Color)),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(height: 12, decoration: BoxDecoration(color: (s['color'] as Color).withOpacity(0.15), borderRadius: BorderRadius.circular(30))),
              AnimatedBuilder(
                animation: _barCtrl,
                builder: (_, __) => FractionallySizedBox(
                  widthFactor: (s['value'] as double) * _barCtrl.value,
                  child: Container(height: 12, decoration: BoxDecoration(color: s['color'] as Color, borderRadius: BorderRadius.circular(30))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}