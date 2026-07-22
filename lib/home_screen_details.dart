import 'package:flutter/material.dart';

class HallDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> hallData;

  const HallDetailsScreen({super.key, required this.hallData});

  @override
  State<HallDetailsScreen> createState() => _HallDetailsScreenState();
}

class _HallDetailsScreenState extends State<HallDetailsScreen> {
  final List<Map<String, dynamic>> addOns = [
    {'name': 'Catering Service', 'price': 800},
    {'name': 'Decoration Package', 'price': 500},
    {'name': 'Sound System', 'price': 300},
    {'name': 'Photography', 'price': 400},
  ];

  @override
  Widget build(BuildContext context) {
    final hall = widget.hallData;
    final imagePath = hall['imageUrl'];

    return Scaffold(
      appBar: AppBar(
        title: Text(hall['hall']),
        backgroundColor: const Color.fromARGB(255, 151, 42, 115),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imagePath ?? 'assets/default.jpg',
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox(height: 200, child: Center(child: Icon(Icons.image_not_supported)))),
          ),
          const SizedBox(height: 16),
          Text(
            hall['hall'],
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text("Price: RM${hall['price']}"),
          Text("Capacity: ${hall['guests']}"),
          const SizedBox(height: 20),
          const Text(
            "Add-On Items:",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          // Display add-ons for reference only, no selection allowed
          ...addOns.map((item) {
            return ListTile(
              title: Text("${item['name']} (RM${item['price']})"),
            );
          }).toList(),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/booking_form', // Update route name as required
                arguments: {
                  'hallType': hall['hall'], // Pass only hallType to BookingFormPage
                  'addOns': addOns, // Pass add-ons for user reference
                  'userData': widget.hallData['userData'], // Pass userData to BookingFormPage
                  'userId': widget.hallData['userData']['userid'], // Pass userId dynamically
                },
              );
            },
            icon: const Icon(Icons.check_circle),
            label: const Text("Proceed to Book"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 151, 42, 115),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          )
        ],
      ),
    );
  }
}
