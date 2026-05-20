<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

// Koneksi ke database
$conn = new mysqli("localhost", "root", "", "refi_frozen_food");

if ($conn->connect_error) {
    echo json_encode(["status" => "error", "message" => "Koneksi database gagal"]);
    exit();
}

// Ambil input JSON
$json = file_get_contents('php://input');
$data = json_decode($json, true);

if (!empty($data['nama']) && !empty($data['nomor_hp']) && !empty($data['items'])) {
    $nama   = $conn->real_escape_string($data['nama']);
    $hp     = $conn->real_escape_string($data['nomor_hp']);
    $metode = $conn->real_escape_string($data['metode_pembayaran']);
    $total  = (int)$data['total_bayar'];
    $items  = $data['items']; 

    // 1. Simpan ke tabel transaksi (id otomatis auto-increment)
    $sql = "INSERT INTO transaksi (nama_pelanggan, nomor_hp, metode_pembayaran, total_bayar) 
            VALUES ('$nama', '$hp', '$metode', $total)";

    if ($conn->query($sql) === TRUE) {
        $id_transaksi = $conn->insert_id; // Mengambil ID transaksi yang baru dibuat

        // 2. Loop simpan detail dan potong stok
        foreach ($items as $item) {
            $p_id    = (int)$item['id'];
            $p_name  = $conn->real_escape_string($item['name']);
            $p_qty   = (int)$item['qty'];
            $p_price = (int)$item['price'];
            $p_img   = $conn->real_escape_string($item['imageUrl']);

            // Simpan detail belanja
            $conn->query("INSERT INTO detail_transaksi (id_transaksi, id_produk, nama_produk, jumlah, harga_satuan, gambar) 
                          VALUES ($id_transaksi, $p_id, '$p_name', $p_qty, $p_price, '$p_img')");

            // POTONG STOK: Mengurangi stok produk di database secara otomatis
            $conn->query("UPDATE produk SET stock = stock - $p_qty WHERE id = $p_id");
        }

        echo json_encode(["status" => "success", "message" => "Pesanan berhasil dan stok diperbarui"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal simpan transaksi: " . $conn->error]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}

$conn->close();
?>