import 'features/chat/screens/messages_screen.dart';
import 'features/donors/screens/donor_profile_setup_screen.dart';

import 'package:drop1/core/app_color.dart';
import 'package:drop1/firebase_options.dart';
import 'package:drop1/screens/auth/edit_profile.dart';
import 'package:drop1/screens/auth/profile.dart';
import 'package:drop1/screens/home_screen.dart';
import 'package:drop1/screens/notifications_screen.dart';
import 'package:drop1/screens/onboarding.dart';
import 'package:drop1/screens/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:drop1/screens/auth/login_screen.dart';
import 'package:drop1/screens/auth/signup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LifeDrop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
      ),
      initialRoute: '/splash',
      routes: {
        '/messages': (_) => const MessagesScreen(),
        '/donor': (_) => const DonorProfileSetupScreen(),
        '/splash': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/edit-profile': (context) => const EditProfileScreen(),
        '/notifications': (context) => const NotificationsScreen(),
      },
    );
  }
}
