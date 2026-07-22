import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  final Map<String, dynamic> userData = {
    'name': 'John Doe', // Example data
    'email': 'johndoe@example.com',
    'phone': '1234567890',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(),
      body: _buildBody(context),
      
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Welcome',
        style: TextStyle(color: Colors.white),
      ),
      backgroundColor: const Color.fromARGB(255, 151, 42, 115),
      centerTitle: true,
      elevation: 0,
      automaticallyImplyLeading: false,
    );
  }

  Widget _buildBody(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFF5F5F5), // Top: Cream White
            const Color(0xFFE0E0E0), // Bottom: Soft Grey
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildLogo(),
              const SizedBox(height: 20),
              _buildTitle(),
              const SizedBox(height: 10),
              _buildSubtitle(),
              const SizedBox(height: 20),
              _buildLoginButton(context),  // Login Button
              const SizedBox(height: 10),   // Space between buttons
              _buildRegisterButton(context), // Register Button
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 120,
      height: 150,
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(255, 158, 158, 158),
            spreadRadius: 2,
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Image(
        image: AssetImage('assets/logo.jpg'),
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'Event Hall Booking',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildSubtitle() {
    return const Text(
      'Book your perfect event space effortlessly.',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 16,
        color: Colors.black54,
      ),
    );
  }

  // Separate Login Button
  Widget _buildLoginButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.pushNamed(context, '/login_page');
      },
      icon: const Icon(Icons.login),
      label: const Text('Login'),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color.fromARGB(255, 151, 42, 115),
        side: const BorderSide(color: Color.fromARGB(255, 151, 42, 115)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // Separate Register Button
  Widget _buildRegisterButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.pushNamed(context, '/register_page');
      },
      icon: const Icon(Icons.person_add),
      label: const Text('Register'),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color.fromARGB(255, 151, 42, 115),
        side: const BorderSide(color: Color.fromARGB(255, 151, 42, 115)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
