import 'package:flutter/material.dart';
import 'session.dart';
import 'home_screen_details.dart';
import 'profile.dart'; // Correct import for ProfilePage

class HomeScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const HomeScreen({Key? key, required this.userData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple[50],
      appBar: AppBar(
        title: const Text('Event Hall Selection'),
        backgroundColor: const Color.fromARGB(255, 151, 42, 115),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          // Edit Profile button, now properly navigates to ProfilePage
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Edit Profile',
            onPressed: () async {
              // Navigate to ProfilePage and pass userData
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilePage(user: userData),
                ),
              );
            },
          ),
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              // Show the confirmation dialog before logging out
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              "Welcome, ${userData['name'] ?? 'User'}!", // Display the user's name
              style: const TextStyle(fontSize: 18),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Choose a Hall to Book:',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildHallCard(
                  context,
                  title: "Grand Ballroom",
                  price: 1000,
                  guests: "Up to 300 guests",
                  imageAsset: "assets/grand.jpg",
                  userData: userData, // Pass the userData to HallDetailsScreen
                ),
                _buildHallCard(
                  context,
                  title: "Ocean View Hall",
                  price: 800,
                  guests: "Up to 200 guests",
                  imageAsset: "assets/oceanview.png",
                  userData: userData, // Pass the userData to HallDetailsScreen
                ),
                _buildHallCard(
                  context,
                  title: "Garden Venue",
                  price: 500,
                  guests: "Up to 100 guests",
                  imageAsset: "assets/garden.jpg",
                  userData: userData, // Pass the userData to HallDetailsScreen
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () {
                // Pass user data to history page
                Navigator.pushNamed(context, '/history', arguments: userData);
              },
              icon: const Icon(Icons.history),
              label: const Text("View Booking History"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 151, 42, 115),
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Method to create hall cards dynamically
  Widget _buildHallCard(
    BuildContext context, {
    required String title,
    required int price,
    required String guests,
    required String imageAsset,
    required Map<String, dynamic> userData,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HallDetailsScreen(
              hallData: {
                'hall': title,
                'price': price,
                'guests': guests,
                'imageUrl': imageAsset,
                'userData': userData, // Pass user data to HallDetailsScreen
              },
            ),
          ),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 6,
        margin: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.asset(
                imageAsset,  // Load the local image asset here
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text("Price: RM$price"),
                  Text("Capacity: $guests"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Show the confirmation dialog before logout
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Session.loggedInUser = null; // Clear session data
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false); // Navigate to login screen
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}

