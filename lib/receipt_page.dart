import 'package:flutter/material.dart';
import 'home_screen.dart';

class ReceiptPage extends StatelessWidget {
  final Map<String, dynamic> booking;
  final Map<String, dynamic> userData; // Add userData here

  const ReceiptPage({super.key, required this.booking, required this.userData});

  @override
  Widget build(BuildContext context) {
    final addItemText = booking['additem'].toString().trim();
    final hasItems = addItemText.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment Receipt"),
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
                const Center(
                  child: Text(
                    "Payment Successful",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
                const Divider(height: 30, thickness: 1),
                Text("Hall Type: ${booking['halltype']}"),
                const SizedBox(height: 8),
                Text("Event Date: ${booking['eventdate']}"),
                Text("Event Time: ${booking['eventtime']}"),
                if (hasItems) ...[
                  const SizedBox(height: 8),
                  Text("Additional Items: $addItemText"),
                ],
                const SizedBox(height: 12),
                Text(
                  "Total Paid: RM${booking['price'].toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                // Display user details
                const Divider(height: 30, thickness: 1),
                Text("User Details:"),
                const SizedBox(height: 8),
                Text("Name: ${userData['name']}"),
                Text("Phone: ${userData['phone']}"),
                Text("Email: ${userData['email']}"),
                const SizedBox(height: 12),
                const Spacer(),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      // Ensure that userData is passed correctly when navigating to HomeScreen
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HomeScreen(
                            userData: userData,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 151, 42, 115),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      "Done",
                      style: TextStyle(color: Colors.white),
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
