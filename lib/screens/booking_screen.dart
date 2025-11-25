import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:wellness_app/config.dart';
import 'package:wellness_app/screens/login_screen.dart';
import 'package:wellness_app/services/auth_storage_service.dart';

class BookingScreen extends StatefulWidget {
  final String title;

  const BookingScreen({super.key, required this.title});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> bookedBookings = [];
  List<dynamic> cancelledBookings = [];
  bool isLoading = true;

  final _authStorage = AuthStorageService(); // ✅ no need for "final type" here

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initData(); // ✅ load everything cleanly
  }

  Future<void> _initData() async {
    final user = await _authStorage.getUser();
    if (!mounted) return;

    if (user == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen(title: 'Login')),
      );
      return;
    }

    setState(() {});

    await _fetchBookings(user.id); // ✅ safe, id is available
  }

  Future<void> _fetchBookings(int userId) async {
    setState(() => isLoading = true);

    final res = await http.get(
      Uri.parse("${AppConfig.baseUrl}/bookings/?user_id=$userId"),
    );

    if (res.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(res.body);
      final List<dynamic> allBookings = data['bookings']; // ✅ extract the list
      print(allBookings);
      setState(() {
        bookedBookings = allBookings
            .where((b) => b['status'] == 'booked')
            .toList();
        cancelledBookings = allBookings
            .where((b) => b['status'] == 'cancelled')
            .toList();
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
      debugPrint("❌ Error fetching bookings: ${res.body}");
    }
  }

  Widget _buildBookingList(List<dynamic> bookings) {
    if (bookings.isEmpty) {
      return const Center(child: Text("No bookings found"));
    }

    final now = DateTime.now();

    return ListView.builder(
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        final slotDate = DateTime.parse(booking['slot_date']);
        final isUpcoming = slotDate.isAfter(now);

        return Card(
          margin: const EdgeInsets.all(8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Service title
                    Expanded(
                      child: Text(
                        "${booking['service_category']}: ${booking['service_name']}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Upcoming / Past pill badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isUpcoming ? Colors.green : Colors.grey,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isUpcoming ? "Upcoming" : "Past",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                Text(
                  "Date: ${booking['slot_date']}",
                  style: const TextStyle(color: Colors.black87),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildBookingList(bookedBookings),
                _buildBookingList(cancelledBookings),
              ],
            ),
      bottomNavigationBar: Material(
        color: Theme.of(context).primaryColor,
        child: TabBar(
          controller: _tabController,
          labelColor: Colors.white, // active tab text color
          unselectedLabelColor: Colors.white70, // inactive tab text color
          indicatorColor: Colors.white, // underline indicator
          tabs: const [
            Tab(text: "Booked"),
            Tab(text: "Cancelled"),
          ],
        ),
      ),
    );
  }
}
