import 'package:flutter/material.dart';

import '../models/blood_request_model.dart';
import '../services/request_provider.dart';
import 'create_blood_request_screen.dart';
import 'delete_request_dialog.dart';
import 'request_format.dart';

class RequestDetailsScreen extends StatelessWidget {
  final String requestId;

  const RequestDetailsScreen({super.key, required this.requestId});

  static const red = Color(0xFFD6283C);
  static const lightRed = Color(0xFFFDECEE);
  static const borderColor = Color(0xFFEDE3E1);
  static const green = Color(0xFF1E8E5A);


  @override
  Widget build(BuildContext context) {
    return StreamBuilder<BloodRequestModel?>(
      stream: requestRepository.watchRequest(requestId),
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text('Could not load request\n${snap.error}')),
          );
        }
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: red)),
          );
        }
        final r = snap.data;
        if (r == null) {
          // Deleted (maybe from this screen) – nothing to show.
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This request no longer exists')),
          );
        }
        return _buildScreen(context, r);
      },
    );
  }

  Future<void> _setStatus(
    BuildContext context,
    BloodRequestModel r,
    String status,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await requestRepository.updateStatus(r.id, status);
      messenger.showSnackBar(SnackBar(content: Text('Marked as $status')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Widget _buildScreen(BuildContext context, BloodRequestModel r) {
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
                    builder: (_) => CreateBloodRequestScreen(request: r),
                  ),
                );
              } else if (value == 'completed') {
                _setStatus(context, r, 'Completed');
              } else if (value == 'cancelled') {
                _setStatus(context, r, 'Cancelled');
              } else if (value == 'active') {
                _setStatus(context, r, 'Active');
              } else if (value == 'delete') {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final confirmed = await confirmDeleteRequest(context);
                if (confirmed) {
                  try {
                    await requestRepository.deleteRequest(r.id);
                    navigator.pop();
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Request deleted')),
                    );
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(content: Text('Failed to delete: $e')),
                    );
                  }
                }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 10),
                    Text('Edit request'),
                  ],
                ),
              ),
              if (r.status == 'Active') ...const [
                PopupMenuItem(
                  value: 'completed',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 18, color: green),
                      SizedBox(width: 10),
                      Text('Mark as completed'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'cancelled',
                  child: Row(
                    children: [
                      Icon(Icons.cancel_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Cancel request'),
                    ],
                  ),
                ),
              ] else
                const PopupMenuItem(
                  value: 'active',
                  child: Row(
                    children: [
                      Icon(Icons.refresh, size: 18),
                      SizedBox(width: 10),
                      Text('Reopen request'),
                    ],
                  ),
                ),
              const PopupMenuItem(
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
            requestInfoCard(r),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Donor Responses',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  r.responsesCount == 0
                      ? 'No responses yet'
                      : '${r.responsesCount} ${r.responsesCount == 1 ? 'donor' : 'donors'} responded',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: r.responsesCount == 0 ? Colors.grey : green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // TODO: list donor responses once a `responses` sub-collection exists.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: const Text(
                'Donor details will appear here once donors respond.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ),
            if (r.status == 'Active') ...[
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => _setStatus(context, r, 'Completed'),
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text(
                    'Mark as Completed',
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
          ],
        ),
      ),
    );
  }

  Widget requestInfoCard(BloodRequestModel r) {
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
                    Text(
                      r.hospital,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Patient: ${r.patientName} · ${r.units} ${r.units == 1 ? 'unit' : 'units'}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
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
                child: Text(
                  r.urgency,
                  style: const TextStyle(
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
          Row(
            children: [
              Expanded(
                child: InfoItem(label: 'Needed By', value: formatNeeded(r.neededAt)),
              ),
              Expanded(child: InfoItem(label: 'Contact Phone', value: r.phone)),
            ],
          ),
          if (r.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              r.notes,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ],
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