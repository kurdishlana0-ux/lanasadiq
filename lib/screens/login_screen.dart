import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../data/sample_businesses.dart';
import 'customer_home_screen.dart';
import 'owner_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLogin = true;
  bool hidePassword = true;
  bool saving = false;
  String role = 'customer';
  String businessId = 'barber1';

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void message(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate() || saving) return;
    setState(() => saving = true);
    try {
      final db = DatabaseHelper.instance;
      Map<String, dynamic>? user;
      if (isLogin) {
        user = await db.loginUser(emailController.text, passwordController.text);
        if (user == null) { message('Incorrect email or password'); return; }
      } else {
        final id = await db.registerUser(
            name: nameController.text, email: emailController.text,
            password: passwordController.text, role: role,
            businessId: role == 'owner' ? businessId : null);
        user = {'id': id, 'name': nameController.text.trim(),
          'role': role, 'business_id': role == 'owner' ? businessId : null};
      }
      if (!mounted) return;
      final currentUser = user!;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(
          builder: (_) => currentUser['role'] == 'owner'
              ? OwnerDashboardScreen(ownerId: currentUser['id'] as int,
              businessId: currentUser['business_id'] as String)
              : CustomerHomeScreen(userId: currentUser['id'] as int,
              userName: currentUser['name'] as String)), (_) => false);
    } catch (e) {
      message(isLogin ? 'Could not log in' : 'Registration failed. Email may already exist.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void switchForm() {
    formKey.currentState?.reset();
    nameController.clear(); emailController.clear(); passwordController.clear();
    setState(() {isLogin = !isLogin; role = 'customer'; businessId = 'barber1';});
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFF111827),
      canvasColor: const Color(0xFF1F2937),
      colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF59E0B),
          onPrimary: Color(0xFF111827),
          surface: Color(0xFF111827)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1F2937),
        labelStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        floatingLabelStyle: const TextStyle(color: Color(0xFFF59E0B)),
        prefixIconColor: const Color(0xFF9CA3AF),
        suffixIconColor: const Color(0xFF9CA3AF),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF374151))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF374151))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFF59E0B), width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFEF4444))),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF59E0B),
          foregroundColor: const Color(0xFF111827),
          disabledBackgroundColor: const Color(0xFF374151),
          disabledForegroundColor: const Color(0xFF9CA3AF),
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: const Color(0xFFF59E0B)),
      ),
    ),
    child: Scaffold(
      appBar: AppBar(
        title: const Text('BookEasy'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF111827),
        foregroundColor: const Color(0xFFF59E0B),
        titleTextStyle: const TextStyle(fontSize: 20,
            fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)),
      ),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(25),
          child: Form(key: formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                Center(child: Container(
                  width: 90, height: 90,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0xFFF59E0B), width: 2),
                  ),
                  child: Stack(alignment: Alignment.bottomRight, children: [
                    const Icon(Icons.calendar_month_rounded,
                        size: 56, color: Color(0xFFF59E0B)),
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF111827), width: 2),
                      ),
                      child: const Icon(Icons.check,
                          size: 13, color: Color(0xFF111827)),
                    ),
                  ]),
                )),
                const SizedBox(height: 16),
                Text(isLogin ? 'Welcome Back!' : 'Create Account', textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 10),
                Center(child: Container(width: 40, height: 2,
                    color: const Color(0xFFF59E0B))),
                const SizedBox(height: 22),
                if (!isLogin) ...[
                  TextFormField(controller: nameController, decoration: const InputDecoration(
                      labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Enter your name' : null),
                  const SizedBox(height: 14),
                ],
                TextFormField(controller: emailController, keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                    validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
                        ? null : 'Enter a valid email'),
                const SizedBox(height: 14),
                TextFormField(controller: passwordController, obscureText: hidePassword,
                    decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(onPressed: () => setState(() => hidePassword = !hidePassword),
                            icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility))),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Enter your password';
                      if (!isLogin && v.length < 6) return 'Use at least 6 characters';
                      return null;
                    }),
                if (!isLogin) ...[
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(value: role,
                      decoration: const InputDecoration(labelText: 'Account Type'),
                      items: const [DropdownMenuItem(value: 'customer', child: Text('Customer')),
                        DropdownMenuItem(value: 'owner', child: Text('Business Owner'))],
                      onChanged: (v) => setState(() => role = v ?? 'customer')),
                  if (role == 'owner') ...[
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(value: businessId,
                        decoration: const InputDecoration(labelText: 'Your Business'),
                        items: SampleBusinesses.businesses.map((b) => DropdownMenuItem(
                            value: b['id']!, child: Text(b['name']!))).toList(),
                        onChanged: (v) => setState(() => businessId = v ?? 'barber1')),
                  ],
                ],
                const SizedBox(height: 30),
                ElevatedButton(onPressed: saving ? null : submit,
                    child: Text(saving ? 'Please wait...' : isLogin ? 'Login' : 'Register')),
                const SizedBox(height: 12),
                TextButton(onPressed: saving ? null : switchForm,
                    child: Text(isLogin ? "Don't have an account? Register" : 'Already have an account? Login')),
                const SizedBox(height: 12),
                const Text('Offline university demonstration only', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
              ])))),
    ),
  );
}