import 'package:drop1/core/app_color.dart';
import 'package:drop1/services/auth_service.dart';
import 'package:drop1/services/prefs_service.dart';
import 'package:drop1/widgets/custom_button.dart';
import 'package:flutter/material.dart';
 
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  Future<void> _getStarted(BuildContext context) async {
    final prefs = PrefsService();
    final loggedIn = await prefs.isLoggedIn();
    final seenOnboarding = await prefs.hasSeenOnboarding();
 
    final firebaseUser = AuthService().getCurrentUser();

    if (!context.mounted) return;

    if (loggedIn && firebaseUser != null) {
      Navigator.pushReplacementNamed(context, '/home');
    } else if (!seenOnboarding) {
      Navigator.pushReplacementNamed(context, '/onboarding');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Widget _dot(bool active) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : const Color(0xFFF1C9C9),
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE3E3),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Center(
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.water_drop,
                        color: Colors.white, size: 30),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'LifeDrop',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Every Drop Can Save a Life.',
                style: TextStyle(color: AppColors.textGrey),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [_dot(true), _dot(false), _dot(false)],
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Get Started',
                showArrow: true,
                onPressed: () => _getStarted(context),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
