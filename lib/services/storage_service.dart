import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';

// Enum SortOption didefinisikan di luar kelas agar bisa diakses global
enum SortOption { dateDesc, dateAsc, titleAsc, titleDesc }

class StorageService {
  
  // ==========================================
  // 1. USER SESSION SECTION
  // ==========================================

  /// Menyimpan sesi login user
  Future<void> saveUserSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLogin', true);
    await prefs.setString('username', username);
  }

  /// Cek apakah ada user yang sedang login
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLogin') ?? false;
  }

  /// Mendapatkan username yang sedang aktif
  Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username') ?? "Guest";
  }

  /// Logout user (hanya mengubah status login, data tidak dihapus)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLogin', false);
    // Kita tidak menghapus key 'username' agar saat login ulang field bisa auto-fill (opsional)
    // atau biarkan logic di UI yang mengurusnya.
  }

  // ==========================================
  // 2. NOTES LOGIC SECTION (USER SPECIFIC)
  // ==========================================

  /// Membuat Key SharedPreferences yang unik berdasarkan Username.
  /// Contoh: 'notes_v2_budi', 'notes_v2_siti'.
  Future<String> _getUserKey() async {
    final prefs = await SharedPreferences.getInstance();
    String username = prefs.getString('username') ?? "Guest";
    return 'notes_v2_$username'; 
  }

  /// Mengambil semua notes milik user yang sedang login
  Future<List<Note>> getAllNotes() async {
    final prefs = await SharedPreferences.getInstance();
    String key = await _getUserKey(); // Ambil key dinamis
    
    // Mengambil List<String> dari SharedPreferences
    List<String>? notesJson = prefs.getStringList(key);
    
    if (notesJson != null) {
      // Convert List<String> JSON menjadi List<Note> objects
      try {
        return notesJson.map((e) => Note.fromJson(jsonDecode(e))).toList();
      } catch (e) {
        // Fallback jika ada data corrupt
        return [];
      }
    }
    return [];
  }

  /// Menyimpan list notes ke storage milik user yang sedang login
  Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    String key = await _getUserKey(); // Ambil key dinamis
    
    // Convert List<Note> menjadi List<String> (JSON String)
    List<String> notesJson = notes.map((e) => jsonEncode(e.toJson())).toList();
    
    await prefs.setStringList(key, notesJson);
  }

  /// Helper untuk Sorting Notes (Sorting dilakukan di memory/RAM)
  List<Note> sortNotes(List<Note> notes, SortOption option) {
    // Kita clone list agar tidak merubah urutan asli referensi (opsional tapi aman)
    List<Note> sortedList = List.from(notes);

    switch (option) {
      case SortOption.dateDesc:
        // Terbaru ke Terlama
        sortedList.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case SortOption.dateAsc:
        // Terlama ke Terbaru
        sortedList.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
        break;
      case SortOption.titleAsc:
        // A - Z
        sortedList.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case SortOption.titleDesc:
        // Z - A
        sortedList.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
        break;
    }
    
    return sortedList;
  }
}