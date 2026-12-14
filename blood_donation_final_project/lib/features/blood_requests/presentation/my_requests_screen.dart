import 'package:flutter/material.dart';

import 'create_blood_request_screen.dart';
import 'request_details_screen.dart';

class RequestItem {
  final String bloodType;
  final String hospital;
  final String urgency;
  final int units;
  final String time;
  final int responses;
  final String status;

  const RequestItem({
    required this.bloodType,
    required this.hospital,
    required this.urgency,
    required this.units,
    required this.time,
    required this.responses,
    required this.status,
  });
}

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  static const red = Color(0xFFD6283C);
  static const lightRed = Color(0xFFFDECEE);
  static const borderColor = Color(0xFFEDE3E1);
  static const green = Color(0xFF1E8E5A);

  final tabs = ['Active', 'Completed', 'Cancelled'];
  String selectedTab = 'Active';

  final requests = const [
    RequestItem(
      bloodType: 'O-',
      hospital: 'Mercy General',
      urgency: 'Urgent',
      units: 2,
      time: 'Today, 4:00 PM',
      responses: 2,
      status: 'Active',
    ),
    RequestItem(
      bloodType: 'B+',
      hospital: 'St. Jude Medical',
      urgency: 'Routine',
      units: 1,
      time: 'Tomorrow, 9:00 AM',
      responses: 1,
      status: 'Active',
    ),
    RequestItem(
      bloodType: 'A+',
      hospital: 'City Hospital',
      urgency: 'Critical',
      units: 3,
      time: 'Dec 5, 10:00 AM',
      responses: 4,
      status: 'Completed',
    ),
    RequestItem(
      bloodType: 'AB-',
      hospital: 'Green Valley Clinic',
      urgency: 'Routine',
      units: 1,
      time: 'Nov 28, 2:00 PM',
      responses: 2,
      status: 'Completed',
    ),
    RequestItem(
      bloodType: 'O+',
      hospital: 'Nile Medical Center',
      urgency: 'Urgent',
      units: 2,
      time: 'Nov 20, 6:00 PM',
      responses: 0,
      status: 'Cancelled',
    ),
  ];

  int countOf(String status) =>
      requests.where((r) => r.status == status).length;

  @override
  Widget build(BuildContext context) {
    final shown = requests.where((r) => r.status == selectedTab).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Requests',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreateBloodRequestScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('New Request'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: red,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1ECEB),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: tabs.map((tab) {
                    final isSelected = tab == selectedTab;
                    return Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => setState(() => selectedTab = tab),
                        child: Container(
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? red : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$tab (${countOf(tab)})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: shown.isEmpty
                    ? const Center(
                  child: Text(
                    'No requests here yet',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
                    : ListView.separated(
                  itemCount: shown.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      requestCard(shown[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget requestCard(RequestItem r) {
    final isRed = r.urgency != 'Routine';
    final responsesText = r.responses == 0
        ? 'No donor responses'
        : '${r.responses} donor ${r.responses == 1 ? 'response' : 'responses'}';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  r.bloodType,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          r.hospital,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isRed ? lightRed : const Color(0xFFF1ECEB),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            r.urgency,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isRed ? red : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${r.units} ${r.units == 1 ? 'unit' : 'units'} · ${r.time}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: borderColor),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                responsesText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: r.responses == 0 ? Colors.grey : green,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RequestDetailsScreen(),
                    ),
                  );
                },
                child: const Row(
                  children: [
                    Text(
                      'View details',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: red,
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 16, color: red),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}