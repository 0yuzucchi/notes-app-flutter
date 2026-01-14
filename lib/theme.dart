import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/login_screen.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const NothingNotesApp());
}

class NothingNotesApp extends StatelessWidget {
  const NothingNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nothing Notes',
      debugShowCheckedModeBanner: false,
      theme: NothingTheme.theme,
      home: const LoginScreen(),
    );
  }
}

class NothingTheme {
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color red = Color(0xFFD71921);
  static const Color darkGrey = Color(0xFF1A1A1A);
  static const Color midGrey = Color(0xFF424242);
  static const Color inputFill = Color(0xFF121212); // Warna isi input box baru

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: black,
      brightness: Brightness.dark,
      primaryColor: red,
      canvasColor: black,
      
      // Typography Global (VT323)
      textTheme: GoogleFonts.vt323TextTheme().apply(
        bodyColor: white,
        displayColor: white,
      ),

      colorScheme: const ColorScheme.dark(
        primary: red,
        surface: black,
        onSurface: white,
        secondary: white,
        error: red,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: black,
        foregroundColor: white,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.vt323(
          fontSize: 32, 
          fontWeight: FontWeight.bold, 
          color: white,
          letterSpacing: 2.0
        ),
        iconTheme: const IconThemeData(color: white),
      ),

      // --- INPUT DECORATION (PERBAIKAN TAMPILAN) ---
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill, // Lebih gelap agar menyatu tapi beda layer
        
        // Teks Hint (Placeholder)
        hintStyle: GoogleFonts.vt323(
          color: Colors.grey.shade700, 
          fontSize: 20
        ),
        
        // Label saat diam (di dalam box)
        labelStyle: GoogleFonts.vt323(
          color: Colors.grey.shade500, 
          fontSize: 20
        ),
        
        // Label saat mengetik (naik ke atas) -> Jadi MERAH (Keren!)
        floatingLabelStyle: GoogleFonts.vt323(
          color: red, 
          fontSize: 20,
          fontWeight: FontWeight.bold
        ),

        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        
        // Border Default (Belum diklik)
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), // Sudut lebih kotak (Technical look)
          borderSide: BorderSide(color: Colors.grey.shade900, width: 1.5),
        ),
        
        // Border Saat Diklik (Fokus)
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: white, width: 2), // Putih tegas
        ),
        
        // Border Saat Error
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: red, width: 1.5),
        ),
        
        // Border Saat Error tapi sedang diklik
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: red, width: 2.5),
        ),
      ),
      // ---------------------------------------------

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: red,
        foregroundColor: white,
        shape: CircleBorder(),
        elevation: 0,
      ),

      dividerTheme: const DividerThemeData(
        color: midGrey,
        thickness: 1,
      ),
      
      popupMenuTheme: PopupMenuThemeData(
        color: darkGrey,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: midGrey),
        ),
        textStyle: GoogleFonts.vt323(color: white, fontSize: 18),
      ),
    );
  }
}