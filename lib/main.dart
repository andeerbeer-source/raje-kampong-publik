import 'package:flutter/material.dart';
import 'screens/beranda_screen.dart';
import 'screens/form_pengaduan_screen.dart';
import 'screens/cari_tiket_screen.dart';
import 'screens/info_screen.dart';

void main() {
  runApp(const RajeKampongApp());
}

class RajeKampongApp extends StatelessWidget {
  const RajeKampongApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Si Raje Kampong',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00796B),
          primary: const Color(0xFF00796B),
          secondary: const Color(0xFFD32F2F),
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF00695C),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  String? _kodeTiketDipilih;

  void _bukaCariTiket([String? kode]) {
    setState(() {
      _kodeTiketDipilih = kode;
      _selectedIndex = 2;
    });
  }

  void _pindahTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      BerandaScreen(
        onCariTiket: _bukaCariTiket,
        onKirimBaru: () => _pindahTab(1),
        onBukaInfo: () => _pindahTab(3),
      ),
      FormPengaduanScreen(
        onSuksesKirim: (kodeBaru) => _bukaCariTiket(kodeBaru),
      ),
      CariTiketScreen(initialKode: _kodeTiketDipilih),
      const InfoScreen(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _pindahTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.send_outlined),
            selectedIcon: Icon(Icons.send),
            label: 'Kirim Aduan',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Cek Tiket',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'Alur & Syarat',
          ),
        ],
      ),
    );
  }
}
