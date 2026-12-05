import 'package:flutter/material.dart';

import '../theme/lifedrop_theme.dart';
import '../data/app_store.dart';

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({super.key, required this.selectedIndex, required this.onSelected});
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const items = [
    (label: 'Home', icon: Icons.home_outlined, active: Icons.home_rounded),
    (label: 'Find Donors', icon: Icons.people_outline, active: Icons.people),
    (label: 'My Requests', icon: Icons.assignment_outlined, active: Icons.assignment_rounded),
    (label: 'Notifications', icon: Icons.notifications_none, active: Icons.notifications_rounded),
    (label: 'Profile', icon: Icons.person_outline, active: Icons.person),
  ];

  @override
  Widget build(BuildContext context) => Container(
        height: 64,
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFEAEAEA)))),
        child: Row(children: List.generate(items.length, (index) {
          final item = items[index];
          final selected = index == selectedIndex;
          return Expanded(
            child: InkWell(
              key: ValueKey('nav-${item.label.toLowerCase().replaceAll(' ', '-')}'),
              onTap: () => onSelected(index),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(selected ? item.active : item.icon, size: 19, color: selected ? red : muted),
                const SizedBox(height: 3),
                Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 9, color: selected ? red : muted, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
              ]),
            ),
          );
        })),
      );
}

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key, required this.onNotifications, required this.onProfile});
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) => Row(children: [
        const BrandMark(),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('LifeDrop', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          Row(children: [Icon(Icons.location_on, size: 12, color: red), SizedBox(width: 2),
            Flexible(child: Text(AppScope.of(context).area, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 10))),
            Icon(Icons.keyboard_arrow_down, size: 14, color: muted)]),
        ])),
        IconButton(onPressed: onNotifications, visualDensity: VisualDensity.compact,
            icon: Badge(key: const ValueKey('unread-badge'), isLabelVisible: AppScope.of(context).alertsEnabled && AppScope.of(context).unreadCount > 0,
              label: Text('${AppScope.of(context).unreadCount}'), child: const Icon(Icons.notifications_none_rounded, size: 21))),
        IconButton(tooltip: 'Your profile', onPressed: onProfile, icon: const UserAvatar(size: 32)),
      ]);
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 30});
  final double size;
  @override
  Widget build(BuildContext context) => Container(width: size, height: size,
      decoration: const BoxDecoration(color: red, shape: BoxShape.circle),
      child: Icon(Icons.water_drop_rounded, color: Colors.white, size: size * .58));
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.size = 38});
  final double size;
  @override
  Widget build(BuildContext context) => Container(width: size, height: size,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFE9D4C8)),
      child: Icon(Icons.person_rounded, color: const Color(0xFF76594B), size: size * .65));
}

class HomeActionCard extends StatelessWidget {
  const HomeActionCard({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap, this.primary = false});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final foreground = primary ? Colors.white : red;
    return Material(color: primary ? red : softRed, borderRadius: BorderRadius.circular(16),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 55), child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [
          const SizedBox(width: 14),
          Container(width: 32, height: 32, decoration: BoxDecoration(color: primary ? Colors.white24 : Colors.white, shape: BoxShape.circle), child: Icon(icon, size: 18, color: foreground)),
          const SizedBox(width: 10),
          Expanded(child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(color: foreground, fontSize: 13, fontWeight: FontWeight.w700)),
            Text(subtitle, style: TextStyle(color: foreground, fontSize: 10)),
          ])),
          Icon(Icons.chevron_right, color: foreground, size: 19), const SizedBox(width: 10),
        ])))));
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        if (action != null) TextButton(onPressed: onTap, style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(40, 28), tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text(action!, style: const TextStyle(fontSize: 10))),
      ]);
}

class BloodTypeCircle extends StatelessWidget {
  const BloodTypeCircle({super.key, required this.type, this.size = 34});
  final String type;
  final double size;
  @override
  Widget build(BuildContext context) => Container(width: size, height: size, alignment: Alignment.center,
      decoration: const BoxDecoration(color: red, shape: BoxShape.circle),
      child: Text(type, style: TextStyle(color: Colors.white, fontSize: size * .34, fontWeight: FontWeight.w700)));
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.color, this.filled = false});
  final String label;
  final Color color;
  final bool filled;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: filled ? const Color(0xFFE7F5EF) : const Color(0xFFFFEEF0), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w600)));
}

class RequestSummaryCard extends StatelessWidget {
  const RequestSummaryCard({super.key, required this.hospital, required this.bloodType, required this.details, required this.distance, required this.status, this.action, this.onTap});
  final String hospital, bloodType, details, distance, status;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final fulfilled = status == 'Fulfilled';
    return Material(color: Colors.white, borderRadius: BorderRadius.circular(15),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15), child: Padding(padding: const EdgeInsets.all(11), child: Column(children: [
        Row(children: [BloodTypeCircle(type: bloodType, size: 34), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(hospital, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)), Text(details, style: const TextStyle(color: muted, fontSize: 10)),
        ])), StatusPill(label: status, color: fulfilled ? green : red, filled: fulfilled)]),
        const Divider(height: 16),
        Row(children: [Expanded(child: Text(distance, style: const TextStyle(color: muted, fontSize: 10))),
          if (action != null) TextButton(onPressed: onTap, style: TextButton.styleFrom(foregroundColor: red, backgroundColor: softRed, minimumSize: const Size(62, 27), padding: const EdgeInsets.symmetric(horizontal: 10), tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text(action!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)))])
      ]))));
  }
}

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({super.key, required this.icon, required this.title, required this.detail, required this.note, required this.onTap});
  final IconData icon;
  final String title, detail, note;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white, borderRadius: BorderRadius.circular(15),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15), child: Padding(padding: const EdgeInsets.all(11), child: Row(children: [
      Container(width: 34, height: 34, decoration: const BoxDecoration(color: softRed, shape: BoxShape.circle), child: Icon(icon, color: red, size: 17)),
      const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        Text(detail, style: const TextStyle(color: muted, fontSize: 10)),
        Text(note, style: const TextStyle(color: green, fontSize: 9, fontWeight: FontWeight.w600)),
      ])), const Icon(Icons.chevron_right, color: muted, size: 18),
    ]))));
}

class PageTitleBar extends StatelessWidget {
  const PageTitleBar({super.key, required this.title, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (subtitle != null) Text(subtitle!, style: const TextStyle(color: muted, fontSize: 10)),
        ])),
        ?trailing,
      ]);
}

class EmptyMessageCard extends StatelessWidget {
  const EmptyMessageCard({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFEAE6E6))),
      child: Column(children: [Icon(icon, size: 30, color: red), const SizedBox(height: 8), Text(text, textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 11))]));
}

class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({super.key, required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap, dense: true,
        leading: Container(width: 26, height: 26, decoration: const BoxDecoration(color: softRed, shape: BoxShape.circle), child: Icon(icon, color: red, size: 14)),
        title: Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, size: 16, color: muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10), visualDensity: VisualDensity.compact,
      );
}
