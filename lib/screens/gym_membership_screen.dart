import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/service.dart';

class GymMembershipScreen extends StatefulWidget {
  final int customerId;
  final String businessId;
  final Service service;

  const GymMembershipScreen({
    super.key,
    required this.customerId,
    required this.businessId,
    required this.service,
  });

  @override
  State<GymMembershipScreen> createState() => _GymMembershipScreenState();
}

class _GymMembershipScreenState extends State<GymMembershipScreen> {
  String plan = '15 days';
  DateTime startDate = DateTime(DateTime.now().year,
      DateTime.now().month, DateTime.now().day);
  bool saving = false;

  DateTime get endDate {
    if (plan == '15 days') {
      return startDate.add(const Duration(days: 14));
    }
    final nextMonthFirstDay = DateTime(startDate.year, startDate.month + 1, 1);
    final nextMonthLastDay = DateTime(startDate.year, startDate.month + 2, 0).day;
    final matchingDay = startDate.day <= nextMonthLastDay
        ? startDate.day : nextMonthLastDay;
    final anniversary = DateTime(nextMonthFirstDay.year,
        nextMonthFirstDay.month, matchingDay);
    return anniversary.subtract(const Duration(days: 1));
  }

  String formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> selectStartDate() async {
    final today = DateTime.now();
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate.isBefore(first) ? first : startDate,
      firstDate: first,
      lastDate: first.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFF59E0B),
            onPrimary: Color(0xFF111827),
            surface: Color(0xFF1F2937),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) setState(() => startDate = picked);
  }

  Future<void> submit() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await DatabaseHelper.instance.addGymMembership(
        customerId: widget.customerId,
        businessId: widget.businessId,
        serviceId: widget.service.id!,
        startDate: startDate,
        endDate: endDate,
        plan: plan,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1F2937),
          title: const Text('Membership Requested',
              style: TextStyle(color: Color(0xFFFBBF24))),
          content: Text(
            '${widget.service.name}\n$plan\n'
                'Start: ${formatDate(startDate)}\n'
                'End: ${formatDate(endDate)}\n\n'
                'Pending gym owner approval. Confirm the membership fee with the gym.',
            style: const TextStyle(color: Colors.white),
          ),
          actions: [TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          )],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
      ));
    } finally {
      if (mounted) setState(() => saving = false);
    }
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
        surface: Color(0xFF111827),
      ),
    ),
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Gym Membership'),
        backgroundColor: const Color(0xFF111827),
        foregroundColor: const Color(0xFFF59E0B),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            color: const Color(0xFF1F2937),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Fit Zone Gym', style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold,
                      color: Color(0xFFFBBF24))),
                  const SizedBox(height: 8),
                  Text('Service: ${widget.service.name}',
                      style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 8),
                  const Text('Membership fee: Confirm with gym',
                      style: TextStyle(color: Color(0xFFD1D5DB))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Choose Membership', style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          RadioListTile<String>(
            value: '15 days',
            groupValue: plan,
            activeColor: const Color(0xFFF59E0B),
            title: const Text('15 Days'),
            onChanged: (value) => setState(() => plan = value!),
          ),
          RadioListTile<String>(
            value: '1 month',
            groupValue: plan,
            activeColor: const Color(0xFFF59E0B),
            title: const Text('1 Month'),
            onChanged: (value) => setState(() => plan = value!),
          ),
          const SizedBox(height: 18),
          const Text('Choose Start Date', style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: saving ? null : selectStartDate,
            icon: const Icon(Icons.calendar_month),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFF59E0B),
              side: const BorderSide(color: Color(0xFFF59E0B)),
              minimumSize: const Size.fromHeight(50),
            ),
            label: Text(formatDate(startDate)),
          ),
          const SizedBox(height: 14),
          Card(
            color: const Color(0xFF1F2937),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Start: ${formatDate(startDate)}',
                      style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('End: ${formatDate(endDate)}',
                      style: const TextStyle(color: Color(0xFFFBBF24),
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Membership covers the dates shown. It does not reserve a specific daily time slot.',
                      style: TextStyle(color: Color(0xFF9CA3AF))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: saving ? null : submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: const Color(0xFF111827),
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(saving ? 'Saving...' : 'Request Membership'),
          ),
          const SizedBox(height: 12),
          const Text('The owner must approve the membership.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF9CA3AF))),
        ],
      ),
    ),
  );
}
