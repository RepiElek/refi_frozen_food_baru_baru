<?php
// Mencegah error PHP tampil sebagai HTML agar JSON tidak rusak
error_reporting(0); 

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
header("Content-Type: application/json");

// Koneksi ke database
$conn = new mysqli("localhost", "root", "", "refi_frozen_food");

// Cek koneksi agar tidak mengeluarkan error teks biasa
if ($conn->connect_error) {
    die(json_encode(["status" => "error", "message" => "Koneksi database gagal"]));
}

$method = $_SERVER['REQUEST_METHOD'];
if ($method == 'OPTIONS') { exit; }

// Ambil data JSON dari Flutter
$input = file_get_contents('php://input');
$data = json_decode($input, true);

switch ($method) {
    case 'GET':
        if (isset($_GET['id'])) {
            $id = (int)$_GET['id'];
            $res = $conn->query("SELECT id_admin, username, nama_lengkap, email, foto FROM admin WHERE id_admin = $id");
            echo json_encode($res->fetch_assoc());
        } else {
            $res = $conn->query("SELECT id_admin, username, nama_lengkap, email, foto FROM admin ORDER BY id_admin DESC");
            echo json_encode($res->fetch_all(MYSQLI_ASSOC));
        }
        break;

    case 'POST':
        // FITUR LOGIN: Jika ada parameter action=login di URL atau JSON
        if ((isset($_GET['action']) && $_GET['action'] == 'login') || (isset($data['action']) && $data['action'] == 'login')) {
            $user = $conn->real_escape_string($data['username']);
            $pass = $conn->real_escape_string($data['password']);

           
// ATAU jika ingin mendukung keduanya:
$sql = "SELECT * FROM admin WHERE (username='$user' OR email='$user') AND password='$pass'";
            $res = $conn->query($sql);

            if ($res->num_rows > 0) {
                $admin = $res->fetch_assoc();
                echo json_encode([
                    "status" => "success",
                    "message" => "Selamat Datang, " . $admin['nama_lengkap'],
                    "data" => [
                        "id_admin"       => $admin['id_admin'],
                        "username"       => $admin['username'],
                        "nama_lengkap"   => $admin['nama_lengkap'],
                        "email"          => $admin['email'],
                        "foto"           => $admin['foto'],
                        "password"       => $admin['password'] // ✅ TAMBAHAN INx
                    ]
                ]);
            } else {
                echo json_encode(["status" => "error", "message" => "Username atau Password salah!"]);
            }
        } 
        // FITUR REGISTER / TAMBAH ADMIN
        else {
            $user = $conn->real_escape_string($data['username']);
            $pass = $conn->real_escape_string($data['password']);
            $nama = $conn->real_escape_string($data['nama_lengkap']);
            $mail = $conn->real_escape_string($data['email']);
            $foto_name = "default.png";

            if (!empty($data['foto_base64'])) {
                $foto_name = "admin_" . time() . ".jpg";
                if(!file_exists(__DIR__ . "/img/")) { mkdir(__DIR__ . "/img/", 0777, true); }
                file_put_contents(__DIR__ . "/img/" . $foto_name, base64_decode($data['foto_base64']));
            }

            $sql = "INSERT INTO admin (username, password, nama_lengkap, email, foto) 
                    VALUES ('$user', '$pass', '$nama', '$mail', '$foto_name')";
            
            if ($conn->query($sql)) {
                echo json_encode(["status" => "success", "message" => "Admin berhasil ditambah"]);
            } else {
                echo json_encode(["status" => "error", "message" => $conn->error]);
            }
        }
        break;

    case 'PUT':
        $id   = (int)$data['id_admin'];
        $user = $conn->real_escape_string($data['username']);
        $pass = $conn->real_escape_string($data['password']);
        $nama = $conn->real_escape_string($data['nama_lengkap']);
        $mail = $conn->real_escape_string($data['email']);

        if (!empty($data['foto_base64'])) {
            $foto_name = "admin_" . time() . ".jpg";
            file_put_contents(__DIR__ . "/img/" . $foto_name, base64_decode($data['foto_base64']));
            $sql = "UPDATE admin SET username='$user', password='$pass', nama_lengkap='$nama', email='$mail', foto='$foto_name' WHERE id_admin=$id";
        } else {
            $sql = "UPDATE admin SET username='$user', password='$pass', nama_lengkap='$nama', email='$mail' WHERE id_admin=$id";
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
            $res = $conn->query("SELECT foto FROM admin WHERE id_admin=$id");
            $row = $res->fetch_assoc();
            if ($row && $row['foto'] != 'default.png') {
                @unlink(__DIR__ . "/img/" . $row['foto']);
            }
            $sql = "DELETE FROM admin WHERE id_admin=$id";
            if ($conn->query($sql)) {
                echo json_encode(["status" => "success"]);
            } else {
                 echo json_encode(["status" => "error", "message" => $conn->error]);
            }
        }
        break;
}
$conn->close();
?>