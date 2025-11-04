// lib/now_playing_screen.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'data.dart';

class NowPlayingScreen extends StatefulWidget {
  final List<Song> songList;
  final int initialIndex;

  const NowPlayingScreen({
    super.key,
    required this.songList,
    required this.initialIndex,
  });

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;

  Song get currentSong => widget.songList[_currentIndex];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    _rotationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 10));

    _audioPlayer = AudioPlayer();

    _audioPlayer.playerStateStream.listen((state) {
      if (state.playing && !_rotationController.isAnimating) {
        _rotationController.repeat();
      } else if (!state.playing && _rotationController.isAnimating) {
        _rotationController.stop();
      }

      if (state.processingState == ProcessingState.completed) {
        _handleNext();
      }
    });

    _initAudioPlayer();
  }

  Future<void> _initAudioPlayer() async {
    try {
      await _audioPlayer.setAsset(currentSong.audioAsset);
      await _audioPlayer.play();
      _rotationController.repeat();
    } catch (e) {
      debugPrint("Error loading audio source: $e");
    }
  }

  Future<void> _handleNext() async {
    if (_currentIndex < widget.songList.length - 1) {
      _currentIndex++;
      await _playCurrentSong();
    }
  }

  Future<void> _handlePrevious() async {
    if (_currentIndex > 0) {
      _currentIndex--;
      await _playCurrentSong();
    }
  }

  Future<void> _playCurrentSong() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setAsset(currentSong.audioAsset);
      await _audioPlayer.play();
      setState(() {});
    } catch (e) {
      debugPrint("Error playing new song: $e");
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  String _formatDuration(Duration? d) {
    if (d == null) return "0:00";
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A0033), Colors.black],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
            onPressed: () => Navigator.pop(context),
          ),
          centerTitle: true,
          title: const Text("NOW PLAYING"),
        ),

        // -------------- NOT SCROLLABLE --------------
        body: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              // ---------- Album cover with glow ----------
              Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _rotationController,
                    builder: (_, __) => Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: SweepGradient(
                          colors: const [
                            Colors.purpleAccent,
                            Colors.deepPurpleAccent,
                            Colors.blueAccent,
                            Colors.purpleAccent,
                          ],
                          stops: const [0.0, 0.4, 0.7, 1.0],
                          transform: GradientRotation(
                              _rotationController.value * 6.28318),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purpleAccent.withOpacity(0.4),
                            blurRadius: 30,
                            spreadRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                  RotationTransition(
                    turns: _rotationController,
                    child: Hero(
                      tag: currentSong.tag,
                      child: ClipOval(
                        child: Image.asset(
                          currentSong.coverAsset,
                          width: 230,
                          height: 230,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // ---------- Song info ----------
              Column(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Colors.purpleAccent, Colors.blueAccent],
                    ).createShader(bounds),
                    child: Text(
                      currentSong.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    currentSong.artist,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white.withOpacity(0.6),
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),

              // ---------- Progress Bar ----------
              StreamBuilder<Duration?>(
                stream: _audioPlayer.positionStream,
                builder: (context, snapshot) {
                  final currentPosition = snapshot.data ?? Duration.zero;
                  final totalDuration =
                      _audioPlayer.duration ?? Duration.zero;
                  final progress = totalDuration.inMilliseconds == 0
                      ? 0.0
                      : currentPosition.inMilliseconds /
                          totalDuration.inMilliseconds;
                  final remaining = totalDuration - currentPosition;

                  return Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          color: Colors.purpleAccent,
                          backgroundColor: Colors.white12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_formatDuration(currentPosition),
                              style: const TextStyle(color: Colors.white70)),
                          Text("-${_formatDuration(remaining)}",
                              style: const TextStyle(color: Colors.white70)),
                        ],
                      )
                    ],
                  );
                },
              ),

              // ---------- Controls ----------
              StreamBuilder<PlayerState>(
                stream: _audioPlayer.playerStateStream,
                builder: (context, snapshot) {
                  final playerState = snapshot.data;
                  final processingState = playerState?.processingState;
                  final playing = playerState?.playing ?? false;

                  if (processingState == ProcessingState.loading ||
                      processingState == ProcessingState.buffering) {
                    return const SizedBox(
                      height: 88,
                      child: Center(
                        child: CircularProgressIndicator(
                            color: Colors.purpleAccent),
                      ),
                    );
                  }

                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(color: Colors.white12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purple.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                      backgroundBlendMode: BlendMode.overlay,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(
                            Icons.skip_previous_rounded,
                            size: 48,
                            color: Colors.white,
                          ),
                          onPressed:
                              _currentIndex > 0 ? _handlePrevious : null,
                        ),
                        GestureDetector(
                          onTap:
                              playing ? _audioPlayer.pause : _audioPlayer.play,
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.purpleAccent,
                                  Colors.deepPurpleAccent
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      Colors.purpleAccent.withOpacity(0.6),
                                  blurRadius: 25,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(
                              playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 56,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.skip_next_rounded,
                            size: 48,
                            color: Colors.white,
                          ),
                          onPressed: _currentIndex <
                                  widget.songList.length - 1
                              ? _handleNext
                              : null,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}