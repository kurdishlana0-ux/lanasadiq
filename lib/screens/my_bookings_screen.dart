import 'package:flutter/material.dart';
import '../data/sample_businesses.dart';
import '../database/database_helper.dart';
import '../models/booking.dart';
import '../models/service.dart';

class MyBookingsScreen extends StatefulWidget {
  final int customerId;
  const MyBookingsScreen({super.key, required this.customerId});
  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<Booking> bookings = [];
  List<Map<String, dynamic>> gymMemberships = [];
  Map<int, Service> services = {};
  bool loading = true;

  @override
  void initState() {super.initState(); loadBookings();}

  void message(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> loadBookings() async {
    setState(() => loading = true);
    try {
      final db = DatabaseHelper.instance;
      final list = await db.getCustomerBookings(widget.customerId);
      final memberships = await db.getCustomerGymMemberships(widget.customerId);
      final serviceMap = <int, Service>{};
      for (final booking in list) {
        if (serviceMap.containsKey(booking.serviceId)) continue;
        final service = await db.getServiceById(booking.serviceId);
        if (service != null) serviceMap[booking.serviceId] = service;
      }
      if (!mounted) return;
      setState(() {bookings = list; gymMemberships = memberships; services = serviceMap; loading = false;});
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      message('Could not load bookings');
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'pending': return const Color(0xFFF59E0B);
      case 'confirmed': return const Color(0xFF34D399);
      case 'rejected': return const Color(0xFFF87171);
      default: return const Color(0xFF9CA3AF);
    }
  }

  Future<void> cancelBooking(Booking booking) async {
    final yes = await showDialog<bool>(context: context,
        builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1F2937),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF374151))),
            titleTextStyle: const TextStyle(fontSize: 20,
                fontWeight: FontWeight.bold, color: Color(0xFFFBBF24)),
            contentTextStyle: const TextStyle(color: Color(0xFFD1D5DB)),
            title: const Text('Cancel Booking?'),
            content: const Text('Are you sure you want to cancel this appointment?'),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx, false),
                style: TextButton.styleFrom(foregroundColor: const Color(0xFFF59E0B)),
                child: const Text('No')),
              TextButton(onPressed: () => Navigator.pop(ctx, true),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFFF87171)),
                  child: const Text('Yes, Cancel'))]));
    if (yes != true || !mounted) return;
    try {
      final count = await DatabaseHelper.instance.cancelBooking(booking.id!, widget.customerId);
      message(count > 0 ? 'Booking cancelled' : 'This booking cannot be cancelled');
      await loadBookings();
    } catch (e) {message('Could not cancel booking');}
  }

  Future<void> cancelMembership(Map<String, dynamic> membership) async {
    final count = await DatabaseHelper.instance.cancelGymMembership(
        membership['id'] as int, widget.customerId);
    message(count > 0 ? 'Membership cancelled' : 'Membership cannot be cancelled');
    await loadBookings();
  }

  Widget membershipCard(Map<String, dynamic> m) {
    final status = m['status'] as String;
    return Card(
      margin: const EdgeInsets.only(bottom: 13),
      color: const Color(0xFF1F2937),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF374151))),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text('Fit Zone Gym Membership',
                style: TextStyle(color: Colors.white, fontSize: 17,
                    fontWeight: FontWeight.bold))),
            Text(status.toUpperCase(), style: TextStyle(color: statusColor(status),
                fontSize: 11, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          Text('${m['service_name'] ?? 'Gym Service'} · ${m['plan']}',
              style: const TextStyle(color: Color(0xFFFBBF24))),
          const Divider(color: Color(0xFF374151)),
          Text('Start: ${m['start_date']}',
              style: const TextStyle(color: Color(0xFFD1D5DB))),
          Text('End: ${m['end_date']}',
              style: const TextStyle(color: Color(0xFFD1D5DB))),
          const Text('Membership fee: Confirm with gym',
              style: TextStyle(color: Color(0xFFD1D5DB))),
          if (status == 'pending' || status == 'confirmed') ...[
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => cancelMembership(m),
                style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFF87171)),
                child: const Text('Cancel Membership')),
          ]
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFF111827),
      colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF59E0B),
          onPrimary: Color(0xFF111827),
          surface: Color(0xFF111827)),
    ),
    child: Scaffold(
      appBar: AppBar(
          title: const Text('My Bookings'),
          centerTitle: true,
          elevation: 0,
          backgroundColor: const Color(0xFF111827),
          foregroundColor: const Color(0xFFF59E0B),
          titleTextStyle: const TextStyle(fontSize: 20,
              fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)),
          actions: [IconButton(onPressed: loadBookings, icon: const Icon(Icons.refresh))]),
      body: loading ? const Center(child: CircularProgressIndicator()) :
      RefreshIndicator(onRefresh: loadBookings,
          color: const Color(0xFFF59E0B),
          backgroundColor: const Color(0xFF1F2937),
          child: bookings.isEmpty && gymMemberships.isEmpty ? ListView(children: const [
            SizedBox(height: 150),
            Icon(Icons.calendar_month, size: 70, color: Color(0xFFF59E0B)),
            SizedBox(height: 8),
            Center(child: Text('No bookings yet',
                style: TextStyle(color: Color(0xFF9CA3AF)))),
          ]) : ListView.builder(padding: const EdgeInsets.all(15),
              itemCount: gymMemberships.length + bookings.length,
              itemBuilder: (context, index) {
                if (index < gymMemberships.length) {
                  return membershipCard(gymMemberships[index]);
                }
                final b = bookings[index - gymMemberships.length];
                final business = SampleBusinesses.getBusinessById(b.businessId);
                final service = services[b.serviceId];
                final canCancel = b.status == 'pending' || b.status == 'confirmed';
                return Card(margin: const EdgeInsets.only(bottom: 13),
                    color: const Color(0xFF1F2937),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFF374151))),
                    child: Padding(padding: const EdgeInsets.all(15), child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(business?['name'] ?? 'Business',
                            style: const TextStyle(fontSize: 18,
                                fontWeight: FontWeight.bold, color: Colors.white))),
                        Text(b.status.toUpperCase(), style: TextStyle(
                            color: statusColor(b.status), fontSize: 12,
                            fontWeight: FontWeight.bold)),
                      ]),
                      const SizedBox(height: 5),
                      Text(service?.name ?? 'Service unavailable',
                          style: const TextStyle(color: Color(0xFFFBBF24))),
                      const Divider(color: Color(0xFF374151)),
                      Text('Date: ${b.date}',
                          style: const TextStyle(color: Color(0xFFD1D5DB))),
                      Text('Time: ${b.time}',
                          style: const TextStyle(color: Color(0xFFD1D5DB))),
                      Text('Price: ${b.bookedPrice ?? service?.price ?? 0} IQD',
                          style: const TextStyle(color: Color(0xFFD1D5DB))),
                      Text('Booking #${b.id}',
                          style: const TextStyle(color: Color(0xFF9CA3AF))),
                      if (canCancel) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(onPressed: () => cancelBooking(b),
                            icon: const Icon(Icons.cancel_outlined),
                            style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFF87171),
                                side: const BorderSide(color: Color(0xFFF87171)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                minimumSize: const Size(double.infinity, 44)),
                            label: const Text('Cancel Booking')),
                      ],
                    ])));
              })),
    ),
  );
}