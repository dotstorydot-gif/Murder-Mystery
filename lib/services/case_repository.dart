import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/case_file.dart';

// ─── Stitch (Google) Backend ─────────────────────────────────────────────────
// Primary data source: Google Stitch MCP endpoint
// Replace with your actual Stitch project path below.
const _stitchApiKey = 'AQ.Ab8RN6JdvJ2BuYvnzw_FNIPwBsQC_L_2DYVevZFlj1BmBn71aw';
const _stitchBaseUrl = 'https://stitch.googleapis.com/mcp';

// ─── Vercel Fallback ──────────────────────────────────────────────────────────
// Secondary fallback: your own Vercel serverless endpoint.
// Set this once you deploy the Vercel API.
const _vercelBaseUrl = 'https://your-project.vercel.app';

class CaseRepository {
  /// Fetch a case episode. Resolution order:
  ///  1. Google Stitch API
  ///  2. Vercel serverless endpoint
  ///  3. Bundled local asset (always available offline)
  Future<CaseFile> fetchCase(int episodeNumber) async {
    // Try Stitch first
    final stitchResult = await _fetchFromStitch(episodeNumber);
    if (stitchResult != null) return stitchResult;

    // Try Vercel fallback
    final vercelResult = await _fetchFromVercel(episodeNumber);
    if (vercelResult != null) return vercelResult;

    // Always-available local asset
    return _fetchFromAssets(episodeNumber);
  }

  Future<CaseFile?> _fetchFromStitch(int episode) async {
    try {
      final response = await http.post(
        Uri.parse('$_stitchBaseUrl/tools/call'),
        headers: {
          'X-Goog-Api-Key': _stitchApiKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': 'get_case',
          'arguments': {'episode': episode},
        }),
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Stitch returns content array; extract the text/JSON payload
        final content = data['content'] as List<dynamic>?;
        if (content != null && content.isNotEmpty) {
          final text = content.first['text'] as String?;
          if (text != null) return CaseFile.fromJsonString(text);
        }
      }
    } catch (_) {
      // Network error or Stitch unavailable — fall through
    }
    return null;
  }

  Future<CaseFile?> _fetchFromVercel(int episode) async {
    try {
      final response = await http
          .get(Uri.parse('$_vercelBaseUrl/api/case/$episode'))
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        return CaseFile.fromJsonString(response.body);
      }
    } catch (_) {
      // Fall through to local asset
    }
    return null;
  }

  Future<CaseFile> _fetchFromAssets(int episode) async {
    final jsonStr = await rootBundle.loadString('assets/data/case_$episode.json');
    return CaseFile.fromJsonString(jsonStr);
  }
}

final caseRepositoryProvider = Provider((_) => CaseRepository());
