import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Centralized multimodal Gemini API service for Math Guru.
///
/// Why this replaces direct `google_generative_ai` + `gemini-2.5-flash` calls:
/// 1. `gemini-2.5-flash` was deprecated and retired on December 1, 2026.
/// 2. The legacy `google_generative_ai` Dart package is deprecated and can fail
///    when parsing Gemini 3.x / 4.x responses that include `thought` parts.
/// 3. Calling the official Gemini `v1beta` REST endpoint directly via `dart:io`
///    requires zero extra dependencies, supports camera/gallery images via
///    base64 `inlineData`, requests strict JSON output, skips `thought` parts,
///    and automatically cascades across Google's active models:
///    - Primary:  `gemini-3.8-flash` (best Flash multimodal math OCR & reasoning)
///    - Fallback 1: `gemini-3.5-flash-lite` (official fast/low-cost 2.5-flash replacement)
///    - Fallback 2: `gemini-4-hydrogen` (latest fast Gemini 4 general-purpose model)
class MathAiService {
  MathAiService._();

  /// Active Gemini model fallback chain (as of December 2026).
  /// Update this single list whenever Google releases newer model versions.
  static const List<String> modelFallbackChain = [
    'gemini-3.8-flash',
    'gemini-3.5-flash-lite',
    'gemini-4-hydrogen',
  ];

  /// Reads the API key from `--dart-define=GEMINI_API_KEY=...` with a fallback
  /// so existing development builds keep working seamlessly.
  static const String defaultApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AQ.Ab8RN6KkjCtOzLWqngmHJauciZcFBcOm0yrBvlw5O_-NEU_A9w',
  );

  /// Sends a text prompt and optional image bytes to Gemini and returns the
  /// parsed JSON object (`Map<String, dynamic>`).
  ///
  /// Throws a [MathAiException] with a user-friendly message if all models in
  /// [modelFallbackChain] fail or if the returned text cannot be decoded as JSON.
  static Future<Map<String, dynamic>> extractJson({
    required String prompt,
    Uint8List? imageBytes,
    String mimeType = 'image/jpeg',
    String? apiKeyOverride,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final String apiKey = (apiKeyOverride ?? defaultApiKey).trim();
    if (apiKey.isEmpty) {
      throw const MathAiException(
        'Gemini API key is missing. Pass --dart-define=GEMINI_API_KEY=YOUR_KEY when building.',
      );
    }

    final List<Map<String, dynamic>> parts = [
      {'text': prompt},
    ];
    if (imageBytes != null && imageBytes.isNotEmpty) {
      parts.add({
        'inline_data': {
          'mime_type': mimeType,
          'data': base64Encode(imageBytes),
        },
      });
    }

    // Note: Gemini 3.x / 4.x manages sampling automatically; omit legacy
    // temperature/topP/topK overrides and request strict JSON output.
    final Map<String, dynamic> requestBody = {
      'contents': [
        {
          'role': 'user',
          'parts': parts,
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
      },
    };

    final String encodedBody = json.encode(requestBody);
    final List<String> attemptErrors = [];

    for (final String modelId in modelFallbackChain) {
      try {
        final String rawText = await _callModelEndpoint(
          modelId: modelId,
          apiKey: apiKey,
          encodedBody: encodedBody,
          timeout: timeout,
        );
        return _decodeJsonObject(rawText);
      } on MathAiException catch (e) {
        attemptErrors.add('$modelId: ${e.message}');
        // Stop immediately on invalid API key (HTTP 401/403) since retrying
        // other models with the same invalid key will not succeed.
        if (e.isAuthError) rethrow;
      } catch (e) {
        attemptErrors.add('$modelId: $e');
      }
    }

    throw MathAiException(
      'Unable to extract question with AI right now. (${attemptErrors.join(' | ')})',
    );
  }

  static Future<String> _callModelEndpoint({
    required String modelId,
    required String apiKey,
    required String encodedBody,
    required Duration timeout,
  }) async {
    final Uri uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$modelId:generateContent',
      {'key': apiKey},
    );

    final HttpClient client = HttpClient()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request =
      await client.postUrl(uri).timeout(timeout);
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );
      request.add(utf8.encode(encodedBody));

      final HttpClientResponse response = await request.close().timeout(timeout);
      final String responseBody =
      await response.transform(utf8.decoder).join().timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        String apiMessage = 'HTTP ${response.statusCode}';
        try {
          final dynamic errJson = json.decode(responseBody);
          if (errJson is Map && errJson['error'] is Map) {
            apiMessage =
                (errJson['error']['message'] ?? apiMessage).toString();
          }
        } catch (_) {
          // Keep default status code message.
        }
        final bool isAuth =
            response.statusCode == 401 || response.statusCode == 403;
        throw MathAiException(apiMessage, isAuthError: isAuth);
      }

      final dynamic decoded = json.decode(responseBody);
      if (decoded is! Map<String, dynamic>) {
        throw const MathAiException('Unexpected non-object response from API.');
      }

      final dynamic candidates = decoded['candidates'];
      if (candidates is! List || candidates.isEmpty) {
        throw const MathAiException('No candidate returned by model.');
      }

      final dynamic content = candidates.first['content'];
      final dynamic respParts = content is Map ? content['parts'] : null;
      if (respParts is! List || respParts.isEmpty) {
        throw const MathAiException('Empty response parts from model.');
      }

      // Concatenate non-thought text parts (Gemini 3.x / 4.x may include
      // internal reasoning parts marked with `"thought": true`).
      final StringBuffer buffer = StringBuffer();
      for (final dynamic part in respParts) {
        if (part is Map) {
          if (part['thought'] == true) continue;
          final dynamic t = part['text'];
          if (t is String && t.isNotEmpty) {
            buffer.write(t);
          }
        }
      }

      final String resultText = buffer.toString().trim();
      if (resultText.isEmpty) {
        throw const MathAiException('Model returned empty text.');
      }
      return resultText;
    } on TimeoutException {
      throw const MathAiException('Request timed out. Check your internet connection.');
    } on SocketException {
      throw const MathAiException('No internet connection detected.');
    } finally {
      client.close(force: true);
    }
  }

  /// Strips optional markdown code fences and parses a JSON map cleanly.
  static Map<String, dynamic> _decodeJsonObject(String rawOutput) {
    String cleaned = rawOutput
        .trim()
        .replaceAll(RegExp(r'^```[a-zA-Z]*\s*'), '')
        .replaceAll(RegExp(r'\s*```$'), '')
        .trim();

    // If the model wrapped JSON with brief commentary, isolate the outermost {...}
    final int firstBrace = cleaned.indexOf('{');
    final int lastBrace = cleaned.lastIndexOf('}');
    if (firstBrace != -1 && lastBrace > firstBrace) {
      cleaned = cleaned.substring(firstBrace, lastBrace + 1);
    }

    final dynamic parsed = json.decode(cleaned);
    if (parsed is Map<String, dynamic>) {
      return parsed;
    }
    throw const MathAiException('AI output was not a valid JSON object.');
  }
}

/// Typed exception thrown by [MathAiService].
class MathAiException implements Exception {
  final String message;
  final bool isAuthError;

  const MathAiException(this.message, {this.isAuthError = false});

  @override
  String toString() => message;
}