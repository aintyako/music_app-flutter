import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AddSongScreen extends StatefulWidget {
  const AddSongScreen({super.key});

  @override
  State<AddSongScreen> createState() => _AddSongScreenState();
}

class _AddSongScreenState extends State<AddSongScreen> {
  final titleCtrl = TextEditingController();
  final artistCtrl = TextEditingController();
  final lyricsCtrl = TextEditingController();

  PlatformFile? audioFile;
  PlatformFile? imageFile;

  bool loading = false;
  String error = "";

  Future<String> uploadFile(PlatformFile file, String folder) async {
    final ref = FirebaseStorage.instance
        .ref()
        .child(folder)
        .child("${DateTime.now().millisecondsSinceEpoch}_${file.name}");

    await ref.putData(file.bytes!);
    return await ref.getDownloadURL();
  }

  Future<String> uploadLyricsLRC(String lyricsText) async {
    final filename = "${DateTime.now().millisecondsSinceEpoch}.lrc";
    final ref = FirebaseStorage.instance.ref().child("lyrics").child(filename);

    Uint8List fileData = Uint8List.fromList(utf8.encode(lyricsText));
    await ref.putData(fileData);

    return await ref.getDownloadURL();
  }

  Future<void> saveSong() async {
    if (titleCtrl.text.isEmpty ||
        artistCtrl.text.isEmpty ||
        lyricsCtrl.text.isEmpty ||
        audioFile == null ||
        imageFile == null) {
      setState(() => error = "Please fill all fields and select audio + image");
      return;
    }

    setState(() => loading = true);

    final audioUrl = await uploadFile(audioFile!, "audio");
    final imageUrl = await uploadFile(imageFile!, "images");
    final lyricsUrl = await uploadLyricsLRC(lyricsCtrl.text);

    await FirebaseFirestore.instance.collection("songs").add({
      "title": titleCtrl.text,
      "artist": artistCtrl.text,
      "audioUrl": audioUrl,
      "imageUrl": imageUrl,
      "lyricsUrl": lyricsUrl,
      "createdBy": FirebaseAuth.instance.currentUser?.email,
      "timestamp": FieldValue.serverTimestamp(),
    });

    setState(() => loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Song added successfully!")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1A1A1A),
              Color(0xFF2C2C2C),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // 🔙 Back Button + Title
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          "Add New Song",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),

                const SizedBox(height: 20),

                // 🎵 Add Song Icon
                const Icon(Icons.library_music, size: 90, color: Colors.white),

                const SizedBox(height: 30),

                _glassInput(controller: titleCtrl, hint: "Song Title"),
                const SizedBox(height: 15),

                _glassInput(controller: artistCtrl, hint: "Artist"),
                const SizedBox(height: 15),

                _glassLyrics(controller: lyricsCtrl, hint: "Paste Lyrics (.lrc text)"),

                const SizedBox(height: 30),

                _pickButton(
                  text: audioFile == null
                      ? "Pick Audio (.mp3)"
                      : "Selected: ${audioFile!.name}",
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['mp3'],
                      withData: true,
                    );
                    if (result != null) {
                      setState(() => audioFile = result.files.first);
                    }
                  },
                ),

                const SizedBox(height: 12),

                _pickButton(
                  text: imageFile == null
                      ? "Pick Album Art (Image)"
                      : "Selected: ${imageFile!.name}",
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.image,
                      withData: true,
                    );
                    if (result != null) {
                      setState(() => imageFile = result.files.first);
                    }
                  },
                ),

                const SizedBox(height: 25),

                if (error.isNotEmpty)
                  Text(error, style: const TextStyle(color: Colors.redAccent)),

                const SizedBox(height: 15),

                ElevatedButton(
                  onPressed: loading ? null : saveSong,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(loading ? "Saving..." : "Save Song"),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ⭐ Glass-style input
  Widget _glassInput({required TextEditingController controller, required String hint}) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.circular(18),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  // ⭐ Glass-style lyrics box
  Widget _glassLyrics({required TextEditingController controller, required String hint}) {
    return TextField(
      controller: controller,
      maxLines: 6,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.circular(18),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  // ⭐ Glass-style pick button
  Widget _pickButton({required String text, required VoidCallback onTap}) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      ),
      child: Text(text),
    );
  }
}