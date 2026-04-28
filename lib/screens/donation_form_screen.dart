import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../api/api_service.dart';
import '../utils/session_manager.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class DonationFormScreen extends StatefulWidget {
  final String userId;
  final String name;
  final String email;
  final String bloodGroup;

  DonationFormScreen({
    required this.userId,
    required this.name,
    required this.email,
    required this.bloodGroup,
  });

  @override
  State<DonationFormScreen> createState() => _DonationFormScreenState();
}

class _DonationFormScreenState extends State<DonationFormScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _dob = TextEditingController();
  final _age = TextEditingController();
  final _mobile = TextEditingController();
  final _preferredDate = TextEditingController();
  final _lastDonation = TextEditingController();

  String? selectedBloodGroup = "Select";

  final List<String> bloodGroups = [
    "Select",
    "A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"
  ];

  List<dynamic> cities = [
    {"id": "9", "name": "Mumbai"},
    {"id": "10", "name": "Thane"},
    {"id": "11", "name": "Nashik"},
    {"id": "12", "name": "Pune"},
  ];

  String? selectedCity;
  String? selectedBank;

  List<dynamic> bankList = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();

    selectedBloodGroup = bloodGroups.contains(widget.bloodGroup)
        ? widget.bloodGroup
        : "Select";
  }

  DateTime? parseDateFlexible(String input) {
    try {
      input = input.trim();
      try { return DateTime.parse(input); } catch (_) {}
      try { return DateFormat("dd-MM-yyyy").parse(input); } catch (_) {}
      try { return DateFormat("dd/MM/yyyy").parse(input); } catch (_) {}
      return null;
    } catch (_) { return null; }
  }

  void _loadUserData() async {
    final userData = await SessionManager.getUser();

    _name.text = widget.name;
    _email.text = widget.email;

    //  AUTO-FILL BLOOD GROUP
   
    String? savedBG = await SessionManager.getSavedBloodGroup();

    if (savedBG != null && savedBG.isNotEmpty && bloodGroups.contains(savedBG)) {
      selectedBloodGroup = savedBG;
    } else if (bloodGroups.contains(widget.bloodGroup)) {
      selectedBloodGroup = widget.bloodGroup;
    } else {
      selectedBloodGroup = "Select";
    }

    // ----------------------------
    // AUTO-FILL MOBILE NUMBER
    // ----------------------------
    String? mobile = userData["mobile"];
    if (mobile != null && mobile.isNotEmpty) {
      mobile = mobile.replaceAll(RegExp(r'[^0-9]'), "");
      if (mobile.length > 10) mobile = mobile.substring(mobile.length - 10);
      _mobile.text = mobile;
    }

    
    //  AUTO-FILL DOB + AGE
   
    String? savedDob = await SessionManager.getUserDOB();
    savedDob ??= userData["dob"];

    if (savedDob != null && savedDob.isNotEmpty) {
      _dob.text = savedDob.contains("T") ? savedDob.split("T")[0] : savedDob;
      _updateAge();
    }

   
    //  AUTO-FILL LAST DONATION
   
    final res = await ApiService.getLastDonation(widget.userId);

    String? last = res["lastDonation"] ??
                   res["lastDonationDate"] ??
                   res["last_donation_date"];

    if (last != null) {
      DateTime? parsed = parseDateFlexible(last);
      _lastDonation.text = parsed != null
          ? "${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}"
          : "Never Donated";
    } else {
      _lastDonation.text = "Never Donated";
    }

    setState(() {});
  }

  void _updateAge() {
    DateTime? birth = parseDateFlexible(_dob.text.trim());
    if (birth == null) return;

    final now = DateTime.now();
    int age = now.year - birth.year;

    if (now.month < birth.month ||
        (now.month == birth.month && now.day < birth.day)) {
      age--;
    }
    setState(() => _age.text = age.toString());
  }

  void _pickDate(TextEditingController c, {bool isDOB = false}) async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1960),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      c.text =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      if (isDOB) _updateAge();
    }
  }

  Future<void> _loadBanksByCity(String cityId) async {
    final response = await ApiService.getBanks(cityId);
    setState(() {
      bankList = response ?? [];
      selectedBank = null;
    });
  }

  Future<void> _submit() async {
    String mobile = _mobile.text.trim();
    mobile = mobile.replaceAll("+91", "").replaceAll(" ", "").replaceAll("-", "");

    if (mobile.length != 10) {
      Fluttertoast.showToast(msg: "Enter a valid 10-digit mobile number");
      return;
    }

    int age = int.tryParse(_age.text.trim()) ?? 0;
    if (age < 18) {
      Fluttertoast.showToast(msg: "You must be at least 18 years old.");
      return;
    }

    final body = {
      "userId": widget.userId,
      "name": _name.text.trim(),
      "email": _email.text.trim(),
      "dob": _dob.text.trim(),
      "age": _age.text.trim(),
      "bloodGroup": selectedBloodGroup,
      "mobile": mobile,
      "city": selectedCity,
      "bloodbank_id": selectedBank,
      "date": _preferredDate.text.trim(),
      "lastDonationDate":
          _lastDonation.text == "Never Donated" ? null : _lastDonation.text,
    };

    setState(() => loading = true);

    final res = await ApiService.submitDonation(body);

    setState(() => loading = false);

    if (res["success"] == true) {
      Fluttertoast.showToast(msg: "Donation Request Submitted!");
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: res["error"] ?? "Submission failed");
    }
  }

  Widget inputField(String label, TextEditingController c,
      {bool number = false, bool readonly = false, VoidCallback? onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.w700)),
        SizedBox(height: 6),
        TextField(
          controller: c,
          readOnly: readonly,
          onTap: readonly ? onTap : null,
          keyboardType: number ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.redAccent)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFBEAEA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(18),
          child: Column(
            children: [
              Text("🩸 Blood Donation Form",
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent)),

              SizedBox(height: 8),
              Text("Your contribution can save up to 3 lives.",
                  style: TextStyle(fontSize: 15)),

              SizedBox(height: 20),

              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.15),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    )
                  ],
                ),

                child: Column(
                  children: [

                    Row(
                      children: [
                        Expanded(child: inputField("Name", _name)),
                        SizedBox(width: 12),
                        Expanded(child: inputField("Email", _email)),
                      ],
                    ),

                    SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: inputField(
                            "Date of Birth",
                            _dob,
                            readonly: true,
                            onTap: () => _pickDate(_dob, isDOB: true),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(child: inputField("Age", _age)),
                      ],
                    ),

                    SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Blood Group",
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                              SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: selectedBloodGroup,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                ),
                                items: bloodGroups
                                    .map((e) =>
                                        DropdownMenuItem(value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => selectedBloodGroup = v),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Mobile",
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                              SizedBox(height: 6),
                              TextField(
                                controller: _mobile,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 12),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide:
                                          BorderSide(color: Colors.redAccent)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("City", style: TextStyle(fontWeight: FontWeight.w700)),
                              SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: selectedCity,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding:
                                      EdgeInsets.symmetric(horizontal: 12),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                ),
                                items: cities
                                    .map((c) => DropdownMenuItem<String>(
                                          value: c["id"].toString(),
                                          child: Text(c["name"]),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() => selectedCity = value);
                                  _loadBanksByCity(value!);
                                },
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Blood Bank",
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                              SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: selectedBank,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding:
                                      EdgeInsets.symmetric(horizontal: 12),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                ),
                                items: bankList.isEmpty
                                    ? [
                                        DropdownMenuItem(
                                          value: null,
                                          child: Text("Not Selected"),
                                        )
                                      ]
                                    : bankList
                                        .map((b) => DropdownMenuItem(
                                              value: b["id"].toString(),
                                              child: Text(
                                                b["name"],
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 1,
                                              ),
                                            ))
                                        .toList(),
                                onChanged: (v) =>
                                    setState(() => selectedBank = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(child: inputField("Last Donation Date", _lastDonation)),
                        SizedBox(width: 12),
                        Expanded(
                          child: inputField(
                            "Preferred Date",
                            _preferredDate,
                            readonly: true,
                            onTap: () => _pickDate(_preferredDate),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 20),

                    loading
                        ? CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _submit,
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                backgroundColor: Colors.redAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text("Submit Donation Request",
                                  style: TextStyle(fontSize: 17)),
                            ),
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
