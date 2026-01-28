import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:lrc/lrc.dart';
import 'dart:async';
import 'package:http/http.dart' as http;

/// 🎵 ANIMATED EQUALIZER
class AnimatedEqualizer extends StatefulWidget {
  final bool isPlaying;

  const AnimatedEqualizer({super.key, required this.isPlaying});

  @override
  State<AnimatedEqualizer> createState() => _AnimatedEqualizerState();
}

class _AnimatedEqualizerState extends State<AnimatedEqualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<double>> _bars;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _bars = List.generate(
      4,
      (i) => Tween<double>(begin: 6, end: 26).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(i * 0.15, 1.0, curve: Curves.easeInOut),
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedEqualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _bars.map((bar) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedBuilder(
              animation: bar,
              builder: (_, __) => Container(
                width: 5,
                height: bar.value,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// 🎶 LYRICS PAGE
class LyricsPage extends StatefulWidget {
  const LyricsPage({super.key});

  @override
  State<LyricsPage> createState() => _LyricsPageState();
}

class _LyricsPageState extends State<LyricsPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ScrollController _scrollController = ScrollController();

  StreamSubscription? _positionSub;
  StreamSubscription? _stateSub;

  String title = "";
  String artist = "";
  String audioUrl = "";
  String imageUrl = "";
  String lyricsUrl = "";

  List<LrcLine> _lyrics = [];
  int _currentLineIndex = 0;
  bool _isPlaying = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args != null) {
      title = args["title"] ?? "";
      artist = args["artist"] ?? "";
      audioUrl = args["audioUrl"] ?? "";
      imageUrl = args["imageUrl"] ?? "";
      lyricsUrl = args["lyricsUrl"] ?? "";
    }

    _loadLyrics();
    _playAudio();

    _positionSub =
        _audioPlayer.onPositionChanged.listen(_updateHighlightedLyric);

    _stateSub = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() => _isPlaying = state == PlayerState.playing);
    });
  }

  Future<void> _loadLyrics() async {
    if (lyricsUrl.isEmpty) return;

    try {
      final res = await http.get(Uri.parse(lyricsUrl));
      if (res.statusCode == 200) {
        final parsed = Lrc.parse(res.body);
        if (!mounted) return;
        setState(() => _lyrics = parsed.lyrics);
      }
    } catch (e) {
      debugPrint("LRC error: $e");
    }
  }

  Future<void> _playAudio() async {
    try {
      await _audioPlayer.play(UrlSource(audioUrl));
    } catch (e) {
      debugPrint("Audio error: $e");
    }
  }

  void _updateHighlightedLyric(Duration position) {
    for (int i = 0; i < _lyrics.length; i++) {
      if (_lyrics[i].timestamp <= position &&
          (i + 1 == _lyrics.length ||
              _lyrics[i + 1].timestamp > position)) {
        if (_currentLineIndex != i) {
          setState(() => _currentLineIndex = i);
          _scrollToCurrentLine();
        }
        break;
      }
    }
  }

  void _scrollToCurrentLine() {
    if (!_scrollController.hasClients) return;

    const itemHeight = 34.0;
    final offset =
        (_currentLineIndex * itemHeight) -
            (_scrollController.position.viewportDimension / 2) +
            (itemHeight / 2);

    _scrollController.animateTo(
      offset.clamp(0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _stateSub?.cancel();
    _audioPlayer.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        title: Text(title, style: const TextStyle(color: Colors.white)),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1F1B24), Color(0xFF121212)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      imageUrl,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    artist,
                    style: const TextStyle(color: Colors.white60),
                  ),

                  const SizedBox(height: 10),

                  /// 🎵 EQUALIZER
                  AnimatedEqualizer(isPlaying: _isPlaying),

                  const SizedBox(height: 16),

                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.12),
                    ),
                    child: IconButton(
                      iconSize: 52,
                      icon: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        _isPlaying
                            ? _audioPlayer.pause()
                            : _audioPlayer.resume();
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListView.builder(
                        controller: _scrollController,
                        itemCount: _lyrics.length,
                        itemBuilder: (context, i) {
                          final active = i == _currentLineIndex;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              _lyrics[i].lyrics,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color:
                                    active ? Colors.white : Colors.white54,
                                fontSize: active ? 20 : 16,
                                fontWeight: active
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
