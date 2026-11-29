import 'package:flutter/material.dart';
import '../data/sample_businesses.dart';
import '../database/database_helper.dart';
import '../models/booking.dart';
import '../models/service.dart';
import 'booking_confirmation_screen.dart';
import 'gym_membership_screen.dart';

class BookingScreen extends StatefulWidget {
  final int customerId;
  final String businessId;
  final Service service;
  const BookingScreen({super.key, required this.customerId,
    required this.businessId, required this.service});
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime selectedDate = DateTime.now();
  String? selectedTime;
  List<String> times = [];
  bool loading = true;
  bool saving = false;

  String formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  int toMinutes(String s) {final p = s.split(':'); return int.parse(p[0]) * 60 + int.parse(p[1]);}
  String toTime(int n) => '${(n ~/ 60).toString().padLeft(2, '0')}:${(n % 60).toString().padLeft(2, '0')}';

  @override
  void initState() {super.initState(); loadTimes();}

  Future<void> ensureGymHours() async {
    if (widget.businessId != 'gym1') return;
    final db = DatabaseHelper.instance;
    final existing = await db.getWorkingHours('gym1');
    for (int day = 1; day <= 7; day++) {
      if (!existing.any((row) => row['day'] == day)) {
        await db.updateWorkingHours(
          businessId: 'gym1', day: day,
          openingTime: '09:00', closingTime: '17:00',
          isOpen: day != 7,
        );
      }
    }
  }

  Future<void> loadTimes() async {
    setState(() {loading = true; selectedTime = null;});
    try {
      final db = DatabaseHelper.instance;
      await ensureGymHours();
      final hours = await db.getWorkingHours(widget.businessId);
      final bookings = await db.getBusinessBookings(widget.businessId);
      final today = formatDate(selectedDate);
      final now = DateTime.now();
      final currentHours = hours.where((h) => h['day'] == selectedDate.weekday).toList();
      final available = <String>[];
      if (currentHours.isNotEmpty && currentHours.first['is_open'] == 1) {
        final open = toMinutes(currentHours.first['opening_time'] as String);
        final close = toMinutes(currentHours.first['closing_time'] as String);
        for (var start = open; start + widget.service.duration <= close; start += 30) {
          final dateTime = DateTime(selectedDate.year, selectedDate.month,
              selectedDate.day, start ~/ 60, start % 60);
          if (!dateTime.isAfter(now)) continue;
          bool conflict = false;
          for (final booking in bookings) {
            if (booking.date != today ||
                !['pending', 'confirmed'].contains(booking.status)) continue;
            final previousStart = toMinutes(booking.time);
            final previousDuration = booking.bookedDuration ??
                (await db.getServiceById(booking.serviceId))?.duration ?? 30;
            if (start < previousStart + previousDuration &&
                start + widget.service.duration > previousStart) {
              conflict = true;
              break;
            }
          }
          if (!conflict) available.add(toTime(start));
        }
      }
      if (!mounted) return;
      setState(() {times = available; loading = false;});
    } catch (e) {
      if (!mounted) return;
      setState(() {loading = false; times = [];});
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load available times')));
    }
  }

  Future<void> chooseDate() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(context: context,
        initialDate: selectedDate.isBefore(start) ? start : selectedDate,
        firstDate: start, lastDate: start.add(const Duration(days: 60)),
        builder: (context, child) => Theme(
          data: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            colorScheme: const ColorScheme.dark(
                primary: Color(0xFFF59E0B),
                onPrimary: Color(0xFF111827),
                surface: Color(0xFF1F2937)),
            textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(foregroundColor: const Color(0xFFF59E0B))),
          ),
          child: child!,
        ));
    if (picked == null || !mounted) return;
    selectedDate = picked;
    await loadTimes();
  }

  Future<void> confirmBooking() async {
    if (selectedTime == null || saving) return;
    final time = selectedTime!;
    setState(() => saving = true);
    try {
      // This method checks availability again inside a SQLite transaction.
      final id = await DatabaseHelper.instance.addBooking(Booking(
          customerId: widget.customerId, businessId: widget.businessId,
          serviceId: widget.service.id!, date: formatDate(selectedDate), time: time));
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>
          BookingConfirmationScreen(bookingId: id, customerId: widget.customerId,
              businessId: widget.businessId, serviceName: widget.service.name,
              date: formatDate(selectedDate), time: time, price: widget.service.price)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', ''))));
      await loadTimes();
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final business = SampleBusinesses.getBusinessById(widget.businessId);
    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF111827),
        colorScheme: const ColorScheme.dark(
            primary: Color(0xFFF59E0B),
            onPrimary: Color(0xFF111827),
            surface: Color(0xFF111827)),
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
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFF59E0B),
            side: const BorderSide(color: Color(0xFFF59E0B)),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Book Appointment'),
          centerTitle: true,
          elevation: 0,
          backgroundColor: const Color(0xFF111827),
          foregroundColor: const Color(0xFFF59E0B),
          titleTextStyle: const TextStyle(fontSize: 20,
              fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)),
        ),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          Card(
              color: const Color(0xFF1F2937),
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF374151))),
              child: Padding(padding: const EdgeInsets.all(16), child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(business?['name'] ?? 'Business',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
                        color: Color(0xFFFBBF24))),
                const SizedBox(height: 12),
                Text('Service: ${widget.service.name}',
                    style: const TextStyle(color: Colors.white)),
                Text('Duration: ${widget.service.duration} minutes',
                    style: const TextStyle(color: Color(0xFF9CA3AF))),
                Text('Price: ${widget.service.price} IQD',
                    style: const TextStyle(color: Color(0xFF9CA3AF))),
              ]))),
          if (widget.businessId == 'gym1') ...[
            const SizedBox(height: 18),
            Card(
              color: const Color(0xFF1F2937),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Gym Membership', style: TextStyle(
                        fontSize: 19, fontWeight: FontWeight.bold,
                        color: Color(0xFFFBBF24))),
                    const SizedBox(height: 6),
                    const Text('Book this gym service for 15 days or 1 month, starting on a date you choose.',
                        style: TextStyle(color: Color(0xFFD1D5DB))),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => GymMembershipScreen(
                            customerId: widget.customerId,
                            businessId: widget.businessId,
                            service: widget.service,
                          ))),
                      child: const Text('Book 15 Days / 1 Month'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Or book a single session',
                style: TextStyle(color: Color(0xFFFBBF24), fontSize: 17,
                    fontWeight: FontWeight.bold)),
          ],
          const SizedBox(height: 24),
          const Text('Select Date', style: TextStyle(fontSize: 20,
              fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 9),
          OutlinedButton.icon(onPressed: saving ? null : chooseDate,
              icon: const Icon(Icons.calendar_month), label: Text(formatDate(selectedDate))),
          const SizedBox(height: 22),
          const Text('Select Time', style: TextStyle(fontSize: 20,
              fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          if (loading) const Center(child: CircularProgressIndicator())
          else if (times.isEmpty) const Padding(padding: EdgeInsets.all(22),
              child: Text('No times available. Please choose another date.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF9CA3AF))))
          else GridView.builder(shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: times.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8,
                    childAspectRatio: 2.3),
                itemBuilder: (context, index) {
                  final time = times[index];
                  final chosen = selectedTime == time;
                  return OutlinedButton(
                      onPressed: saving ? null : () => setState(() => selectedTime = time),
                      style: OutlinedButton.styleFrom(padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          backgroundColor: chosen
                              ? const Color(0xFFF59E0B) : const Color(0xFF1F2937),
                          foregroundColor: chosen
                              ? const Color(0xFF111827) : const Color(0xFFF59E0B),
                          side: BorderSide(color: chosen
                              ? const Color(0xFFF59E0B) : const Color(0xFF374151)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      child: Text(time));
                }),
          const SizedBox(height: 22),
          ElevatedButton.icon(onPressed: selectedTime == null || loading || saving
              ? null : confirmBooking, icon: const Icon(Icons.check),
              label: Text(saving ? 'Saving...' : 'Confirm Booking')),
          const SizedBox(height: 10),
          const Text('Booking remains pending until the owner accepts it.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
        ]),
      ),
    );
  }
}