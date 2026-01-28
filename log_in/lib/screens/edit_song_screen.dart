import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class EditSongScreen extends StatefulWidget {
  final String docId;
  final String title;
  final String artist;
  final String audioUrl;
  final String imageUrl;
  final String lyricsLrc;

  const EditSongScreen({
    super.key,
    required this.docId,
    required this.title,
    required this.artist,
    required this.audioUrl,
    required this.imageUrl,
    required this.lyricsLrc,
  });

  @override
  State<EditSongScreen> createState() => _EditSongScreenState();
}

class _EditSongScreenState extends State<EditSongScreen> {
  late TextEditingController titleCtrl;
  late TextEditingController artistCtrl;
  late TextEditingController lyricsCtrl;

  PlatformFile? newAudioFile;
  PlatformFile? newImageFile;

  bool loading = false;

  Future<String> uploadFile(PlatformFile file, String folder) async {
    final ref = FirebaseStorage.instance
        .ref()
        .child(folder)
        .child("${DateTime.now().millisecondsSinceEpoch}_${file.name}");

    await ref.putData(file.bytes!);
    return await ref.getDownloadURL();
  }

  Future<void> updateSong() async {
    setState(() => loading = true);

    String audioUrl = widget.audioUrl;
    String imageUrl = widget.imageUrl;

    if (newAudioFile != null) {
      audioUrl = await uploadFile(newAudioFile!, "audio");
    }

    if (newImageFile != null) {
      imageUrl = await uploadFile(newImageFile!, "images");
    }

    await FirebaseFirestore.instance.collection("songs").doc(widget.docId).update({
      "title": titleCtrl.text,
      "artist": artistCtrl.text,
      "lyrics_lrc": lyricsCtrl.text,
      "audioUrl": audioUrl,
      "imageUrl": imageUrl,
      "timestamp": FieldValue.serverTimestamp(),
    });

    setState(() => loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Song updated successfully!")),
    );

    Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    titleCtrl = TextEditingController(text: widget.title);
    artistCtrl = TextEditingController(text: widget.artist);
    lyricsCtrl = TextEditingController(text: widget.lyricsLrc);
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
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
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
                          "Edit Song",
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

                // 🎵 Edit Icon
                const Icon(Icons.edit_note, size: 90, color: Colors.white),

                const SizedBox(height: 30),

                _glassInput(controller: titleCtrl, hint: "Song Title"),
                const SizedBox(height: 15),

                _glassInput(controller: artistCtrl, hint: "Artist"),
                const SizedBox(height: 15),

                _glassLyrics(controller: lyricsCtrl, hint: "Lyrics (.lrc text)"),
                const SizedBox(height: 25),

                _pickButton(
                  text: newAudioFile == null
                      ? "Change Audio (optional)"
                      : "Selected: ${newAudioFile!.name}",
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['mp3'],
                      withData: true,
                    );
                    if (result != null) {
                      setState(() => newAudioFile = result.files.first);
                    }
                  },
                ),

                const SizedBox(height: 12),

                _pickButton(
                  text: newImageFile == null
                      ? "Change Album Art (optional)"
                      : "Selected: ${newImageFile!.name}",
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.image,
                      withData: true,
                    );
                    if (result != null) {
                      setState(() => newImageFile = result.files.first);
                    }
                  },
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: loading ? null : updateSong,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    loading ? "Updating..." : "Save Changes",
                    style: const TextStyle(fontSize: 18),
                  ),
                ),

                const SizedBox(height: 35),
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