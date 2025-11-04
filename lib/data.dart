import 'package:flutter/material.dart';

class Song {
  final String title;
  final String artist;
  final String audioAsset;
  final String coverAsset;
  final String tag;

  Song({
    required this.title,
    required this.artist,
    required this.audioAsset,
    required this.coverAsset,
    required this.tag,
  });
}

class Album {
  final String title;
  final String artist;
  final String coverAsset;
  final List<Song> songs;

  Album({
    required this.title,
    required this.artist,
    required this.coverAsset,
    required this.songs,
  });
}

final List<Album> albums = [
  Album(
    title: "XXXTentacion",
    artist: "The XXXTentacion Collective",
    coverAsset: "assets/images/album_cover_5.jpg",
    songs: [
      Song(
        title: "Hope",
        artist: "The Synth Collective",
        audioAsset: "assets/audio/song_1.mp3",
        coverAsset: "assets/images/album_cover_6.jpg",
        tag: "neon_nights",
      ),
      Song(
        title: "Moonlit Highways",
        artist: "The Synth Collective",
        audioAsset: "assets/audio/song_2.mp3",
        coverAsset: "assets/images/album_cover_1.jpg",
        tag: "moonlit_highways",
      ),
    ],
  ),
  Album(
    title: "Ocean Waves",
    artist: "Ambient Dreams",
    coverAsset: "assets/images/album_cover_2.jpg",
    songs: [
      Song(
        title: "Tide Whisper",
        artist: "Ambient Dreams",
        audioAsset: "assets/audio/song_2.mp3",
        coverAsset: "assets/images/album_cover_4.jpg",
        tag: "tide_whisper",
      ),
      Song(
        title: "Deep Current",
        artist: "Ambient Dreams",
        audioAsset: "assets/audio/song_3.mp3",
        coverAsset: "assets/images/album_cover_3.jpg",
        tag: "deep_current",
      ),
    ],
  ),
  Album(
    title: "Golden Echoes",
    artist: "Lo‑Fi Flow",
    coverAsset: "assets/images/album_cover_3.jpg",
    songs: [
      Song(
        title: "Sunrise Loop",
        artist: "Lo‑Fi Flow",
        audioAsset: "assets/audio/song_1.mp3",
        coverAsset: "assets/images/album_cover_3.jpg",
        tag: "sunrise_loop",
      ),
      Song(
        title: "Coffee Clouds",
        artist: "Lo‑Fi Flow",
        audioAsset: "assets/audio/song_2.mp3",
        coverAsset: "assets/images/album_cover_3.jpg",
        tag: "coffee_clouds",
      ),
    ],
  ),
  Album(
    title: "Dreamscape",
    artist: "Aurora Fields",
    coverAsset: "assets/images/album_cover_4.jpg",
    songs: [
      Song(
        title: "Ethereal Journey",
        artist: "Aurora Fields",
        audioAsset: "assets/audio/song_3.mp3",
        coverAsset: "assets/images/album_cover_4.jpg",
        tag: "ethereal_journey",
      ),
      Song(
        title: "Starlight",
        artist: "Aurora Fields",
        audioAsset: "assets/audio/song_1.mp3",
        coverAsset: "assets/images/album_cover_4.jpg",
        tag: "starlight",
      ),
    ],
  ),
];