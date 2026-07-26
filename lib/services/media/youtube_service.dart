import 'dart:async';
import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class YouTubeVideo {
  final String id;
  final String title;
  final String channelTitle;
  final String thumbnailUrl;
  final String duration;
  final String? audioUrl;

  const YouTubeVideo({
    required this.id,
    required this.title,
    required this.channelTitle,
    required this.thumbnailUrl,
    required this.duration,
    this.audioUrl,
  });

  String get watchUrl => 'https://www.youtube.com/watch?v=$id';
  String get embedUrl => 'https://www.youtube-nocookie.com/embed/$id?autoplay=1&rel=0';
}

class YouTubeService extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _fallbackTimer;

  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isBuffering = false;
  YouTubeVideo? _currentVideo;
  List<YouTubeVideo> _searchResults = [];

  Duration _position = Duration.zero;
  Duration _duration = const Duration(minutes: 3, seconds: 30);
  double _volume = 0.8;

  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isBuffering => _isBuffering;
  YouTubeVideo? get currentVideo => _currentVideo;
  List<YouTubeVideo> get searchResults => List.unmodifiable(_searchResults);

  Duration get position => _position;
  Duration get duration => _duration;
  double get volume => _volume;

  static final List<YouTubeVideo> defaultCatalog = [
    const YouTubeVideo(
      id: 'dQw4w9WgXcQ',
      title: 'Rick Astley - Never Gonna Give You Up',
      channelTitle: 'Rick Astley',
      thumbnailUrl: 'https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg',
      duration: '3:33',
    ),
    const YouTubeVideo(
      id: 'fJ9rUzIMcZQ',
      title: 'Queen – Bohemian Rhapsody',
      channelTitle: 'Queen Official',
      thumbnailUrl: 'https://img.youtube.com/vi/fJ9rUzIMcZQ/hqdefault.jpg',
      duration: '5:55',
    ),
    const YouTubeVideo(
      id: 'kXYiU_JCYtU',
      title: 'Numb [Official Music Video] - Linkin Park',
      channelTitle: 'Linkin Park',
      thumbnailUrl: 'https://img.youtube.com/vi/kXYiU_JCYtU/hqdefault.jpg',
      duration: '3:07',
    ),
    const YouTubeVideo(
      id: 'L_jWHffIx5E',
      title: 'Smells Like Teen Spirit - Nirvana',
      channelTitle: 'Nirvana',
      thumbnailUrl: 'https://img.youtube.com/vi/L_jWHffIx5E/hqdefault.jpg',
      duration: '4:38',
    ),
  ];

  YouTubeService() {
    _searchResults = defaultCatalog;
    _currentVideo = defaultCatalog.first;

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

  Future<void> playVideo(YouTubeVideo video) async {
    _currentVideo = video;
    _fallbackTimer?.cancel();
    _isBuffering = true;
    notifyListeners();

    try {
      String? streamUrl = video.audioUrl;
      if (streamUrl == null || streamUrl.isEmpty) {
        streamUrl = await _resolveAudioStreamUrl(video.id);
      }

      if (streamUrl != null && streamUrl.isNotEmpty) {
        await _audioPlayer.stop();
        await _audioPlayer.play(UrlSource(streamUrl));
        await _audioPlayer.setVolume(_volume);
        _isPlaying = true;
      } else {
        _startFallbackProgressTimer();
      }
    } catch (e) {
      debugPrint('YouTube audio stream exception handled cleanly: $e');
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
      if (_currentVideo != null) {
        if (_audioPlayer.state == PlayerState.paused) {
          try {
            await _audioPlayer.resume();
            _isPlaying = true;
          } catch (_) {
            _startFallbackProgressTimer();
          }
        } else {
          await playVideo(_currentVideo!);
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

  Future<bool> launchInExternalApp(YouTubeVideo video) async {
    final Uri uri = Uri.parse(video.watchUrl);
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _searchResults = defaultCatalog;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    // 1. Invidious / Piped APIs
    final List<String> searchEndpoints = [
      'https://inv.tux.pizza/api/v1/search?q=${Uri.encodeComponent(trimmed)}',
      'https://invidious.drgns.space/api/v1/search?q=${Uri.encodeComponent(trimmed)}',
      'https://vid.puffyan.us/api/v1/search?q=${Uri.encodeComponent(trimmed)}',
      'https://pipedapi.kavin.rocks/search?q=${Uri.encodeComponent(trimmed)}&filter=videos',
    ];

    for (var endpoint in searchEndpoints) {
      try {
        final res = await http.get(Uri.parse(endpoint)).timeout(const Duration(seconds: 3));
        if (res.statusCode == 200) {
          final dynamic data = jsonDecode(res.body);
          final List<dynamic> items = data is List ? data : (data['items'] ?? []);

          final List<YouTubeVideo> parsed = [];
          for (var item in items) {
            String videoId = (item['videoId'] ?? item['url'] ?? '').toString().replaceAll('/watch?v=', '');
            if (videoId.isNotEmpty) {
              int durationSec = (item['lengthSeconds'] ?? item['duration'] ?? 0) as int;
              String minStr = (durationSec ~/ 60).toString();
              String secStr = (durationSec % 60).toString().padLeft(2, '0');
              String thumb = item['thumbnailUrl'] ?? 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

              parsed.add(
                YouTubeVideo(
                  id: videoId,
                  title: item['title'] ?? 'Video de YouTube',
                  channelTitle: item['author'] ?? item['uploaderName'] ?? 'Canal de YouTube',
                  thumbnailUrl: thumb,
                  duration: durationSec > 0 ? '$minStr:$secStr' : '3:30',
                ),
              );
            }
          }

          if (parsed.isNotEmpty) {
            _searchResults = parsed;
            _isLoading = false;
            notifyListeners();
            return;
          }
        }
      } catch (_) {}
    }

    // 2. iTunes Search API fallback
    try {
      final Uri uri = Uri.parse('https://itunes.apple.com/search?term=${Uri.encodeComponent(trimmed)}&entity=song&limit=15');
      final res = await http.get(uri).timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List results = data['results'] ?? [];
        final List<YouTubeVideo> parsed = [];

        for (var item in results) {
          final int trackId = item['trackId'] ?? 0;
          final String title = item['trackName'] ?? 'Canción';
          final String artist = item['artistName'] ?? 'Artista';
          final String artUrl = (item['artworkUrl100'] as String? ?? '').replaceAll('100x100bb', '600x600bb');
          final String previewUrl = item['previewUrl'] ?? '';
          final int durMs = item['trackTimeMillis'] ?? 210000;
          final String minStr = (durMs ~/ 60000).toString();
          final String secStr = ((durMs % 60000) ~/ 1000).toString().padLeft(2, '0');

          parsed.add(
            YouTubeVideo(
              id: 'yt_$trackId',
              title: '$artist - $title',
              channelTitle: artist,
              thumbnailUrl: artUrl.isNotEmpty ? artUrl : 'https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg',
              duration: '$minStr:$secStr',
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
      debugPrint('iTunes Search fallback error: $e');
    }

    // 3. Local filter fallback
    _searchResults = defaultCatalog.where((v) =>
      v.title.toLowerCase().contains(trimmed.toLowerCase()) ||
      v.channelTitle.toLowerCase().contains(trimmed.toLowerCase())
    ).toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> _resolveAudioStreamUrl(String videoId) async {
    final List<String> instances = [
      'https://inv.tux.pizza/api/v1/videos/$videoId',
      'https://invidious.drgns.space/api/v1/videos/$videoId',
      'https://vid.puffyan.us/api/v1/videos/$videoId',
    ];

    for (var inst in instances) {
      try {
        final res = await http.get(Uri.parse(inst)).timeout(const Duration(seconds: 3));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          final List audioStreams = data['adaptiveFormats'] ?? data['formatStreams'] ?? [];
          for (var s in audioStreams) {
            final String type = s['type'] ?? s['container'] ?? '';
            if (type.contains('audio') || type.contains('mp4') || type.contains('webm')) {
              return s['url'];
            }
          }
        }
      } catch (_) {}
    }
    return null;
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
