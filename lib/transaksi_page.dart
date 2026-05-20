import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_provider.dart';
import 'services/api_service.dart';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hpController = TextEditingController();
  final ApiService _apiService = ApiService();
  String _metodePembayaran = 'Tunai';

  @override
  void dispose() {
    _namaController.dispose();
    _hpController.dispose();
    super.dispose();
  }

  void _prosesSelesai(BuildContext context, CartProvider cart) async {
    if (_namaController.text.isEmpty || _hpController.text.isEmpty) {
      _showSnackBar('Tolong isi Nama dan Nomor HP dulu ya!');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final respon = await _apiService.kirimPesanan({
        'nama': _namaController.text,
        'nomor_hp': _hpController.text,
        'metode_pembayaran': _metodePembayaran,
        'total_bayar': cart.subtotal,
        'items': cart.items.map((item) => {
          'id': item['id'],
          'name': item['name'],
          'qty': item['qty'],
          'price': item['price'],
          'imageUrl': item['image'],
        }).toList(),
      });

      if (!mounted) return;
      Navigator.pop(context); // tutup loading

      if (respon['status'] == 'success') {
        _showDialogSukses(context, cart);
      } else {
        _showSnackBar(respon['message'] ?? 'Gagal menyimpan pesanan');
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showSnackBar('Terjadi kesalahan koneksi: $e');
    }
  }

  void _showSnackBar(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  void _showDialogSukses(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Berhasil!',
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
        content: Text(
            'Pesanan atas nama ${_namaController.text} berhasil dikirim, silahkan datang ke toko untuk melakukan pembayaran.'),
        actions: [
          TextButton(
            onPressed: () {
              cart.clearCart();
              Navigator.pop(context); // tutup dialog
              Navigator.pop(context); // kembali dari TransaksiPage
              Navigator.pop(context); // kembali dari CartPage ke Beranda
            },
            child: const Text('OKE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF9CA7D2),
      appBar: AppBar(
        title: const Text('Konfirmasi Pesanan',
            style: TextStyle(
                color: Color(0xFF1F21AA), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCard(
              title: 'Data Penerima',
              icon: Icons.person_outline,
              child: Column(
                children: [
                  TextField(
                    controller: _namaController,
                    decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _hpController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'Nomor WhatsApp',
                        border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            _buildCard(
              title: 'Rincian Barang',
              icon: Icons.list_alt,
              child: Column(
                children: [
                  ...cart.items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item['image'],
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) =>
                                    const Icon(Icons.fastfood, size: 50),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item['name'],
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  Text(
                                      "${item['qty']} x ${cart.formatRupiah(item['price'])}"),
                                ],
                              ),
                            ),
                            Text(
                                cart.formatRupiah(
                                    item['price'] * item['qty']),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Bayar:',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(cart.formatRupiah(cart.subtotal),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            _buildCard(
              title: 'Metode Pembayaran',
              icon: Icons.payment,
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('Tunai / COD'),
                    value: 'Tunai',
                    groupValue: _metodePembayaran,
                    onChanged: (v) => setState(() => _metodePembayaran = v!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Transfer / QRIS'),
                    value: 'Non-Tunai',
                    groupValue: _metodePembayaran,
                    onChanged: (v) => setState(() => _metodePembayaran = v!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1F21AA),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () => _prosesSelesai(context, cart),
                child: const Text('KONFIRMASI SEKARANG',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
      {required String title,
      required IconData icon,
      required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1F21AA)),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 25),
          child,
        ],
      ),
    );
  }
}