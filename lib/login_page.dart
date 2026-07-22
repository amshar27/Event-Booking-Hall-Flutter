import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'database_helper.dart';
import 'admin_main_dashboard.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  String _username = '';
  String _password = '';
  String? _selectedRole; // 'admin' or 'customer'

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (_selectedRole == 'admin') {
  final admins = await DatabaseHelper.getAdministrators();

  final matchedAdmin = admins.firstWhere(
    (admin) => admin['username'] == _username,
    orElse: () => {},
  );

  if (matchedAdmin.isNotEmpty && matchedAdmin['password'] == _password) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => AdminMainDashboard(adminData: matchedAdmin),
      ),
    );
  } else {
    _showDialog('Login Failed', 'Invalid admin credentials.');
  }
} else if (_selectedRole == 'customer') {
        final users = await DatabaseHelper.getUsers(); // Get all users from the database

        final matchedUser = users.firstWhere(
          (user) => user['username'] == _username,
          orElse: () => {}, // Return an empty map if no match is found
        );

        if (matchedUser.isNotEmpty && matchedUser['password'] == _password) {
          Navigator.pushReplacementNamed(
            context,
            '/home', // Ensure this is the correct route name for the home screen
            arguments: Map<String, dynamic>.from(matchedUser), // Pass mutable user data
          );
        } else {
          _showDialog('Login Failed', 'Incorrect username or password.');
        }
      } else {
        _showDialog('Login Failed', 'Please select a role.');
      }
    }
  }


  void _showDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login', style: TextStyle(color: Colors.white)),
        backgroundColor: Color.fromARGB(255, 151, 42, 115),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pushNamed(context, '/'), // Navigate back to WelcomePage
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedRole,
                hint: Text('Select Role', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                items: [
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  DropdownMenuItem(value: 'customer', child: Text('Customer')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedRole = value;
                  });
                },
                validator: (value) => value == null || value.isEmpty ? 'Please select a role' : null,
                onSaved: (value) => _selectedRole = value,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color.fromARGB(255, 151, 42, 115)),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(labelText: 'Username', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Please enter your username' : null,
                onSaved: (value) => _username = value!,
              ),
              SizedBox(height: 16),
              TextFormField(
                obscureText: true,
                decoration: InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Please enter your password' : null,
                onSaved: (value) => _password = value!,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 151, 42, 115),
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: Text('Login', style: TextStyle(color: Colors.white)),
              ),
              SizedBox(height: 16),
              RichText(
                text: TextSpan(
                  style: TextStyle(color: Colors.black, fontSize: 14),
                  children: [
                    TextSpan(text: "Don't have an account? "),
                    TextSpan(
                      text: 'Register here',
                      style: TextStyle(color: Color.fromARGB(255, 151, 42, 115), decoration: TextDecoration.underline),
                      recognizer: TapGestureRecognizer()..onTap = () => Navigator.pushNamed(context, '/register_page'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
