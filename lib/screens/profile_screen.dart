import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../data/sample_businesses.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int userId;
  const ProfileScreen({super.key, required this.userId});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? user;
  bool loading = true;

  // ---------- Design helpers (charcoal and gold) ----------
  ThemeData get darkTheme => ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFF111827),
    colorScheme: const ColorScheme.dark(
        primary: Color(0xFFF59E0B),
        onPrimary: Color(0xFF111827),
        surface: Color(0xFF111827)),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: const Color(0xFFF59E0B)),
    ),
  );

  PreferredSizeWidget profileBar() => AppBar(
    title: const Text('My Profile'),
    centerTitle: true,
    elevation: 0,
    backgroundColor: const Color(0xFF111827),
    foregroundColor: const Color(0xFFF59E0B),
    titleTextStyle: const TextStyle(fontSize: 20,
        fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)),
  );
  // --------------------------------------------------------

  @override
  void initState() {super.initState(); loadUser();}

  Future<void> loadUser() async {
    try {
      final result = await DatabaseHelper.instance.getUser(widget.userId);
      if (!mounted) return;
      setState(() {user = result; loading = false;});
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
    }
  }

  Future<void> logout() async {
    final yes = await showDialog<bool>(context: context,
        builder: (ctx) => Theme(
          data: darkTheme,
          child: AlertDialog(
              backgroundColor: const Color(0xFF1F2937),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF374151))),
              titleTextStyle: const TextStyle(fontSize: 20,
                  fontWeight: FontWeight.bold, color: Color(0xFFFBBF24)),
              contentTextStyle: const TextStyle(color: Color(0xFFD1D5DB)),
              title: const Text('Logout?'),
              content: const Text('Are you sure you want to log out?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(ctx, true),
                    style: TextButton.styleFrom(foregroundColor: const Color(0xFFF87171)),
                    child: const Text('Logout')),
              ]),
        ));
    if (yes != true || !mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  Widget detail(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10), child: Row(children: [
    Icon(icon, color: const Color(0xFFF59E0B)),
    const SizedBox(width: 13),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
      Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
          color: Colors.white)),
    ])),
  ]));

  @override
  Widget build(BuildContext context) {
    if (loading) return Theme(data: darkTheme,
        child: Scaffold(appBar: profileBar(),
            body: const Center(child: CircularProgressIndicator())));
    if (user == null) return Theme(data: darkTheme,
        child: Scaffold(appBar: profileBar(),
            body: const Center(child: Text('User not found',
                style: TextStyle(color: Color(0xFF9CA3AF))))));
    final name = user!['name'] as String;
    final email = user!['email'] as String;
    final owner = user!['role'] == 'owner';
    final business = owner && user!['business_id'] != null
        ? SampleBusinesses.getBusinessById(user!['business_id'] as String) : null;
    return Theme(
      data: darkTheme,
      child: Scaffold(appBar: profileBar(),
          body: ListView(padding: const EdgeInsets.all(20), children: [
            const SizedBox(height: 22),
            Center(child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFF59E0B), width: 2)),
              child: CircleAvatar(radius: 52, backgroundColor: const Color(0xFF1F2937),
                  child: Text(name.isEmpty ? 'U' : name[0].toUpperCase(),
                      style: const TextStyle(fontSize: 45, color: Color(0xFFF59E0B)))),
            )),
            const SizedBox(height: 16),
            Text(name, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 5),
            Text(owner ? 'Business Owner' : 'Customer', textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.bold)),
            const SizedBox(height: 28),
            Card(
                color: const Color(0xFF1F2937),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFF374151))),
                child: Padding(padding: const EdgeInsets.all(17), child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Account Information', style: TextStyle(fontSize: 20,
                      fontWeight: FontWeight.bold, color: Color(0xFFFBBF24))),
                  detail(Icons.person_outline, 'Full Name', name),
                  const Divider(color: Color(0xFF374151)),
                  detail(Icons.email_outlined, 'Email Address', email),
                  const Divider(color: Color(0xFF374151)),
                  detail(Icons.badge_outlined, 'Account Type', owner ? 'Business Owner' : 'Customer'),
                  if (owner) ...[
                    const Divider(color: Color(0xFF374151)),
                    detail(Icons.store, 'My Business', business?['name'] ?? 'Business'),
                  ],
                ]))),
            const SizedBox(height: 24),
            OutlinedButton.icon(onPressed: logout, icon: const Icon(Icons.logout),
                style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF87171),
                    side: const BorderSide(color: Color(0xFFF87171)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    minimumSize: const Size(double.infinity, 48)),
                label: const Text('Logout')),
            const SizedBox(height: 22),
            const Text('BookEasy · Version 1.0.0', textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9CA3AF))),
          ])),
    );
  }
}