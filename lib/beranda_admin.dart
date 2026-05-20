import 'package:flutter/material.dart';
import 'detail_pesanan.dart';
import 'services/api_service.dart';

// --- KONSTANTA WARNA ---
const _orange     = Color(0xFFFF8605);
const _green      = Color(0xFF34C759);
const _titleColor = Color(0xFF1F21AA);
const _bgColor    = Color(0xFF9CA7D2);

// --- ENUM STATUS ---
enum OrderStatus { selesai, diproses }

// --- MODEL ITEM ---
class OrderItem {
  final String imageUrl;
  final String name;
  final int qty;
  final int price;

  const OrderItem({
    required this.imageUrl,
    required this.name,
    required this.qty,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      imageUrl: json['imageUrl'] ?? '',
      name: json['name'] ?? '',
      qty: int.tryParse(json['qty'].toString()) ?? 0,
      price: int.tryParse(json['price'].toString()) ?? 0,
    );
  }
}

// Menyimpan data pesanan
class Order {
  final int id;
  final String name;
  final String date;
  final String phone;
  OrderStatus status;
  final List<OrderItem> items;

  // Metode pembayaran
  final String metode; // 'tunai' / 'non_tunai'

  //Membuat Objek Order
  Order({
    required this.id,
    required this.name,
    required this.date,
    required this.phone,
    required this.status,
    required this.items,
    required this.metode,
  });

  int get total =>
      items.fold(0, (sum, i) => sum + (i.price * i.qty));

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      date: json['date'] ?? '',
      phone: json['phone'] ?? '',
      status: json['status'] == 'selesai'
          ? OrderStatus.selesai
          : OrderStatus.diproses,

      items: (json['items'] as List? ?? [])
          .map((e) => OrderItem.fromJson(e))
          .toList(),

      // Menghindari eror jika 'metode' tidak ada atau null
      metode: (json['metode'] ?? 'tunai')
          .toString()
          .toLowerCase(),
    );
  }
}

// Menyimpan daftar pesanan secara globsl
final ordersNotifier = ValueNotifier<List<Order>>([]);
List<Order> get orders => ordersNotifier.value;

// --- UPDATE STATUS ---
void updateOrderStatus(Order order, OrderStatus newStatus) async {
  order.status = newStatus;
  ordersNotifier.notifyListeners();

  await ApiService().updateStatus(
    order.id,
    newStatus == OrderStatus.selesai ? "selesai" : "diproses",
  );
}

// Ambil data pesanan dari API dan simpan ke ordersNotifier
Future<void> loadOrders() async {
  try {
    final data = await ApiService().fetchPesanan();

    ordersNotifier.value =
        data.map((e) => Order.fromJson(e)).toList();
  } catch (e) {
    print("ERROR LOAD ORDERS: $e");
  }
}

// ==============================
// HALAMAN ADMIN
// ==============================

class DaftarOrderPage extends StatefulWidget {
  const DaftarOrderPage({super.key});

  @override
  State<DaftarOrderPage> createState() => _DaftarOrderPageState();
}
//SEARCH: DAFTAR ORDER PAGE
class _DaftarOrderPageState extends State<DaftarOrderPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: ValueListenableBuilder<List<Order>>(
          valueListenable: ordersNotifier,
          builder: (context, orderList, _) {
            // Filter PENCARIAN pesanan berdasarkan NAMA search
            final list = orderList
                .where((o) =>
                    o.name.toLowerCase().contains(_query))
                .toList();

            return Column(
              children: [
                _buildHeader(),
                _buildSearchBar(),
                const SizedBox(height: 16),
                Expanded(child: _buildOrderList(list)),
              ],
            );
          },
        ),
      ),
    );
  }
  //HEADER, SEARCH BAR, DAN LIST PESANAN
  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Dashboard Admin',
          style: TextStyle(
            color: _titleColor,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
  //MEMBUAT SEARCH BAR
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _query = v.toLowerCase()),
        decoration: InputDecoration(
          hintText: 'Cari nama...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
  
  Widget _buildOrderList(List<Order> list) {
    if (list.isEmpty) {
      return const Center(child: Text('Data tidak ditemukan'));
    }
    // Menampilkan daftar pesanan SECARA OTOMATIS
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: list.length,
      itemBuilder: (context, index) => OrderCard(
        order: list[index],
        onStatusChanged: () => setState(() {}),
      ),
    );
  }
}

// ==============================
// CARD PESANAN
// ==============================
class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onStatusChanged;

  const OrderCard({
    super.key,
    required this.order,
    required this.onStatusChanged,
  });
  //MEMBUAT CARD PESANAN DENGAN WARNA BERBEDA SESUAI STATUS
  @override
  Widget build(BuildContext context) {
    bool isSelesai = order.status == OrderStatus.selesai;
    //MENGATUR CARD PESANAN
    return Card(
      color: Colors.red[900],
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        isThreeLine: true,
        leading: CircleAvatar(
          backgroundColor: Colors.white,
          child: Text('${order.id}',
              style: const TextStyle(color: Colors.black)),
        ),
        //MENAMPILKAN NAMA, TANGGAL, NOMOR HP, STATUS, DAN DETAIL PESANAN
        title: Text(
          order.name,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${order.date}\n${order.phone}',
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            //STATUS PESANAN DENGAN WARNA BERBEDA SESUAI STATUS
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelesai ? _green : _orange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isSelesai ? 'Selesai' : 'Diproses',
                style:
                    const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
            const SizedBox(height: 4),
            // TOMBOL DETAIL PESANAN YANG MENGARAH KE HALAMAN DETAIL PESANAN
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailPesananPage(
                    order: order,
                    onStatusChanged: onStatusChanged,
                  ),
                ),
              ),
              child: const Text(
                'Detail >',
                style: TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}