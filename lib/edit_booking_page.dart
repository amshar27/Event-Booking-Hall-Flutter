import 'package:flutter/material.dart';
import 'database_helper.dart';

class BookingManagementPage extends StatefulWidget {
  final int bookingId;

  const BookingManagementPage({super.key, required this.bookingId});

  @override
  State<BookingManagementPage> createState() => _BookingManagementPageState();
}

class _BookingManagementPageState extends State<BookingManagementPage> {
  Map<String, dynamic>? booking;

  final hallPrices = {'Standard': 200.0, 'VIP': 400.0, 'Deluxe': 600.0};
  final itemPrices = {
    'Catering Service': 800.0,
    'Decoration Package': 500.0,
    'Sound System': 300.0,
    'Photography': 400.0,
  };

  @override
  void initState() {
    super.initState();
    loadBooking();
  }

  Future<void> loadBooking() async {
    final all = await DatabaseHelper.getBookings();
    final updated = all.firstWhere((b) => b['bookid'] == widget.bookingId);
    if (mounted) {
      setState(() {
        booking = updated;
      });
    }
  }

  void _editBookingDialog() {
    showDialog(
      context: context,
      builder: (context) {
        List<String> selectedItems = booking!['additem']
            .toString()
            .split(',')
            .where((s) => s.trim().isNotEmpty)
            .toList();

        selectedItems = selectedItems.where((item) => itemPrices.containsKey(item)).toList();

        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text("Update Add-Ons"),
              content: SingleChildScrollView(
                child: Column(
                  children: itemPrices.keys.map((item) {
                    return CheckboxListTile(
                      title: Text(item),
                      value: selectedItems.contains(item),
                      onChanged: (checked) {
                        setModalState(() {
                          checked!
                              ? selectedItems.add(item)
                              : selectedItems.remove(item);
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 151, 42, 115),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    double hallPrice = 0;
                    switch (booking!['halltype']) {
                      case 'Grand Ballroom':
                        hallPrice = 1000;
                        break;
                      case 'Ocean View Hall':
                        hallPrice = 800;
                        break;
                      case 'Garden Venue':
                        hallPrice = 500;
                        break;
                      default:
                        hallPrice = 0;
                    }
                    double newPrice = hallPrice +
                      selectedItems.fold(
                        0,
                        (sum, item) => sum + (itemPrices[item] ?? 0),
                      );
                    final db = await DatabaseHelper.getDatabase();
                    await db.update(
                      'hallbook',
                      {
                        'additem': selectedItems.join(','),
                        'price': newPrice
                      },
                      where: 'bookid = ?',
                      whereArgs: [widget.bookingId],
                    );

                    await loadBooking();
                    if (mounted) Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Booking updated successfully"),
                      ),
                    );
                  },
                  child: const Text("Save Changes"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (booking == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final addItemText = booking!['additem'].toString().trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Booking Summary"),
        backgroundColor: const Color.fromARGB(255, 151, 42, 115),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${booking!['halltype']}",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text("Event Date: ${booking!['eventdate']}"),
                Text("Event Time: ${booking!['eventtime']}"),
                const SizedBox(height: 12),
                if (addItemText.isNotEmpty)
                  Text("Additional Items: $addItemText"),
                const SizedBox(height: 20),
                Text(
                  "Total to Pay: RM${booking!['price'].toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 30),
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: const Text(
                      "Update Add-Ons",
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: _editBookingDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color.fromARGB(255, 151, 42, 115),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
