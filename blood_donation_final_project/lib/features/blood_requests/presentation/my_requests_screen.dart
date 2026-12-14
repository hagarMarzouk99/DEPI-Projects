import 'package:flutter/material.dart';

import '../models/blood_request_model.dart';
import '../services/request_provider.dart';
import 'create_blood_request_screen.dart';
import 'request_details_screen.dart';
import 'request_format.dart';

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

  late final Stream<List<BloodRequestModel>> _stream =
      requestRepository.watchMyRequests();

  int countOf(List<BloodRequestModel> all, String status) =>
      all.where((r) => r.status == status).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F8),
      body: SafeArea(
        child: StreamBuilder<List<BloodRequestModel>>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(
                child: Text(
                  'Could not load requests\n${snap.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              );
            }
            if (!snap.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: red),
              );
            }
            final all = snap.data!;
            final shown = all.where((r) => r.status == selectedTab).toList();
            return Padding(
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
                            '$tab (${countOf(all, tab)})',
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
            );
          },
        ),
      ),
    );
  }

  Widget requestCard(BloodRequestModel r) {
    final isRed = r.urgency != 'Routine';
    final responsesText = r.responsesCount == 0
        ? 'No donor responses'
        : '${r.responsesCount} donor ${r.responsesCount == 1 ? 'response' : 'responses'}';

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
                      '${r.units} ${r.units == 1 ? 'unit' : 'units'} · ${formatNeeded(r.neededAt)}',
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
                  color: r.responsesCount == 0 ? Colors.grey : green,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RequestDetailsScreen(requestId: r.id),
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