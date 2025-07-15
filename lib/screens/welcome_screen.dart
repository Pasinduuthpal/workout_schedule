import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
// import '../providers/settings_provider.dart';
// import 'package:provider/provider.dart';
import '../screens/profile_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppTheme.gradientLight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        _buildLogo()
                            .animate()
                            .fadeIn(duration: 800.ms, curve: Curves.easeOut)
                            .scale(
                              begin: const Offset(0.8, 0.8),
                              end: const Offset(1, 1),
                              duration: 800.ms,
                              curve: Curves.easeOut,
                            ),
                        const SizedBox(height: 40),
                        _buildTitle()
                            .animate()
                            .fadeIn(
                              duration: 800.ms,
                              curve: Curves.easeOut,
                              delay: 400.ms,
                            )
                            .slideY(
                              begin: 0.2,
                              end: 0,
                              duration: 800.ms,
                              curve: Curves.easeOut,
                              delay: 400.ms,
                            ),
                        const SizedBox(height: 12),
                        _buildSubtitle()
                            .animate()
                            .fadeIn(
                              duration: 800.ms,
                              curve: Curves.easeOut,
                              delay: 600.ms,
                            )
                            .slideY(
                              begin: 0.2,
                              end: 0,
                              duration: 800.ms,
                              curve: Curves.easeOut,
                              delay: 600.ms,
                            ),
                        const SizedBox(height: 60),
                        _buildFeatureCards()
                            .animate()
                            .fadeIn(
                              duration: 800.ms,
                              curve: Curves.easeOut,
                              delay: 800.ms,
                            )
                            .slideY(
                              begin: 0.2,
                              end: 0,
                              duration: 800.ms,
                              curve: Curves.easeOut,
                              delay: 800.ms,
                            ),
                      ],
                    ),
                  ),
                ),
              ),
              _buildGetStartedButton(context)
                  .animate()
                  .fadeIn(
                    duration: 800.ms,
                    curve: Curves.easeOut,
                    delay: 1200.ms,
                  )
                  .slideY(
                    begin: 0.2,
                    end: 0,
                    duration: 800.ms,
                    curve: Curves.easeOut,
                    delay: 1200.ms,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.2 * 255).toInt()),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.fitness_center,
          size: 80,
          color: AppTheme.gradientLight[0],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'Workout Schedule',
      style: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildSubtitle() {
    return const Text(
      'Your personalized \nworkout plans',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 18, color: Colors.white, height: 1.5),
    );
  }

  Widget _buildFeatureCards() {
    return Column(
      children: [
        _buildFeatureCard(
          icon: Icons.calendar_today,
          title: 'Personalized Plans',
          description:
              'Custom workout schedules based on your goals, level, and available time',
        ),
        const SizedBox(height: 16),
        _buildFeatureCard(
          icon: Icons.track_changes,
          title: 'Progress Tracking',
          description:
              'Track your weight, measurements and see your progress over time',
        ),
        const SizedBox(height: 16),
        _buildFeatureCard(
          icon: Icons.sports_gymnastics,
          title: 'Adaptive Workouts',
          description: 'Exercises tailored to your equipment and fitness level',
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((0.15 * 255).toInt()),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withAlpha((0.2 * 255).toInt()),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.gradientLight[0], size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withAlpha((0.8 * 255).toInt()),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGetStartedButton(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      child: ElevatedButton(
        onPressed: () {
          // Use direct navigation to bypass router redirects
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => const ProfileScreen(isEditing: false),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.gradientLight[0],
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 10,
          shadowColor: Colors.black.withAlpha((0.3 * 255).toInt()),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Get Started',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded),
          ],
        ),
      ),
    );
  }
}
