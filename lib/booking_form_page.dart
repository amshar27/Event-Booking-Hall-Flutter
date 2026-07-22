import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'receipt_page.dart';

class BookingFormPage extends StatefulWidget {
  final int userId; 

  const BookingFormPage({super.key, required this.userId});

  @override
  _BookingFormPageState createState() => _BookingFormPageState(); 
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  String bookingDate = '';
  String bookingTime = '';
  List<String> selectedItems = [];
  String hallType = 'Please select';
  double totalPrice = 0.0; // Default price is 0

  // Variables to hold user info
  String userName = '';
  String userPhone = '';
  String userEmail = '';

  List<Map<String, dynamic>> additionalItems = [];

  // Base price for each hall type
  final Map<String, double> hallPrices = {
    'Ocean View Hall': 800,
    'Garden Venue': 500,
    'Grand Ballroom': 1000,
  };

  final List<String> _timeSlots = [
    '9:00 AM', '9:30 AM', '10:00 AM', '10:30 AM', '11:00 AM', '11:30 AM', '12:00 PM', 
    '12:30 PM', '1:00 PM', '1:30 PM', '2:00 PM', '2:30 PM', '3:00 PM', '3:30 PM',
    '4:00 PM', '4:30 PM', '5:00 PM', '5:30 PM', '6:00 PM', '6:30 PM', '7:00 PM',
    '7:30 PM', '8:00 PM'
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    additionalItems = List<Map<String, dynamic>>.from(arguments['addOns'] ?? []);
    
    // Extract user data from the arguments
    userName = arguments['userData']['name'] ?? 'Unknown';
    userPhone = arguments['userData']['phone'] ?? 'N/A';
    userEmail = arguments['userData']['email'] ?? 'N/A';
  }

  // Recalculates the total price
  void calculateTotalPrice() {
    if (hallType == 'Please select') {
      totalPrice = 0.0; // If hall type is "Please select", totalPrice is 0
    } else {
      totalPrice = hallPrices[hallType] ?? 0.0; // Otherwise, update price based on hall type
    }

    // Add prices of selected additional items
    for (var item in selectedItems) {
      var selectedItem = additionalItems.firstWhere((i) => i['name'] == item);
      totalPrice += selectedItem['price'] ?? 0.0;
    }

    setState(() {}); // Trigger a re-render to update the totalPrice on the screen
  }

  void submitBookingForm() async {
    if (_formKey.currentState!.validate()) {
      // Show confirmation dialog first
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Booking Confirmation'),
          content: Column(
            mainAxisSize: MainAxisSize.min, // Ensure the dialog content adjusts based on its size
            crossAxisAlignment: CrossAxisAlignment.start, // Align content to the left
            children: [
              // Personal details section
              const Text(
                'Personal Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Name: $userName', style: TextStyle(fontSize: 16)),
              SizedBox(height: 8),
              Text('Phone: $userPhone', style: TextStyle(fontSize: 16)),
              SizedBox(height: 8),
              Text('Email: $userEmail', style: TextStyle(fontSize: 16)),
              SizedBox(height: 16), // Bigger gap before the divider

              // Divider between personal and booking details
              Divider(thickness: 1, color: Colors.grey),

              SizedBox(height: 16), // Space after the divider

              // Booking details section
              const Text(
                'Booking Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Booking Date: $bookingDate', style: TextStyle(fontSize: 16),),
              SizedBox(height: 8),
              Text('Booking Time: $bookingTime', style: TextStyle(fontSize: 16)),
              SizedBox(height: 8),
              Text('Hall Type: $hallType', style: TextStyle(fontSize: 16)),
              SizedBox(height: 8),
              const Text(
                "Additional Items:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              // Display each selected additional item in its own row with spacing
              ...selectedItems.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0), // Spacing between each additional item
                  child: Text(item, style: TextStyle(fontSize: 14)),
                );
              }).toList(),
              SizedBox(height: 16),

              // Total price section
              const Divider(),
              SizedBox(height: 8),
              Text(
                'Total Price: RM ${totalPrice.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            // OK button to confirm booking
            TextButton(
              onPressed: () async {
                // Insert the booking data into the database after confirmation
                String currentDate =
                    DateTime.now().toUtc().add(Duration(hours: 8)).toString().split(' ')[0]; // Current date
                String currentTime =
                    DateTime.now().toUtc().add(Duration(hours: 8)).toString().split(' ')[1].split('.')[0]; // Current time

                // Insert the booking data into the database
                await DatabaseHelper.insertBooking(
                  currentDate,
                  currentTime,
                  hallType,
                  selectedItems.join(', '), // Add-ons
                  totalPrice,
                  widget.userId, // Pass userId to the database
                  bookingDate,
                  bookingTime,
                );

                // After booking is successful, navigate to the ReceiptPage
                Navigator.pop(context); // Close the confirmation dialog
                Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ReceiptPage(
                    booking: {
                      'halltype': hallType,
                      'eventdate': bookingDate,
                      'eventtime': bookingTime,
                      'additem': selectedItems.join(', '),
                      'price': totalPrice,
                    },
                    userData: {
                      'userid': widget.userId,
                      'name': userName,
                      'phone': userPhone,
                      'email': userEmail,
                    },
                  ),
                ),
              );
              },
              child: Text('OK'),
            ),
            // Cancel button to cancel the booking process
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),
          ],
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text('Event Hall Booking Form', style: TextStyle(color: Colors.white)),
        backgroundColor: Color.fromARGB(255, 151, 42, 115),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Booking Date',
                  labelStyle: TextStyle(color: Colors.grey[600]),
                  border: OutlineInputBorder(),
                ),
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      bookingDate = '${pickedDate.year}-${pickedDate.month}-${pickedDate.day}';
                    });
                  }
                },
                readOnly: true,
                controller: TextEditingController(text: bookingDate),
                validator: (val) => val == null || val.isEmpty ? 'Please select a booking date' : null,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: bookingTime.isEmpty ? null : bookingTime,
                decoration: InputDecoration(
                  labelText: 'Booking Time',
                  labelStyle: TextStyle(color: Colors.grey[600]),
                  border: OutlineInputBorder(),
                ),
                items: _timeSlots.map((time) => DropdownMenuItem<String>(child: Text(time), value: time)).toList(),
                onChanged: (val) => setState(() { bookingTime = val!; }),
                validator: (val) => val == null || val.isEmpty ? 'Please select a booking time' : null,
              ),
              SizedBox(height: 16),
              // Hall type dropdown, set default to "Please select"
              DropdownButtonFormField<String>(
                value: hallType,
                decoration: InputDecoration(
                  labelText: 'Hall Type',
                  labelStyle: TextStyle(color: Colors.grey[600]),
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Please select', // First item remains the same
                  'Grand Ballroom', 
                  'Ocean View Hall', 
                  'Garden Venue'
                ].map((type) => DropdownMenuItem(child: Text(type), value: type)).toList(),
                onChanged: (val) => setState(() { 
                  hallType = val!; 
                  calculateTotalPrice(); // Recalculate price when hall type changes
                }),
                validator: (val) => val == 'Please select' ? 'Select hall type' : null,
              ),
              SizedBox(height: 16),
              const Text("Add-On Items:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              MultiSelectChip(
                additionalItems,
                onSelectionChanged: (selectedList) {
                  setState(() {
                    selectedItems = selectedList;
                    calculateTotalPrice();
                  });
                },
              ),
              SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  'Total Price: RM ${totalPrice.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Color.fromARGB(255, 151, 42, 115)),
                onPressed: submitBookingForm,
                child: Text('Submit Booking', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MultiSelectChip extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final Function(List<String>) onSelectionChanged;

  MultiSelectChip(this.items, {required this.onSelectionChanged});

  @override
  _MultiSelectChipState createState() => _MultiSelectChipState();
}

class _MultiSelectChipState extends State<MultiSelectChip> {
  List<String> selectedItems = [];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      children: widget.items.map((item) {
        return ChoiceChip(
          label: Text("${item['name']} (RM${item['price']})"),
          selected: selectedItems.contains(item['name']),
          onSelected: (selected) {
            setState(() {
              if (selected) {
                selectedItems.add(item['name']);
              } else {
                selectedItems.remove(item['name']);
              }
              widget.onSelectionChanged(selectedItems);
            });
          },
          selectedColor: Color.fromARGB(255, 74, 228, 82),
        );
      }).toList(),
    );
  }
}
