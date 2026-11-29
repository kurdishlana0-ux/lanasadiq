import 'package:flutter/material.dart';
import '../data/sample_businesses.dart';
import 'my_bookings_screen.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final int bookingId;
  final int customerId;
  final String businessId;
  final String serviceName;
  final String date;
  final String time;
  final int price;

  const BookingConfirmationScreen({super.key, required this.bookingId,
    required this.customerId, required this.businessId, required this.serviceName,
    required this.date, required this.time, required this.price});

  Widget detail(IconData icon, String title, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Icon(icon, color: const Color(0xFFF59E0B)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF))),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600,
                  color: Colors.white))])),
      ]));

  @override
  Widget build(BuildContext context) {
    final business = SampleBusinesses.getBusinessById(businessId);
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
          title: const Text('Booking Confirmation'),
          automaticallyImplyLeading: false,
          centerTitle: true,
          elevation: 0,
          backgroundColor: const Color(0xFF111827),
          foregroundColor: const Color(0xFFF59E0B),
          titleTextStyle: const TextStyle(fontSize: 20,
              fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)),
        ),
        body: ListView(padding: const EdgeInsets.all(22), children: [
          const SizedBox(height: 15),
          const Icon(Icons.check_circle, size: 105, color: Color(0xFFF59E0B)),
          const SizedBox(height: 14),
          const Text('Booking Successful!', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 8),
          const Text('Your appointment request has been submitted.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF9CA3AF))),
          const SizedBox(height: 20),
          Card(
              color: const Color(0xFF1F2937),
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF374151))),
              child: Padding(padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Appointment Details',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
                            color: Color(0xFFFBBF24))),
                    const SizedBox(height: 12),
                    detail(Icons.confirmation_number_outlined, 'Booking ID', '#$bookingId'),
                    detail(Icons.storefront, 'Business', business?['name'] ?? 'Business'),
                    detail(Icons.design_services, 'Service', serviceName),
                    detail(Icons.calendar_today, 'Date', date),
                    detail(Icons.access_time, 'Time', time),
                    detail(Icons.payments_outlined, 'Price', '$price IQD'),
                  ]))),
          const SizedBox(height: 14),
          const Card(
              color: Color(0xFF1F2937),
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  side: BorderSide(color: Color(0xFFF59E0B))),
              child: Padding(
                  padding: EdgeInsets.all(14), child: Text(
                  'Status: Pending — waiting for business owner approval.',
                  style: TextStyle(color: Color(0xFFFBBF24))))),
          const SizedBox(height: 18),
          ElevatedButton.icon(icon: const Icon(Icons.calendar_month),
              onPressed: () => Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => MyBookingsScreen(customerId: customerId))),
              label: const Text('View My Bookings')),
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Back to Business')),
        ]),
      ),
    );
  }
}