import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../theme/lifedrop_theme.dart';
import '../widgets/lifedrop_widgets.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});
  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  RequestStatus _status = RequestStatus.active;

  Future<void> _newRequest() async {
    final saved = await openRequestEditor(context);
    if (mounted && saved == true) setState(() => _status = RequestStatus.active);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final requests = store.requests.where((request) => request.status == _status).toList();
    return SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageTitleBar(title: 'My Requests', trailing: FilledButton.icon(onPressed: _newRequest,
          icon: const Icon(Icons.add, size: 15), label: const Text('New Request', style: TextStyle(fontSize: 10)),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10)))),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final status in RequestStatus.values) ChoiceChip(
            label: Text('${switch (status) {RequestStatus.active => 'Active', RequestStatus.completed => 'Completed', RequestStatus.cancelled => 'Cancelled'}} (${store.count(status)})', style: const TextStyle(fontSize: 10)),
            selected: _status == status, onSelected: (_) => setState(() => _status = status)),
        ]),
        const SizedBox(height: 12),
        const Text('Local records only. Requests are not published or sent to donors.', style: TextStyle(fontSize: 11)),
        const SizedBox(height: 12),
        if (requests.isEmpty) EmptyMessageCard(icon: Icons.inbox_outlined,
          text: switch (_status) {RequestStatus.active => 'No active request drafts.', RequestStatus.completed => 'Completed requests will appear here.', RequestStatus.cancelled => 'Cancelled requests will appear here.'}),
        for (final request in requests) Padding(padding: const EdgeInsets.only(bottom: 8),
          child: MyRequestCard(request: request)),
      ]));
  }
}

Future<bool?> openRequestEditor(BuildContext context) {
  final store = AppScope.of(context);
  return showModalBottomSheet<bool>(context: context, isScrollControlled: true, showDragHandle: true,
    builder: (_) => AppScope(store: store, child: const _RequestEditor()));
}

class _RequestEditor extends StatefulWidget {
  const _RequestEditor();
  @override
  State<_RequestEditor> createState() => _RequestEditorState();
}

class _RequestEditorState extends State<_RequestEditor> {
  final _formKey = GlobalKey<FormState>();
  final _hospital = TextEditingController();
  final _units = TextEditingController(text: '1');
  String _bloodType = 'O-';
  bool _urgent = true, _saving = false, _added = false;

  @override
  void dispose() {
    _hospital.dispose();
    _units.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final store = AppScope.of(context);
    setState(() => _saving = true);
    if (!_added) {
      store.addRequest(hospital: _hospital.text, bloodType: _bloodType,
        units: int.parse(_units.text), urgent: _urgent);
      _added = true;
    } else {
      store.retrySave();
    }
    await store.flush();
    if (!mounted) return;
    if (store.storageError != null) {
      setState(() => _saving = false);
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return SafeArea(child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Form(key: _formKey, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('New Blood Request', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(initialValue: _bloodType,
          decoration: const InputDecoration(labelText: 'Blood type', border: OutlineInputBorder()),
          items: bloodTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
          onChanged: _added ? null : (value) => setState(() => _bloodType = value ?? _bloodType)),
        const SizedBox(height: 12),
        TextFormField(controller: _hospital, enabled: !_added, maxLength: 100,
          decoration: const InputDecoration(labelText: 'Hospital or medical center', border: OutlineInputBorder()),
          textCapitalization: TextCapitalization.words,
          validator: (value) => value == null || value.trim().isEmpty ? 'Enter the hospital name' : null),
        const SizedBox(height: 12),
        TextFormField(controller: _units, enabled: !_added, keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Units (1–20)', border: OutlineInputBorder()),
          validator: (value) {
            final units = int.tryParse(value ?? '');
            return units == null || units < 1 || units > 20 ? 'Enter 1 to 20 units' : null;
          }),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Urgent'), value: _urgent,
          onChanged: _added ? null : (value) => setState(() => _urgent = value)),
        if (store.storageError != null) Text(store.storageError!, style: const TextStyle(color: red)),
        FilledButton.icon(onPressed: _saving ? null : _save, icon: const Icon(Icons.save_outlined),
          label: Text(_saving ? 'Saving…' : _added ? 'Retry device save' : 'Save request draft')),
        const SizedBox(height: 8),
        const Text('Saved on this device only. No request or emergency alert is sent.', style: TextStyle(color: muted, fontSize: 11)),
      ])),
    ));
  }
}

class MyRequestCard extends StatelessWidget {
  const MyRequestCard({super.key, required this.request});
  final BloodRequest request;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0xFFEAE6E6))),
    clipBehavior: Clip.antiAlias,
    child: ListTile(key: ValueKey('request-${request.id}'), onTap: () => showRequestDetails(context, request.id),
      leading: BloodTypeCircle(type: request.bloodType),
      title: Text(request.hospital, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      subtitle: Text('${request.units} ${request.units == 1 ? 'unit' : 'units'} · ${request.status.name}\n${request.urgent ? 'Urgent · ' : ''}Local record', style: const TextStyle(fontSize: 10)),
      trailing: const Icon(Icons.chevron_right)));
}

Future<void> showRequestDetails(BuildContext context, String requestId) {
  final store = AppScope.of(context);
  return showModalBottomSheet<void>(context: context, showDragHandle: true, isScrollControlled: true,
    builder: (_) => AppScope(store: store, child: _RequestDetails(requestId: requestId)));
}

class _RequestDetails extends StatelessWidget {
  const _RequestDetails({required this.requestId});
  final String requestId;
  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final request = store.requests.firstWhere((request) => request.id == requestId);
    return SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(request.hospital, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('${request.bloodType} blood · ${request.units} units · ${request.status.name}'),
        const SizedBox(height: 8),
        const Text('This is a local record. Changing its status does not notify donors or confirm a donation.'),
        if (request.status == RequestStatus.active) ...[
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton(onPressed: () => store.changeRequestStatus(request.id, RequestStatus.completed), child: const Text('Mark completed')),
            OutlinedButton(onPressed: () => store.changeRequestStatus(request.id, RequestStatus.cancelled), child: const Text('Cancel request')),
          ]),
        ],
        if (store.storageError != null) ...[
          Text(store.storageError!), TextButton(onPressed: store.retrySave, child: const Text('Retry device save')),
        ],
      ])));
  }
}
