import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'opening.dart';
import 'beranda.dart';
import 'kontak.dart';
import 'katalog_produk.dart';
import 'keranjang_page.dart';
import 'cart_provider.dart';
import 'login_admin.dart';
import 'beranda_admin.dart';
import 'kelola_produk.dart';
import 'laporan_penjualan.dart';
import 'profile_admin.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Refi Frozen Food',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4919B9)),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFF9CA7D2),
      ),
      home: const SplashScreenAdmin(),
      routes: {
        '/opening': (context) => const SplashScreenAdmin(),
        '/beranda': (context) => const MainShell(currentIndex: 0, isAdmin: false),
        '/admin-dashboard': (context) => const MainShell(currentIndex: 0, isAdmin: true),
        '/kontak': (context) => const MainShell(currentIndex: 1),
        '/katalog': (context) => const MainShell(currentIndex: 2),
        '/keranjang': (context) => const KeranjangPage(),
        '/login-admin': (context) => const LoginAdminPage(),
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final int currentIndex;
  final bool isAdmin;

  const MainShell({super.key, this.currentIndex = 0, this.isAdmin = false});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _selectedIndex;

  final List<Widget> _userPages = [
    const Beranda(),
    const KontakPage(),
    const KatalogProduk(),
  ];

  final List<Widget> _adminPages = [
    const DaftarOrderPage(),
    const KelolaProdukScreen(),
    const LaporanPenjualanPage(),
    const ProfileAdminPage(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.currentIndex;
  }

  void _onItemTapped(int index) {
    if (!widget.isAdmin && index == 3) {
      Navigator.pushNamed(context, '/login-admin');
      return;
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final currentPages = widget.isAdmin ? _adminPages : _userPages;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: currentPages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white60,
        backgroundColor: const Color(0xFF4919B9),
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
        items: widget.isAdmin ? _adminNavItems() : _userNavItems(),
      ),
    );
  }

  List<BottomNavigationBarItem> _adminNavItems() {
    return const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Produk'),
      BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Laporan'),
      BottomNavigationBarItem(icon: Icon(Icons.account_circle), label: 'Profile'),
    ];
  }

  List<BottomNavigationBarItem> _userNavItems() {
    return const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
      BottomNavigationBarItem(icon: Icon(Icons.phone), label: 'Kontak'),
      BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Katalog'),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Admin'),
    ];
  }
}