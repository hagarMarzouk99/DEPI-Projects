import 'package:flutter/material.dart';

import 'data/app_store.dart';
import 'screens/lifedrop_screens.dart';
import 'theme/lifedrop_theme.dart';
import 'widgets/lifedrop_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LifeDropApp());
}

class LifeDropApp extends StatefulWidget {
  const LifeDropApp({super.key, this.store});
  final AppStore? store;
  @override
  State<LifeDropApp> createState() => _LifeDropAppState();
}

class _LifeDropAppState extends State<LifeDropApp> {
  late Future<AppStore> _loading;
  AppStore? _ownedStore;

  @override
  void initState() {
    super.initState();
    _loading = _load();
  }

  Future<AppStore> _load() async {
    if (widget.store != null) return widget.store!;
    final store = await AppStore.load();
    if (!mounted) {
      store.dispose();
    } else {
      _ownedStore = store;
    }
    return store;
  }

  @override
  void dispose() {
    _ownedStore?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'LifeDrop', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFFFFBFB),
      colorScheme: ColorScheme.fromSeed(seedColor: red).copyWith(primary: red),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(color: ink, fontSize: 24, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w700),
        bodyMedium: TextStyle(color: muted, fontSize: 12, height: 1.4))),
    home: FutureBuilder<AppStore>(future: _loading, builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(body: SafeArea(child: Center(child: Padding(
          padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Could not load saved data. Existing device data has not been overwritten.'),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => setState(() => _loading = _load()), child: const Text('Retry')),
          ])))));
      }
      if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      return AppScope(store: snapshot.data!, child: const AppShell());
    }),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  int _requestsGeneration = 0;
  void _openTab(int index) => setState(() => _selectedIndex = index);

  void _openRequests() => setState(() {
    _selectedIndex = 2;
    _requestsGeneration++;
  });

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Scaffold(
      body: SafeArea(child: Column(children: [
        if (store.storageError != null) MaterialBanner(
          content: Text(store.storageError!),
          actions: [TextButton(onPressed: store.retrySave, child: const Text('Retry'))]),
        Expanded(child: IndexedStack(index: _selectedIndex, children: [
          HomeScreen(onFindDonors: () => _openTab(1), onRequests: _openRequests, onNotifications: () => _openTab(3), onProfile: () => _openTab(4)),
          const FindDonorsScreen(), MyRequestsScreen(key: ValueKey(_requestsGeneration)), const NotificationsScreen(), const ProfileScreen(),
        ])),
      ])),
      bottomNavigationBar: SafeArea(top: false,
        child: AppBottomNavigationBar(selectedIndex: _selectedIndex, onSelected: _openTab)),
    );
  }
}
