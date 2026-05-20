import 'package:flutter/material.dart';
import 'beranda_admin.dart';

class DetailPesananPage extends StatefulWidget {
  final Order order;
  final VoidCallback onStatusChanged;

  const DetailPesananPage({
    super.key,
    required this.order,
    required this.onStatusChanged,
  });

  @override
  State<DetailPesananPage> createState() => _DetailPesananPageState();
}

class _DetailPesananPageState extends State<DetailPesananPage> {

  // ================= IP SERVER =================
  static const String serverHost = "172.16.106.22";

  // ================= FIX URL GAMBAR =================
  String getImageUrl(String path) {
    if (path.isEmpty) return "";

    path = path.trim();

    // otomatis ganti IP lama ke IP baru
    path = path.replaceAll(
      "172.16.115.111",
      serverHost,
    );

    // kalau sudah full URL
    if (path.startsWith('http')) {
      return path;
    }

    // hapus slash depan
    if (path.startsWith('/')) {
      path = path.substring(1);
    }

    // default
    return "http://$serverHost/$path";
  }

  // ================= DIALOG STATUS =================
  void _showStatusDialog(OrderStatus newStatus) {
    bool isSelesai = newStatus == OrderStatus.selesai;

    String statusTitle =
        isSelesai ? "Selesaikan Pesanan?" : "Proses Pesanan?";

    Color themeColor =
        isSelesai ? const Color(0xFF34C759) : const Color(0xFFFF8605);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          alignment: Alignment.topCenter,
          backgroundColor: themeColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),

          // ================= TITLE =================
          title: Row(
            children: [
              Icon(
                isSelesai
                    ? Icons.check_circle
                    : Icons.sync,
                color: Colors.white,
              ),

              const SizedBox(width: 10),

              Text(
                statusTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ],
          ),

          // ================= CONTENT =================
          content: Text(
            "Anda akan mengubah status pesanan ini menjadi "
            "${isSelesai ? 'SELESAI' : 'DIPROSES'}.",
            style: const TextStyle(
              color: Colors.white,
            ),
          ),

          // ================= BUTTON =================
          actions: [

            // batal
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                "BATAL",
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
            ),

            // ubah status
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: themeColor,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              onPressed: () {

                updateOrderStatus(
                  widget.order,
                  newStatus,
                );

                widget.onStatusChanged();

                setState(() {});

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isSelesai
                          ? "Pesanan selesai! Cek di laporan."
                          : "Status berhasil diperbarui!",
                    ),

                    backgroundColor:
                        isSelesai
                            ? Colors.green[800]
                            : Colors.orange[800],

                    behavior:
                        SnackBarBehavior.floating,
                  ),
                );
              },

              child: const Text("YA, UBAH"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    final o = widget.order;

    return Scaffold(

      backgroundColor: const Color(0xFF9CA7D2),

      // ================= APPBAR =================
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      // ================= BODY =================
      body: SingleChildScrollView(

        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            // ================= CARD =================
            Card(
              elevation: 3,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),

              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Column(
                  children: [

                    // ================= INFO =================
                    _infoRow('Nama', o.name),
                    _infoRow('Tanggal', o.date),
                    _infoRow('Telepon', o.phone),

                    const Divider(
                      height: 30,
                      thickness: 1,
                    ),

                    // ================= LIST PRODUK =================
                    ...o.items.map((item) {

                      final imageUrl =
                          getImageUrl(item.imageUrl);

                      // debug
                      print("IMAGE DB = ${item.imageUrl}");
                      print("FINAL URL = $imageUrl");

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                        ),

                        child: Row(
                          children: [

                            // ================= IMAGE =================
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(8),

                              child: imageUrl.isEmpty
                                  ? _placeholder()
                                  : Image.network(

                                      imageUrl,

                                      width: 60,
                                      height: 60,

                                      fit: BoxFit.cover,

                                      loadingBuilder:
                                          (context,
                                              child,
                                              progress) {

                                        if (progress == null) {
                                          return child;
                                        }

                                        return Container(
                                          width: 60,
                                          height: 60,
                                          color: Colors.grey[200],

                                          child: const Center(
                                            child:
                                                CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        );
                                      },

                                      errorBuilder:
                                          (context,
                                              error,
                                              stackTrace) {

                                        print(
                                          "ERROR IMAGE = $error",
                                        );

                                        print(
                                          "FAILED URL = $imageUrl",
                                        );

                                        return _placeholder();
                                      },
                                    ),
                            ),

                            const SizedBox(width: 12),

                            // ================= NAMA PRODUK =================
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [

                                  Text(
                                    item.name,

                                    style: const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,

                                      fontSize: 16,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    '${item.qty} x Rp ${item.price}',

                                    style: const TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // ================= TOTAL ITEM =================
                            Text(
                              'Rp ${item.qty * item.price}',

                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const Divider(
                      height: 30,
                      thickness: 1,
                    ),

                    // ================= TOTAL =================
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,

                      children: [

                        const Text(
                          'Total Pembayaran',

                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        Text(
                          'Rp ${o.total}',

                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold,

                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ================= BUTTON STATUS =================
            Row(
              children: [

                // ================= DIPROSES =================
                Expanded(
                  child: ElevatedButton(

                    onPressed: () {
                      _showStatusDialog(
                        OrderStatus.diproses,
                      );
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFFFF8605),

                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 15,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),

                    child: const Text(
                      'Set Diproses',

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // ================= SELESAI =================
                Expanded(
                  child: ElevatedButton(

                    onPressed: () {
                      _showStatusDialog(
                        OrderStatus.selesai,
                      );
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF34C759),

                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 15,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),

                    child: const Text(
                      'Set Selesai',

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= PLACEHOLDER =================
  Widget _placeholder() {
    return Container(
      width: 60,
      height: 60,

      color: Colors.grey[300],

      child: const Icon(
        Icons.fastfood,
        size: 30,
      ),
    );
  }

  // ================= INFO ROW =================
  Widget _infoRow(
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 6,
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          SizedBox(
            width: 90,

            child: Text(
              '$label:',

              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,

              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}