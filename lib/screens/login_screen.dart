import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../api/api_service.dart';
import '../utils/session_manager.dart';
import 'user_dashboard.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool loading = false;
  bool _obs = true;

  void _login() async {
    if (_email.text.isEmpty || _password.text.isEmpty) {
      Fluttertoast.showToast(msg: "Enter email and password");
      return;
    }

    setState(() => loading = true);

    try {
      final resp = await ApiService.login(
        _email.text.trim(),
        _password.text.trim(),
      );

      setState(() => loading = false);

      if (resp["success"] == true && resp["user"] != null) {
        final user = resp["user"];
        final role = user["role"];

        // Reject all other roles
        if (role != "user") {
          Fluttertoast.showToast(
              msg: "Only normal users can login in mobile app");
          return;
        }

       await SessionManager.saveUser({
  "id": user["id"].toString(),
  "name": user["name"],
  "email": user["email"],
  "role": user["role"],

  // ⭐ ADD THESE ⭐
  "mobile": user["mobile"] ?? "",
  "address": user["address"] ?? "",
  "age": user["age"]?.toString() ?? "",
  "dob": user["dob"] ?? "",
  "bloodGroup": user["blood_group"] ?? "",
});



        Fluttertoast.showToast(msg: "Login successful");

        //  Redirect to User Dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => UserDashboardScreen()),
        );
      } else {
        Fluttertoast.showToast(msg: resp["error"] ?? "Login failed");
      }
    } catch (e) {
      setState(() => loading = false);
      Fluttertoast.showToast(msg: "Network error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
              child: Image.asset("assets/hero.jpg", fit: BoxFit.cover)),
          Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.5))),
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 10,
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text("User Login",
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w500)),
                      SizedBox(height: 15),

                      TextField(
                        controller: _email,
                        decoration: InputDecoration(labelText: "Enter valid Email"),
                      ),
                      SizedBox(height: 10),

                      TextField(
                        controller: _password,
                        obscureText: _obs,
                        decoration: InputDecoration(
                          labelText: "Password",
                          suffixIcon: IconButton(
                            icon: Icon(_obs
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () =>
                                setState(() => _obs = !_obs),
                          ),
                        ),
                      ),

                      SizedBox(height: 20),

                      loading
                          ? CircularProgressIndicator()
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _login,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                    padding:
                                        EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10))),
                                child: Text("Login",
                                    style: TextStyle(fontSize: 16)),
                              ),
                            ),

                      SizedBox(height: 10),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => RegisterScreen()),
                          );
                        },
                        child: Text("Don’t have an account? Register"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
