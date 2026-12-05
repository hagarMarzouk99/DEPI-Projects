import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_store.dart';

Future<void> openMapAttribution(BuildContext context) async {
  try {
    if (await launchUrl(Uri.https('www.openstreetmap.org', '/copyright'), mode: LaunchMode.externalApplication)) return;
  } catch (_) {}
  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open OpenStreetMap attribution.')));
}

Future<void> openMap(BuildContext context, {double latitude = 40.758, double longitude = -73.991}) async {
  final url = Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': '$latitude,$longitude'});
  try {
    if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    if (!context.mounted) return;
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open Maps. Check that a browser or Maps app is installed.')));
  }
}

Future<void> showDonorDetails(BuildContext context, Donor donor) => showModalBottomSheet<void>(
  context: context, isScrollControlled: true, showDragHandle: true,
  builder: (sheetContext) => SafeArea(child: SingleChildScrollView(
    padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(donor.name, style: Theme.of(sheetContext).textTheme.titleLarge),
      const SizedBox(height: 8),
      Text('${donor.bloodType} · ${donor.area} · ${donor.distanceKm} km'),
      Text(donor.available ? 'Available Now' : 'Currently unavailable'),
      const SizedBox(height: 12),
      const Text('Sample donor and approximate sample location. Availability is not verified. Messages can be saved as local drafts; delivery is not connected.'),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        FilledButton.icon(onPressed: () {
          Navigator.pop(sheetContext);
          openMessageComposer(context, donor.id);
        }, icon: const Icon(Icons.edit_outlined), label: const Text('Draft message')),
        OutlinedButton.icon(onPressed: () => openMap(sheetContext, latitude: donor.latitude, longitude: donor.longitude),
          icon: const Icon(Icons.map_outlined), label: const Text('Open sample location')),
      ]),
    ]))),
);

Future<void> openMessageComposer(BuildContext context, String donorId, {MessageDraft? draft}) {
  final store = AppScope.of(context);
  return showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true,
    builder: (_) => AppScope(store: store, child: _MessageEditor(donorId: donorId, draft: draft)));
}

class _MessageEditor extends StatefulWidget {
  const _MessageEditor({required this.donorId, this.draft});
  final String donorId;
  final MessageDraft? draft;
  @override
  State<_MessageEditor> createState() => _MessageEditorState();
}

class _MessageEditorState extends State<_MessageEditor> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  String? _draftId;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.draft?.text ?? '');
    _draftId = widget.draft?.id;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final donor = sampleDonors.firstWhere((donor) => donor.id == widget.donorId);
    return SafeArea(child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Form(key: _formKey, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Message to ${donor.name}', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        TextFormField(controller: _controller, enabled: !_saving, minLines: 3, maxLines: 6, maxLength: 2000,
          decoration: const InputDecoration(labelText: 'Message', border: OutlineInputBorder()),
          validator: (value) => value == null || value.trim().isEmpty ? 'Enter a message' : null),
        const SizedBox(height: 12),
        FilledButton(onPressed: _saving ? null : () async {
          if (!_formKey.currentState!.validate()) return;
          final store = AppScope.of(context);
          setState(() => _saving = true);
          _draftId = store.saveDraft(widget.donorId, _controller.text, id: _draftId);
          await store.flush();
          if (!context.mounted) return;
          if (store.storageError != null) {
            setState(() => _saving = false);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(store.storageError!)));
            return;
          }
          Navigator.pop(context);
        }, child: Text(_saving ? 'Saving…' : 'Save message draft')),
        const SizedBox(height: 8),
        const Text('Stored on this device only. This message will not be sent.'),
      ])),
    ));
  }
}
