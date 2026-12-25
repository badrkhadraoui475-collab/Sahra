/// Artiste renvoyé par l'API publique Deezer (`api.deezer.com`).
class DeezerArtist {
  const DeezerArtist({
    required this.id,
    required this.name,
    required this.pictureUrl,
    required this.fans,
    required this.albums,
    required this.link,
  });

  final int id;
  final String name;
  final String pictureUrl;
  final int fans;
  final int albums;
  final String link;

  factory DeezerArtist.fromJson(Map<String, dynamic> json) => DeezerArtist(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String? ?? '',
    pictureUrl:
        json['picture_xl'] as String? ??
        json['picture_big'] as String? ??
        json['picture_medium'] as String? ??
        '',
    fans: (json['nb_fan'] as num?)?.toInt() ?? 0,
    albums: (json['nb_album'] as num?)?.toInt() ?? 0,
    link: json['link'] as String? ?? 'https://www.deezer.com',
  );
}

class DeezerTrack {
  const DeezerTrack({
    required this.id,
    required this.title,
    required this.durationSeconds,
    required this.albumTitle,
    required this.coverUrl,
    required this.link,
    this.previewUrl,
  });

  final int id;
  final String title;
  final int durationSeconds;
  final String albumTitle;
  final String coverUrl;
  final String link;

  /// Extrait de 30 secondes (MP3), absent pour certains titres.
  final String? previewUrl;

  factory DeezerTrack.fromJson(Map<String, dynamic> json) {
    final album = (json['album'] as Map?)?.cast<String, dynamic>() ?? const {};
    final preview = json['preview'] as String?;
    return DeezerTrack(
      id: (json['id'] as num).toInt(),
      title: json['title_short'] as String? ?? json['title'] as String? ?? '',
      durationSeconds: (json['duration'] as num?)?.toInt() ?? 0,
      albumTitle: album['title'] as String? ?? '',
      coverUrl: album['cover_medium'] as String? ?? '',
      link: json['link'] as String? ?? 'https://www.deezer.com',
      previewUrl: (preview == null || preview.isEmpty) ? null : preview,
    );
  }
}

/// Page artiste : fiche + titres populaires.
class ArtistPage {
  const ArtistPage({required this.artist, required this.topTracks});

  final DeezerArtist artist;
  final List<DeezerTrack> topTracks;
}
