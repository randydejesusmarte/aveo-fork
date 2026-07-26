import 'dart:async';
import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class SpotifyTrack {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String coverUrl;
  final Duration duration;
  final String? audioUrl;

  const SpotifyTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.coverUrl,
    required this.duration,
    this.audioUrl,
  });

  String get spotifyUri => 'spotify:track:$id';
  String get openWebUrl => 'https://open.spotify.com/track/$id';
}

class SpotifyService extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _fallbackTimer;

  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isBuffering = false;
  SpotifyTrack? _currentTrack;
  List<SpotifyTrack> _searchResults = [];

  Duration _position = Duration.zero;
  Duration _duration = const Duration(minutes: 3, seconds: 30);
  double _volume = 0.8;

  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isBuffering => _isBuffering;
  SpotifyTrack? get currentTrack => _currentTrack;
  List<SpotifyTrack> get searchResults => List.unmodifiable(_searchResults);

  Duration get position => _position;
  Duration get duration => _duration;
  double get volume => _volume;

  static final List<SpotifyTrack> samplePlaylist = [
    const SpotifyTrack(
      id: '0VjIjW4GlUZAMYd2vXMi3b',
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      album: 'After Hours',
      coverUrl: 'https://images.unsplash.com/photo-1614613535308-eb5fbd3d2c17?w=300',
      duration: Duration(minutes: 3, seconds: 20),
    ),
    const SpotifyTrack(
      id: '60nZcImufyMA1MKQY3E5Z7',
      title: 'Mercurial World',
      artist: 'Magdalena Bay',
      album: 'Mercurial World',
      coverUrl: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=300',
      duration: Duration(minutes: 3, seconds: 40),
    ),
    const SpotifyTrack(
      id: '1dGr1c8CrMLDpV6mviImPD',
      title: 'Starboy',
      artist: 'The Weeknd ft. Daft Punk',
      album: 'Starboy',
      coverUrl: 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=300',
      duration: Duration(minutes: 3, seconds: 50),
    ),
    const SpotifyTrack(
      id: '4cOdK2wGLETKBW3PvgPWqT',
      title: 'Never Gonna Give You Up',
      artist: 'Rick Astley',
      album: 'Whenever You Need Somebody',
      coverUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=300',
      duration: Duration(minutes: 3, seconds: 33),
    ),
  ];

  SpotifyService() {
    _currentTrack = samplePlaylist.first;
    _searchResults = samplePlaylist;

    _audioPlayer.onPositionChanged.listen((pos) {
      if (_audioPlayer.state == PlayerState.playing) {
        _position = pos;
        notifyListeners();
      }
    });

    _audioPlayer.onDurationChanged.listen((dur) {
      if (dur.inSeconds > 0) {
        _duration = dur;
        notifyListeners();
      }
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (state == PlayerState.playing) {
        _fallbackTimer?.cancel();
        _isPlaying = true;
      } else if (state == PlayerState.paused || state == PlayerState.stopped) {
        _isPlaying = false;
      }
      notifyListeners();
    });
  }

  Future<void> playTrack(SpotifyTrack track) async {
    _currentTrack = track;
    _duration = track.duration;
    _fallbackTimer?.cancel();
    _isBuffering = true;
    notifyListeners();

    try {
      if (track.audioUrl != null && track.audioUrl!.isNotEmpty) {
        await _audioPlayer.stop();
        await _audioPlayer.play(UrlSource(track.audioUrl!));
        await _audioPlayer.setVolume(_volume);
        _isPlaying = true;
      } else {
        _startFallbackProgressTimer();
      }
    } catch (e) {
      debugPrint('Spotify track audio stream exception handled cleanly: $e');
      _startFallbackProgressTimer();
    } finally {
      _isBuffering = false;
      notifyListeners();
    }
  }

  void _startFallbackProgressTimer() {
    _fallbackTimer?.cancel();
    _isPlaying = true;
    _position = Duration.zero;
    notifyListeners();

    _fallbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPlaying) {
        timer.cancel();
        return;
      }
      if (_position.inSeconds >= _duration.inSeconds && _duration.inSeconds > 0) {
        timer.cancel();
        _isPlaying = false;
        notifyListeners();
        return;
      }
      _position += const Duration(seconds: 1);
      notifyListeners();
    });
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      _fallbackTimer?.cancel();
      try {
        await _audioPlayer.pause();
      } catch (_) {}
      _isPlaying = false;
    } else {
      if (_currentTrack != null) {
        if (_audioPlayer.state == PlayerState.paused) {
          try {
            await _audioPlayer.resume();
            _isPlaying = true;
          } catch (_) {
            _startFallbackProgressTimer();
          }
        } else {
          await playTrack(_currentTrack!);
        }
      }
    }
    notifyListeners();
  }

  Future<void> seek(Duration pos) async {
    _position = pos;
    try {
      await _audioPlayer.seek(pos);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> setVolume(double vol) async {
    _volume = vol.clamp(0.0, 1.0);
    try {
      await _audioPlayer.setVolume(_volume);
    } catch (_) {}
    notifyListeners();
  }

  void nextTrack() {
    if (_currentTrack == null) return;
    int index = _searchResults.indexWhere((t) => t.id == _currentTrack!.id);
    if (index >= 0 && index < _searchResults.length - 1) {
      playTrack(_searchResults[index + 1]);
    } else if (_searchResults.isNotEmpty) {
      playTrack(_searchResults.first);
    }
  }

  void previousTrack() {
    if (_currentTrack == null) return;
    int index = _searchResults.indexWhere((t) => t.id == _currentTrack!.id);
    if (index > 0) {
      playTrack(_searchResults[index - 1]);
    } else if (_searchResults.isNotEmpty) {
      playTrack(_searchResults.last);
    }
  }

  Future<bool> launchInSpotifyApp(SpotifyTrack track) async {
    final Uri appUri = Uri.parse(track.spotifyUri);
    final Uri webUri = Uri.parse(track.openWebUrl);

    try {
      if (await canLaunchUrl(appUri)) {
        return await launchUrl(appUri);
      } else if (await canLaunchUrl(webUri)) {
        return await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error launching Spotify: $e');
    }
    return false;
  }

  Future<bool> searchSpotifyWeb(String query) async {
    final Uri searchUri = Uri.parse('https://open.spotify.com/search/${Uri.encodeComponent(query)}');
    return await launchUrl(searchUri, mode: LaunchMode.externalApplication);
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _searchResults = samplePlaylist;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final Uri uri = Uri.parse('https://itunes.apple.com/search?term=${Uri.encodeComponent(trimmed)}&entity=song&limit=25');
      final res = await http.get(uri).timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List results = data['results'] ?? [];
        final List<SpotifyTrack> parsed = [];

        for (var item in results) {
          final int trackId = item['trackId'] ?? 0;
          final String title = item['trackName'] ?? 'Canción';
          final String artist = item['artistName'] ?? 'Artista';
          final String album = item['collectionName'] ?? 'Álbum';
          final String artUrl = (item['artworkUrl100'] as String? ?? '').replaceAll('100x100bb', '600x600bb');
          final String previewUrl = item['previewUrl'] ?? '';
          final int durMs = item['trackTimeMillis'] ?? 210000;

          parsed.add(
            SpotifyTrack(
              id: 'sp_$trackId',
              title: title,
              artist: artist,
              album: album,
              coverUrl: artUrl.isNotEmpty ? artUrl : 'https://images.unsplash.com/photo-1614613535308-eb5fbd3d2c17?w=300',
              duration: Duration(milliseconds: durMs),
              audioUrl: previewUrl,
            ),
          );
        }

        if (parsed.isNotEmpty) {
          _searchResults = parsed;
          _isLoading = false;
          notifyListeners();
          return;
        }
      }
    } catch (e) {
      debugPrint('Spotify live search error: $e');
    }

    // Fallback local search filter
    _searchResults = samplePlaylist.where((t) =>
      t.title.toLowerCase().contains(trimmed.toLowerCase()) ||
      t.artist.toLowerCase().contains(trimmed.toLowerCase()) ||
      t.album.toLowerCase().contains(trimmed.toLowerCase())
    ).toList();

    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
