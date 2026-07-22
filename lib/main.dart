import 'package:flutter/material.dart';
import 'package:mobile_project/welcome_page.dart';
import 'package:mobile_project/login_page.dart';
import 'package:mobile_project/register_page.dart';
import 'package:mobile_project/home_screen.dart';
import 'package:mobile_project/edit_profile_screen.dart';
import 'package:mobile_project/booking_form_page.dart';
import 'package:mobile_project/booking_history_page.dart'; 
import 'package:mobile_project/admin_main_dashboard.dart';




void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Event Hall Booking App',
      theme: ThemeData(
        primaryColor: const Color.fromARGB(255, 151, 42, 115),
        scaffoldBackgroundColor: Colors.purple[50],
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 151, 42, 115),
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 151, 42, 115),
            foregroundColor: Colors.white,
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => WelcomePage(),
        '/login_page': (context) => LoginPage(),
        '/register_page': (context) => RegisterPage(),
        '/home': (context) => HomeScreen(userData: ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>),
        '/admin_dashboard': (context) => AdminMainDashboard(adminData: ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>),
        '/editProfile': (context) => EditProfileScreen(userData: ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>),
        '/booking_form': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          final userId = args['userId'];  // Extract userId from the arguments
          return BookingFormPage(userId: userId);  // Pass userId to BookingFormPage
        },
        '/history': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BookingHistoryPage(userData: args);
        },
      },
    );
  }
}
