import 'package:flutter/material.dart';
import 'session.dart';
import 'services/api_service.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic>? adminData;

  const EditProfilePage({super.key, this.adminData});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {

  late TextEditingController nama;
  late TextEditingController username;
  late TextEditingController email;
  late TextEditingController password;

  @override
  void initState() {
    super.initState();

    final data = widget.adminData;

    nama = TextEditingController(text: data?['nama_lengkap']);
    username = TextEditingController(text: data?['username']);
    email = TextEditingController(text: data?['email']);
    password = TextEditingController(text: data?['password']);
  }

  Widget buildField(String label,
      {required TextEditingController controller, bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label :",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            obscureText: obscure,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.grey,
                  width: 1.2,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.deepPurple,
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xff4b2bc4);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 28,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // HEADER (TIDAK DIUBAH)
              InkWell(
                onTap: () => Navigator.pop(context),
                child: const Row(
                  children: [
                    Icon(
                      Icons.arrow_back,
                      size: 34,
                      color: Colors.black,
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Keamanan Akun",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 55),

              // FIELD (SUDAH DINAMIS)
              buildField("Nama", controller: nama),
              buildField("Nomer Telpon", controller: username),
              buildField("Email", controller: email),
              buildField("Password", controller: password, obscure: true),

              const SizedBox(height: 45),

              Center(
                child: SizedBox(
                  width: 220,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),

                    // ✅ FIX SAVE
                    onPressed: () async {
                      final data = {
                        "id_admin": widget.adminData?['id_admin'],
                        "username": username.text,
                        "password": password.text,
                        "nama_lengkap": nama.text,
                        "email": email.text,
                      };

                        final res = await ApiService() .updateAdmin(data);

                      if (res['status'] == 'success') {
                        AdminSession.save(data);
                        Navigator.pop(context);
                      }
                    },

                    child: const Text(
                      "SIMPAN PERUBAHAN",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}