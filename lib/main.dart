import 'screens/donation_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/user_dashboard.dart';
import 'screens/user_offers.dart';
import 'utils/session_manager.dart';
import 'screens/edit_profile_screen.dart';   
//import 'screens/user_profile_screen.dart';  


void main() {
  runApp(BloodBankApp());
}

class BloodBankApp extends StatefulWidget {
  @override
  State<BloodBankApp> createState() => _BloodBankAppState();
}

class _BloodBankAppState extends State<BloodBankApp> {
  Widget _start = WelcomeScreen();
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  //  Session Check
  void _checkSession() async {
    final data = await SessionManager.getUser();

    if (data != null && data["id"] != null && data["role"] == "user") {
      _start = UserDashboardScreen();
    } else {
      _start = WelcomeScreen();
    }

    setState(() => _checking = false);
  }

  @override
Widget build(BuildContext context) {
  if (_checking) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }

  return MaterialApp(
    title: "Blood Bank",
    debugShowCheckedModeBanner: false,

    routes: {
      "/login": (_) => LoginScreen(),
      "/userHome": (_) => UserDashboardScreen(),
      "/offers": (_) => UserOffersScreen(),
      "/editProfile": (_) => EditProfileScreen(),

      "/donationForm": (context) => DonationFormScreen(
            userId: "",
            name: "",
            email: "",
            bloodGroup: "",
          ),
    },

    theme: ThemeData(
      primarySwatch: Colors.red,
      textTheme: GoogleFonts.poppinsTextTheme(),
    ),

    home: _start,
  );
}

    }
  

