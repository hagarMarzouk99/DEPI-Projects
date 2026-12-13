import 'package:drop1/features/chat/screens/messages_screen.dart';
import 'package:drop1/features/donors/screens/donor_profile_setup_screen.dart';
import 'package:drop1/features/donors/screens/find_donors_screen.dart';
import 'package:drop1/services/auth_service.dart';
import 'package:drop1/services/notification_service.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _addTestNotifications(BuildContext context) async {
    final user = AuthService().getCurrentUser();
    if (user == null) return;
    final s = NotificationService();
    await s.addNotification(
      userId: user.uid,
      type: 'request',
      title: 'O- Blood Needed Nearby',
      body: 'Mercy General Hospital (1.1 km away) requested 2 units of O- blood.',
    );
    await s.addNotification(
      userId: user.uid,
      type: 'response',
      title: 'Elena Rostova responded',
      body: 'Elena confirmed availability and is on her way to Mercy General.',
    );
    await s.addNotification(
      userId: user.uid,
      type: 'drive',
      title: 'Midtown Blood Drive Today',
      body: 'Walk-ins welcome until 6:00 PM at Midtown Community Center.',
    );
    await s.addNotification(
      userId: user.uid,
      type: 'eligible',
      title: 'You are eligible to donate',
      body: 'It has been 90 days since your last donation. Thank you for helping!',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/profile'),
              child: const Text('Open Profile '),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/notifications'),
              child: const Text('Open Notifications '),
            ),
            ElevatedButton(
              onPressed: () => _addTestNotifications(context),
              child: const Text('Add test notifications (temporary)'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FindDonorsScreen()),
              ),
              child: const Text('Find Donors'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DonorProfileSetupScreen(),
                ),
              ),
              child: const Text('Donor Profile Setup'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MessagesScreen()),
              ),
              child: const Text('Messages'),
            ),
          ],
        ),
      ),
    );
  }
}