import 'package:bloodbank_app/utils/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import '../api/api_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _age = TextEditingController();
  final _address = TextEditingController();
  final _mobile = TextEditingController();
  final _dob = TextEditingController();

  bool _obs = true;
  bool loading = false;

  final bloodGroups = ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"];
  String? selectedBloodGroup;

  bool isValidEmail(String email) {
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  int calculateAge(DateTime dob) {
    final today = DateTime.now();
    int age = today.year - dob.year;

    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    return age;
  }

  Future<void> _selectDOB() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      _dob.text = DateFormat("dd/MM/yyyy").format(picked);
      int age = calculateAge(picked);
      _age.text = age.toString();
      setState(() {});
    }
  }

  String convertToMysqlDate(String dobText) {
    DateTime date = DateFormat("dd/MM/yyyy").parse(dobText);
    return DateFormat("yyyy-MM-dd").format(date);
  }

  void _registerUser() async {
    if (_name.text.isEmpty ||
        _email.text.isEmpty ||
        _password.text.isEmpty ||
        _age.text.isEmpty ||
        _dob.text.isEmpty ||
        selectedBloodGroup == null ||
        _address.text.isEmpty ||
        _mobile.text.isEmpty) {
      Fluttertoast.showToast(msg: "Please fill all fields");
      return;
    }

    if (!isValidEmail(_email.text.trim())) {
      Fluttertoast.showToast(msg: "Please enter a valid email");
      return;
    }

    if (_mobile.text.length != 10) {
      Fluttertoast.showToast(msg: "Mobile number must be exactly 10 digits");
      return;
    }

    if (!_mobile.text.startsWith(RegExp(r'[6-9]'))) {
      Fluttertoast.showToast(msg: "Enter a valid Indian mobile number");
      return;
    }

    setState(() => loading = true);

    String mysqlDob = convertToMysqlDate(_dob.text.trim());

    final body = {
      "name": _name.text.trim(),
      "email": _email.text.trim(),
      "password": _password.text.trim(),
      "mobile": _mobile.text.trim(),
      "age": _age.text.trim(),
      "dob": mysqlDob,
      "bloodGroup": selectedBloodGroup,
      "address": _address.text.trim(),
      "state_id": "1",
      "district_id": "1",
      "city_id": "1"
    };

    try {
      final resp = await ApiService.register(body);
      setState(() => loading = false);

      if (resp["success"] == true) {
        await SessionManager.saveUser({
          "id": resp["id"].toString(),
          "name": _name.text.trim(),
          "email": _email.text.trim(),
          "mobile": _mobile.text.trim(),
          "age": _age.text.trim(),
          "dob": mysqlDob,
          "address": _address.text.trim(),
          "blood_group": selectedBloodGroup,
          "role": "user",
        });

        await SessionManager.saveUserDOB(mysqlDob);
        await SessionManager.saveUserAge(_age.text.trim());
        await SessionManager.saveBloodGroup(selectedBloodGroup!);

        Fluttertoast.showToast(msg: "Registration Successful!");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
        );
      } else {
        Fluttertoast.showToast(msg: resp["error"] ?? "Error");
      }
    } catch (e) {
      setState(() => loading = false);
      Fluttertoast.showToast(msg: "Network error: $e");
    }
  }

  Widget _input(String label, TextEditingController controller,
      {bool number = false,
      bool password = false,
      bool readOnly = false,
      VoidCallback? onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: password ? _obs : false,
          readOnly: readOnly,
          onTap: onTap,
          keyboardType: number ? TextInputType.number : TextInputType.text,
          inputFormatters: number
              ? [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ]
              : [],
          decoration: InputDecoration(
            suffixIcon: password
                ? IconButton(
                    icon: Icon(
                      _obs ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey,
                    ),
                    onPressed: () => setState(() => _obs = !_obs),
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.black12),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.red.shade700,
                  Colors.red.shade500,
                  Colors.red.shade300,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          Positioned(
            top: -40,
            right: -40,
            child: CircleAvatar(
              radius: 120,
              backgroundColor: Colors.white.withOpacity(0.13),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: CircleAvatar(
              radius: 140,
              backgroundColor: Colors.white.withOpacity(0.12),
            ),
          ),

          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(18),
              child: Container(
                padding: EdgeInsets.all(22),
                width: MediaQuery.of(context).size.width * 0.90,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Icon(Icons.favorite,
                              color: Colors.redAccent, size: 60),
                          SizedBox(height: 8),
                          Text(
                            "User Registration",
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    _input("Name", _name),
                    SizedBox(height: 14),

                    _input("Email", _email),
                    SizedBox(height: 14),

                    _input("Password", _password, password: true),
                    SizedBox(height: 14),

                    _input("Date of Birth", _dob,
                        readOnly: true, onTap: _selectDOB),
                    SizedBox(height: 14),

                    _input("Age", _age, readOnly: true),
                    SizedBox(height: 14),

                    Text("Blood Group",
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                    SizedBox(height: 6),

                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: DropdownButtonFormField(
                        value: selectedBloodGroup,
                        decoration: InputDecoration(border: InputBorder.none),
                        items: bloodGroups
                            .map((bg) =>
                                DropdownMenuItem(value: bg, child: Text(bg)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => selectedBloodGroup = v),
                      ),
                    ),

                    SizedBox(height: 14),

                    _input("Address", _address),
                    SizedBox(height: 14),

                    _input("Mobile Number", _mobile, number: true),
                    SizedBox(height: 20),

                    loading
                        ? Center(child: CircularProgressIndicator())
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _registerUser,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                padding: EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text("Register",
                                  style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),

                    SizedBox(height: 18),

                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => LoginScreen()),
                        ),
                        child: Text(
                          "Already have an account? Login",
                          style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
