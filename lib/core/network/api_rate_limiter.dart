/// Simple in-memory rate limiter & response cache to prevent unnecessary API calls.
class ApiRateLimiter {
  ApiRateLimiter({this.minInterval = const Duration(seconds: 1)});

  final Duration minInterval;
  DateTime? _lastCallAt;

  bool canMakeRequest() {
    final now = DateTime.now();
    if (_lastCallAt != null && now.difference(_lastCallAt!) < minInterval) {
      return false;
    }
    _lastCallAt = now;
    return true;
  }
}
