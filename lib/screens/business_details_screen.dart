
import 'package:flutter/material.dart';
import '../data/sample_businesses.dart';
import '../data/service_pictures.dart';
import '../database/database_helper.dart';
import '../models/service.dart';
import 'booking_screen.dart';

class BusinessDetailsScreen extends StatefulWidget {
  final String businessId;
  final int customerId;

  const BusinessDetailsScreen({
    super.key,
    required this.businessId,
    required this.customerId,
  });

  @override
  State<BusinessDetailsScreen> createState() =>
      _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState
    extends State<BusinessDetailsScreen> {
  List<Service> services = [];
  Service? selectedService;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadServices();
  }

  Future<void> loadServices() async {
    try {
      final items = await DatabaseHelper.instance
          .getServices(widget.businessId);

      if (!mounted) return;

      setState(() {
        services = items;
        selectedService = null;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load services'),
        ),
      );
    }
  }

  Widget displayPicture(
      String path, {
        double? height,
        double? width,
        BorderRadius? borderRadius,
      }) {
    final image = path.startsWith('http')
        ? Image.network(
      path,
      height: height,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: width,
          color: const Color(0xFF374151),
        );
      },
    )
        : Image.asset(
      path,
      height: height,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: width,
          color: const Color(0xFF374151),
        );
      },
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: image,
      );
    }

    return image;
  }

  @override
  Widget build(BuildContext context) {
    final business =
    SampleBusinesses.getBusinessById(widget.businessId);

    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF111827),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF59E0B),
          onPrimary: Color(0xFF111827),
          surface: Color(0xFF111827),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF59E0B),
            foregroundColor: const Color(0xFF111827),
            disabledBackgroundColor: const Color(0xFF374151),
            disabledForegroundColor: const Color(0xFF9CA3AF),
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      child: business == null
          ? Scaffold(
        appBar: AppBar(
          title: const Text('Business Details'),
          centerTitle: true,
          elevation: 0,
          backgroundColor: const Color(0xFF111827),
          foregroundColor: const Color(0xFFF59E0B),
          titleTextStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF59E0B),
          ),
        ),
        body: const Center(
          child: Text(
            'Business not found',
            style: TextStyle(color: Color(0xFF9CA3AF)),
          ),
        ),
      )
          : Scaffold(
        appBar: AppBar(
          title: const Text('Business Details'),
          centerTitle: true,
          elevation: 0,
          backgroundColor: const Color(0xFF111827),
          foregroundColor: const Color(0xFFF59E0B),
          titleTextStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF59E0B),
          ),
        ),
        body: loading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : ListView(
          children: [
            displayPicture(
              business['image']!,
              height: 220,
              width: double.infinity,
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.stretch,
                children: [
                  Text(
                    business['name']!,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${business['category']} · ${business['location']}',
                    style: const TextStyle(
                      color: Color(0xFFFBBF24),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    business['description']!,
                    style: const TextStyle(
                      color: Color(0xFFD1D5DB),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Available Services',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'Select a service to book',
                    style: TextStyle(
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (services.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No services available',
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ),
                  for (final service in services)
                    Card(
                      color: selectedService?.id ==
                          service.id
                          ? const Color(0xFF2A2415)
                          : const Color(0xFF1F2937),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(16),
                        side: BorderSide(
                          color: selectedService?.id ==
                              service.id
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFF374151),
                          width: selectedService?.id ==
                              service.id
                              ? 1.5
                              : 1,
                        ),
                      ),
                      child: ListTile(
                        onTap: () => setState(
                              () => selectedService = service,
                        ),
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        leading: displayPicture(
                          ServicePictures.getPicture(
                            widget.businessId,
                            service.name,
                          ),
                          height: 56,
                          width: 56,
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        title: Text(
                          service.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${service.duration} min · ${service.price} IQD',
                          style: const TextStyle(
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                        trailing: Icon(
                          selectedService?.id == service.id
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: const Color(0xFFF59E0B),
                        ),
                      ),
                    ),
                  if (selectedService != null) ...[
                    const SizedBox(height: 14),
                    Card(
                      color: const Color(0xFF1F2937),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(16),
                        side: const BorderSide(
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Selected Service',
                              style: TextStyle(
                                color: Color(0xFFFBBF24),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              selectedService!.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${selectedService!.duration} min · ${selectedService!.price} IQD',
                              style: const TextStyle(
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    icon: const Icon(
                      Icons.calendar_month,
                    ),
                    onPressed: selectedService == null
                        ? null
                        : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            BookingScreen(
                              customerId:
                              widget.customerId,
                              businessId:
                              widget.businessId,
                              service:
                              selectedService!,
                            ),
                      ),
                    ),
                    label: const Text('Book Now'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
