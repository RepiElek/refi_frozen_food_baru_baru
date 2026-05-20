<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

$conn = new mysqli("localhost", "root", "", "refi_frozen_food");

if ($conn->connect_error) {
    die(json_encode([
        "status" => "error",
        "message" => "Koneksi gagal"
    ]));
}

$sql = "
SELECT 
    t.id AS transaksi_id,
    t.nama_pelanggan,
    t.nomor_hp,
    t.metode_pembayaran,
    t.total_bayar,
    t.tanggal,
    t.status,

    dt.id_produk,
    dt.nama_produk,
    dt.harga_satuan,
    dt.jumlah,
    dt.gambar

FROM transaksi t
JOIN detail_transaksi dt 
    ON t.id = dt.id_transaksi
ORDER BY t.id DESC
";

$result = $conn->query($sql);

if (!$result) {
    die(json_encode([
        "status" => "error",
        "message" => $conn->error
    ]));
}

$orders = [];

while ($row = $result->fetch_assoc()) {

    $id = $row['transaksi_id'];

    if (!isset($orders[$id])) {
        $orders[$id] = [
            "id" => $id,
            "name" => $row['nama_pelanggan'],
            "phone" => $row['nomor_hp'],
            "payment" => $row['metode_pembayaran'],
            "date" => $row['tanggal'],
            "status" => $row['status'],
            "total" => (int)$row['total_bayar'],
            "items" => []
        ];
    }

    $orders[$id]["items"][] = [
        "product_id" => $row['id_produk'],
        "name" => $row['nama_produk'],
        "imageUrl" => $row['gambar'],
        "qty" => (int)$row['jumlah'],
        "price" => (int)$row['harga_satuan']
    ];
}

echo json_encode([
    "status" => "success",
    "data" => array_values($orders)
]);

$conn->close();
?>