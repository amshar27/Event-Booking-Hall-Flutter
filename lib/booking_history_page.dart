import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'edit_booking_page.dart';
import 'package:intl/intl.dart'; // for date parsing

class BookingHistoryPage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const BookingHistoryPage({Key? key, required this.userData}) : super(key: key);

  @override
  State<BookingHistoryPage> createState() => _BookingHistoryPageState();
}

class _BookingHistoryPageState extends State<BookingHistoryPage> {
  List<Map<String, dynamic>> _currentBookings = [];
  List<Map<String, dynamic>> _pastBookings = [];

  @override
  void initState() {
    super.initState();
    _loadUserBookings();
  }

  void _loadUserBookings() async {
    try {
      final allBookings = await DatabaseHelper.getBookings();
      final userId = widget.userData['userid'];
      final userBookings = allBookings.where((b) => b['userid'] == userId).toList();

      final now = DateTime.now();
      final List<Map<String, dynamic>> current = [];
      final List<Map<String, dynamic>> past = [];

      for (var booking in userBookings) {
        final eventDateStr = booking['eventdate'];
        if (eventDateStr == null) {
          past.add(booking); // fallback if missing
          continue;
        }

        try {
          final eventDate = DateFormat('yyyy-MM-dd').parse(eventDateStr);
          if (eventDate.isBefore(now)) {
            past.add(booking);
          } else {
            current.add(booking);
          }
        } catch (_) {
          past.add(booking); // fallback if parse fails
        }
      }

      setState(() {
        _currentBookings = current;
        _pastBookings = past;
      });
    } catch (e) {
      print("Error loading booking history: $e");
    }
  }

  void _editBooking(Map<String, dynamic> booking) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingManagementPage(bookingId: booking['bookid']),
      ),
    );
    _loadUserBookings();
  }

  Widget _buildBookingCard(Map<String, dynamic> booking, {bool editable = false}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hall: ${booking['halltype'] ?? 'Unknown'}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text("Booking Date: ${booking['bookdate'] ?? 'N/A'}"),
            Text("Booking Time: ${booking['booktime'] ?? 'N/A'}"),
            const SizedBox(height: 8),
            Text("Event Date: ${booking['eventdate'] ?? 'N/A'}"),
            Text("Event Time: ${booking['eventtime'] ?? 'N/A'}"),
            const SizedBox(height: 8),
            Text("Add-On Items: ${booking['additem'] ?? 'None'}"),
            Text("Total Price: RM ${booking['price']?.toStringAsFixed(2) ?? '0.00'}"),
            if (editable) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: () => _editBooking(booking),
                  icon: const Icon(Icons.edit),
                  label: const Text("Edit"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple[50],
      appBar: AppBar(
        title: const Text("Booking History"),
        backgroundColor: const Color.fromARGB(255, 151, 42, 115),
        foregroundColor: Colors.white,
      ),
      body: (_currentBookings.isEmpty && _pastBookings.isEmpty)
          ? const Center(child: Text("No booking history found."))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_currentBookings.isNotEmpty) ...[
                    const Text("Upcoming / Current Bookings", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ..._currentBookings.map((b) => _buildBookingCard(b, editable: true)).toList(),
                    const SizedBox(height: 32),
                  ],
                  if (_pastBookings.isNotEmpty) ...[
                    const Text("Past Bookings", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ..._pastBookings.map((b) => _buildBookingCard(b)).toList(),
                  ],
                ],
              ),
            ),
    );
  }
}
