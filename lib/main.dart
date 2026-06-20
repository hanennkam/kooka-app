// lib/main.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/firebase_service.dart';
import 'services/audio_service.dart';
import 'screens/quiz_entry_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/role_select_screen.dart';
import 'screens/story_world_screen.dart';
import 'screens/creative_challenges_screen.dart';
import 'screens/analytics_dashboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AudioService.instance.startBackgroundMusic();
  runApp(const KookaApp());
}

class KookaApp extends StatelessWidget {
  const KookaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: AudioService.instance,
      child: MaterialApp(
        title: 'KOOKA! Learning Hub',
        debugShowCheckedModeBanner: false,
        theme: KookaTheme.theme,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/role': (context) => const RoleSelectScreen(),
          '/home': (context) => const StudentDashboard(),
        },
      ),
    );
  }
}

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final mockService = MockFirebaseService(studentUid: 'student_cd23011');

    return Scaffold(
      backgroundColor: KookaColors.offWhite,
      body: Column(
        children: [
          // ── Teal gradient header (ikut storyboard) ──────────────────────
          _DashboardHeader(),

          // ── Module grid ─────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Streak bar
                  _StreakBar(),
                  const SizedBox(height: 24),

                  // Section label
                  Text(
                    'PILIH MODUL',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: KookaColors.gray,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2×2 grid — ikut storyboard Scene 3/8
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount:
                        MediaQuery.of(context).size.width > 600 ? 2 : 1,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio:
                        MediaQuery.of(context).size.width > 600 ? 1.7 : 2.8,
                    children: [
                      // Module 1 — Quiz (Teal gradient)
                      _ModuleTile(
                        title: 'Enjin Kuiz Adaptif',
                        subtitle: 'Literasi & Numerasi',
                        emoji: '📝',
                        gradient: KookaGradients.quiz,
                        badge: 'BARU',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuizEntryScreen(
                              firebaseService: mockService,
                              studentUid: 'student_cd23011',
                            ),
                          ),
                        ),
                      ),

                      // Module 2 — Story (Orange gradient)
                      _ModuleTile(
                        title: 'Dunia Cerita Interaktif',
                        subtitle: 'BM & English',
                        emoji: '📖',
                        gradient: KookaGradients.story,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StoryWorldScreen(),
                          ),
                        ),
                      ),

                      // Module 3 — Creative (Red gradient)
                      _ModuleTile(
                        title: 'Cabaran Kreatif',
                        subtitle: 'Lukis, Teka-teki & Perasaan',
                        emoji: '🎨',
                        gradient: KookaGradients.creative,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CreativeChallengesScreen(),
                          ),
                        ),
                      ),

                      // Module 4 — Dashboard (Dark slate gradient)
                      _ModuleTile(
                        title: 'Analitik Pencapaian',
                        subtitle: 'Prestasi & Laporan PDF',
                        emoji: '📊',
                        gradient: KookaGradients.dashboard,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AnalyticsDashboardScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Today's activity section
                  _TodayActivity(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Dashboard Header (Scene 3/8 — teal gradient) ────────────────────────────
class _DashboardHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Account for status bar height
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topPadding + 20, 20, 28),
      decoration: const BoxDecoration(
        gradient: KookaGradients.header,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat pagi!',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.8),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ahmad Suhaib ⭐',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: KookaColors.white,
                  ),
                ),
                const SizedBox(height: 6),
                // Level badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.3), width: 1),
                  ),
                  child: Text(
                    'Lv.3 Penjelajah',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: KookaColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Music toggle button
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Consumer<AudioService>(
              builder: (_, audio, __) => GestureDetector(
                onTap: () => audio.toggleMute(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.3), width: 1.5),
                  ),
                  child: Icon(
                    audio.isMuted ? Icons.music_off : Icons.music_note,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
          // KOOKA logo
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: Colors.white.withOpacity(0.4), width: 2),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8)],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/kooka_logo.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Streak bar ───────────────────────────────────────────────────────────────
class _StreakBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: KookaColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Streak 5 hari! Teruskan semangat!',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: KookaColors.charcoal,
              ),
            ),
          ),
          // 5 flame icons
          Row(
            children: List.generate(
              5,
              (_) => const Padding(
                padding: EdgeInsets.only(left: 2),
                child: Text('🔥', style: TextStyle(fontSize: 18)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Module Tile (2×2 grid, ikut storyboard) ─────────────────────────────────
class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.gradient,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String subtitle;
  final String emoji;
  final LinearGradient gradient;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: Colors.white.withOpacity(0.15),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Stack(
                children: [
                  // Badge (e.g. "BARU")
                  if (badge != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          badge!,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: KookaColors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),

                  // Content
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(emoji,
                          style: const TextStyle(fontSize: 42)),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: KookaColors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Today's Activity section ─────────────────────────────────────────────────
class _TodayActivity extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'AKTIVITI HARI INI',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: KookaColors.gray,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: KookaColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _ActivityRow(
                emoji: '📝',
                iconBg: KookaColors.tealLight,
                title: 'Kuiz: Literasi — Skor 8/10',
                subtitle: 'Hari ini · +120 mata',
                trailing: '✓',
                trailingColor: KookaColors.teal,
                isLast: false,
              ),
              _ActivityRow(
                emoji: '📖',
                iconBg: KookaColors.orangeLight,
                title: 'Cerita: Hutan Nombor',
                subtitle: 'Hari ini',
                trailing: '›',
                trailingColor: KookaColors.orange,
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.emoji,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.trailingColor,
    required this.isLast,
  });

  final String emoji;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String trailing;
  final Color trailingColor;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: Color(0xFFF1EFE8), width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
                child: Text(emoji,
                    style: const TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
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
          Text(
            trailing,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: trailingColor,
            ),
          ),
        ],
      ),
    );
  }
}