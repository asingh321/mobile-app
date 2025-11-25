// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// class ServiceSlotScreen extends StatefulWidget {
//   final int serviceId;
//   final int locationId;
//   final DateTime initialDate;

//   const ServiceSlotScreen({
//     super.key,
//     required this.serviceId,
//     required this.locationId,
//     required this.initialDate,
//   });

//   @override
//   State<ServiceSlotScreen> createState() => _ServiceSlotScreenState();
// }

// class _ServiceSlotScreenState extends State<ServiceSlotScreen> {
//   late DateTime _selectedDate;
//   late Future<List<String>> futureSlots;

//   @override
//   void initState() {
//     super.initState();
//     _selectedDate = widget.initialDate;
//     futureSlots = fetchSlots(_selectedDate);
//   }

//   Future<List<String>> fetchSlots(DateTime date) async {
//     final formattedDate =
//         "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

//     final url =
//         "http://10.0.2.2:8000/slots/by-service-location?service_ids=${widget.serviceId}&location_id=${widget.locationId}&slot_date=$formattedDate";

//     final response = await http.get(
//       Uri.parse(url),
//       headers: {"accept": "application/json"},
//     );

//     if (response.statusCode == 200) {
//       final List<dynamic> data = jsonDecode(response.body);
//       // Assume each item has "start_time" and "end_time"
//       return data
//           .map((s) => "${s['start_time']}-${s['end_time']}")
//           .cast<String>()
//           .toList();
//     } else {
//       throw Exception("Failed to load slots");
//     }
//   }

//   void _onDateSelected(DateTime date) {
//     setState(() {
//       _selectedDate = date;
//       futureSlots = fetchSlots(date);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Example: show 4 days from selected
//     final dates = List.generate(
//       4,
//       (i) => widget.initialDate.add(Duration(days: i)),
//     );

//     return Scaffold(
//       appBar: AppBar(title: const Text("Available Slots")),
//       body: Column(
//         children: [
//           // --- Date selector ---
//           Container(
//             height: 60,
//             padding: const EdgeInsets.symmetric(vertical: 10),
//             child: ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: dates.length,
//               itemBuilder: (context, index) {
//                 final date = dates[index];
//                 final isSelected = _selectedDate.day == date.day;
//                 return GestureDetector(
//                   onTap: () => _onDateSelected(date),
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(horizontal: 8),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 10,
//                     ),
//                     decoration: BoxDecoration(
//                       color: isSelected ? Colors.deepPurple : Colors.grey[300],
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Center(
//                       child: Text(
//                         "${date.day}",
//                         style: TextStyle(
//                           fontSize: 18,
//                           color: isSelected ? Colors.white : Colors.black,
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),

//           const Divider(),

//           // --- Slot list ---
//           Expanded(
//             child: FutureBuilder<List<String>>(
//               future: futureSlots,
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 } else if (snapshot.hasError) {
//                   return Center(child: Text("Error: ${snapshot.error}"));
//                 } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                   return const Center(child: Text("No slots available"));
//                 } else {
//                   final slots = snapshot.data!;
//                   return GridView.builder(
//                     padding: const EdgeInsets.all(12),
//                     gridDelegate:
//                         const SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount: 2, // two columns
//                           crossAxisSpacing: 10,
//                           mainAxisSpacing: 10,
//                           childAspectRatio: 2.5,
//                         ),
//                     itemCount: slots.length,
//                     itemBuilder: (context, index) {
//                       final slot = slots[index];
//                       return GestureDetector(
//                         onTap: () {
//                           // TODO: handle booking action
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(content: Text("Selected slot: $slot")),
//                           );
//                         },
//                         child: Container(
//                           decoration: BoxDecoration(
//                             border: Border.all(color: Colors.deepPurple),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Center(
//                             child: Text(
//                               slot,
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 }
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// class ServiceSlotScreen extends StatefulWidget {
//   final int serviceId;
//   final int locationId;
//   final DateTime initialDate;

//   const ServiceSlotScreen({
//     super.key,
//     required this.serviceId,
//     required this.locationId,
//     required this.initialDate,
//   });

//   @override
//   State<ServiceSlotScreen> createState() => _ServiceSlotScreenState();
// }

// class _ServiceSlotScreenState extends State<ServiceSlotScreen> {
//   late DateTime _selectedDate;
//   late Future<List<String>> futureSlots;

//   @override
//   void initState() {
//     super.initState();
//     _selectedDate = widget.initialDate;
//     futureSlots = fetchSlots(_selectedDate);
//   }

//   Future<List<String>> fetchSlots(DateTime date) async {
//     final formattedDate =
//         "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

//     final url =
//         "http://10.0.2.2:8000/slots/by-service-location?service_ids=${widget.serviceId}&location_id=${widget.locationId}&slot_date=$formattedDate";

//     final response = await http.get(
//       Uri.parse(url),
//       headers: {"accept": "application/json"},
//     );

//     if (response.statusCode == 200) {
//       final List<dynamic> data = jsonDecode(response.body);
//       // Assume each item has "start_time" and "end_time"
//       return data
//           .map((s) => "${s['start_time']}-${s['end_time']}")
//           .cast<String>()
//           .toList();
//     } else {
//       throw Exception("Failed to load slots");
//     }
//   }

//   void _onDateSelected(DateTime date) {
//     setState(() {
//       _selectedDate = date;
//       futureSlots = fetchSlots(date);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Example: show 4 days from selected
//     final dates = List.generate(
//       4,
//       (i) => widget.initialDate.add(Duration(days: i)),
//     );

//     return Scaffold(
//       appBar: AppBar(title: const Text("Available Slots")),
//       body: Column(
//         children: [
//           // --- Date selector ---
//           Container(
//             height: 60,
//             padding: const EdgeInsets.symmetric(vertical: 10),
//             child: ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: dates.length,
//               itemBuilder: (context, index) {
//                 final date = dates[index];
//                 final isSelected = _selectedDate.day == date.day;
//                 return GestureDetector(
//                   onTap: () => _onDateSelected(date),
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(horizontal: 8),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 10,
//                     ),
//                     decoration: BoxDecoration(
//                       color: isSelected ? Colors.deepPurple : Colors.grey[300],
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Center(
//                       child: Text(
//                         "${date.day}",
//                         style: TextStyle(
//                           fontSize: 18,
//                           color: isSelected ? Colors.white : Colors.black,
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),

//           const Divider(),

//           // --- Slot list ---
//           Expanded(
//             child: FutureBuilder<List<String>>(
//               future: futureSlots,
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 } else if (snapshot.hasError) {
//                   return Center(child: Text("Error: ${snapshot.error}"));
//                 } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                   return const Center(child: Text("No slots available"));
//                 } else {
//                   final slots = snapshot.data!;
//                   return GridView.builder(
//                     padding: const EdgeInsets.all(12),
//                     gridDelegate:
//                         const SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount: 2, // two columns
//                           crossAxisSpacing: 10,
//                           mainAxisSpacing: 10,
//                           childAspectRatio: 2.5,
//                         ),
//                     itemCount: slots.length,
//                     itemBuilder: (context, index) {
//                       final slot = slots[index];
//                       return GestureDetector(
//                         onTap: () {
//                           // TODO: handle booking action
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(content: Text("Selected slot: $slot")),
//                           );
//                         },
//                         child: Container(
//                           decoration: BoxDecoration(
//                             border: Border.all(color: Colors.deepPurple),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Center(
//                             child: Text(
//                               slot,
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 }
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:wellness_app/components/custom_menu_scaffold.dart';
import 'package:intl/intl.dart';
import 'package:wellness_app/config.dart'; // Add this at the top
import 'package:wellness_app/services/auth_storage_service.dart';

class SlotScreen extends StatefulWidget {
  final int serviceId;
  final int locationId;
  final DateTime initialDate;

  const SlotScreen({
    super.key,
    required this.serviceId,
    required this.locationId,
    required this.initialDate,
  });

  @override
  State<SlotScreen> createState() => _SlotScreenState();
}

class _SlotScreenState extends State<SlotScreen> {
  final AuthStorageService _authStorage = AuthStorageService();
  late DateTime selectedDate;
  List<dynamic> slots = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate;
    fetchSlots();
  }

  Future<void> fetchSlots() async {
    setState(() => isLoading = true); // Start loading

    try {
      final formattedDate =
          "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
      final response = await http.get(
        Uri.parse(
          "${AppConfig.baseUrl}/slots/by-service-location?service_ids=${widget.serviceId}&location_id=${widget.locationId}&slot_date=$formattedDate",
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("✅ Slot API Response: $data");

        setState(() {
          slots = data['slots'] ?? [];
          isLoading = false; // ✅ stop loading here
        });

        print("🟢 Total slots loaded: ${slots.length}");
      } else {
        print("❌ Failed to fetch slots: ${response.statusCode}");
        setState(() => isLoading = false); // ✅ stop loading on error
      }
    } catch (e) {
      print("⚠️ Error fetching slots: $e");
      setState(() => isLoading = false); // ✅ stop loading on exception
    }

    // ✅ Use this inside your date list widget
  }

  @override
  Widget build(BuildContext context) {
    return CustomMenuScaffold(
      body: Column(
        children: [
          Column(
            children: [
              Container(
                margin: const EdgeInsets.all(12), // space around
                padding: const EdgeInsets.all(12), // inner padding
                decoration: BoxDecoration(
                  color: Colors.purple[100], // ✅ background color
                  borderRadius: BorderRadius.circular(16), // ✅ round corners
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3), // subtle shadow
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Selected Date Display
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        DateFormat("dd - MMM - yyyy").format(selectedDate),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    // Horizontal Date Picker
                    SizedBox(
                      height: 60,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 7,
                        itemBuilder: (context, index) {
                          final date = widget.initialDate.add(
                            Duration(days: index),
                          );
                          final isSelected =
                              date.day == selectedDate.day &&
                              date.month == selectedDate.month &&
                              date.year == selectedDate.year;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedDate = date;
                              });
                              fetchSlots();
                            },
                            child: Container(
                              width: 50,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.deepPurple
                                    : Colors.grey[300],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                "${date.day}",
                                style: TextStyle(
                                  fontSize: 15,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ⏰ Slot Grid
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : slots.isEmpty
                ? const Center(child: Text("No slots available"))
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // 2 columns
                          crossAxisSpacing: 5,
                          mainAxisSpacing: 5,
                          childAspectRatio: 4.0, // Adjust aspect ratio
                        ),
                    itemCount: slots.length,
                    itemBuilder: (context, index) {
                      final slot = slots[index];
                      return GestureDetector(
                        onTap: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Confirm Booking"),
                              content: Text(
                                "Do you want to book this slot?\n${slot['start_time']} - ${slot['end_time']}",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text("Cancel"),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text("Confirm"),
                                ),
                              ],
                            ),
                          );

                          if (confirm != null && confirm) {
                            await bookSlot(slot);
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.deepPurple[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "${slot['start_time']} - ${slot['end_time']}",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: slot['is_booked']
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      title: 'Book Your Spot',
    );
  }

  Future<void> bookSlot(Map<String, dynamic> slot) async {
    try {
      final url = "${AppConfig.baseUrl}/bookings/";

      print("Booking URL: $url");

      final user = await _authStorage.getUser();
      final int? userId = user?.id;

      if (userId == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("User not logged in")));
        return;
      }

      // Payload for booking
      final payload = {
        "user_id": userId,
        "slot_id": slot['slot_id'],
        "location_id": slot['location_id'],
        "service_id": slot['service_id'],
        "guest_id": 0, // Optional if booking for a guest
        "room_id": slot['room_id'],
      };

      print("Booking Payload: $payload");

      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Booking confirmed!")));
        await fetchSlots(); // Refresh slots after successful booking
      } else {
        // Decode the response safely
        String errorMessage;
        try {
          final responseBody = jsonDecode(response.body);
          errorMessage =
              responseBody['detail'] ??
              responseBody['message'] ??
              responseBody.toString();
        } catch (_) {
          errorMessage = response.body.toString();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to book slot: $errorMessage")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("An error occurred: $e")));
    }
  }
}
