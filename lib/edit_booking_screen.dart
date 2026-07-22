import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';

class EditBookingScreen extends StatefulWidget {
  final int bookingId; 
  final Map<String, dynamic> initialData;

  const EditBookingScreen({
    Key? key,
    required this.bookingId,
    required this.initialData,
  }) : super(key: key);

  @override
  _EditBookingScreenState createState() => _EditBookingScreenState();
}

class _EditBookingScreenState extends State<EditBookingScreen> {
  late TextEditingController _eventDateController;
  late TextEditingController _eventTimeController;

  String hallType = 'Please select';
  String selectedTime = '';
  DateTime selectedDate = DateTime.now();
  String userEmail = '';
  List<String> selectedItems = [];
  double totalPrice = 0.0; // Initial total price

  // Available add-on items and their prices
  final List<Map<String, dynamic>> additionalItems = [
    {'name': 'Catering Service', 'price': 800.0},
    {'name': 'Decoration Package', 'price': 500.0},
    {'name': 'Sound System', 'price': 300.0},
    {'name': 'Photography', 'price': 400.0},
  ];

  // Hardcoded hall prices
  final Map<String, double> hallPrices = {
    'Ocean View Hall': 800.0,
    'Garden Venue': 500.0,
    'Grand Ballroom': 1000.0,
  };

  // Time slots for event booking
  final List<String> timeSlots = [
    '9:00 AM', '9:30 AM', '10:00 AM', '10:30 AM', '11:00 AM', '11:30 AM', '12:00 PM',
    '12:30 PM', '1:00 PM', '1:30 PM', '2:00 PM', '2:30 PM', '3:00 PM', '3:30 PM',
    '4:00 PM', '4:30 PM', '5:00 PM', '5:30 PM', '6:00 PM', '6:30 PM', '7:00 PM',
    '7:30 PM', '8:00 PM'
  ];

  @override
  void initState() {
    super.initState();
    _eventDateController = TextEditingController(text: widget.initialData['eventdate']);
    _eventTimeController = TextEditingController(text: widget.initialData['eventtime']);
    hallType = widget.initialData['halltype'] ?? 'Please select'; // Set initial hall type

    // Fetch the user's email from the database
    _fetchUserEmail();
    calculateTotalPrice(); // Initialize total price calculation
  }

  // Fetch the user's email from the database
  void _fetchUserEmail() async {
    final userData = await DatabaseHelper.getUserById(widget.initialData['userid']);
    setState(() {
      userEmail = userData?['email'] ?? 'Unknown';
    });
  }

  // Recalculates the total price based on selected items and hall type
  void calculateTotalPrice() {
    double price = hallPrices[hallType] ?? 0.0; // Base price for hall

    // Add price of selected add-ons
    for (var item in selectedItems) {
      var selectedItem = additionalItems.firstWhere((i) => i['name'] == item);
      price += selectedItem['price'] ?? 0.0;
    }

    setState(() {
      totalPrice = price;
    });
  }

  // Save the updated booking details
  void _saveChanges() async {
    if (selectedTime.isEmpty || hallType == 'Please select') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both event time and hall type')),
      );
      return;
    }

    final currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now()); // Current date
    final currentTime = DateFormat('HH:mm:ss').format(DateTime.now()); // Current time

    final updatedBooking = {
      'bookid': widget.bookingId,
      'userid': widget.initialData['userid'],
      'name': userEmail,  // Store the email as the name
      'bookdate': currentDate,
      'booktime': currentTime,
      'eventdate': DateFormat('yyyy-MM-dd').format(selectedDate),
      'eventtime': selectedTime,
      'halltype': hallType,
      'additem': selectedItems.join(', '),
      'price': totalPrice
    };

    // Update the booking in the database using your database helper
    await DatabaseHelper.updateBooking(updatedBooking);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking updated successfully')),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _eventDateController.dispose();
    _eventTimeController.dispose();
    super.dispose();
  }

  // Date Picker method with date restrictions (Cannot select before today and max 365 days)
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(), // Current date
      lastDate: DateTime.now().add(Duration(days: 365)), // Limit to next 365 days
    );
    if (pickedDate != null && pickedDate != selectedDate) {
      setState(() {
        selectedDate = pickedDate;
        _eventDateController.text = DateFormat('yyyy-MM-dd').format(selectedDate); // Set selected date in the text field
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Booking'),
        backgroundColor: const Color.fromARGB(255, 151, 42, 115),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Update Booking Information',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _eventDateController,
              decoration: const InputDecoration(
                labelText: 'Booking Event Date',
                border: OutlineInputBorder(),
              ),
              readOnly: true,
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 16),
            const Text('Hall Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: hallType,
              decoration: const InputDecoration(
                labelText: 'Select Hall Type',
                border: OutlineInputBorder(),
              ),
              items: ['Please select', 'Ocean View Hall', 'Garden Venue', 'Grand Ballroom']
                  .map((type) => DropdownMenuItem(child: Text(type), value: type))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  hallType = value!;
                  calculateTotalPrice();
                });
              },
            ),
            const SizedBox(height: 16),
            const Text('Booking Event Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: selectedTime.isEmpty ? null : selectedTime,
              decoration: const InputDecoration(
                labelText: 'Select Booking Time',
                border: OutlineInputBorder(),
              ),
              items: timeSlots.map((time) => DropdownMenuItem(child: Text(time), value: time)).toList(),
              onChanged: (value) {
                setState(() {
                  selectedTime = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            const Text('Add-On Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Column(
              children: additionalItems.map((item) {
                return ListTile(
                  title: Text("${item['name']} (RM${item['price']})"),
                  leading: Checkbox(
                    value: selectedItems.contains(item['name']),
                    onChanged: (selected) {
                      setState(() {
                        if (selected!) {
                          selectedItems.add(item['name']);
                        } else {
                          selectedItems.remove(item['name']);
                        }
                        calculateTotalPrice();
                      });
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'Total Price: RM ${totalPrice.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 151, 42, 115),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Save Changes',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}