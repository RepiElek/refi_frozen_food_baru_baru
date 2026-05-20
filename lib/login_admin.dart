import 'package:flutter/material.dart'; 
import 'services/api_service.dart';     
import 'session.dart';                  

// ================= HALAMAN LOGIN ADMIN =================
class LoginAdminPage extends StatefulWidget { 
  const LoginAdminPage({super.key}); 
  State<LoginAdminPage> createState() =>
      _LoginAdminPageState(); 
}

class _LoginAdminPageState extends State<LoginAdminPage> {
  final _emailController = TextEditingController();   // untuk mengambil teks yang diketik user di field email/username
  final _passwordController = TextEditingController(); // untuk mengambil teks yang diketik user di field password
  final _formKey = GlobalKey<FormState>();             // Key unik untuk form, untuk validasi semua field sekaligus

  bool _obscurePassword = true;  // true = password disembunyikan
  bool _isLoading = false;       // true = sedang proses login, tombol login akan disabled dan spinner muncul

  // ================= WARNA =================
  static const Color _purple   = Color(0xFF4818B9); 
  static const Color _bgScreen = Color(0xFFF0F2FF); 
  static const Color _fieldBg  = Colors.white;      
  static const Color _borderIdle = Color(0xFFE2E5F8); 
  // ================= FUNGSI LOGIN =================
  void _handleLogin() async { // Fungsi async (bisa menunggu proses)
    if (!_formKey.currentState!.validate()) return; // Cek validasi semua field. Jika ada yang kosong/salah
    setState(() => _isLoading = true); // Ubah _isLoading jadi true agar tombol berubah jadi spinner loading
    try {
      final result = await ApiService().loginAdmin( // Kirim request login ke server API
        _emailController.text.trim(), // Email/username yang diketik user, .trim() hapus spasi di awal/akhir
        _passwordController.text,     // Password yang diketik user
      );

      setState(() => _isLoading = false); // Setelah dapat respons dari server, matikan loading kembali
      if (!mounted) return; // Pastikan widget masih aktif di layar sebelum update UI (mencegah error)
      if (result['status'] == 'success') { // Cek apakah server mengembalikan status sukses
        AdminSession.save(result['data']); // Simpan data admin

        // Tampil snackbar sukses (notifikasi hijau di bawah layar)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ?? 'Login Berhasil', // Tampilkan pesan dari server, jika null pakai teks default
            ),
            backgroundColor: Colors.green,          // Warna hijau untuk notifikasi sukses
            behavior: SnackBarBehavior.floating,     // Snackbar mengambang, tidak menempel di bawah layar
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), // Sudut snackbar dibuat melengkung
            ),
            margin: const EdgeInsets.all(16),          // Jarak snackbar dari tepi layar
          ),
        );

        // Pindah ke halaman dashboard, halaman login dihapus dari history (tidak bisa back)
        Navigator.pushReplacementNamed(
          context,
          '/admin-dashboard',
        );

      } else {
        // tampilkan pesan error dari server
        _showErrorSnackBar(
          result['message'] ?? 'Login gagal', // Tampilkan pesan dari server, jika null pakai teks default
        );
      }

    } catch (e) {
      print("ERROR ASLI: $e");    // Print error di console untuk keperluan debug
      _showErrorSnackBar("Error: $e"); // Tampilkan error di layar juga
    }
  }

  // ================= SNACKBAR ERROR =================
  void _showErrorSnackBar(String message) { // Fungsi khusus untuk menampilkan notifikasi merah di bawah layar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),                   // Teks pesan error yang diterima dari parameter
        backgroundColor: const Color(0xFFE24B4A), // Warna merah untuk notifikasi error
        behavior: SnackBarBehavior.floating,       // Snackbar mengambang, tidak menempel di bawah layar
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), // Sudut snackbar dibuat melengkung
        ),
        margin: const EdgeInsets.all(16),          // Jarak snackbar dari tepi layar
      ),
    );
  }

  @override
  void dispose() {
    // Bersihkan controller dari memori saat halaman ditutup. Wajib dilakukan untuk mencegah memory leak
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ================= TEMPLATE INPUT =================
  Widget _buildField({ // Fungsi reusable untuk membuat field input. Dipakai ulang untuk field email dan password
    required TextEditingController controller, // Controller wajib diisi untuk membaca nilai input
    required String label,      // Teks label di atas field
    required String hint,       // Teks placeholder di dalam field
    required IconData prefixIcon, // Icon di sisi kiri field

    bool isPassword = false, // Default false, set true untuk field password

    String? Function(String?)? validator, // Fungsi validasi, kembalikan String jika error, null jika valid
  }) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label di atas field
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF666680),
            letterSpacing: 0.3,
          ),
        ),

        const SizedBox(height: 8),

        // Field input utama
        TextFormField(
          controller: controller,
          obscureText: isPassword ? _obscurePassword : false, // Jika field password DAN _obscurePassword true, teks disembunyikan
          keyboardType: isPassword                            // Tampilkan keyboard
              ? TextInputType.visiblePassword                 // Keyboard password untuk field password
              : TextInputType.emailAddress,                   // Keyboard email untuk field username/email
          validator: validator, // Fungsi validasi yang diberikan dari luar

          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF1A1A2E),
            fontWeight: FontWeight.w500,
          ),

          decoration: InputDecoration(
            hintText: hint, // Teks placeholder yang muncul saat field kosong
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 15,
            ),

            prefixIcon: Icon( // Icon di sisi kiri field
              prefixIcon,
              color: Colors.grey.shade400,
              size: 20,
            ),

            // Tombol mata untuk show/hide password
            suffixIcon: isPassword
                ? IconButton(
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword); // Toggle tampil/sembunyikan password
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined // Icon mata dicoret = password tersembunyi
                          : Icons.visibility_outlined,    // Icon mata normal = password terlihat
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                  )
                : null, // Null = tidak ada icon di kanan untuk field selain password

            filled: true,
            fillColor: _fieldBg,         // Warna background field, putih
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 18,
            ),

            // Border saat field tidak aktif (tidak diklik)
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: _borderIdle,
                width: 1.5,
              ),
            ),

            // Border berubah saat field sedang diklik user
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: _purple,
                width: 1.8,
              ),
            ),

            // Border berubah jadi merah saat validasi gagal (field kosong atau salah)
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFFE24B4A),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: _bgScreen, // Warna background seluruh halaman
      body: Column(
        children: [

          // ================= HEADER UNGU =================
          Container(
            color: _purple, // Background header berwarna ungu
            child: SafeArea(
              bottom: false, // SafeArea hanya di atas (mencegah konten tertutup status bar HP)
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Tombol back dengan efek ripple saat ditekan
                    Material(
                      color: Colors.white10, // Background transparan putih
                      borderRadius: BorderRadius.circular(50),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(50),
                        onTap: () => Navigator.maybePop(context), // Kembali ke halaman sebelumnya jika bisa
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    Row(
                      children: [

                        // Logo toko berbentuk lingkaran
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white24,
                              width: 1.5,
                            ),
                          ),

                          child: ClipOval( // Potong gambar menjadi lingkaran
                            child: Image.asset(
                              'assets/logo_refi.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon( // Jika gambar gagal dimuat, tampilkan icon toko
                                Icons.storefront_rounded,
                                color: Colors.white70,
                                size: 26,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 14),

                        // Teks header di samping logo
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PANEL PENGELOLA',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.8,
                              ),
                            ),

                            SizedBox(height: 2),

                            Text(
                              'Refi Frozen Food',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ================= GELOMBANG =================
          // Efek gelombang di bawah header ungu sebagai transisi visual ke area form
          ClipPath(
            clipper: _WaveClipper(), // Gunakan custom clipper untuk bentuk gelombang
            child: Container(
              height: 36,
              color: _purple, // Warna sama dengan header agar menyambung
            ),
          ),

          // ================= FORM LOGIN =================
          Expanded( // Expanded = ambil sisa ruang layar yang tersedia
            child: SingleChildScrollView( // Agar form bisa discroll jika keyboard muncul
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),

              child: Form(
                key: _formKey, // Hubungkan form dengan _formKey untuk validasi
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Judul form
                    const Text(
                      'MASUK KE AKUN',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _purple,
                        letterSpacing: 2.0,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Field username menggunakan fungsi _buildField yang sudah dibuat
                    _buildField(
                      controller: _emailController,
                      label: 'Username / Email',
                      hint: 'admin',
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Username tidak boleh kosong'; // Pesan error jika field kosong
                        }
                        return null; // null = valid, tidak ada error
                      },
                    ),

                    const SizedBox(height: 16),

                    // Field password menggunakan fungsi _buildField dengan isPassword: true
                    _buildField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'minimal 6 digit',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true, // Aktifkan mode password (teks tersembunyi + tombol mata)
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Password tidak boleh kosong'; // Pesan error jika field kosong
                        }
                        return null; // null = valid, tidak ada error
                      },
                    ),

                    const SizedBox(height: 32),

                    // Tombol login
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin, // Jika loading: disable tombol, jika tidak: jalankan login
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _purple,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),

                        child: _isLoading
                            // Tampilkan spinner jika sedang loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            // Tampilkan teks + icon jika tidak loading
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Masuk Sekarang',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                      ),
                    ),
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

// ================= CLIPPER GELOMBANG =================
// CustomClipper memungkinkan membuat bentuk potongan kustom (bukan kotak/lingkaran biasa)
class _WaveClipper extends CustomClipper<Path> {

  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 0);                    // Titik awal kiri atas
    path.lineTo(0, size.height * 0.3);    // Turun sedikit di sisi kiri
    path.quadraticBezierTo(               // Buat lengkungan gelombang
      size.width * 0.5,                   // Titik kontrol: tengah horizontal
      size.height * 1.6,                  // Titik kontrol: bawah (nilai >1 = di luar batas, bikin kurva dalam)
      size.width,                         // Titik akhir: sisi kanan
      size.height * 0.3,                  // Titik akhir: sedikit turun di sisi kanan
    );
    path.lineTo(size.width, 0);           // Naik ke kanan atas
    path.close();                         // Tutup path kembali ke titik awal
    return path;
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) => false; // false = jangan gambar ulang saat rebuild, hemat performa
}