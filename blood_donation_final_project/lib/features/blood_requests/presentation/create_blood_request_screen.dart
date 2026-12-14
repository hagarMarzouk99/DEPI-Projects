import 'package:flutter/material.dart';

import '../models/blood_request_model.dart';
import '../services/request_provider.dart';
import 'delete_request_dialog.dart';
import 'request_format.dart';

class CreateBloodRequestScreen extends StatefulWidget {
  /// Pass an existing request to edit it; leave null to create a new one.
  final BloodRequestModel? request;

  const CreateBloodRequestScreen({super.key, this.request});

  bool get isEdit => request != null;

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

  final _formKey = GlobalKey<FormState>();
  final _patient = TextEditingController();
  final _hospital = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();

  String? selectedBlood;
  String selectedUrgency = 'Routine';
  int units = 1;
  DateTime? _date;
  TimeOfDay? _time;
  bool _saving = false;
  bool _bloodError = false;

  @override
  void initState() {
    super.initState();
    final r = widget.request;
    if (r != null) {
      _patient.text = r.patientName;
      _hospital.text = r.hospital;
      _phone.text = r.phone;
      _notes.text = r.notes;
      selectedBlood = r.bloodType;
      selectedUrgency = r.urgency;
      units = r.units;
      _date = r.neededAt;
      _time = TimeOfDay.fromDateTime(r.neededAt);
    }
  }

  @override
  void dispose() {
    _patient.dispose();
    _hospital.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> save() async {
    setState(() => _bloodError = selectedBlood == null);
    final valid = _formKey.currentState!.validate();
    if (!valid || selectedBlood == null || _date == null || _time == null) {
      return;
    }

    final neededAt = DateTime(
      _date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute,
    );
    final model = BloodRequestModel(
      patientName: _patient.text.trim(),
      hospital: _hospital.text.trim(),
      bloodType: selectedBlood!,
      units: units,
      urgency: selectedUrgency,
      neededAt: neededAt,
      phone: _phone.text.trim(),
      notes: _notes.text.trim(),
    );

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      if (widget.isEdit) {
        await requestRepository.updateRequest(widget.request!.id, model);
      } else {
        await requestRepository.createRequest(model);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(widget.isEdit ? 'Request updated' : 'Request created'),
        ),
      );
      navigator.pop();
    } catch (e) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    }
  }

  Future<void> deleteRequest() async {
    final confirmed = await confirmDeleteRequest(context);
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await requestRepository.deleteRequest(widget.request!.id);
      navigator.popUntil((route) => route.isFirst);
      messenger.showSnackBar(
        const SnackBar(content: Text('Request deleted')),
      );
    } catch (e) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
    }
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
        child: Form(
          key: _formKey,
          child: Column(
          children: [
            card(
              title: 'Patient & Hospital',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label('Patient Name'),
                  field('Enter patient name', controller: _patient, required: true),
                  const SizedBox(height: 14),
                  label('Hospital / Medical Center'),
                  field('Enter hospital name', controller: _hospital, required: true),
                ],
              ),
            ),
            const SizedBox(height: 14),
            card(
              title: 'Blood Type Needed',
              trailing: Text(
                _bloodError ? 'Please select a blood type' : 'Required',
                style: const TextStyle(color: red, fontSize: 12),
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
                        onTap: () => setState(() {
                          selectedBlood = type;
                          _bloodError = false;
                        }),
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
                            pickerField(
                              'MM / DD / YYYY',
                              _date == null ? null : formatDate(_date!),
                              _pickDate,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            label('By Time'),
                            pickerField(
                              '04:00 PM',
                              _time == null
                                  ? null
                                  : formatTime(DateTime(0, 1, 1, _time!.hour, _time!.minute)),
                              _pickTime,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  label('Contact Phone'),
                  field(
                    '+20 100 000 0000',
                    controller: _phone,
                    required: true,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  label('Additional Notes'),
                  field(
                    'Any extra details for donors...',
                    maxLines: 4,
                    controller: _notes,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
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
                  onPressed: _saving ? null : deleteRequest,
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
      ),
    );
  }

  Widget pickerField(String hint, String? value, VoidCallback onTap) {
    return FormField<String>(
      initialValue: value,
      validator: (_) => value == null ? 'Required' : null,
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: state.hasError ? red : borderColor,
                ),
              ),
              child: Text(
                value ?? hint,
                style: TextStyle(
                  fontSize: value == null ? 13 : 16,
                  color: value == null ? Colors.grey : Colors.black,
                ),
              ),
            ),
          ),
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 12),
              child: Text(
                state.errorText!,
                style: const TextStyle(color: red, fontSize: 12),
              ),
            ),
        ],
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

  Widget field(
    String hint, {
    int maxLines = 1,
    TextEditingController? controller,
    bool required = false,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: required
          ? (val) => (val == null || val.trim().isEmpty) ? 'Required' : null
          : null,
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