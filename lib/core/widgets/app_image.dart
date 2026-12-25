import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Image réseau mise en cache sur le disque : les affiches déjà vues
/// restent visibles hors ligne.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: context.colors.surfaceContainerHigh,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: context.colors.outline,
          size: 28,
        ),
      ),
    );
    if (url.isEmpty) {
      return SizedBox(width: width, height: height, child: placeholder);
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: width,
      height: height,
      fadeInDuration: const Duration(milliseconds: 250),
      placeholder: (context, _) => placeholder,
      errorWidget: (context, _, _) => placeholder,
    );
  }
}

/// Avatar : photo Google si disponible, sinon initiales.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.photoUrl,
    this.radius = 24,
  });

  final String initials;
  final String? photoUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: context.colors.primaryContainer,
      foregroundColor: context.colors.onPrimaryContainer,
      foregroundImage: (url == null || url.isEmpty)
          ? null
          : CachedNetworkImageProvider(url),
      child: Text(
        initials,
        style: context.text.titleMedium?.copyWith(
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w600,
          color: context.colors.onPrimaryContainer,
        ),
      ),
    );
  }
}
