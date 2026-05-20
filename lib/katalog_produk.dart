import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_service.dart';
import 'kelola_produk.dart';
import 'cart_provider.dart';

class KatalogProduk extends StatefulWidget {
  const KatalogProduk({super.key});

  @override
  State<KatalogProduk> createState() => _KatalogProdukState();
}

class _KatalogProdukState extends State<KatalogProduk> {
  final ApiService _apiService = ApiService();
  List<Produk> _listProduk = [];
  bool _isLoading = true;

  final String storageUrl = "http://${ApiService.serverHost}/img/";

  String selectedCategory = "Sosis";
  String searchText = "";
  TextEditingController searchController = TextEditingController();
  double cartScale = 1.0;

  @override
  void initState() {
    super.initState();
    _ambilDataProduk();
  }

  Future<void> _ambilDataProduk() async {
    setState(() => _isLoading = true);
    try {
      final data = await _apiService.fetchProduk();
      setState(() {
        _listProduk = data.map((item) => Produk(
          id: item['id'].toString(),
          nama: item['nama'].toString(),
          kategori: item['kategori'] ?? 'Sosis',
          deskripsi: item['deskripsi'] ?? '',
          stock: int.tryParse(item['stock'].toString()) ?? 0,
          harga: double.tryParse(item['harga'].toString()) ?? 0,
          imageUrl: item['image_url'] ?? '',
        )).toList();
      });
    } catch (e) {
      debugPrint("Error API: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Produk> filteredProducts = _listProduk.where((p) {
      bool matchCategory = p.kategori.toLowerCase() == selectedCategory.toLowerCase();
      bool matchSearch = p.nama.toLowerCase().contains(searchText.toLowerCase());
      return matchCategory && matchSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 75, 23, 185),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Katalog Produk",
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xff1F2A66))),
                      Text("Order Your Favourite Produk!",
                          style: TextStyle(fontSize: 14, color: Colors.black54)),
                    ],
                  ),
                  _buildCartBadge(),
                ],
              ),
            ),

            /// SEARCH BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 45,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) => setState(() => searchText = value),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: "Cari frozen food...",
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// PRODUCT AREA
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(top: 20, left: 15, right: 15),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    /// CATEGORY SELECTOR
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ["Sosis", "Nugget", "Bakso"]
                            .map((cat) => _categoryItem(cat))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 15),

                    /// GRID VIEW
                    Expanded(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : filteredProducts.isEmpty
                              ? const Center(child: Text("Produk tidak ditemukan"))
                              : GridView.builder(
                                  itemCount: filteredProducts.length,
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.75,
                                  ),
                                  itemBuilder: (context, index) =>
                                      _productCard(filteredProducts[index]),
                                ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartBadge() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/keranjang'),
      child: Stack(
        children: [
          const Icon(Icons.shopping_cart_outlined, size: 35, color: Color(0xff1F2A66)),
          Positioned(
            right: 0,
            top: 0,
            child: AnimatedScale(
              scale: cartScale,
              duration: const Duration(milliseconds: 200),
              child: Consumer<CartProvider>(
                builder: (context, cart, child) => cart.items.isEmpty
                    ? const SizedBox()
                    : Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                            color: Colors.red, shape: BoxShape.circle),
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                        child: Text(
                          // ── Angka = jumlah JENIS produk, bukan total qty ──
                          "${cart.items.length}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryItem(String name) {
    bool isActive = selectedCategory == name;
    return GestureDetector(
      onTap: () => setState(() {
        selectedCategory = name;
        searchController.clear();
        searchText = "";
      }),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xff4A34B1) : const Color(0xffD9D9D9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(name,
            style: TextStyle(
                color: isActive ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _productCard(Produk produk) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final sudahDiKeranjang = cart.isInCart(produk.id);
        final habis = produk.stock <= 0;
        final bisaTambah = !habis && !sudahDiKeranjang;

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xff4A34B1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Gambar produk dengan overlay abu jika sudah di keranjang ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Gambar produk
                        Image.network(
                          "$storageUrl${produk.imageUrl}",
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.white24,
                            child: const Icon(Icons.fastfood,
                                color: Colors.white, size: 40),
                          ),
                        ),

                        // Overlay abu-abu + icon centang jika sudah di keranjang
                        if (sudahDiKeranjang)
                          Container(
                            color: Colors.black.withOpacity(0.55),
                            child: const Center(
                              child: Icon(
                                Icons.check_circle,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ),

                        // Overlay merah + icon block jika stok habis
                        if (habis)
                          Container(
                            color: Colors.black.withOpacity(0.55),
                            child: const Center(
                              child: Icon(
                                Icons.block,
                                color: Colors.redAccent,
                                size: 40,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  produk.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  "Stok: ${produk.stock}",
                  style: TextStyle(
                      color: habis ? Colors.redAccent : Colors.white70,
                      fontSize: 11),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Rp ${produk.harga.toInt()}",
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                    GestureDetector(
                      onTap: bisaTambah
                          ? () {
                              cart.addItem(
                                id: produk.id,
                                name: produk.nama,
                                price: produk.harga.toInt(),
                                image: "$storageUrl${produk.imageUrl}",
                                stock: produk.stock,
                              );
                              _animateCart();
                            }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: bisaTambah ? Colors.white : Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          habis
                              ? Icons.block
                              : sudahDiKeranjang
                                  ? Icons.check
                                  : Icons.add,
                          color: sudahDiKeranjang ? Colors.green : Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _animateCart() {
    setState(() => cartScale = 1.5);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => cartScale = 1.0);
    });
  }
}