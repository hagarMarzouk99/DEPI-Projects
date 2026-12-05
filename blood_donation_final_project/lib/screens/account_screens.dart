import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../theme/lifedrop_theme.dart';
import '../widgets/app_actions.dart';
import '../widgets/lifedrop_widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  static const _items = [
    (icon: Icons.emergency_rounded, title: 'O- Blood Needed Nearby', body: 'Sample: Mercy General requested 2 units of O- blood.', time: 'Sample alert', color: red),
    (icon: Icons.check_circle_outline, title: 'Elena Rosales responded', body: 'Sample donor response. No live response has been received.', time: 'Sample alert', color: green),
    (icon: Icons.add_box_outlined, title: 'Midtown Blood Drive', body: 'Sample donation opportunity in Midtown West.', time: 'Sample alert', color: red),
    (icon: Icons.favorite_border, title: 'Donation reminder', body: 'Check eligibility with your donation center before donating.', time: 'Sample alert', color: muted),
  ];

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageTitleBar(title: 'Notifications', subtitle: store.unreadCount == 0 ? 'All caught up' : '${store.unreadCount} unread alerts',
          trailing: TextButton(onPressed: store.unreadCount == 0 ? null : store.markAllRead, child: const Text('Mark all read', style: TextStyle(fontSize: 10)))),
        const Text('Sample alerts. Read status is saved on this device.', style: TextStyle(fontSize: 10)),
        const SizedBox(height: 10),
        for (var index = 0; index < _items.length; index++) _notification(context, store, index),
      ]));
  }

  Widget _notification(BuildContext context, AppStore store, int index) {
    final item = _items[index];
    final unread = !store.isRead(index);
    return Padding(padding: const EdgeInsets.only(bottom: 9), child: Material(
      color: unread ? const Color(0xFFFFF7F8) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13), side: BorderSide(color: unread ? const Color(0xFFFFA0AA) : const Color(0xFFEAE6E6))),
      clipBehavior: Clip.antiAlias,
      child: ListTile(key: ValueKey('notification-$index'), onTap: () => store.markRead(index),
        leading: CircleAvatar(radius: 16, backgroundColor: softRed, child: Icon(item.icon, color: item.color, size: 18)),
        title: Text(item.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        subtitle: Text('${item.body}\n${item.time}', style: const TextStyle(fontSize: 11)),
        trailing: unread ? const Icon(Icons.circle, color: red, size: 7) : null)));
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, String title, Widget page) {
    final store = AppScope.of(context);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AppScope(store: store,
      child: Scaffold(appBar: AppBar(title: Text(title)), body: SafeArea(child: page)))));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageTitleBar(title: 'Profile', trailing: IconButton(tooltip: 'Preferences & Settings',
          onPressed: () => _open(context, 'Preferences & Settings', const _SettingsPage()), icon: const Icon(Icons.settings_outlined))),
        const SizedBox(height: 12),
        _ProfilePanel(child: Column(children: [
          const UserAvatar(size: 66), const SizedBox(height: 10),
          Text(store.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3), Text('${store.area} · ${store.bloodType}', style: const TextStyle(fontSize: 11)),
          const Text('Local profile · donor identity is not verified', style: TextStyle(fontSize: 10)),
          const Divider(height: 24),
          Wrap(spacing: 24, runSpacing: 12, alignment: WrapAlignment.center, children: [
            _ProfileStat(value: '${store.requests.length}', label: 'Local requests'),
            _ProfileStat(value: '${store.drafts.length}', label: 'Message drafts'),
          ]),
        ])),
        const SizedBox(height: 14),
        _ProfilePanel(child: SwitchListTile(contentPadding: EdgeInsets.zero,
          title: const Text('Available to Donate', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          subtitle: Text(store.available ? 'Local preference: available. No live listing is published.' : 'Local preference: unavailable.', style: const TextStyle(fontSize: 11)),
          value: store.available, onChanged: store.setAvailable)),
        const SizedBox(height: 14),
        _ProfilePanel(padding: EdgeInsets.zero, child: Column(children: [
          ProfileMenuTile(icon: Icons.edit_outlined, title: 'Edit Donor Profile', onTap: () {
            showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true,
              builder: (_) => AppScope(store: store, child: const _ProfileEditor()));
          }),
          const Divider(height: 1, indent: 12, endIndent: 12),
          ProfileMenuTile(icon: Icons.message_outlined, title: 'Donor Messages', onTap: () => _open(context, 'Donor Messages', const _MessagesPage())),
          const Divider(height: 1, indent: 12, endIndent: 12),
          ProfileMenuTile(icon: Icons.tune_rounded, title: 'Preferences & Settings', onTap: () => _open(context, 'Preferences & Settings', const _SettingsPage())),
        ])),
      ]));
  }
}

class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor();
  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  String _area = donorAreas.first, _bloodType = 'O+';
  bool _initialized = false, _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final store = AppScope.of(context);
    _name.text = store.name;
    _area = store.area;
    _bloodType = store.bloodType;
    _initialized = true;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(child: SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
    child: Form(key: _formKey, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Edit Donor Profile', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      TextFormField(controller: _name, enabled: !_saving, maxLength: 80, textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Full name', border: OutlineInputBorder()),
        validator: (value) => value == null || value.trim().isEmpty ? 'Enter your name' : null),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(initialValue: _bloodType, decoration: const InputDecoration(labelText: 'Blood type', border: OutlineInputBorder()),
        items: bloodTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
        onChanged: _saving ? null : (value) => setState(() => _bloodType = value!)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(initialValue: _area, isExpanded: true, decoration: const InputDecoration(labelText: 'Area', border: OutlineInputBorder()),
        items: donorAreas.map((area) => DropdownMenuItem(value: area, child: Text(area))).toList(),
        onChanged: _saving ? null : (value) => setState(() => _area = value!)),
      const SizedBox(height: 16),
      FilledButton(onPressed: _saving ? null : () async {
        if (!_formKey.currentState!.validate()) return;
        final store = AppScope.of(context);
        setState(() => _saving = true);
        store.updateProfile(name: _name.text, area: _area, bloodType: _bloodType);
        await store.flush();
        if (!context.mounted) return;
        if (store.storageError != null) {
          setState(() => _saving = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(store.storageError!)));
          return;
        }
        Navigator.pop(context);
      }, child: Text(_saving ? 'Saving…' : 'Save profile')),
      const SizedBox(height: 8), const Text('Saved on this device only. No identity verification is performed.'),
    ])),
  ));
}

class _MessagesPage extends StatelessWidget {
  const _MessagesPage();
  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (store.storageError != null) MaterialBanner(content: Text(store.storageError!),
        actions: [TextButton(onPressed: store.retrySave, child: const Text('Retry'))]),
      const Text('Local message drafts. Delivery and incoming messages require a backend.'),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: () async {
        final donorId = await showModalBottomSheet<String>(context: context, showDragHandle: true,
          builder: (context) => SafeArea(child: ListView(shrinkWrap: true, children: [
            for (final donor in sampleDonors) ListTile(title: Text(donor.name), subtitle: Text(donor.bloodType), onTap: () => Navigator.pop(context, donor.id)),
          ])));
        if (context.mounted && donorId != null) openMessageComposer(context, donorId);
      }, icon: const Icon(Icons.edit_outlined), label: const Text('New message draft')),
      const SizedBox(height: 12),
      if (store.drafts.isEmpty) const EmptyMessageCard(icon: Icons.drafts_outlined, text: 'No message drafts yet.'),
      for (final draft in store.drafts) Card(child: ListTile(
        title: Text(sampleDonors.firstWhere((donor) => donor.id == draft.donorId).name),
        subtitle: Text(draft.text, maxLines: 3, overflow: TextOverflow.ellipsis),
        onTap: () => openMessageComposer(context, draft.donorId, draft: draft),
        trailing: IconButton(tooltip: 'Delete draft', icon: const Icon(Icons.delete_outline), onPressed: () {
          store.deleteDraft(draft.id);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Draft deleted'),
            action: SnackBarAction(label: 'Undo', onPressed: () => store.saveDraft(draft.donorId, draft.text, id: draft.id))));
        }),
      )),
    ]);
  }
}

class _SettingsPage extends StatelessWidget {
  const _SettingsPage();
  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (store.storageError != null) MaterialBanner(content: Text(store.storageError!),
        actions: [TextButton(onPressed: store.retrySave, child: const Text('Retry'))]),
      SwitchListTile(title: const Text('Show unread badge'),
        subtitle: const Text('Controls the badge inside this app. Push notifications are not connected.'),
        value: store.alertsEnabled, onChanged: store.setAlertsEnabled),
      const Divider(),
      const ListTile(title: Text('Device storage'), subtitle: Text('Profile, availability, local requests, read status and message drafts are saved on this device. Uninstalling the app removes this data.')),
      const ListTile(title: Text('Sample data and service connections'), subtitle: Text('Donors, alerts and venues are examples. No login, live donor search, location tracking, request delivery or messaging server is connected. External maps open the approximate sample area.')),
    ]);
  }
}

class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFEAE6E6))),
    clipBehavior: Clip.antiAlias,
    child: SizedBox(width: double.infinity, child: Padding(padding: padding, child: child)));
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(color: red, fontSize: 18, fontWeight: FontWeight.w700)),
    const SizedBox(height: 3), Text(label, style: const TextStyle(fontSize: 11)),
  ]);
}
