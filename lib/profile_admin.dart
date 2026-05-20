import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'edit_profile.dart';
import 'session.dart';

class ProfileAdminPage extends StatefulWidget {
  const ProfileAdminPage({super.key});

  @override
  State<ProfileAdminPage> createState() => _ProfileAdminPageState();
}

class _ProfileAdminPageState extends State<ProfileAdminPage> {
  bool showPassword = false;

  XFile? profileImage;
  Uint8List? profileBytes;

  final ImagePicker picker = ImagePicker();

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();

      setState(() {
        profileImage = image;
        profileBytes = bytes;
      });
    }
  }

  Widget infoTile(
    IconData icon,
    String text, {
    bool showTopBorder = true,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        border: showTopBorder
            ? const Border(
                top: BorderSide(
                  color: Color(0xff9aa7d8),
                  width: 1.5,
                ),
              )
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, size: 32, color: const Color(0xff6573b1)),
          const SizedBox(width: 25),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = AdminSession.get();
    const mainColor = Color(0xff6573b1);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: 180,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: mainColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.elliptical(250, 50),
                    bottomRight: Radius.elliptical(250, 50),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.only(top: 35),
                  child: Text(
                    "Me Profile",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              Transform.translate(
                offset: const Offset(0, -45),
                child: GestureDetector(
                  onTap: pickImage,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: const Color(0xff5a2f85),
                        backgroundImage: profileBytes != null
                            ? MemoryImage(profileBytes!)
                            : null,
                        child: profileBytes == null
                            ? const Icon(
                                Icons.person,
                                size: 70,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.person_add,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              infoTile(
                Icons.person,
                admin?['nama_lengkap'] ?? "-",
                showTopBorder: false,
              ),
              infoTile(Icons.phone_android, admin?['username'] ?? "-"),
              infoTile(Icons.email, admin?['email'] ?? "-"),
              infoTile(
                Icons.lock,
                showPassword
                    ? (admin?['password'] ?? "******")
                    : "******",
                trailing: IconButton(
                  onPressed: () {
                    setState(() {
                      showPassword = !showPassword;
                    });
                  },
                  icon: Icon(
                    showPassword
                        ? Icons.visibility_off
                        : Icons.remove_red_eye,
                    color: const Color(0xff6573b1),
                  ),
                ),
              ),

              const Divider(
                color: Color(0xff9aa7d8),
                thickness: 1.5,
                height: 1,
              ),

              const SizedBox(height: 40),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                title: const Row(
                                  children: [
                                    Icon(
                                      Icons.logout,
                                      color: Color(0xff6573b1),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      "Konfirmasi Logout",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xff6573b1),
                                      ),
                                    ),
                                  ],
                                ),
                                content: const Text(
                                  "Yakin mau keluar dari akun ini?",
                                  style: TextStyle(
                                    fontSize: 16,
                                  ),
                                ),
                                actionsPadding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 10,
                                ),
                                actions: [
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Color(0xff6573b1),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text(
                                      "Batal",
                                      style: TextStyle(
                                        color: Color(0xff6573b1),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      AdminSession.clear();
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        '/beranda',
                                        (route) => false,
                                      );
                                    },
                                    child: const Text(
                                      "Logout",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: const Text(
                            "Log Out",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: SizedBox(
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: mainColor,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditProfilePage(
                                  adminData: admin,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            "Edit Profile",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}