<?php
$host = "localhost";
$user = "root";
$pass = "";        // kosong = default XAMPP
$db   = "coba";

$conn = new mysqli($host, $user, $pass, $db);

if ($conn->connect_error) {
    die(json_encode([
        "status"  => "error",
        "message" => "Koneksi gagal: " . $conn->connect_error
    ]));
}

$conn->set_charset("utf8");
?>
