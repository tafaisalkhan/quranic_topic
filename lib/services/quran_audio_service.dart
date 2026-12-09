import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/app_config.dart';
import '../core/network/api_rate_limiter.dart';
import 'settings_store.dart';

class QuranAudioService extends ChangeNotifier {
  QuranAudioService._() {
    _player.onPositionChanged.listen((pos) {
      _positionMs = pos.inMilliseconds;
      notifyListeners();
    });
    _player.onPlayerComplete.listen((_) {
      _playingAyahKey = null;
      _positionMs = 0;
      _activeSegments = const [];
      notifyListeners();
    });
  }
  static final QuranAudioService instance = QuranAudioService._();

  final AudioPlayer _player = AudioPlayer();
  final ApiRateLimiter _rateLimiter = ApiRateLimiter();
  final Map<String, String> _audioUrlCache = {};
  final Map<String, List<List<int>>> _segmentsCache = {};
  String? _playingAyahKey;
  bool _isLoading = false;
  String? _lastError;
  int _positionMs = 0;
  List<List<int>> _activeSegments = const [];

  String? get playingAyahKey => _playingAyahKey;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  int? get activeWordIndex {
    if (_playingAyahKey == null || _activeSegments.isEmpty) return null;
    for (final seg in _activeSegments) {
      if (seg.length >= 3 && _positionMs >= seg[1] && _positionMs <= seg[2]) {
        return seg[0] - 1;
      }
    }
    return null;
  }

  Future<void> toggleAyahRecitation(String ayahKey) async {
    if (_playingAyahKey == ayahKey) {
      await stop();
      return;
    }

    _isLoading = true;
    _lastError = null;
    _playingAyahKey = ayahKey;
    notifyListeners();

    try {
      final url = await _fetchRecitationUrl(ayahKey);
      if (url != null) {
        final reciterId = SettingsStore.instance.reciterId;
        _activeSegments = _segmentsCache['audio_url_${reciterId}_$ayahKey'] ?? const [];
        _positionMs = 0;
        await _player.setReleaseMode(ReleaseMode.stop);
        await _player.play(UrlSource(url, mimeType: 'audio/mpeg'));
      } else {
        _lastError = 'No audio URL found for $ayahKey';
        _playingAyahKey = null;
      }
    } catch (e) {
      _lastError = e.toString();
      _playingAyahKey = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    await _player.stop();
    _playingAyahKey = null;
    _positionMs = 0;
    _activeSegments = const [];
    notifyListeners();
  }

  Future<String?> _fetchRecitationUrl(String ayahKey) async {
    final reciterId = SettingsStore.instance.reciterId;
    final cacheKey = 'audio_url_${reciterId}_$ayahKey';
    if (_audioUrlCache.containsKey(cacheKey)) {
      return _audioUrlCache[cacheKey];
    }

    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(cacheKey);
    if (savedUrl != null && savedUrl.isNotEmpty) {
      _audioUrlCache[cacheKey] = savedUrl;
      return savedUrl;
    }

    if (!AppConfig.hasQuranCredentials || !_rateLimiter.canMakeRequest()) {
      return _fallbackEveryAyahUrl(ayahKey);
    }

    try {
      final uri = Uri.parse(
        '${AppConfig.quranApiBaseUrl}/recitations/$reciterId/by_ayah/$ayahKey?segments=true',
      );
      final response = await http.get(
        uri,
        headers: {'x-client-id': AppConfig.quranClientId},
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final audioFiles = decoded['audio_files'] as List<dynamic>?;
        if (audioFiles != null && audioFiles.isNotEmpty) {
          final rawUrl = audioFiles.first['url'] as String?;
          if (rawUrl != null && rawUrl.isNotEmpty) {
            final rawSegments = audioFiles.first['segments'] as List<dynamic>?;
            if (rawSegments != null) {
              _segmentsCache[cacheKey] = rawSegments
                  .whereType<List<dynamic>>()
                  .map((s) => s.map((n) => (n as num).toInt()).toList())
                  .toList();
            }
            final resolved = rawUrl.startsWith('http')
                ? rawUrl
                : 'https://verses.quran.com/$rawUrl';
            _audioUrlCache[cacheKey] = resolved;
            await prefs.setString(cacheKey, resolved);
            return resolved;
          }
        }
      }
    } catch (_) {}

    return _fallbackEveryAyahUrl(ayahKey);
  }

  String? _fallbackEveryAyahUrl(String ayahKey) {
    final parts = ayahKey.split(':');
    if (parts.length != 2) return null;
    final surah = parts[0].padLeft(3, '0');
    final ayah = parts[1].padLeft(3, '0');
    return 'https://everyayah.com/data/Alafasy_128kbps/$surah$ayah.mp3';
  }
}
