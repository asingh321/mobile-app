import 'package:flutter/material.dart';
import 'package:wellness_app/screens/booking_screen.dart';
import 'package:wellness_app/screens/classes_screen.dart';
import 'package:wellness_app/screens/profile_screen.dart';
import 'package:wellness_app/screens/therapy_screen.dart';
import 'package:wellness_app/screens/treatment_screen.dart';
import 'package:wellness_app/services/auth_storage_service.dart';
import 'package:wellness_app/screens/home_screen.dart';
import 'package:wellness_app/screens/login_screen.dart';

class CustomMenuScaffold extends StatefulWidget {
  final String title;
  final Widget body;
  final int selectedIndex; // ✅ NEW

  const CustomMenuScaffold({
    super.key,
    required this.title,
    required this.body,
    this.selectedIndex = 0, // ✅ default 0
  });

  @override
  State<CustomMenuScaffold> createState() => _CustomMenuScaffoldState();
}

class _CustomMenuScaffoldState extends State<CustomMenuScaffold> {
  final AuthStorageService _authStorage = AuthStorageService();
  late int _selectedIndex; // ✅ late instead of hardcoded 0

  final List<Map<String, dynamic>> _menuItems = [
    {"icon": Icons.home, "label": "Home", "route": "/home"},
    {"icon": Icons.healing, "label": "Treatments", "route": "/treatments"},
    {"icon": Icons.favorite_border, "label": "Therapy", "route": "/therapy"},
    {"icon": Icons.accessibility_new, "label": "Classes", "route": "/Classes"},
    {"icon": Icons.calendar_today, "label": "Booking", "route": "/Booking"},
    // {"icon": Icons.person, "label": "Profile", "route": "/profile"},
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex; // ✅ initialize here
  }

  Future<void> _onItemTapped(int index) async {
    setState(() {
      _selectedIndex = index; // ✅ set from widget
    });

    if (_menuItems[index]['label'] == "Home") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(title: 'Home'),
        ),
      );
    } else if (_menuItems[index]['label'] == "Treatments") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => CustomMenuScaffold(
            title: 'Treatments',
            body: const TreatmentScreen(),
            selectedIndex: 1, // ✅ keep Treatments active
          ),
        ),
      );
    } else if (_menuItems[index]['label'] == "Therapy") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => CustomMenuScaffold(
            title: 'Therapy',
            body: const TherapyScreen(),
            selectedIndex: 2, // ✅ keep Treatments active
          ),
        ),
      );
    } else if (_menuItems[index]['label'] == "Classes") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => CustomMenuScaffold(
            title: 'Classes',
            body: const ClassesScreen(),
            selectedIndex: 3, // ✅ keep Treatments active
          ),
        ),
      );
    } else if (_menuItems[index]['label'] == "Booking") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => CustomMenuScaffold(
            title: 'Booking',
            body: const BookingScreen(title: 'Booking'),
            selectedIndex: 4, // ✅ keep Inbox active
          ),
        ),
      );
      // } else if (_menuItems[index]['label'] == "Profile") {
      //   final user = await _authStorage.getUser();
      //   final int? userId = user?.id;

      //   Navigator.pushReplacement(
      //     // ignore: use_build_context_synchronously
      //     context,
      //     MaterialPageRoute(
      //       builder: (context) => CustomMenuScaffold(
      //         title: 'Profile',
      //         body: ProfileScreen(title: 'Profile', userId: userId ?? 0),
      //         selectedIndex: 3, // ✅ keep Profile active
      //       ),
      //     ),
      //   );
    } else {
      Navigator.pushReplacementNamed(context, _menuItems[index]['route']);
    }
  }

  Widget _drawerMenuLink(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(12), // ✅ round top left
        topRight: Radius.circular(12), // ✅ round top right
      ),
      child: Container(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 20,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      drawer: SizedBox(
        width: screenWidth,
        child: Drawer(
          backgroundColor: Color(0xFFAB47BC).withValues(alpha: 0.5),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _drawerMenuLink('My Profile', () async {
                          Navigator.pop(context);
                          final user = await _authStorage.getUser();
                          final int? userId = user?.id;
                          Navigator.pushReplacement(
                            // ignore: use_build_context_synchronously
                            context,
                            MaterialPageRoute(
                              builder: (context) => CustomMenuScaffold(
                                title: 'Profile',
                                body: ProfileScreen(
                                  title: 'Profile',
                                  userId: userId ?? 0,
                                ),
                                selectedIndex: 3, // ✅ keep Profile active
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        _drawerMenuLink('Settings', () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, '/settings');
                        }),
                        const SizedBox(height: 10),
                        _drawerMenuLink('Help', () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, '/help');
                        }),
                        const SizedBox(height: 10),
                        _drawerMenuLink('Logout', () async {
                          await _authStorage
                              .clearLoginData(); // Clear secure storage
                          Navigator.pop(context); // Close the drawer
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginScreen(title: ''),
                            ),
                            (route) => false,
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 28,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      appBar: AppBar(
        centerTitle: true,
        leading: Builder(
          builder: (innerContext) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(innerContext).openDrawer();
            },
          ),
        ),
        title: Text(widget.title),
      ),

      body: widget.body,

      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20), // ✅ adjust curve size
          topRight: Radius.circular(20),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color.fromARGB(
            255,
            255,
            255,
            255,
          ), // ✅ will now respect rounded corners
          selectedItemColor: Color(0xFFAB47BC),
          unselectedItemColor: Color(0xFFFFC107),
          items: _menuItems
              .map(
                (item) => BottomNavigationBarItem(
                  icon: Icon(item['icon'] as IconData),
                  label: item['label'] as String,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
