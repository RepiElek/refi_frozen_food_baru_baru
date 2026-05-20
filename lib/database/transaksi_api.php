<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

$conn = new mysqli("localhost", "root", "", "refi_frozen_food");

$sql = "SELECT id, nama_pelanggan as name, tanggal as date, nomor_hp as phone, total_bayar as total, status 
        FROM transaksi ORDER BY tanggal DESC";
$result = $conn->query($sql);

$riwayat = [];

if ($result) {
    while ($row = $result->fetch_assoc()) {
        $id_t = $row['id'];
        
        // Ambil produk yang dibeli untuk transaksi ini
        $items_query = "SELECT nama_produk as name, harga_satuan as price, jumlah as qty, gambar as imageUrl 
                        FROM detail_transaksi WHERE id_transaksi = $id_t";
        $items_result = $conn->query($items_query);
        
        $row['items'] = $items_result->fetch_all(MYSQLI_ASSOC);
        $riwayat[] = $row;
    }
    echo json_encode($riwayat);
} else {
    echo json_encode([]);
}

$conn->close();
?>