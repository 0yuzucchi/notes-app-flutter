import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _storageService = StorageService();

  // 1. Fungsi saat tombol ditekan (Hanya validasi form & Munculkan Dialog)
  void _onLoginPressed() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus(); // Tutup keyboard
      _showConfirmationDialog();
    }
  }

  // 2. Menampilkan Dialog Konfirmasi
  void _showConfirmationDialog() {
    // Membuat string sensor password (misal: "password123" jadi "***********")
    String maskedPassword = '*' * _passwordController.text.length;
    String username = _usernameController.text;

    showDialog(
      context: context,
      barrierDismissible: false, // User harus memilih tombol
      builder: (context) {
        return AlertDialog(
          backgroundColor: NothingTheme.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: NothingTheme.midGrey, width: 1),
          ),
          title: Text(
            "SYSTEM CONFIRMATION",
            style: GoogleFonts.vt323(
              color: NothingTheme.red,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Confirm access with credentials?",
                style: GoogleFonts.vt323(color: Colors.grey, fontSize: 18),
              ),
              const SizedBox(height: 16),
              _buildDialogRow("IDENTITY :", username),
              const SizedBox(height: 8),
              _buildDialogRow("PASSPHRASE :", maskedPassword),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Batalkan
              child: Text(
                "ABORT",
                style: GoogleFonts.vt323(color: Colors.grey, fontSize: 20),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Tutup dialog
                _processLogin(); // Lanjut login
              },
              child: Text(
                "CONFIRM",
                style: GoogleFonts.vt323(
                  color: NothingTheme.white, 
                  fontSize: 20, 
                  fontWeight: FontWeight.bold
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // 3. Helper untuk tampilan baris di dialog
  Widget _buildDialogRow(String label, String value) {
    return RichText(
      text: TextSpan(
        style: GoogleFonts.vt323(fontSize: 20, color: NothingTheme.white),
        children: [
          TextSpan(text: "$label\n", style: const TextStyle(color: NothingTheme.red)),
          TextSpan(text: "[$value]"),
        ],
      ),
    );
  }

  // 4. Proses Login Sebenarnya (Simpan ke Storage & Navigasi)
  void _processLogin() async {
    await _storageService.saveUserSession(_usernameController.text);
    if (mounted) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NothingTheme.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- LOGO SECTION (UPDATED) ---
                Center(
                  child: Container(
                    width: 120, 
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(color: NothingTheme.red, width: 2),
                      shape: BoxShape.circle,
                      color: NothingTheme.black,
                      // Menggunakan Gambar Aset
                      image: const DecorationImage(
                        image: AssetImage('assets/logo.png'),
                        fit: BoxFit.cover, // Menyesuaikan gambar agar penuh lingkaran
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // TITLE
                Text(
                  "NOTHING//NOTES",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.vt323(
                    fontSize: 48,
                    height: 0.9,
                    fontWeight: FontWeight.bold,
                    color: NothingTheme.white,
                  ),
                ),
                
                const SizedBox(height: 60),
                
                // INPUTS
                _buildInput(_usernameController, "IDENTITY", Icons.fingerprint),
                const SizedBox(height: 16),
                _buildInput(_passwordController, "PASSPHRASE", Icons.lock_outline, isObscure: true),
                
                const SizedBox(height: 40),
                
                // BUTTON (UPDATED ACTION)
                SizedBox(
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _onLoginPressed, // Panggil fungsi validasi dulu
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NothingTheme.white,
                      foregroundColor: NothingTheme.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "LOGIN",
                      style: GoogleFonts.vt323(
                        fontSize: 24, 
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, String hint, IconData icon, {bool isObscure = false}) {
    return TextFormField(
      controller: controller,
      obscureText: isObscure,
      style: const TextStyle(fontSize: 20, color: NothingTheme.white),
      cursorColor: NothingTheme.red,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.grey),
        labelText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
      validator: (val) => val!.isEmpty ? "REQUIRED FIELD" : null,
    );
  }
}