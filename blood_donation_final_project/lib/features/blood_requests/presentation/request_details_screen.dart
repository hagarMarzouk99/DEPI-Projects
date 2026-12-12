import 'package:flutter/material.dart';

import '../../messages/presentation/chat_screen.dart';
import 'create_blood_request_screen.dart';
import 'delete_request_dialog.dart';

class Donor {
  final String name;
  final String bloodType;
  final String distance;
  final String status;
  final bool confirmed;
  final bool canCall;

  const Donor({
    required this.name,
    required this.bloodType,
    required this.distance,
    required this.status,
    required this.confirmed,
    required this.canCall,
  });
}

class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen({super.key});

  static const red = Color(0xFFD6283C);
  static const lightRed = Color(0xFFFDECEE);
  static const borderColor = Color(0xFFEDE3E1);
  static const green = Color(0xFF1E8E5A);
  static const lightGreen = Color(0xFFE6F5EE);

  final donors = const [
    Donor(
      name: 'Elena Rostova',
      bloodType: 'O-',
      distance: '0.8 km away',
      status: 'Confirmed · En route',
      confirmed: true,
      canCall: true,
    ),
    Donor(
      name: 'Marcus Chen',
      bloodType: 'O-',
      distance: '1.2 km away',
      status: 'Offered to donate at 3 PM',
      confirmed: false,
      canCall: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF9F8),
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Request Details',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {},
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) async {
              if (value == 'edit') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateBloodRequestScreen(isEdit: true),
                  ),
                );
              } else if (value == 'delete') {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final confirmed = await confirmDeleteRequest(context);
                if (confirmed) {
                  navigator.pop();
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Request deleted')),
                  );
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 10),
                    Text('Edit request'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: red),
                    SizedBox(width: 10),
                    Text('Delete request', style: TextStyle(color: red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            requestInfoCard(),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Donor Responses',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${donors.length} donors responded',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...donors.map(
                  (d) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: donorCard(context, d),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.volunteer_activism_outlined, size: 18),
                label: const Text(
                  'Respond to Request',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: red,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget requestInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                child: const Text(
                  'O-',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mercy General',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Patient: Karim Hassan · 2 units',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: lightRed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Urgent',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: red,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: borderColor),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(child: InfoItem(label: 'Needed By', value: 'Today, 4:00 PM')),
              Expanded(child: InfoItem(label: 'Contact Phone', value: '(212) 555-0194')),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Surgical Wing B, 3rd floor reception. Please bring photo ID.',
            style: TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget donorCard(BuildContext context, Donor d) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFFF1ECEB),
            child: Icon(Icons.person, color: Colors.grey.shade500),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      d.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified, size: 14, color: green),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${d.bloodType} · ${d.distance}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: d.confirmed ? lightGreen : const Color(0xFFF1ECEB),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    d.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: d.confirmed ? green : Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              if (!d.canCall) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ChatScreen(name: d.name)),
                );
              }
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: lightRed,
                shape: BoxShape.circle,
              ),
              child: Icon(
                d.canCall ? Icons.phone_outlined : Icons.chat_bubble_outline,
                size: 18,
                color: red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const InfoItem({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}