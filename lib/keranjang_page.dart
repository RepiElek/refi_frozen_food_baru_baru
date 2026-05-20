import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_provider.dart';
import 'transaksi_page.dart';

class KeranjangPage extends StatelessWidget {
  const KeranjangPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF9CA7D2),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: cart.items.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                      child: Column(
                        children: [
                          _buildOrderSummaryCard(context, cart),
                          const SizedBox(height: 14),
                          _buildTotalCard(context, cart),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.canPop(context) ? Navigator.pop(context) : null,
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1F21AA), size: 28),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8),
          const Text(
            'Keranjang Saya',
            style: TextStyle(
              color: Color(0xFF1F21AA),
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.white54),
          SizedBox(height: 16),
          Text('Keranjang masih kosong',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          Text('Tambahkan produk dari katalog',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryCard(BuildContext context, CartProvider cart) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text('Rangkuman Pesanan',
                style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w700)),
          ),
          const Divider(color: Color(0xFFD9D9D9), thickness: 2, height: 0),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cart.items.length,
            separatorBuilder: (_, __) =>
                const Divider(color: Color(0xFFD9D9D9), thickness: 2, height: 0),
            itemBuilder: (context, index) {
              final item = cart.items[index];
              return _buildCartItem(context, cart, item);
            },
          ),
          const Divider(color: Color(0xFFD9D9D9), thickness: 2, height: 0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal Pesanan',
                    style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w400)),
                Text(cart.formatRupiah(cart.subtotal),
                    style: const TextStyle(
                        color: Colors.black, fontSize: 18, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(BuildContext context, CartProvider cart) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Total',
                        style: TextStyle(
                            color: Colors.black, fontSize: 22, fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: ' (${cart.totalItems} item)',
                        style: const TextStyle(
                            color: Colors.black, fontSize: 22, fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                Text(
                  cart.formatRupiah(cart.subtotal),
                  style: const TextStyle(
                      color: Color(0xFFFF0000), fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: cart.items.isEmpty
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const TransaksiPage()),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4919B9),
                  disabledBackgroundColor: Colors.grey,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                  elevation: 4,
                ),
                child: const Text(
                  'Lanjut Ke Pembayaran',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartProvider cart, Map<String, dynamic> item) {
    final String productId = item['id'];
    final bool maxReached = item['qty'] >= item['stock'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Gambar produk
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              item['image'],
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.fastfood, color: Colors.grey, size: 36),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Info produk + qty control
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'],
                  style: const TextStyle(
                      color: Colors.black, fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text('Stok: ${item['stock']}',
                    style: const TextStyle(color: Colors.black54, fontSize: 13)),
                const SizedBox(height: 8),

                // Tombol - qty +
                Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: const Color(0xFF1F21AA), width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol kurang
                      GestureDetector(
                        onTap: () => cart.decrement(productId),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: const Icon(Icons.remove, size: 14, color: Color(0xFF1F21AA)),
                        ),
                      ),

                      // Angka qty
                      Container(
                        constraints: const BoxConstraints(minWidth: 28),
                        alignment: Alignment.center,
                        child: Text(
                          '${item['qty']}',
                          style: const TextStyle(
                              color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),

                      // Tombol tambah (abu jika sudah max stok)
                      GestureDetector(
                        onTap: maxReached ? null : () => cart.increment(productId),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Icon(
                            Icons.add,
                            size: 14,
                            // Abu jika sudah max, biru jika masih bisa tambah
                            color: maxReached
                                ? Colors.grey
                                : const Color(0xFF1F21AA),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Harga + hapus
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Tombol hapus
              GestureDetector(
                onTap: () {
                  final name = item['name'];
                  cart.removeItem(productId); // pakai ID bukan name
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$name dihapus dari keranjang'),
                      backgroundColor: Colors.redAccent,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
              ),
              const SizedBox(height: 18),

              // Total harga item
              Text(
                cart.formatRupiah(item['price'] * item['qty']),
                style: const TextStyle(
                    color: Colors.black, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              if (item['qty'] > 1)
                Text(
                  '${cart.formatRupiah(item['price'])}/pcs',
                  style: const TextStyle(color: Colors.black38, fontSize: 11),
                ),
            ],
          ),
        ],
      ),
    );
  }
}