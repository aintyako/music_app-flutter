import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/google_signin_services.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  User? user = FirebaseAuth.instance.currentUser;
  String searchText = "";

  Future<void> logout() async {
    await googleSignIn.disconnect().catchError((e) {});
    await FirebaseAuth.instance.signOut();
  }

  /// ❤️ TOGGLE FAVORITE (CORRECT LOCATION)
  Future<void> toggleFavorite(
    String songId,
    Map<String, dynamic> data,
  ) async {
    if (user == null) return;

    final favRef = FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("favorites")
        .doc(songId);

    final snap = await favRef.get();

    if (snap.exists) {
      await favRef.delete();
    } else {
      await favRef.set({
        "songId": songId,
        "title": data["title"],
        "artist": data["artist"],
        "imageUrl": data["imageUrl"],
        "audioUrl": data["audioUrl"],
        "lyricsUrl": data["lyricsUrl"],
        "timestamp": FieldValue.serverTimestamp(),
      });
    }
  }

  /// 🗑️ DELETE SONG
  Future<void> deleteSong(String docId) async {
    await FirebaseFirestore.instance.collection("songs").doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      /// 🍔 APP BAR
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.equalizer, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text("Song List", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1F1B24),
        elevation: 0,
      ),

      /// 🍔 DRAWER
      drawer: Drawer(
        backgroundColor: const Color(0xFF121212),
        child: Column(
          children: [
            const SizedBox(height: 50),
            CircleAvatar(
              radius: 45,
              backgroundImage:
                  user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
              child: user?.photoURL == null
                  ? const Icon(Icons.person, size: 40, color: Colors.white70)
                  : null,
            ),
            const SizedBox(height: 12),
            Text(user?.displayName ?? "Guest User",
                style: const TextStyle(color: Colors.white, fontSize: 18)),
            Text(user?.email ?? "",
                style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 30),
            const Divider(color: Colors.white24),

            ListTile(
              leading: const Icon(Icons.add, color: Colors.white),
              title:
                  const Text("Add Song", style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, "/addSong");
              },
            ),

            ListTile(
              leading: const Icon(Icons.favorite, color: Colors.redAccent),
              title:
                  const Text("Favorites", style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, "/favorites");
              },
            ),

            const Spacer(),
            const Divider(color: Colors.white24),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.white),
              title:
                  const Text("Logout", style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(context);
                await logout();
                Navigator.pushNamedAndRemoveUntil(
                    context, "/login", (_) => false);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),

      /// BODY
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                hintText: "Search songs...",
                hintStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) =>
                  setState(() => searchText = v.toLowerCase()),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("songs")
                  .orderBy("timestamp", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: Colors.white),
                  );
                }

                final docs = snapshot.data!.docs.where((doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  return (d["title"] ?? "")
                          .toLowerCase()
                          .contains(searchText) ||
                      (d["artist"] ?? "")
                          .toLowerCase()
                          .contains(searchText);
                }).toList();

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundImage:
                              data["imageUrl"] != null &&
                                      data["imageUrl"] != ""
                                  ? NetworkImage(data["imageUrl"])
                                  : null,
                        ),

                        title: Text(data["title"],
                            style: const TextStyle(color: Colors.white)),
                        subtitle: Text(data["artist"],
                            style:
                                const TextStyle(color: Colors.white70)),

                        /// ❤️ ✏️ 🗑️ ACTIONS (FIXED)
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (user != null)
                              StreamBuilder<DocumentSnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection("users")
                                    .doc(user!.uid)
                                    .collection("favorites")
                                    .doc(doc.id)
                                    .snapshots(),
                                builder: (context, favSnap) {
                                  final isFav =
                                      favSnap.data?.exists ?? false;

                                  return IconButton(
                                    icon: Icon(
                                      isFav
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed: () =>
                                        toggleFavorite(doc.id, data),
                                  );
                                },
                              ),

                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.white),
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  "/editSong",
                                  arguments: {
                                    "docId": doc.id,
                                    ...data,
                                  },
                                );
                              },
                            ),

                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.white70),
                              onPressed: () => deleteSong(doc.id),
                            ),
                          ],
                        ),

                        /// ▶️ PLAY SONG
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            "/lyrics",
                            arguments: {
                              "title": data["title"],
                              "artist": data["artist"],
                              "audioUrl": data["audioUrl"],
                              "imageUrl": data["imageUrl"],
                              "lyricsUrl": data["lyricsUrl"],
                            },
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
