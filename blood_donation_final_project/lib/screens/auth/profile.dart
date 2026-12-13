import 'package:drop1/core/app_color.dart';
import 'package:drop1/services/auth_service.dart';
import 'package:drop1/services/prefs_service.dart';
import 'package:drop1/services/user_service.dart';
import 'package:flutter/material.dart';
 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _userService = UserService();

  Map<String, dynamic>? _data;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }
    final data = await _userService.getUser(user.uid);
    if (!mounted) return;
    setState(() {
      _data = data;
      _isLoading = false;
    });
  }

  Future<void> _toggleAvailable(bool value) async {
    final user = _authService.getCurrentUser();
    if (user == null) return;
    setState(() => _data = {...?_data, 'isAvailable': value});
    await _userService.updateUser(user.uid, {'isAvailable': value});
  }

  Future<void> _logout() async {
    await _authService.logout();
    await PrefsService().setLoggedIn(false);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  void _comingSoon(String name) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$name - coming soon')));
  }

  Future<void> _openEdit() async {
    await Navigator.pushNamed(context, '/edit-profile');
    _loadUser(); 
  }

  @override
  Widget build(BuildContext context) {
    final name = (_data?['name'] ?? 'User') as String;
    final area = (_data?['area'] ?? '') as String;
    final bloodType = (_data?['bloodType'] ?? '') as String;
    final isAvailable = (_data?['isAvailable'] ?? true) as bool;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined,
                color: AppColors.textDark, size: 20),
            onPressed: () => _comingSoon('Settings'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: _cardDecoration(),
                    child: Column(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: const Color(0xFFFFE3E3),
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            if (bloodType.isNotEmpty)
                              Positioned(
                                right: -6,
                                bottom: -2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: Colors.white, width: 2),
                                  ),
                                  child: Text(
                                    bloodType,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          area.isEmpty
                              ? 'Verified Donor'
                              : '$area · Verified Donor',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textGrey),
                        ),
                        const Divider(height: 28),
                       
                        Row(
                          children: [
                            _stat('4', 'Donations', AppColors.primary),
                            _stat('12', 'Lives Impacted',
                                const Color(0xFF1B6B4A)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Available to Donate
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: _cardDecoration(),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available to Donate',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Visible in nearby donor searches',
                                style: TextStyle(
                                    fontSize: 11, color: AppColors.textGrey),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: isAvailable,
                          activeColor: const Color(0xFF1B6B4A),
                          onChanged: _toggleAvailable,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  
                  Container(
                    decoration: _cardDecoration(),
                    child: Column(
                      children: [
                        _menuItem(Icons.edit_outlined, 'Edit Donor Profile',
                            _openEdit),
                        const Divider(height: 1),
                        _menuItem(Icons.chat_bubble_outline, 'Donor Messages',
                            () => _comingSoon('Donor Messages')),
                        const Divider(height: 1),
                        _menuItem(Icons.tune, 'Preferences & Settings',
                            () => _comingSoon('Settings')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Logout
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton.icon(
                      onPressed: _logout,
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFFFE3E3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      icon: const Icon(Icons.logout,
                          color: AppColors.primary, size: 18),
                      label: const Text(
                        'Logout',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    );
  }

  Widget _stat(String number, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            number,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xFFFFE3E3),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 18),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      trailing: const Icon(Icons.chevron_right,
          color: AppColors.textGrey, size: 20),
    );
  }
}
