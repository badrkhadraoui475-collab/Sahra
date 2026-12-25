import 'package:dio/dio.dart';

import '../models/deezer.dart';

class DeezerException implements Exception {
  const DeezerException(this.message);

  final String message;

  @override
  String toString() => 'DeezerException: $message';
}

/// API REST publique Deezer (sans clé) : fiche artiste et titres populaires
/// avec extraits de 30 secondes.
class DeezerApi {
  DeezerApi({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://api.deezer.com',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
            ),
          );

  final Dio _dio;

  /// `null` si aucun artiste ne correspond à [name].
  Future<ArtistPage?> artistPage(String name) async {
    final search = await _get('/search/artist', {'q': name, 'limit': 5});
    final results = (search['data'] as List? ?? const [])
        .map((item) => DeezerArtist.fromJson((item as Map).cast()))
        .toList();
    if (results.isEmpty) return null;
    // Plusieurs homonymes possibles (« Fairuz », « Miles Davis ») : on garde
    // le plus suivi, qui est en général l'artiste attendu.
    final artist = results.reduce((a, b) => b.fans > a.fans ? b : a);
    final top = await _get('/artist/${artist.id}/top', {'limit': 10});
    final tracks = (top['data'] as List? ?? const [])
        .map((track) => DeezerTrack.fromJson((track as Map).cast()))
        .toList();
    return ArtistPage(artist: artist, topTracks: tracks);
  }

  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, dynamic> query,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    final body = response.data ?? const {};
    // Deezer signale ses erreurs dans un corps HTTP 200 : {"error": {...}}.
    final error = body['error'];
    if (error is Map) {
      throw DeezerException(error['message'] as String? ?? 'Deezer error');
    }
    return body;
  }
}
