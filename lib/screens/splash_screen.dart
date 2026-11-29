import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    openLogin();
  }

  Future<void> openLogin() async {
    await Future.delayed(const Duration(seconds:3));
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF111827),
    body: Column(children: [
      Expanded(flex: 6, child: SizedBox(
        width: double.infinity,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox(width: 110, height: 110, child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: -60, top: -60, child: Container(
                width: 230, height: 230,
                decoration: const BoxDecoration(
                    color: Color(0xFF1F2937), shape: BoxShape.circle),
              )),
              Container(
                width: 110, height: 110,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: const Color(0xFFF59E0B), width: 2),
                ),
                child: Stack(alignment: Alignment.bottomRight, children: [
                  const Icon(Icons.calendar_month_rounded,
                      size: 70, color: Color(0xFFF59E0B)),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: const Color(0xFF111827), width: 3),
                    ),
                    child: const Icon(Icons.check,
                        size: 16, color: Color(0xFF111827)),
                  ),
                ]),
              ),
            ],
          )),
          const SizedBox(height: 40),
          const Text('BookEasy', style: TextStyle(fontSize: 40,
              color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Appointment Booking App', style: TextStyle(
              color: Color(0xFFFBBF24), fontSize: 16)),
          const SizedBox(height: 18),
          Container(width: 40, height: 2, color: const Color(0xFFF59E0B)),
        ]),
      )),
      Expanded(flex: 4, child: Center(child: Column(
          mainAxisAlignment: MainAxisAlignment.center, children: [
        const Padding(padding: EdgeInsets.symmetric(horizontal: 30), child: Text(
            'Book appointments easily\nwith your favorite businesses\nin Iraq.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, height: 1.5,
                color: Color(0xFF9CA3AF)))),
        const SizedBox(height: 30),
        SizedBox(width: 120, child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: const LinearProgressIndicator(
            minHeight: 5,
            backgroundColor: Color(0xFF374151),
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
          ),
        )),
      ]))),
    ]),
  );
}