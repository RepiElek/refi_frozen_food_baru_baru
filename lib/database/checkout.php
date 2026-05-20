<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=utf-8");

// Tangani preflight OPTIONS request dari Flutter
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

include "koneksi.php";

// Ambil data JSON dari body request
$raw  = file_get_contents("php://input");
$data = json_decode($raw, true);

// Validasi: pastikan semua field ada
if (
    empty($data["nama_pelanggan"]) ||
    empty($data["nomor_wa"]) ||
    empty($data["metode_pembayaran"]) ||
    !isset($data["total_bayar"])
) {
    echo json_encode([
        "status"  => "error",
        "message" => "Data tidak lengkap. Pastikan semua field terisi."
    ]);
    exit();
}

// Sanitasi input
$nama   = $conn->real_escape_string(trim($data["nama_pelanggan"]));
$wa     = $conn->real_escape_string(trim($data["nomor_wa"]));
$metode = $conn->real_escape_string(trim($data["metode_pembayaran"]));
$total  = floatval($data["total_bayar"]);

// Simpan ke database
$sql = "INSERT INTO transaksi (nama_pelanggan, nomor_wa, metode_pembayaran, total_bayar)
        VALUES ('$nama', '$wa', '$metode', '$total')";

if ($conn->query($sql)) {
    echo json_encode([
        "status"       => "success",
        "message"      => "Transaksi berhasil disimpan",
        "id_transaksi" => $conn->insert_id
    ]);
} else {
    echo json_encode([
        "status"  => "error",
        "message" => "Gagal menyimpan: " . $conn->error
    ]);
}

$conn->close();
?>
