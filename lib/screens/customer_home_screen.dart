import 'package:flutter/material.dart';
import '../data/sample_businesses.dart';
import 'business_details_screen.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  final int userId;
  final String userName;

  const CustomerHomeScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  String search = '';
  String category = 'All';

  final categories = ['All', 'Barber', 'Clinic', 'Salon', 'Gym'];
  final searchController = TextEditingController();

  // Category pictures
  String categoryImage(String value) {
    switch (value.toLowerCase()) {
      case 'barber':
        return 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=400';

      case 'clinic':
        return 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=400';

      case 'salon':
        return 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=400';

      case 'gym':
        return 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400';

      default:
        return 'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=400';
    }
  }

  // Display local and online pictures
  Widget displayPicture(
      String path, {
        double height = 100,
        double? width,
      }) {
    if (path.startsWith('assets/')) {
      return Image.asset(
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
    }

    return Image.network(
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
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openTab(int index) {
    if (index == 0) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => index == 1
            ? MyBookingsScreen(customerId: widget.userId)
            : ProfileScreen(userId: widget.userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final businesses = SampleBusinesses.businesses.where((b) {
      final businessCategory =
      (b['category'] ?? '').toString().toLowerCase();

      final allowedCategory = [
        'barber',
        'clinic',
        'salon',
        'gym',
      ].contains(businessCategory);

      return allowedCategory &&
          (category == 'All' ||
              businessCategory == category.toLowerCase()) &&
          b['name']!.toLowerCase().contains(search.toLowerCase());
    }).toList();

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
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1F2937),
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
          prefixIconColor: const Color(0xFF9CA3AF),
          suffixIconColor: const Color(0xFF9CA3AF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF374151)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF374151)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFF59E0B), width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF59E0B),
            foregroundColor: const Color(0xFF111827),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF111827),
          selectedItemColor: Color(0xFFF59E0B),
          unselectedItemColor: Color(0xFF9CA3AF),
          type: BottomNavigationBarType.fixed,
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('BookEasy'),
          automaticallyImplyLeading: false,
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

        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 0,
          onTap: openTab,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month),
              label: 'My Bookings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),

        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Hello, ${widget.userName} 👋',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const Text(
              'Find and book your next appointment',
              style: TextStyle(color: Color(0xFF9CA3AF)),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search businesses...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    setState(() => search = '');
                  },
                ),
              ),
              onChanged: (text) => setState(() => search = text),
            ),

            const SizedBox(height: 20),

            const Text(
              'Categories',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 10),

            // Category pictures
            SizedBox(
              height: 92,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: categories.map((c) {
                  final selected = category == c;

                  return GestureDetector(
                    onTap: () => setState(() => category = c),
                    child: Container(
                      width: 75,
                      margin: const EdgeInsets.only(right: 9),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF2A2415)
                            : const Color(0xFF1F2937),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFF374151),
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Column(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: displayPicture(
                                    categoryImage(c),
                                    width: double.infinity,
                                  ),
                                ),
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                c,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                  color: selected
                                      ? const Color(0xFFFBBF24)
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Available Businesses',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 10),

            if (businesses.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    'No businesses found',
                    style: TextStyle(color: Color(0xFF9CA3AF)),
                  ),
                ),
              ),

            // Business cards with category pictures
            for (final business in businesses)
              Card(
                margin: const EdgeInsets.only(bottom: 14),
                clipBehavior: Clip.antiAlias,
                color: const Color(0xFF1F2937),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF374151)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: displayPicture(
                          categoryImage(business['category'] ?? ''),
                          height: 110,
                          width: 110,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              business['name']!,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              '${business['category']} · ${business['location']}',
                              style: const TextStyle(
                                color: Color(0xFFFBBF24),
                              ),
                            ),

                            const SizedBox(height: 10),

                            ElevatedButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BusinessDetailsScreen(
                                    businessId: business['id']!,
                                    customerId: widget.userId,
                                  ),
                                ),
                              ),
                              child: const Text('View Services'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}