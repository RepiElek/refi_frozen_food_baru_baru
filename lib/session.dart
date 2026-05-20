// ================= CLASS SESSION ADMIN =================
class AdminSession {
  static Map<String, dynamic>? adminData; // Variabel statis untuk menyimpan data admin sementara di memori selama aplikasi berjalan

  // ================= SIMPAN DATA =================
  static void save(
    Map<String, dynamic> data, // Menerima data berupa Map (kunci-nilai) dari hasil login API, contoh: {'nama': 'Admin', 'token': 'abc123'}
  ) {
    adminData = data; // Simpan data yang diterima ke variabel adminData agar bisa diakses dari halaman mana saja
  }

  // ================= AMBIL DATA =================
  static Map<String, dynamic>? get() {
    return adminData; // Kembalikan data admin yang tersimpan. Tanda ? artinya bisa null jika belum login
  }

  // ================= HAPUS SESSION =================
  static void clear() {
    adminData = null; // Hapus data admin dengan mengisi null, biasanya dipanggil saat user logout
  }
}