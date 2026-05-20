import 'package:flutter/material.dart';                        
import 'package:url_launcher/url_launcher.dart';               
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; 
import 'package:flutter_map/flutter_map.dart';                 
import 'package:latlong2/latlong.dart';                        

// ================= WARNA =================
const Color kPrimary    = Color(0xFF4919B9); // Warna ungu utama, dipakai di header, icon, dan aksen
const Color kBackground = Color(0xFFF0F2FF); // Warna background halaman, biru muda sangat terang
const Color kBlue       = Color(0xFF1F21AA); // Warna biru tua untuk judul section
const Color kSurface    = Colors.white;      // Warna putih untuk background card

class KontakPage extends StatelessWidget { // StatelessWidget karena tidak ada data yang berubah di halaman ini
  const KontakPage({super.key});

  // ================= FUNGSI BUKA LINK =================
  Future<void> _launch(String url) async {          // Fungsi async untuk membuka URL ke aplikasi luar
    final uri = Uri.parse(url);                     // Ubah String URL menjadi tipe Uri yang dibutuhkan Flutter
    if (await canLaunchUrl(uri)) {                  // Cek apakah URL bisa dibuka di perangkat ini
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,       // Buka di aplikasi luar (browser, WhatsApp, Maps, dll)
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,                 // Warna background seluruh halaman
      body: SafeArea(
        child: SingleChildScrollView(               // Agar seluruh konten bisa discroll jika melebihi layar
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ================= HEADER =================
              Container(
                width: double.infinity,             // Lebar penuh mengikuti layar
                decoration: const BoxDecoration(
                  color: kPrimary,                  // Background header berwarna ungu
                  borderRadius: BorderRadius.only(  // Hanya sudut bawah yang melengkung
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),

                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Badge "HUBUNGI KAMI" di atas nama toko
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white12,                   // Background transparan putih
                        borderRadius: BorderRadius.circular(20), // Bentuk pil/oval
                      ),
                      child: const Text(
                        'HUBUNGI KAMI',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,                    // Jarak antar huruf agar terlihat lebih rapi
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Nama toko
                    const Text(
                      'Refi Frozen Food',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,             // Tebal maksimal
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Alamat singkat di bawah nama toko
                    const Text(
                      'Jl. Dahlia No.II, Ds. Warujayeng',
                      style: TextStyle(
                        color: Colors.white60,                   // Putih transparan agar tidak terlalu dominan
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ================= INFORMASI USAHA =================
              _buildSection(                                      // Gunakan fungsi _buildSection untuk membungkus dengan card putih
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Informasi Usaha'),            // Judul section

                    const SizedBox(height: 12),

                    // Baris informasi alamat
                    _InfoRow(
                      iconWidget: _CircleIcon(
                        bgColor: const Color(0xFFEEEDFE),        // Background ungu muda untuk icon
                        child: const Icon(
                          Icons.location_on,
                          color: kPrimary,
                          size: 20,
                        ),
                      ),
                      label: 'Alamat',
                      value: 'Jl. Dahlia No.II, Ds. Warujayeng',
                    ),

                    _divider(), // Garis pemisah antar baris

                    // Baris informasi telepon
                    _InfoRow(
                      iconWidget: _CircleIcon(
                        bgColor: const Color(0xFFE8F5E9),        // Background hijau muda untuk icon telepon
                        child: const Icon(
                          Icons.phone,
                          color: Color(0xFF2E7D32),              // Hijau tua untuk icon telepon
                          size: 20,
                        ),
                      ),
                      label: 'No. Telepon',
                      value: '0857-5535-4846',
                    ),

                    _divider(),

                    // Baris informasi jam operasional
                    _InfoRow(
                      iconWidget: _CircleIcon(
                        bgColor: const Color(0xFFFFF3E0),        // Background oranye muda untuk icon jam
                        child: const Icon(
                          Icons.access_time,
                          color: Color(0xFFE65100),              // Oranye tua untuk icon jam
                          size: 20,
                        ),
                      ),
                      label: 'Jam Operasional',
                      value: '08:00 – 16:00 WIB',
                    ),

                    _divider(),

                    // Baris informasi jenis usaha
                    _InfoRow(
                      iconWidget: _CircleIcon(
                        bgColor: const Color(0xFFF3E5F5),        // Background ungu muda untuk icon toko
                        child: const Icon(
                          Icons.storefront,
                          color: Color(0xFF6A1B9A),              // Ungu tua untuk icon toko
                          size: 20,
                        ),
                      ),
                      label: 'Jenis Usaha',
                      value: 'Toko Refi Frozen Food',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ================= SOSIAL MEDIA =================
              _buildSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Sosial Media'),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        // Tombol WhatsApp
                        _SosmedTile(
                          icon: FontAwesomeIcons.whatsapp,
                          label: 'WhatsApp',
                          color: const Color(0xFF25D366),        // Hijau khas WhatsApp
                          bgColor: const Color(0xFFE8F5E9),      // Background hijau muda
                          onTap: () => _launch('https://wa.me/6285755354846'), // Buka chat WA langsung ke nomor ini
                        ),

                        const SizedBox(width: 12),

                        // Tombol TikTok
                        _SosmedTile(
                          icon: FontAwesomeIcons.tiktok,
                          label: 'TikTok',
                          color: Colors.black87,
                          bgColor: const Color(0xFFF5F5F5),      // Background abu-abu muda
                          onTap: () => _launch('https://www.tiktok.com/'),
                        ),

                        const SizedBox(width: 12),

                        // Tombol Instagram
                        _SosmedTile(
                          icon: FontAwesomeIcons.instagram,
                          label: 'Instagram',
                          color: const Color(0xFFE1306C),        // Merah muda khas Instagram
                          bgColor: const Color(0xFFFCE4EC),      // Background merah muda muda
                          onTap: () => _launch('https://www.instagram.com/'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ================= LOKASI MAP =================
              _buildSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Judul kiri, tombol kanan
                      children: [
                        _sectionTitle('Lokasi Kami'),

                        // Tombol "Buka Maps" di pojok kanan atas
                        GestureDetector(
                          onTap: () => _launch('https://maps.app.goo.gl/'), // Buka Google Maps saat ditekan
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEEDFE),             // Background ungu muda
                              borderRadius: BorderRadius.circular(20),    // Bentuk pil
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.open_in_new, size: 12, color: kPrimary), // Icon buka tab baru
                                SizedBox(width: 4),
                                Text(
                                  'Buka Maps',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: kPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Peta lokasi — ditekan akan membuka Google Maps
                    Stack(
                      children: [

                        // Tampilan peta OpenStreetMap
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14), // Sudut peta melengkung
                          child: SizedBox(
                            width: double.infinity,
                            height: 170,
                            child: FlutterMap(
                              options: const MapOptions(
                                initialCenter: LatLng(-7.5631, 111.9187), // Koordinat lokasi toko
                                initialZoom: 15,                          // Level zoom peta (semakin besar semakin dekat)
                                interactionOptions: InteractionOptions(
                                  flags: InteractiveFlag.none,            // Nonaktifkan semua gesture (zoom, drag) agar peta statis
                                ),
                              ),
                              children: [

                                // Layer tile peta dari OpenStreetMap
                                TileLayer(
                                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', // Template URL tile peta
                                  userAgentPackageName: 'com.example.app',                       // Identitas app untuk request tile
                                ),

                                // Layer marker merah penanda lokasi toko
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: const LatLng(-7.5631, 111.9187), // Koordinat marker sama dengan center peta
                                      width: 40,
                                      height: 40,
                                      child: const Icon(
                                        Icons.location_on,
                                        color: Colors.red,                    // Merah agar mudah terlihat di peta
                                        size: 36,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Layer transparan di atas peta untuk menangkap tap user
                        Positioned.fill(
                          child: GestureDetector(
                            onTap: () async {
                              // Coba buka via aplikasi Google Maps (geo: scheme)
                              final geoUri = Uri.parse(
                                'geo:-7.5631,111.9187?q=-7.5631,111.9187(Refi+Frozen+Food)',
                              );
                              if (await canLaunchUrl(geoUri)) {
                                await launchUrl(geoUri);              // Buka langsung di aplikasi Maps
                              } else {
                                // Jika aplikasi Maps tidak ada, buka via browser
                                final webUri = Uri.parse(
                                  'https://www.google.com/maps/search/?api=1&query=-7.5631,111.9187',
                                );
                                await launchUrl(webUri, mode: LaunchMode.externalApplication);
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.transparent,            // Transparan agar peta tetap terlihat
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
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

  // ================= TITLE SECTION =================
  Widget _sectionTitle(String text) {   // Fungsi reusable untuk membuat judul di setiap section
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: kBlue,                   // Warna biru tua untuk semua judul section
      ),
    );
  }

  // ================= GARIS PEMBATAS =================
  Widget _divider() => Divider(         // Garis tipis pemisah antar baris informasi
        height: 1,
        thickness: 0.8,
        color: Colors.grey.shade100,    // Abu-abu sangat muda agar tidak terlalu mencolok
      );

  // ================= TEMPLATE CARD =================
  Widget _buildSection({required Widget child}) { // Fungsi reusable untuk membungkus konten dalam card putih dengan shadow
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface,                            // Background putih
        borderRadius: BorderRadius.circular(18),    // Sudut card melengkung
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4919B9).withValues(alpha: 0.06), // Shadow ungu sangat transparan
            blurRadius: 16,
            offset: const Offset(0, 4),             // Shadow ke bawah agar terlihat seperti mengambang
          ),
        ],
      ),
      child: child,
    );
  }
}

// ================= WIDGET INFO ROW =================
class _InfoRow extends StatelessWidget {  // Widget reusable untuk satu baris informasi (icon + label + value)

  final Widget iconWidget;   // Icon bulat di sisi kiri
  final String label;        // Teks label (judul info)
  final String value;        // Teks isi informasi
  final VoidCallback? onTap; // Opsional: fungsi yang dijalankan saat baris ditekan

  const _InfoRow({
    required this.iconWidget,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,                              // Jalankan fungsi onTap jika ada
      borderRadius: BorderRadius.circular(10),   // Area ripple effect mengikuti sudut
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            iconWidget,                          // Icon bulat berwarna di sisi kiri

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(                          // Label/judul informasi
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(                          // Isi/nilai informasi
                    value,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500, // Abu-abu agar berbeda dari label
                    ),
                  ),
                ],
              ),
            ),

            // Icon panah kanan, hanya muncul jika baris bisa ditekan (onTap tidak null)
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                color: Colors.black26,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }
}

// ================= ICON BULAT =================
class _CircleIcon extends StatelessWidget { // Widget reusable untuk membuat icon dengan background lingkaran berwarna

  final Color bgColor; // Warna background lingkaran
  final Widget child;  // Icon di dalam lingkaran

  const _CircleIcon({
    required this.bgColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle, // Bentuk lingkaran sempurna
      ),
      child: Center(child: child), // Icon diposisikan tepat di tengah lingkaran
    );
  }
}

// ================= SOSMED TILE =================
class _SosmedTile extends StatelessWidget { // Widget reusable untuk tombol sosial media (icon + label dalam kotak)

  final IconData icon;      // Icon sosial media dari FontAwesome
  final String label;       // Nama sosial media (WhatsApp, TikTok, dll)
  final Color color;        // Warna icon dan teks
  final Color bgColor;      // Warna background kotak tombol
  final VoidCallback onTap; // Fungsi yang dijalankan saat tombol ditekan

  const _SosmedTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(          // Expanded agar setiap tombol mengambil lebar yang sama secara otomatis
      child: GestureDetector(
        onTap: onTap,         // Jalankan fungsi buka link saat ditekan
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              FaIcon(icon, color: color, size: 22), // Icon sosmed dari FontAwesome
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,                     // Warna teks sama dengan warna icon
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}