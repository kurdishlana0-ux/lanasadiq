import 'package:flutter/material.dart';
import '../data/sample_businesses.dart';
import '../database/database_helper.dart';
import '../models/booking.dart';
import '../models/service.dart';
import 'profile_screen.dart';

class OwnerDashboardScreen extends StatefulWidget {
  final int ownerId;
  final String businessId;
  const OwnerDashboardScreen({super.key, required this.ownerId, required this.businessId});
  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  List<Booking> bookings = [];
  List<Map<String, dynamic>> gymMemberships = [];
  List<Service> services = [];
  List<Map<String, dynamic>> hours = [];
  Map<int, String> customerNames = {};
  Map<int, Service> bookedServices = {};
  bool loading = true;
  final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  // ---------- Design helpers (charcoal and gold) ----------
  ThemeData get darkTheme => ThemeData(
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
      fillColor: const Color(0xFF111827),
      labelStyle: const TextStyle(color: Color(0xFF9CA3AF)),
      floatingLabelStyle: const TextStyle(color: Color(0xFFF59E0B)),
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
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: const Color(0xFFF59E0B)),
    ),
  );

  Widget darkDialog({required Widget title, required Widget content,
    required List<Widget> actions}) => Theme(
      data: darkTheme,
      child: AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF374151))),
        titleTextStyle: const TextStyle(fontSize: 20,
            fontWeight: FontWeight.bold, color: Color(0xFFFBBF24)),
        contentTextStyle: const TextStyle(color: Color(0xFFD1D5DB)),
        title: title, content: content, actions: actions,
      ));

  Widget darkCard({EdgeInsetsGeometry? margin, required Widget child}) => Card(
      margin: margin,
      color: const Color(0xFF1F2937),
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF374151))),
      child: child);
  // --------------------------------------------------------

  @override
  void initState() {super.initState(); loadData();}

  void message(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> loadData() async {
    setState(() => loading = true);
    try {
      final db = DatabaseHelper.instance;
      final newBookings = await db.getBusinessBookings(widget.businessId);
      final newGymMemberships = widget.businessId == 'gym1'
          ? await db.getBusinessGymMemberships(widget.businessId)
          : <Map<String, dynamic>>[];
      final newServices = await db.getServices(widget.businessId);
      final newHours = await db.getWorkingHours(widget.businessId);
      final names = <int, String>{};
      final booked = <int, Service>{};
      for (final b in newBookings) {
        if (!names.containsKey(b.customerId)) {
          final user = await db.getUser(b.customerId);
          names[b.customerId] = user?['name'] as String? ?? 'Customer';
        }
        if (!booked.containsKey(b.serviceId)) {
          final s = await db.getServiceById(b.serviceId);
          if (s != null) booked[b.serviceId] = s;
        }
      }
      if (!mounted) return;
      setState(() {
        bookings = newBookings; gymMemberships = newGymMemberships;
        services = newServices; hours = newHours;
        customerNames = names; bookedServices = booked; loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      message('Could not load dashboard');
    }
  }

  Future<void> decide(Booking booking, bool accept) async {
    try {
      final db = DatabaseHelper.instance;
      final updated = accept
          ? await db.acceptBooking(booking.id!, widget.businessId)
          : await db.rejectBooking(booking.id!, widget.businessId);
      if (!mounted) return;
      message(updated > 0 ? (accept ? 'Booking accepted' : 'Booking rejected')
          : 'Booking already updated');
      await loadData();
    } catch (e) {message('Could not update booking');}
  }

  // Add or edit a service using one simple form dialog.
  Future<void> serviceDialog({Service? service}) async {
    final name = TextEditingController(text: service?.name ?? '');
    final price = TextEditingController(text: service?.price.toString() ?? '');
    final duration = TextEditingController(text: service?.duration.toString() ?? '');
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<Service>(context: context,
        builder: (ctx) => darkDialog(
          title: Text(service == null ? 'Add Service' : 'Edit Service'),
          content: SingleChildScrollView(child: Form(key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Service Name'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Enter a name' : null),
                const SizedBox(height: 12),
                TextFormField(controller: price, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price (IQD)'),
                    validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Enter a positive price' : null),
                const SizedBox(height: 12),
                TextFormField(controller: duration, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Duration (minutes)'),
                    validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Enter minutes' : null),
              ]))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx, Service(id: service?.id, businessId: widget.businessId,
                  name: name.text.trim(), price: int.parse(price.text),
                  duration: int.parse(duration.text)));
            }, child: const Text('Save')),
          ],
        ));
    // Controllers belong to this dialog only.
    name.dispose(); price.dispose(); duration.dispose();
    if (result == null || !mounted) return;
    try {
      if (service == null) {
        await DatabaseHelper.instance.addService(result);
      } else {
        await DatabaseHelper.instance.updateService(result);
      }
      message('Service saved');
      await loadData();
    } catch (e) {message('Could not save service');}
  }

  Future<void> removeService(Service service) async {
    final yes = await showDialog<bool>(context: context,
        builder: (ctx) => darkDialog(title: const Text('Delete Service?'),
            content: Text('Delete ${service.name}? Existing bookings will stay in history.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(ctx, true),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFFF87171)),
                  child: const Text('Delete')),
            ]));
    if (yes != true || !mounted) return;
    try {
      await DatabaseHelper.instance.deleteService(service.id!, widget.businessId);
      message('Service deleted'); await loadData();
    } catch (e) {message('Could not delete service');}
  }

  TimeOfDay parseTime(String s) {
    final p = s.split(':');
    return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
  }
  String formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  int minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<void> saveHours(Map<String, dynamic> h, String opening,
      String closing, bool isOpen) async {
    try {
      await DatabaseHelper.instance.updateWorkingHours(
          businessId: widget.businessId, day: h['day'] as int,
          openingTime: opening, closingTime: closing, isOpen: isOpen);
      message('Working hours saved'); await loadData();
    } catch (e) {message('Could not save working hours');}
  }

  Future<void> editHours(Map<String, dynamic> h) async {
    TimeOfDay opening = parseTime(h['opening_time'] as String);
    TimeOfDay closing = parseTime(h['closing_time'] as String);
    final result = await showDialog<List<TimeOfDay>>(
        context: context, builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, change) => darkDialog(
          title: Text('Edit ${days[(h['day'] as int) - 1]}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(title: const Text('Opening'),
                subtitle: Text(formatTime(opening),
                    style: const TextStyle(color: Color(0xFFFBBF24))),
                onTap: () async {
                  final t = await showTimePicker(context: ctx, initialTime: opening,
                      builder: (c, child) => Theme(data: darkTheme, child: child!));
                  if (t != null && ctx.mounted) change(() => opening = t);
                }),
            ListTile(title: const Text('Closing'),
                subtitle: Text(formatTime(closing),
                    style: const TextStyle(color: Color(0xFFFBBF24))),
                onTap: () async {
                  final t = await showTimePicker(context: ctx, initialTime: closing,
                      builder: (c, child) => Theme(data: darkTheme, child: child!));
                  if (t != null && ctx.mounted) change(() => closing = t);
                }),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(onPressed: () {
              if (minutes(closing) <= minutes(opening)) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Closing must be after opening')));
                return;
              }
              Navigator.pop(ctx, [opening, closing]);
            }, child: const Text('Save')),
          ],
        )));
    if (result == null || !mounted) return;
    await saveHours(h, formatTime(result[0]), formatTime(result[1]), h['is_open'] == 1);
  }

  Color statusColor(String status) {
    switch (status) {
      case 'pending': return const Color(0xFFF59E0B);
      case 'confirmed': return const Color(0xFF34D399);
      case 'rejected': return const Color(0xFFF87171);
      default: return const Color(0xFF9CA3AF);
    }
  }

  Future<void> decideMembership(Map<String, dynamic> membership, bool accept) async {
    try {
      final updated = await DatabaseHelper.instance.decideGymMembership(
          membership['id'] as int, widget.businessId, accept);
      message(updated > 0 ? (accept ? 'Membership accepted' : 'Membership rejected')
          : 'Membership already updated');
      await loadData();
    } catch (e) {
      message('Could not update membership');
    }
  }

  Widget membershipOwnerCard(Map<String, dynamic> m) => darkCard(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(padding: const EdgeInsets.all(15), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(m['customer_name'] as String? ?? 'Customer',
              style: const TextStyle(color: Colors.white, fontSize: 17,
                  fontWeight: FontWeight.bold))),
          Text((m['status'] as String).toUpperCase(),
              style: TextStyle(color: statusColor(m['status'] as String), fontSize: 11)),
        ]),
        const SizedBox(height: 8),
        Text('Membership: ${m['service_name'] ?? 'Gym'} · ${m['plan']}',
            style: const TextStyle(color: Color(0xFFFBBF24))),
        Text('Start: ${m['start_date']}',
            style: const TextStyle(color: Color(0xFFD1D5DB))),
        Text('End: ${m['end_date']}',
            style: const TextStyle(color: Color(0xFFD1D5DB))),
        if (m['status'] == 'pending') ...[
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: ElevatedButton(onPressed: () => decideMembership(m, true),
                child: const Text('Accept'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton(onPressed: () => decideMembership(m, false),
                child: const Text('Reject'))),
          ]),
        ],
      ])));

  Widget bookingsTab() => (bookings.isEmpty && gymMemberships.isEmpty)
      ? const Center(child: Text('No bookings yet',
      style: TextStyle(color: Color(0xFF9CA3AF))))
      : ListView.builder(padding: const EdgeInsets.all(15), itemCount: gymMemberships.length + bookings.length,
      itemBuilder: (context, index) {
        if (index < gymMemberships.length) {
          return membershipOwnerCard(gymMemberships[index]);
        }
        final b = bookings[index - gymMemberships.length];
        final service = bookedServices[b.serviceId];
        return darkCard(margin: const EdgeInsets.only(bottom: 14),
            child: Padding(padding: const EdgeInsets.all(15), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(customerNames[b.customerId] ?? 'Customer',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold,
                        color: Colors.white))),
                Text(b.status.toUpperCase(), style: TextStyle(
                    fontSize: 11, color: statusColor(b.status), fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 8),
              Text('Service: ${service?.name ?? 'Service'}',
                  style: const TextStyle(color: Color(0xFFFBBF24))),
              Text('Date: ${b.date}', style: const TextStyle(color: Color(0xFFD1D5DB))),
              Text('Time: ${b.time}', style: const TextStyle(color: Color(0xFFD1D5DB))),
              Text('Price: ${b.bookedPrice ?? service?.price ?? 0} IQD',
                  style: const TextStyle(color: Color(0xFFD1D5DB))),
              if (b.status == 'pending') ...[
                const SizedBox(height: 13),
                Row(children: [
                  Expanded(child: ElevatedButton(onPressed: () => decide(b, true),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF34D399),
                          foregroundColor: const Color(0xFF111827)),
                      child: const Text('Accept'))),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton(onPressed: () => decide(b, false),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFF87171),
                          side: const BorderSide(color: Color(0xFFF87171))),
                      child: const Text('Reject'))),
                ]),
              ],
            ])));
      });

  Widget servicesTab() => Column(children: [
    Padding(padding: const EdgeInsets.all(14),
        child: ElevatedButton.icon(onPressed: () => serviceDialog(),
            icon: const Icon(Icons.add), label: const Text('Add New Service'))),
    Expanded(child: services.isEmpty ? const Center(child: Text('No services available',
        style: TextStyle(color: Color(0xFF9CA3AF))))
        : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: services.length, itemBuilder: (context, index) {
          final s = services[index];
          return darkCard(margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(leading: const Icon(Icons.design_services, color: Color(0xFFF59E0B)),
                  title: Text(s.name, style: const TextStyle(color: Colors.white)),
                  subtitle: Text('${s.price} IQD · ${s.duration} minutes',
                      style: const TextStyle(color: Color(0xFF9CA3AF))),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.edit_outlined, color: Color(0xFF9CA3AF)),
                        onPressed: () => serviceDialog(service: s)),
                    IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFFF87171)),
                        onPressed: () => removeService(s)),
                  ])));
        })),
  ]);

  Widget hoursTab() => ListView.builder(padding: const EdgeInsets.all(14),
      itemCount: hours.length, itemBuilder: (context, index) {
        final h = hours[index];
        final open = h['is_open'] == 1;
        return darkCard(margin: const EdgeInsets.only(bottom: 10),
            child: Padding(padding: const EdgeInsets.all(10),
                child: Column(children: [
                  Row(children: [
                    Expanded(child: Text(days[(h['day'] as int) - 1],
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold,
                            color: Colors.white))),
                    Switch(value: open,
                        activeColor: const Color(0xFF111827),
                        activeTrackColor: const Color(0xFFF59E0B),
                        onChanged: (value) => saveHours(h,
                            h['opening_time'] as String, h['closing_time'] as String, value)),
                  ]),
                  Row(children: [
                    Expanded(child: Text(open ? '${h['opening_time']} - ${h['closing_time']}' : 'Closed',
                        style: const TextStyle(color: Color(0xFF9CA3AF)))),
                    if (open) TextButton.icon(onPressed: () => editHours(h),
                        icon: const Icon(Icons.edit), label: const Text('Edit')),
                  ]),
                ])));
      });

  @override
  Widget build(BuildContext context) {
    final business = SampleBusinesses.getBusinessById(widget.businessId);
    return Theme(
      data: darkTheme,
      child: DefaultTabController(length: 3, child: Scaffold(
        appBar: AppBar(title: const Text('Owner Dashboard'), automaticallyImplyLeading: false,
            centerTitle: true,
            elevation: 0,
            backgroundColor: const Color(0xFF111827),
            foregroundColor: const Color(0xFFF59E0B),
            titleTextStyle: const TextStyle(fontSize: 20,
                fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)),
            actions: [
              IconButton(icon: const Icon(Icons.person_outline),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ProfileScreen(userId: widget.ownerId)))),
              IconButton(icon: const Icon(Icons.refresh), onPressed: loadData),
            ],
            bottom: const TabBar(labelColor: Color(0xFFF59E0B),
                unselectedLabelColor: Color(0xFF9CA3AF), indicatorColor: Color(0xFFF59E0B),
                tabs: [Tab(text: 'Bookings'), Tab(text: 'Services'), Tab(text: 'Hours')])),
        body: Column(children: [
          Container(width: double.infinity,
              decoration: const BoxDecoration(color: Color(0xFF1F2937),
                  border: Border(bottom: BorderSide(color: Color(0xFF374151)))),
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(business?['name'] ?? 'My Business',
                    style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold,
                        color: Color(0xFFFBBF24))),
                const Text('Manage appointments and services',
                    style: TextStyle(color: Color(0xFF9CA3AF))),
              ])),
          Expanded(child: loading ? const Center(child: CircularProgressIndicator()) :
          TabBarView(children: [bookingsTab(), servicesTab(), hoursTab()])),
        ]),
      )),
    );
  }
}