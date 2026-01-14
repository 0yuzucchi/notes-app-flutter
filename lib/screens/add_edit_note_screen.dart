import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../models/note_model.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;
  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _categoryController = TextEditingController(text: 'General');

  List<String> _attachedImages = [];
  bool _isPreviewMode = false;

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _categoryController.text = widget.note!.category;
      _attachedImages = List.from(widget.note!.images);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _saveFinal() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "ERROR: TITLE_MISSING",
            style: GoogleFonts.vt323(fontSize: 18, color: NothingTheme.white),
          ),
          backgroundColor: NothingTheme.red,
        ),
      );
      return;
    }

    final now = DateTime.now();
    final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(now);

    final newNote = Note(
      id: widget.note?.id ?? const Uuid().v4(),
      title: _titleController.text,
      content: _contentController.text,
      date: formattedDate,
      updatedAt: now,
      isPinned: widget.note?.isPinned ?? false,
      isTrashed: widget.note?.isTrashed ?? false,
      category: _categoryController.text.isEmpty
          ? 'General'
          : _categoryController.text,
      images: _attachedImages,
    );

    Navigator.pop(context, newNote);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _attachedImages.add(image.path));
    }
  }

  void _insertMarkdown(String syntax) {
    final text = _contentController.text;
    final selection = _contentController.selection;

    int start = selection.start;
    int end = selection.end;

    if (start < 0) {
      start = text.length;
      end = text.length;
    }

    String newText;
    int newSelectionIndex;

    if (syntax == '\n- [ ] ') {
      newText = text.replaceRange(start, end, syntax);
      newSelectionIndex = start + syntax.length;
    } else {
      newText = text.replaceRange(
        start,
        end,
        "$syntax${text.substring(start, end)}$syntax",
      );
      newSelectionIndex = start + syntax.length;
    }

    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newSelectionIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NothingTheme.black,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade800),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: NothingTheme.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _isPreviewMode
                        ? NothingTheme.midGrey
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isPreviewMode
                          ? Colors.transparent
                          : Colors.grey.shade800,
                    ),
                  ),
                  child: Text(
                    _isPreviewMode ? "PREVIEW MODE" : "EDITOR",
                    style: GoogleFonts.vt323(
                      color: Colors.grey,
                      fontSize: 16,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _saveFinal,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: NothingTheme.red,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      "SAVE",
                      style: GoogleFonts.vt323(
                        color: NothingTheme.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // --- HEADER SECTION ---
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              children: [
                TextField(
                  controller: _categoryController,
                  decoration: const InputDecoration(labelText: "CATEGORY"),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _titleController,
                  style: GoogleFonts.vt323(
                    color: NothingTheme.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(hintText: "UNTITLED_NOTE"),
                ),
              ],
            ),
          ),

          // --- ATTACHMENTS HORIZONTAL LIST ---
          if (_attachedImages.isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _attachedImages.length,
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade800),
                          image: DecorationImage(
                            image: FileImage(File(_attachedImages[index])),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 16,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _attachedImages.removeAt(index)),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: NothingTheme.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

          // --- EDITOR AREA (REVISED) ---
          // --- EDITOR AREA (REVISED FOR CONSISTENCY) ---
          Expanded(
            child: Padding(
              // Beri padding horizontal agar sejajar dengan input di atas
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: _isPreviewMode
                  // Tampilan Preview Mode: Kita buat container manual yang meniru gaya input
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: NothingTheme.inputFill,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade900,
                          width: 1.5,
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: MarkdownBody(
                          data: _contentController.text,
                          styleSheet: MarkdownStyleSheet(
                            p: GoogleFonts.vt323(
                              fontSize: 20,
                              color: NothingTheme.white,
                              height: 1.5,
                            ),
                            h1: GoogleFonts.vt323(
                              fontSize: 32,
                              color: NothingTheme.red,
                              fontWeight: FontWeight.bold,
                            ),
                            h2: GoogleFonts.vt323(
                              fontSize: 28,
                              color: NothingTheme.white,
                              fontWeight: FontWeight.bold,
                            ),
                            listBullet: GoogleFonts.vt323(
                              color: NothingTheme.red,
                            ),
                            blockquote: GoogleFonts.vt323(
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                            checkbox: const TextStyle(color: NothingTheme.red),
                          ),
                        ),
                      ),
                    )
                  // Tampilan Editor Mode: Gunakan TextField langsung agar tema teraplikasi
                  : TextField(
                      controller: _contentController,
                      // Properti ini membuat TextField mengisi Expanded
                      expands: true,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      // Membuat teks dan kursor mulai dari atas
                      textAlignVertical: TextAlignVertical.top,
                      style: GoogleFonts.vt323(
                        fontSize: 20,
                        color: NothingTheme.white,
                        height: 1.5,
                      ),
                      cursorColor: NothingTheme.red,
                      decoration: InputDecoration(
                        // Gunakan label agar konsisten dengan 'CATEGORY'
                        labelText: "CONTENT",
                        hintText: "Start typing here...",
                        // Penting untuk multiline agar label tidak menutupi teks
                        alignLabelWithHint: true,
                      ),
                    ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: NothingTheme.black,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: NothingTheme.darkGrey,
            border: Border(top: BorderSide(color: Colors.grey.shade800)),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  _isPreviewMode ? Icons.edit_note : Icons.remove_red_eye,
                  color: NothingTheme.white,
                ),
                onPressed: () =>
                    setState(() => _isPreviewMode = !_isPreviewMode),
                tooltip: "Toggle Preview",
              ),
              Container(
                width: 1,
                height: 24,
                color: Colors.grey.shade700,
                margin: const EdgeInsets.symmetric(horizontal: 8),
              ),
              Expanded(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _toolBtn(Icons.format_bold, () => _insertMarkdown('**')),
                    _toolBtn(Icons.format_italic, () => _insertMarkdown('_')),
                    _toolBtn(Icons.title, () => _insertMarkdown('# ')),
                    _toolBtn(
                      Icons.check_box_outlined,
                      () => _insertMarkdown('\n- [ ] '),
                    ),
                    _toolBtn(Icons.code, () => _insertMarkdown('`')),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 24,
                color: Colors.grey.shade700,
                margin: const EdgeInsets.symmetric(horizontal: 8),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_photo_alternate,
                  color: NothingTheme.red,
                ),
                onPressed: _pickImage,
                tooltip: "Add Image",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolBtn(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        icon: Icon(icon, color: Colors.grey.shade400, size: 22),
        onPressed: onTap,
        constraints: const BoxConstraints(minWidth: 40),
        style: IconButton.styleFrom(
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
