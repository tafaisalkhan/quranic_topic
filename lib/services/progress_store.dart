import 'package:flutter/foundation.dart';

class CorrectionReport {
  const CorrectionReport({
    required this.topicId,
    required this.note,
    required this.createdAt,
  });

  final String topicId;
  final String note;
  final DateTime createdAt;
}

class ProgressStore extends ChangeNotifier {
  ProgressStore._();
  static final ProgressStore instance = ProgressStore._();

  final Set<String> _bookmarkedTopicIds = {};
  final Set<String> _completedTopicIds = {};
  final List<CorrectionReport> _reports = [];

  Set<String> get bookmarkedTopicIds => Set.unmodifiable(_bookmarkedTopicIds);
  Set<String> get completedTopicIds => Set.unmodifiable(_completedTopicIds);
  List<CorrectionReport> get reports => List.unmodifiable(_reports);

  bool isBookmarked(String topicId) => _bookmarkedTopicIds.contains(topicId);
  bool isCompleted(String topicId) => _completedTopicIds.contains(topicId);

  void toggleBookmark(String topicId) {
    if (_bookmarkedTopicIds.contains(topicId)) {
      _bookmarkedTopicIds.remove(topicId);
    } else {
      _bookmarkedTopicIds.add(topicId);
    }
    notifyListeners();
  }

  void markCompleted(String topicId) {
    if (_completedTopicIds.add(topicId)) {
      notifyListeners();
    }
  }

  void submitCorrection(String topicId, String note) {
    _reports.add(
      CorrectionReport(
        topicId: topicId,
        note: note,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }
}
