<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

$conn = new mysqli("localhost", "root", "", "refi_frozen_food");

$id = $_POST['id'] ?? null;
$status = $_POST['status'] ?? null;

if (!$id || !$status) {
    echo json_encode([
        "status" => "error",
        "message" => "ID atau STATUS kosong"
    ]);
    exit;
}

$sql = "UPDATE transaksi SET status='$status' WHERE id='$id'";

$conn->query($sql);

// 🔥 CEK APAKAH DATA BENAR2 KEUPDATE
if ($conn->affected_rows > 0) {
    echo json_encode([
        "status" => "success",
        "id" => $id,
        "status_baru" => $status
    ]);
} else {
    echo json_encode([
        "status" => "error",
        "message" => "ID tidak ditemukan / data tidak berubah",
        "id" => $id
    ]);
}

$conn->close();
?>