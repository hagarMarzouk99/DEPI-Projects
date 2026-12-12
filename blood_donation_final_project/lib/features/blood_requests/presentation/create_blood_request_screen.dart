import 'package:flutter/material.dart';

import 'delete_request_dialog.dart';

class CreateBloodRequestScreen extends StatefulWidget {
  final bool isEdit;

  const CreateBloodRequestScreen({super.key, this.isEdit = false});

  @override
  State<CreateBloodRequestScreen> createState() =>
      _CreateBloodRequestScreenState();
}

class _CreateBloodRequestScreenState extends State<CreateBloodRequestScreen> {
  static const red = Color(0xFFD6283C);
  static const lightRed = Color(0xFFFDECEE);
  static const borderColor = Color(0xFFEDE3E1);

  final bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final urgencies = ['Routine', 'Urgent', 'Critical'];

  String selectedBlood = 'O-';
  String selectedUrgency = 'Urgent';
  int units = 2;

  String? v(String s) => widget.isEdit ? s : null;

  void save() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request updated')),
    );
    Navigator.pop(context);
  }

  Future<void> deleteRequest() async {
    final confirmed = await confirmDeleteRequest(context);
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    messenger.showSnackBar(
      const SnackBar(content: Text('Request deleted')),
    );
  }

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isEdit ? 'Edit Blood Request' : 'Create Blood Request',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            Text(
              widget.isEdit
                  ? 'Update your request details'
                  : 'Alert nearby compatible donors',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            card(
              title: 'Patient & Hospital',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label('Patient Name'),
                  field('Enter patient name', initial: v('Karim Hassan')),
                  const SizedBox(height: 14),
                  label('Hospital / Medical Center'),
                  field('Enter hospital name', initial: v('Mercy General Hospital')),
                ],
              ),
            ),
            const SizedBox(height: 14),
            card(
              title: 'Blood Type Needed',
              trailing: const Text(
                'Required',
                style: TextStyle(color: red, fontSize: 12),
              ),
              child: Column(
                children: [
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.1,
                    children: bloodTypes.map((type) {
                      final isSelected = type == selectedBlood;
                      return InkWell(
                        onTap: () => setState(() => selectedBlood = type),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? red : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? red : borderColor,
                            ),
                          ),
                          child: Text(
                            type,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Units Required',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              'Whole blood or red cells',
                              style: TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      circleButton(Icons.remove, () {
                        if (units > 1) setState(() => units--);
                      }),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          '$units',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      circleButton(Icons.add, () {
                        setState(() => units++);
                      }),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            card(
              title: 'Timing & Contact',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label('Urgency Level'),
                  Row(
                    children: urgencies.map((u) {
                      final isSelected = u == selectedUrgency;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(() => selectedUrgency = u),
                            child: Container(
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected ? lightRed : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected ? red : borderColor,
                                ),
                              ),
                              child: Text(
                                u,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? red : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            label('Needed Date'),
                            field('MM / DD / YYYY', initial: v('11 / 24 / 2026')),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            label('By Time'),
                            field('04:00 PM', initial: v('04:00 PM')),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  label('Contact Phone'),
                  field('+20 100 000 0000', initial: v('+1 (212) 555-0194')),
                  const SizedBox(height: 14),
                  label('Additional Notes'),
                  field(
                    'Any extra details for donors...',
                    maxLines: 4,
                    initial: v(
                      'Surgical Wing B, 3rd floor reception. Please bring photo ID.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: widget.isEdit ? save : () {},
                icon: Icon(
                  widget.isEdit ? Icons.check : Icons.send_outlined,
                  size: 18,
                ),
                label: Text(
                  widget.isEdit ? 'Save Changes' : 'Submit Blood Request',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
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
            if (widget.isEdit) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: deleteRequest,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text(
                    'Delete Request',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: red,
                    side: const BorderSide(color: red),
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

  Widget card({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
    );
  }

  Widget field(String hint, {int maxLines = 1, String? initial}) {
    return TextFormField(
      initialValue: initial,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: red),
        ),
      ),
    );
  }

  Widget circleButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}