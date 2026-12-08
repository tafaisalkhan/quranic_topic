import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';

class QafAiService {
  QafAiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Sends a retrieval-grounded question to Qaf.ai.
  /// Returns a clear fallback message if credentials are not configured.
  Future<String> askVerifiedQuestion({
    required String question,
    required List<String> verifiedContextSnippets,
  }) async {
    if (!AppConfig.hasQafCredentials) {
      return 'Qaf.ai API key not configured. Pass --dart-define=QAF_API_KEY=... to enable live AI Q&A.';
    }

    final uri = Uri.parse('${AppConfig.qafApiBaseUrl}/chat/completions');
    final response = await _client.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AppConfig.qafApiKey}',
      },
      body: jsonEncode({
        'question': question,
        'context': verifiedContextSnippets,
        'strict_citations': true,
      }),
    );

    if (response.statusCode != 200) {
      return 'Unable to reach Qaf.ai (HTTP ${response.statusCode}).';
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded['answer'] as String? ?? 'Evidence needs verification.';
  }
}
