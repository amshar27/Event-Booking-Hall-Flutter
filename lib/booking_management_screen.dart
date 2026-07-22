import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'edit_booking_screen.dart';

class BookingManagementScreen extends StatefulWidget {
  final Map<String, dynamic> adminData;

  const BookingManagementScreen({Key? key, required this.adminData}) : super(key: key);

  @override
  _BookingManagementScreenState createState() => _BookingManagementScreenState();
}

class _BookingManagementScreenState extends State<BookingManagementScreen> {
  List<Map<String, dynamic>> _allBookings = [];
  List<Map<String, dynamic>> _filteredBookings = [];
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBookings();
    _searchController.addListener(_onSearchChanged);
  }

  void _loadBookings() async {
    try {
      final bookings = await DatabaseHelper.getAllBookings();
      setState(() {
        _allBookings = bookings;
        _filteredBookings = bookings;
      });
    } catch (e) {
      print("Error loading bookings: $e");
    }
  }

  void _onSearchChanged() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredBookings = _allBookings.where((booking) {
        final name = (booking['name']?.toString() ?? '').toLowerCase();
        return name.contains(query);
      }).toList();
    });
  }

  void _editBooking(Map<String, dynamic> booking) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditBookingScreen(
          bookingId: booking['bookid'],
          initialData: booking,
        ),
      ),
    );
    _loadBookings();
  }

  void _deleteBooking(int bookid) async {
    try {
      await DatabaseHelper.deleteBooking(bookid);
      _loadBookings();
    } catch (e) {
      print("Error deleting booking: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color.fromARGB(255, 151, 42, 115);

    return Scaffold(
      appBar: AppBar(
        title: Text('Booking Management - ${widget.adminData['username']}'),
        backgroundColor: primaryColor,
        automaticallyImplyLeading: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by name',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: _filteredBookings.isEmpty
                ? const Center(child: Text('No bookings found'))
                : ListView.builder(
                    itemCount: _filteredBookings.length,
                    itemBuilder: (context, index) {
                      final booking = _filteredBookings[index];

                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          title: Text(
                            booking['name'] ?? 'No Name',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hall: ${booking['halltype'] ?? 'No Hall'}',
                                style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Booking Date: ${booking['bookdate'] ?? 'No Date'}           Booking Time: ${booking['booktime'] ?? 'No Time'}',
                                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Event Date: ${booking['eventdate'] ?? 'No Date'}                    Event Time: ${booking['eventtime'] ?? 'No Time'}',
                                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                color: Colors.blueAccent,
                                onPressed: () {
                                  final bookingId = booking['bookid'];
                                  if (bookingId != null) {
                                    _editBooking(booking);
                                  } else {
                                    print("Invalid booking ID: $bookingId");
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                color: Colors.redAccent,
                                onPressed: () {
                                  final bookingId = booking['bookid'];
                                  if (bookingId != null) {
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Delete Booking'),
                                        content: const Text('Are you sure you want to delete this booking?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(context).pop(),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                              _deleteBooking(bookingId);
                                            },
                                            child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                          ),
                                        ],
                                      ),
                                    );
                                  } else {
                                    print("Invalid booking ID: $bookingId");
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
