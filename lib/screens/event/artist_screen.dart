import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routing/route_args.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/snackbars.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/content_text.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../models/deezer.dart';
import '../../services/deezer_api.dart';

/// Fiche artiste depuis l'API REST Deezer : FutureBuilder + ListView.builder
/// des titres populaires, avec écoute d'un extrait de 30 secondes.
class ArtistScreen extends StatefulWidget {
  const ArtistScreen({super.key, required this.args});

  final ArtistArgs args;

  @override
  State<ArtistScreen> createState() => _ArtistScreenState();
}

class _ArtistScreenState extends State<ArtistScreen> {
  late Future<ArtistPage?> _future;
  final _player = AudioPlayer();
  StreamSubscription<void>? _completion;
  int? _playingId;

  @override
  void initState() {
    super.initState();
    _future = _load();
    _completion = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingId = null);
    });
  }

  Future<ArtistPage?> _load() =>
      context.read<DeezerApi>().artistPage(widget.args.name);

  Future<void> _togglePreview(DeezerTrack track) async {
    final l10n = AppLocalizations.of(context);
    try {
      if (_playingId == track.id) {
        await _player.stop();
        setState(() => _playingId = null);
        return;
      }
      final url = track.previewUrl;
      if (url == null) return;
      await _player.stop();
      await _player.play(UrlSource(url));
      if (mounted) setState(() => _playingId = track.id);
    } catch (error) {
      if (!mounted) return;
      setState(() => _playingId = null);
      showAppSnackBar(
        context,
        describeError(l10n, error),
        kind: SnackKind.error,
      );
    }
  }

  @override
  void dispose() {
    _completion?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.artistTitle)),
      body: FutureBuilder<ArtistPage?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(message: l10n.commonLoading);
          }
          if (snapshot.hasError) {
            return ErrorState(
              message: describeError(l10n, snapshot.error!),
              onRetry: () => setState(() => _future = _load()),
            );
          }
          final page = snapshot.data;
          if (page == null) {
            return EmptyState(
              title: l10n.artistNotFoundTitle,
              message: l10n.artistNotFoundBody(widget.args.name),
            );
          }
          final tracks = page.topTracks;
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: tracks.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) return _ArtistHeader(artist: page.artist);
              if (index == tracks.length + 1) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    tracks.isEmpty ? l10n.artistNoTracks : l10n.artistSource,
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                );
              }
              final track = tracks[index - 1];
              return _TrackTile(
                position: index,
                track: track,
                playing: _playingId == track.id,
                onToggle: () => _togglePreview(track),
              );
            },
          );
        },
      ),
    );
  }
}

class _ArtistHeader extends StatelessWidget {
  const _ArtistHeader({required this.artist});

  final DeezerArtist artist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        children: [
          CircleAvatar(
            radius: 64,
            backgroundColor: context.colors.surfaceContainerHigh,
            foregroundImage: artist.pictureUrl.isEmpty
                ? null
                : CachedNetworkImageProvider(artist.pictureUrl),
            child: const Icon(Icons.person_rounded, size: 48),
          ),
          const SizedBox(height: 14),
          ContentText(
            artist.name,
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            Formatters.list(context, [
              l10n.artistFans(Formatters.compact(context, artist.fans)),
              l10n.artistAlbums(artist.albums),
            ]),
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(artist.link),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(l10n.artistOpenDeezer),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(l10n.artistTopTracks, style: context.text.titleLarge),
          ),
        ],
      ),
    );
  }
}

class _TrackTile extends StatelessWidget {
  const _TrackTile({
    required this.position,
    required this.track,
    required this.playing,
    required this.onToggle,
  });

  final int position;
  final DeezerTrack track;
  final bool playing;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasPreview = track.previewUrl != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: playing ? context.colors.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: ListTile(
        onTap: hasPreview ? onToggle : null,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AppNetworkImage(url: track.coverUrl, width: 52, height: 52),
        ),
        title: ContentText(
          '$position. ${track.title}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
        subtitle: Text(
          Formatters.list(context, [
            track.albumTitle,
            Formatters.duration(track.durationSeconds),
          ]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: hasPreview
            ? IconButton(
                tooltip: playing
                    ? l10n.artistStopPreview
                    : l10n.artistPlayPreview,
                onPressed: onToggle,
                icon: Icon(
                  playing
                      ? Icons.stop_circle_rounded
                      : Icons.play_circle_fill_rounded,
                  size: 34,
                  color: context.colors.primary,
                ),
              )
            : null,
      ),
    );
  }
}
