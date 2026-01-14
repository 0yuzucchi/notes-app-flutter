import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Diperlukan untuk SystemChrome
import 'package:google_fonts/google_fonts.dart'; // Untuk font VT323
import 'theme.dart';
import 'services/storage_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  // Pastikan binding terinisialisasi sebelum mengatur System UI
  WidgetsFlutterBinding.ensureInitialized();

  // Mengatur tampilan Status Bar & Navigation Bar agar menyatu (Hitam/Transparan)
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, // Status bar transparan
    statusBarIconBrightness: Brightness.light, // Ikon status bar putih
    systemNavigationBarColor: NothingTheme.black, // Navigasi bawah hitam pekat
    systemNavigationBarIconBrightness: Brightness.light, // Ikon navigasi putih
  ));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nothing Notes',
      debugShowCheckedModeBanner: false,
      theme: NothingTheme.theme, // Menggunakan tema Nothing dari theme.dart
      home: const CheckAuth(),
    );
  }
}

// Widget Booting / Cek Auth
class CheckAuth extends StatefulWidget {
  const CheckAuth({super.key});

  @override
  State<CheckAuth> createState() => _CheckAuthState();
}

class _CheckAuthState extends State<CheckAuth> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    // Optional: Tambah sedikit delay untuk efek estetik "Booting"
    await Future.delayed(const Duration(milliseconds: 1500));

    final storage = StorageService();
    
    // Pastikan method isLoggedIn() sudah ditambahkan di storage_service.dart
    bool isLoggedIn = await storage.isLoggedIn();

    if (mounted) {
      if (isLoggedIn) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => const HomeScreen()));
      } else {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => const LoginScreen()));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NothingTheme.black, // Background Hitam Pekat
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Loader Merah khas Nothing
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: NothingTheme.red,
                strokeWidth: 2,
              ),
            ),
            const SizedBox(height: 20),
            // Teks Booting dengan Font VT323
            Text(
              "SYSTEM_BOOT...",
              style: GoogleFonts.vt323(
                color: NothingTheme.midGrey,
                fontSize: 18,
                letterSpacing: 2.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}