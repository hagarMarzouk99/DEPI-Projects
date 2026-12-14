import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../features/blood_requests/models/blood_request_model.dart';
import '../features/blood_requests/presentation/create_blood_request_screen.dart';
import '../features/blood_requests/presentation/my_requests_screen.dart';
import '../features/blood_requests/presentation/request_details_screen.dart';
import '../features/blood_requests/services/request_provider.dart';
import '../features/donors/screens/find_donors_screen.dart';
import '../services/notification_service.dart';
import '../widgets/lifedrop_widgets.dart';
import 'auth/profile.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  void select(int i) => setState(() => index = i);
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: index == 0,
    onPopInvokedWithResult: (popped, _) {
      if (!popped && index != 0) select(0);
    },
    child: Scaffold(
      body: SafeArea(
        child: switch (index) {
          1 => const FindDonorsScreen(),
          2 => const MyRequestsScreen(),
          3 => const NotificationsScreen(),
          4 => const ProfileScreen(),
          _ => _Dashboard(select: select),
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: AppBottomNavigationBar(selectedIndex: index, onSelected: select),
      ),
    ),
  );
}

class _Dashboard extends StatefulWidget {
  const _Dashboard({required this.select});
  final ValueChanged<int> select;
  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> {
  late final uid = FirebaseAuth.instance.currentUser!.uid;
  late final profile = FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .snapshots();
  late final alerts = NotificationService().getNotifications(uid);
  late final requests = requestRepository.watchMyRequests();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
    children: [
      StreamBuilder(
        stream: profile,
        builder: (context, s) {
          final data = s.data?.data();
          final name = (data?['name'] as String? ?? '').trim();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StreamBuilder(
                stream: alerts,
                builder: (context, a) => HomeTopBar(
                  area: data?['area'] ?? '',
                  unread: data?['showBadge'] == false
                      ? 0
                      : a.data?.docs
                                .where(
                                  (d) => (d.data() as Map)['isRead'] == false,
                                )
                                .length ??
                            0,
                  onNotifications: () => widget.select(3),
                  onProfile: () => widget.select(4),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Every Drop Can Save a Life.',
                style: TextStyle(
                  color: red,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                name.isEmpty ? 'Welcome' : 'Hello, ${name.split(' ').first}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (s.hasError) const Text('Could not load your profile.'),
            ],
          );
        },
      ),
      const SizedBox(height: 18),
      HomeActionCard(
        icon: Icons.emergency_rounded,
        title: 'Emergency Blood Request',
        subtitle: 'Create a blood request',
        primary: true,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateBloodRequestScreen()),
        ),
      ),
      const SizedBox(height: 9),
      HomeActionCard(
        icon: Icons.person_search_rounded,
        title: 'Find Blood Donors',
        subtitle: 'Search by blood type, city or distance',
        onTap: () => widget.select(1),
      ),
      const SizedBox(height: 12),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          TextButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/donor'),
            icon: const Icon(Icons.volunteer_activism_outlined),
            label: const Text('Donor profile'),
          ),
          TextButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/messages'),
            icon: const Icon(Icons.chat_outlined),
            label: const Text('Messages'),
          ),
        ],
      ),
      SectionHeading(
        title: 'Recent Requests',
        action: 'View all',
        onTap: () => widget.select(2),
      ),
      RecentRequests(requests: requests),
    ],
  );
}

class RecentRequests extends StatelessWidget {
  const RecentRequests({super.key, required this.requests});
  final Stream<List<BloodRequestModel>> requests;
  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: requests,
    builder: (context, s) {
      if (s.hasError) {
        return const Text(
          'Could not load your requests. Check your connection or account permissions.',
        );
      }
      if (!s.hasData) return const LinearProgressIndicator();
      if (s.data!.isEmpty) return const Text('No requests yet.');
      return Column(
        children: [
          for (final r in s.data!.take(3))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: RequestSummaryCard(
                hospital: r.hospital,
                bloodType: r.bloodType,
                details: '${r.units} units · ${r.urgency}',
                distance:
                    'Needed ${MaterialLocalizations.of(context).formatShortDate(r.neededAt)}',
                status: r.status,
                action: 'Details',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RequestDetailsScreen(requestId: r.id),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
