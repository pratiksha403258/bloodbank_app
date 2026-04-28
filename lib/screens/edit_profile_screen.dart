import 'package:flutter/material.dart';
import '../utils/session_manager.dart';
import 'package:flutter/services.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  TextEditingController addressController = TextEditingController();

  String? selectedBloodGroup;

  final List<String> bloodGroups = [
    "A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"
  ];

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final user = await SessionManager.getUser();
    final savedBg = await SessionManager.getSavedBloodGroup();

    nameController.text = user["name"] ?? "";
    emailController.text = user["email"] ?? "";
    mobileController.text = user["mobile"] ?? "";
    ageController.text = user["age"] ?? "";
    addressController.text = user["address"] ?? "";

    selectedBloodGroup = savedBg ?? user["bloodGroup"] ?? "O+";

    if (!bloodGroups.contains(selectedBloodGroup)) {
      selectedBloodGroup = "O+";
    }

    setState(() {});
  }

  Future<void> saveProfile() async {
    final user = await SessionManager.getUser();

    await SessionManager.saveUser({
      "id": user["id"],
      "name": nameController.text,
      "email": emailController.text,
      "role": user["role"],
      "mobile": mobileController.text,
      "age": ageController.text,
      "address": addressController.text,
      "bloodGroup": selectedBloodGroup ?? user["bloodGroup"],
    });

    if (selectedBloodGroup != null) {
      await SessionManager.saveBloodGroup(selectedBloodGroup!);
    }

    Navigator.pop(context, {
      "name": nameController.text,
      "bloodGroup": selectedBloodGroup,
      "mobile": mobileController.text,
      "age": ageController.text,
      "address": addressController.text,
    });
  }

  // ⭐ Reusable Input Field
  Widget inputField(String label, TextEditingController controller,
      {int maxLines = 1, bool readOnly = false, bool number = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        SizedBox(height: 6),

        TextField(
          controller: controller,
          readOnly: readOnly,
          maxLines: maxLines,
          keyboardType: number ? TextInputType.number : TextInputType.text,
          inputFormatters: number
              ? [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ]
              : [],
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        )
      ],
    );
  }

  //  Correct build() method
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Profile"),
        backgroundColor: Colors.redAccent,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Edit Profile",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),

            inputField("Name", nameController),
            SizedBox(height: 16),

            inputField("Email", emailController, readOnly: true),
            SizedBox(height: 16),

            inputField("Mobile", mobileController, number: true),
            SizedBox(height: 16),

            Text("Blood Group",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            SizedBox(height: 6),

            DropdownButtonFormField<String>(
              value: selectedBloodGroup,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              items: bloodGroups
                  .map((bg) =>
                      DropdownMenuItem(value: bg, child: Text(bg)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedBloodGroup = value;
                });
              },
            ),

            SizedBox(height: 16),

            inputField("Age", ageController),
            SizedBox(height: 16),

            inputField("Address", addressController, maxLines: 3),
            SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text("Save",
                        style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[700],
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text("Cancel",
                        style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
