import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drop1/core/services/location_service.dart';
import 'package:drop1/services/auth_service.dart';

import '../services/firestore_donor_repository.dart';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/donor_profile_model.dart';
import '../services/donor_repository.dart';

class DonorProfileSetupScreen extends StatefulWidget {
  final DonorRepository? donorRepository;
  const DonorProfileSetupScreen({super.key, this.donorRepository});

  @override
  State<DonorProfileSetupScreen> createState() =>
      _DonorProfileSetupScreenState();
}

class _DonorProfileSetupScreenState extends State<DonorProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  late final DonorRepository _donorRepo =
      widget.donorRepository ?? FirestoreDonorRepository.instance;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  static const _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const _governorates = [
    'Cairo',
    'Giza',
    'Alexandria',
    'Sharqia',
    'Dakahlia',
    'Gharbia',
    'Qalyubia',
    'Menoufia',
    'Beheira',
    'Fayoum',
    'Minya',
    'Assiut',
    'Sohag',
    'Qena',
    'Luxor',
    'Aswan',
  ];

  String? _bloodType;
  bool _bloodTypeError = false;
  String _governorate = 'Cairo';
  bool _locationPermission = false;
  bool _loading = true, _failed = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final uid = AuthService().getCurrentUser()!.uid;
      final docs = await Future.wait([
        for (final col in ['users', 'donors'])
          FirebaseFirestore.instance.collection(col).doc(uid).get(),
      ]);
      if (!mounted) return;
      final data = {...?docs.first.data(), ...?docs.last.data()};
      _nameCtrl.text = data['name'] ?? '';
      _phoneCtrl.text = data['phone'] ?? '';
      _cityCtrl.text = data['city'] ?? data['area'] ?? '';
      if (_bloodTypes.contains(data['bloodType'])) {
        _bloodType = data['bloodType'];
      }
      if (_governorates.contains(data['governorate'])) {
        _governorate = data['governorate'];
      }
      _available = data['isAvailable'] ?? true;
      _locationPermission = data['locationPermission'] == true;
      _emergencyAlerts = data['emergencyAlerts'] == true;
      _driveReminders = data['driveReminders'] == true;
      _failed = false;
    } catch (_) {
      _failed = true;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _available = true;
  bool _emergencyAlerts = true;
  bool _driveReminders = true;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final formOk = _formKey.currentState!.validate();
    setState(() => _bloodTypeError = _bloodType == null);
    if (!formOk || _bloodType == null) return;

    setState(() => _saving = true);

    try {
      final loc = _locationPermission
          ? await LocationService().getCurrentLocation()
          : null;
      if (_locationPermission && loc == null) {
        throw Exception('Enable GPS or turn off location sharing.');
      }

      final profile = DonorProfileModel(
        fullName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        bloodType: _bloodType!,
        governorate: _governorate,
        city: _cityCtrl.text.trim(),
        locationPermission: _locationPermission,
        availableToDonate: _available,
        emergencyAlerts: _emergencyAlerts,
        driveReminders: _driveReminders,
      );

      final user = AuthService().getCurrentUser();
      if (user == null) throw Exception('Please log in first');
      final uid = user.uid;

      await _donorRepo.addDonor(
        profile.toDonor(
          id: uid,
          userId: uid,
          latitude: double.parse((loc?.latitude ?? 0).toStringAsFixed(2)),
          longitude: double.parse((loc?.longitude ?? 0).toStringAsFixed(2)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save: $e')));
      return;
    }

    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Donor profile saved')));
    Navigator.of(context).maybePop();
  }

  // ---------- Helpers ----------

  Widget _card({
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: textTheme.titleLarge),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _labeled(String label, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        field,
      ],
    );
  }

  Widget _switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required Color activeColor,
    required ValueChanged<bool> onChanged,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: textTheme.titleMedium),
      subtitle: Text(
        subtitle,
        style: textTheme.bodyMedium?.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
      ),
      value: value,
      thumbColor: const WidgetStatePropertyAll(AppColors.surface),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? activeColor
            : AppColors.outlineVariant,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      onChanged: onChanged,
    );
  }

  Widget _checkTile({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => onChanged(!value),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      trailing: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: value ? AppColors.primary : AppColors.surface,
          border: Border.all(
            color: value ? AppColors.primary : AppColors.outline,
            width: 1.5,
          ),
        ),
        child: value
            ? const Icon(Icons.check, size: 14, color: AppColors.onPrimary)
            : null,
      ),
    );
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_failed) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: TextButton(
            onPressed: _load,
            child: const Text('Could not load profile. Retry'),
          ),
        ),
      );
    }
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Donor Profile Setup', style: textTheme.headlineMedium),
            Text(
              'Help nearby patients reach you',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ===== Personal Details =====
              _card(
                title: 'Personal Details',
                child: Column(
                  children: [
                    _labeled(
                      'Full Name',
                      TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _labeled(
                      'Phone Number',
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          final s = v?.trim() ?? '';
                          if (s.length < 10) {
                            return 'Enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // ===== Blood Type =====
              _card(
                title: 'Blood Type',
                trailing: Text(
                  'Required',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.count(
                      crossAxisCount: 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.5,
                      children: _bloodTypes.map((t) {
                        final selected = _bloodType == t;
                        return InkWell(
                          onTap: () => setState(() {
                            _bloodType = t;
                            _bloodTypeError = false;
                          }),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.surface,
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.outlineVariant,
                              ),
                            ),
                            child: Text(
                              t,
                              style: textTheme.titleMedium?.copyWith(
                                color: selected
                                    ? AppColors.onPrimary
                                    : AppColors.darkText,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (_bloodTypeError)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Please select a blood type',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // ===== Location =====
              _card(
                title: 'Location',
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _labeled(
                        'Governorate',
                        DropdownButtonFormField<String>(
                          initialValue: _governorate,
                          isExpanded: true,
                          items: _governorates
                              .map(
                                (g) =>
                                    DropdownMenuItem(value: g, child: Text(g)),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _governorate = v!),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _labeled(
                        'City / Area',
                        TextFormField(
                          controller: _cityCtrl,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ===== Availability & Alerts =====
              _card(
                title: 'Availability & Alerts',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _switchTile(
                      title: 'Location Permission',
                      subtitle: 'Share your approximate location with signed-in users',
                      value: _locationPermission,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setState(() => _locationPermission = v),
                    ),
                    const Divider(),
                    _switchTile(
                      title: 'Available to Donate',
                      subtitle: 'Appear in nearby donor searches',
                      value: _available,
                      activeColor: AppColors.success,
                      onChanged: (v) => setState(() => _available = v),
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 4),
                      child: Text(
                        'Notification Preferences',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    _checkTile(
                      title: 'Emergency blood requests nearby',
                      value: _emergencyAlerts,
                      onChanged: (v) =>
                          setState(() => _emergencyAlerts = v ?? false),
                    ),
                    _checkTile(
                      title: 'Community blood drive reminders',
                      value: _driveReminders,
                      onChanged: (v) =>
                          setState(() => _driveReminders = v ?? false),
                    ),
                  ],
                ),
              ),

              // ===== Save =====
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : const Text('Save Donor Profile'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
