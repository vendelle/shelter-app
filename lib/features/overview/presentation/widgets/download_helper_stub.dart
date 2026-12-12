import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';

/// Download CSV on non-web platforms (mobile) — fetches it with the sign-in
/// token (a plain browser link would be anonymous and get 401) and opens
/// the share sheet so the file can be saved or sent.
Future<void> downloadCsv(String url, String? idToken) async {
  final response = await http.get(
    Uri.parse(url),
    headers: {if (idToken != null) 'Authorization': 'Bearer $idToken'},
  );
  if (response.statusCode != 200) {
    throw Exception('Failed to download CSV: ${response.statusCode}');
  }
  // UTF-8 BOM so Excel detects the encoding (same as on web).
  final bytes = utf8.encode('\uFEFF${response.body}');
  await Share.shareXFiles([
    XFile.fromData(bytes, mimeType: 'text/csv', name: 'walks_export.csv'),
  ]);
}
