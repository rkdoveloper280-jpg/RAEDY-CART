import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? userData;
  bool isLoading = true;
  bool isEditing = false;
  File? _selectedImage;

  final picker = ImagePicker();
  final String imgbbApiKey = "cdd0523012612878dfb4019a42120671";

  final nameController = TextEditingController();
  final surnameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchUserDetails();
  }

  Future<void> fetchUserDetails() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (snapshot.exists) {
      final data = snapshot.data()!;
      setState(() {
        userData = data;
        nameController.text = data['name'] ?? '';
        surnameController.text = data['surname'] ?? '';
        phoneController.text = data['phone'] ?? '';
        emailController.text = data['email'] ?? '';
        isLoading = false;
      });
    }
  }

  Future<String?> uploadImageToImgbb(File imageFile) async {
    try {
      var uri = Uri.parse('https://api.imgbb.com/1/upload?key=$imgbbApiKey');
      var request = http.MultipartRequest('POST', uri)
        ..files.add(await http.MultipartFile.fromPath('image', imageFile.path));
      var response = await request.send();
      var resBody = await response.stream.bytesToString();
      var jsonData = json.decode(resBody);
      return jsonData['data']['url'];
    } catch (e) {
      print("Upload error: $e");
      return null;
    }
  }

  Future<void> pickProfileImage() async {
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.cyan),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                final picked = await picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 70,
                );
                if (picked != null) {
                  setState(() => _selectedImage = File(picked.path));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.cyan),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final picked = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 70,
                );
                if (picked != null) {
                  setState(() => _selectedImage = File(picked.path));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> updateProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String? imageUrl = userData?['profileImage'];
    if (_selectedImage != null) {
      imageUrl = await uploadImageToImgbb(_selectedImage!);
    }

    Map<String, dynamic> updateData = {
      "name": nameController.text.trim(),
      "surname": surnameController.text.trim(),
      "phone": phoneController.text.trim(),
      "profileImage": imageUrl ?? '',
      "timestamp": Timestamp.now(),
    };

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set(updateData, SetOptions(merge: true));

    setState(() {
      isEditing = false;
      _selectedImage = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Profile updated successfully.')),
    );

    fetchUserDetails();
  }

  Widget buildProfileImage() {
    ImageProvider? imageProvider;

    if (_selectedImage != null) {
      imageProvider = FileImage(_selectedImage!);
    } else if (userData?['profileImage'] != null &&
        userData!['profileImage'].toString().isNotEmpty) {
      imageProvider = NetworkImage(userData!['profileImage']);
    }

    return GestureDetector(
      onTap: isEditing ? pickProfileImage : null,
      child: Column(
        children: [
          CircleAvatar(
            radius: 65,
            backgroundColor: Colors.cyan.shade100,
            backgroundImage: imageProvider,
            child: imageProvider == null
                ? const Icon(Icons.add_a_photo_outlined,
                size: 40, color: Colors.cyan)
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            "${nameController.text} ${surnameController.text}",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF263238),
            ),
          ),
          Text(
            emailController.text,
            style: const TextStyle(
              color: Color(0xFF607D8B),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTextField(
      String label,
      TextEditingController controller,
      IconData icon,
      bool enabled,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        enabled: enabled,
        style: const TextStyle(color: Color(0xFF263238), fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF607D8B)),
          prefixIcon: Icon(icon, color: Colors.cyan),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.cyan.shade100, width: 1.5),
            borderRadius: BorderRadius.circular(14),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.cyan.shade400, width: 1.8),
            borderRadius: BorderRadius.circular(14),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget buildModernButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    required bool enabled,
  }) {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: enabled ? onPressed : null,
        icon: Icon(icon, size: 20),
        label: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: enabled ? Colors.cyan : Colors.grey.shade400,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        title: const Text(
          "My Profile",
          style: TextStyle(
            color: Color(0xFF263238),
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        elevation: 1,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF263238)),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyan))
          : Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: isDesktop ? 550 : double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                )
              ],
            ),

            child: Column(
              children: [
                buildProfileImage(),
                const SizedBox(height: 30),

                buildTextField("First Name", nameController, Icons.person, isEditing),
                buildTextField("Surname", surnameController, Icons.person_outline, isEditing),
                buildTextField("Phone Number", phoneController, Icons.phone, isEditing),
                buildTextField("Email", emailController, Icons.email, false),

                const SizedBox(height: 35),

                Row(
                  children: [
                    Expanded(
                      child: buildModernButton(
                        text: isEditing ? 'Cancel' : 'Edit',
                        icon: isEditing ? Icons.close : Icons.edit_outlined,
                        onPressed: () {
                          setState(() {
                            if (isEditing) {
                              isEditing = false;
                              _selectedImage = null;
                              fetchUserDetails();
                            } else {
                              isEditing = true;
                            }
                          });
                        },
                        enabled: true,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: buildModernButton(
                        text: 'Submit',
                        icon: Icons.check,
                        onPressed: updateProfile,
                        enabled: isEditing,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
