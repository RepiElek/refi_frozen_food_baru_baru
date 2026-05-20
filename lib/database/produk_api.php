<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
header("Content-Type: application/json");

// Ganti "coba" dengan nama database frozen food kamu jika berbeda
$conn = new mysqli("localhost", "root", "", "refi_frozen_food");
$method = $_SERVER['REQUEST_METHOD'];

if ($method == 'OPTIONS') { exit; }

// Ambil data JSON dari Flutter
$data = json_decode(file_get_contents('php://input'), true);

switch ($method) {
    case 'GET':
        // Mengambil semua produk, diurutkan dari yang terbaru
        $res = $conn->query("SELECT * FROM produk ORDER BY id DESC");
        echo json_encode($res->fetch_all(MYSQLI_ASSOC));
        break;

    case 'POST':
        $nama = $conn->real_escape_string($data['nama']);
        $kate = $conn->real_escape_string($data['kategori']); // BARU: Tangkap kategori
        $desk = $conn->real_escape_string($data['deskripsi']);
        $stok = (int)$data['stock'];
        $harg = (double)$data['harga'];
        $img_name = "default.png";

        if (!empty($data['image_base64'])) {
            $img_name = "img_" . time() . ".jpg";
            file_put_contents(__DIR__ . "/img/" . $img_name, base64_decode($data['image_base64']));
        }

        // UPDATE Query INSERT agar menyertakan kolom 'kategori'
        $sql = "INSERT INTO produk (nama, kategori, deskripsi, stock, harga, image_url) 
                VALUES ('$nama', '$kate', '$desk', $stok, $harg, '$img_name')";
        
        if ($conn->query($sql)) {
            echo json_encode(["status" => "success"]);
        } else {
            echo json_encode(["status" => "error", "message" => $conn->error]);
        }
        break;

    case 'PUT':
        $id   = (int)$data['id'];
        $nama = $conn->real_escape_string($data['nama']);
        $kate = $conn->real_escape_string($data['kategori']); // BARU: Tangkap kategori saat edit
        $desk = $conn->real_escape_string($data['deskripsi']);
        $stok = (int)$data['stock'];
        $harg = (double)$data['harga'];

        if (!empty($data['image_base64'])) {
            $img_name = "img_" . time() . ".jpg";
            file_put_contents(__DIR__ . "/img/" . $img_name, base64_decode($data['image_base64']));
            // UPDATE Query dengan gambar & kategori
            $sql = "UPDATE produk SET nama='$nama', kategori='$kate', deskripsi='$desk', stock=$stok, harga=$harg, image_url='$img_name' WHERE id=$id";
        } else {
            // UPDATE Query tanpa ganti gambar tapi tetap update kategori
            $sql = "UPDATE produk SET nama='$nama', kategori='$kate', deskripsi='$desk', stock=$stok, harga=$harg WHERE id=$id";
        }
        
        if ($conn->query($sql)) {
            echo json_encode(["status" => "success"]);
        } else {
            echo json_encode(["status" => "error", "message" => $conn->error]);
        }
        break;

    case 'DELETE':
        if (isset($_GET['id'])) {
            $id = (int)$_GET['id'];
            
            // Ambil nama file lama agar bisa dihapus dari folder img
            $res = $conn->query("SELECT image_url FROM produk WHERE id=$id");
            $row = $res->fetch_assoc();
            if ($row && $row['image_url'] != 'default.png') {
                @unlink(__DIR__ . "/img/" . $row['image_url']);
            }

            $sql = "DELETE FROM produk WHERE id=$id";
            if ($conn->query($sql)) {
                echo json_encode(["status" => "success"]);
            } else {
                 echo json_encode(["status" => "error", "message" => $conn->error]);
            }
        }
        break;
}
?>