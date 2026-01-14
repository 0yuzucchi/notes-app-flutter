import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../models/note_model.dart';
import '../services/storage_service.dart';
import 'add_edit_note_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storageService = StorageService();
  List<Note> _allNotes = [];
  List<Note> _displayedNotes = [];
  String _username = "User";
  
  // State UI
  bool _isTrashMode = false;
  SortOption _currentSort = SortOption.dateDesc;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    String user = await _storageService.getUsername();
    List<Note> savedNotes = await _storageService.getAllNotes();
    setState(() {
      _username = user;
      _allNotes = savedNotes;
    });
    _filterAndSortNotes();
  }

  void _filterAndSortNotes() {
    List<Note> filtered;
    
    // 1. Filter Trash / Active
    if (_isTrashMode) {
      filtered = _allNotes.where((n) => n.isTrashed).toList();
    } else {
      filtered = _allNotes.where((n) => !n.isTrashed).toList();
    }

    // 2. Filter Search
    String query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((n) {
        return n.title.toLowerCase().contains(query) || 
               n.content.toLowerCase().contains(query);
      }).toList();
    }

    // 3. Filter Category
    if (_selectedCategory != 'All' && !_isTrashMode) {
      filtered = filtered.where((n) => n.category == _selectedCategory).toList();
    }

    // 4. Sort
    filtered = _storageService.sortNotes(filtered, _currentSort);

    // 5. Pin Priority
    if (!_isTrashMode && _currentSort == SortOption.dateDesc) {
       filtered.sort((a, b) {
         if (a.isPinned == b.isPinned) return 0;
         return a.isPinned ? -1 : 1;
       });
    }

    setState(() {
      _displayedNotes = filtered;
    });
  }

  // --- ACTIONS & UPDATE LOGIC ---

  void _toggleTrashMode() {
    setState(() {
      _isTrashMode = !_isTrashMode;
      _selectedCategory = 'All';
    });
    _filterAndSortNotes();
  }

  void _updateNoteInList(Note note, {bool delete = false}) {
    int index = _allNotes.indexWhere((n) => n.id == note.id);
    if (delete) {
      _allNotes.removeAt(index);
    } else if (index != -1) {
      _allNotes[index] = note;
    } else {
      _allNotes.add(note);
    }
    _saveAndRefresh();
  }

  Future<void> _saveAndRefresh() async {
    await _storageService.saveNotes(_allNotes);
    _filterAndSortNotes();
  }

  // --- VALIDATION DIALOGS ---

  void _showConfirmation({
    required String title,
    required String content,
    required String confirmLabel,
    required VoidCallback onConfirm,
    bool isDangerous = false,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NothingTheme.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: NothingTheme.midGrey),
        ),
        title: Text(
          title,
          style: GoogleFonts.vt323(
            color: NothingTheme.red,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        content: Text(
          content,
          style: GoogleFonts.vt323(color: NothingTheme.white, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("CANCEL", style: GoogleFonts.vt323(color: Colors.grey, fontSize: 18)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onConfirm();
            },
            child: Text(
              confirmLabel,
              style: GoogleFonts.vt323(
                color: isDangerous ? NothingTheme.red : NothingTheme.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Action Handlers
  void _handleLogout() {
    _showConfirmation(
      title: "SYSTEM LOGOUT",
      content: "Terminate current session for $_username?",
      confirmLabel: "DISCONNECT",
      onConfirm: () async {
        await _storageService.logout();
        if (mounted) {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => const LoginScreen()));
        }
      },
    );
  }

  void _handleDeleteForever(Note note) {
    _showConfirmation(
      title: "PERMANENT DELETE",
      content: "Data cannot be recovered. Proceed?",
      confirmLabel: "ERASE",
      isDangerous: true,
      onConfirm: () => _updateNoteInList(note, delete: true),
    );
  }

  void _handleRestore(Note note) {
    _showConfirmation(
      title: "RESTORE DATA",
      content: "Move this file back to active notes?",
      confirmLabel: "RESTORE",
      onConfirm: () => _updateNoteInList(note.copyWith(isTrashed: false)),
    );
  }

  @override
  Widget build(BuildContext context) {
    Set<String> categories = _allNotes.where((n) => !n.isTrashed).map((n) => n.category).toSet();

    return Scaffold(
      backgroundColor: NothingTheme.black,
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isTrashMode ? "TRASH_BIN" : "ARCHIVE",
                        style: GoogleFonts.vt323(fontSize: 16, color: NothingTheme.red, letterSpacing: 2),
                      ),
                      Text(
                        _isTrashMode ? "DELETED FILES" : "NOTES // $_username".toUpperCase(),
                        style: GoogleFonts.vt323(fontSize: 30, color: NothingTheme.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.power_settings_new, color: NothingTheme.red),
                    onPressed: _handleLogout, // Menggunakan handler dengan validasi
                  )
                ],
              ),
            ),
            
            const SizedBox(height: 16),

            // --- CATEGORY CHIPS ---
            if (!_isTrashMode)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _buildChip('All'),
                    ...categories.map((c) => _buildChip(c)),
                  ],
                ),
              ),

            // --- CONTROLS ROW ---
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "[ ${_displayedNotes.length} RECORDS ]",
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  Row(
                    children: [
                       PopupMenuButton<SortOption>(
                        icon: const Icon(Icons.sort, color: NothingTheme.white),
                        color: NothingTheme.darkGrey,
                        onSelected: (val) {
                          setState(() => _currentSort = val);
                          _filterAndSortNotes();
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: SortOption.dateDesc, child: Text("NEWEST -> OLDEST")),
                          const PopupMenuItem(value: SortOption.dateAsc, child: Text("OLDEST -> NEWEST")),
                          const PopupMenuItem(value: SortOption.titleAsc, child: Text("ALPHA [A-Z]")),
                        ],
                      ),
                      const SizedBox(width: 8),
                      // Trash Toggle Button
                      GestureDetector(
                        onTap: _toggleTrashMode,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isTrashMode ? NothingTheme.red : Colors.transparent,
                            border: Border.all(color: _isTrashMode ? NothingTheme.red : Colors.grey)
                          ),
                          child: Icon(
                            _isTrashMode ? Icons.close : Icons.delete_outline, 
                            color: NothingTheme.white, size: 20
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            const Divider(height: 30),

            // --- LIST CONTENT ---
            Expanded(
              child: _displayedNotes.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                      itemCount: _displayedNotes.length,
                      itemBuilder: (context, index) {
                        return _buildNoteItem(_displayedNotes[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: _isTrashMode ? null : FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditNoteScreen()),
          );
          if (result != null) _updateNoteInList(result);
        },
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  // --- WIDGET COMPONENTS ---

  Widget _buildChip(String label) {
    bool isSelected = _selectedCategory == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          setState(() => _selectedCategory = label);
          _filterAndSortNotes();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? NothingTheme.white : NothingTheme.darkGrey,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? NothingTheme.white : Colors.grey.shade800),
          ),
          child: Text(
            label.toUpperCase(),
            style: TextStyle(
              color: isSelected ? NothingTheme.black : Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 16
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(_isTrashMode ? Icons.delete_forever_outlined : Icons.grid_off, 
             size: 60, color: NothingTheme.darkGrey),
        const SizedBox(height: 16),
        Text(
          "NO DATA AVAILABLE",
          style: GoogleFonts.vt323(fontSize: 24, color: NothingTheme.midGrey),
        ),
      ],
    );
  }

  Widget _buildNoteItem(Note note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: NothingTheme.black,
        border: Border.all(
          color: note.isPinned ? NothingTheme.red : NothingTheme.midGrey,
          width: note.isPinned ? 2 : 1
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: _isTrashMode ? null : () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddEditNoteScreen(note: note)),
            );
            if (result != null) _updateNoteInList(result);
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Note Header
                Row(
                  children: [
                    if (note.isPinned)
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(Icons.circle, size: 12, color: NothingTheme.red),
                      ),
                    Expanded(
                      child: Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: NothingTheme.white),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: NothingTheme.white,
                        borderRadius: BorderRadius.circular(4)
                      ),
                      child: Text(
                        note.category.toUpperCase(),
                        style: const TextStyle(fontSize: 14, color: NothingTheme.black, fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Note Preview
                Text(
                  note.content.replaceAll(RegExp(r'[#*]'), ''),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, color: Colors.grey),
                ),
                
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                
                // Note Footer & Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(note.date, style: const TextStyle(color: NothingTheme.red, fontSize: 16)),
                    
                    if (_isTrashMode)
                       // Mode Trash: Tombol Restore & Delete Permanen (Dengan Validasi)
                       Row(
                         children: [
                           IconButton(
                             icon: const Icon(Icons.restore, color: Colors.green),
                             tooltip: "Restore",
                             onPressed: () => _handleRestore(note),
                           ),
                           IconButton(
                             icon: const Icon(Icons.delete_forever, color: NothingTheme.red),
                             tooltip: "Delete Permanently",
                             onPressed: () => _handleDeleteForever(note),
                           ),
                         ],
                       )
                    else
                      // Mode Normal: Pin & Move to Trash
                      Row(
                        children: [
                           GestureDetector(
                             onTap: () => _updateNoteInList(note.copyWith(isPinned: !note.isPinned)),
                             child: Icon(
                               note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                               color: note.isPinned ? NothingTheme.red : Colors.grey,
                               size: 20
                             ),
                           ),
                           const SizedBox(width: 16),
                           GestureDetector(
                             onTap: () => _updateNoteInList(note.copyWith(isTrashed: true, isPinned: false)),
                             child: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                           ),
                        ],
                      )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}