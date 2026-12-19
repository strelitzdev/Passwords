import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';

bool _hasUrl(String? url) => url != null && url.isNotEmpty && url != 'N/A';

/// A rounded network image with a themed placeholder for missing or broken URLs.
///
/// URLs that are null, empty or `'N/A'` show the placeholder.
class AppPoster extends StatelessWidget {
  const AppPoster({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.radius,
    this.placeholderIcon = Icons.movie_outlined,
    this.placeholderIconSize,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final double width;
  final double height;

  /// Defaults to [AppTokens.radiusSm].
  final double? radius;
  final IconData placeholderIcon;
  final double? placeholderIconSize;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Icon(
        placeholderIcon,
        size: placeholderIconSize,
        color: colors.onSurfaceVariant,
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? context.tokens.radiusSm),
      child: SizedBox(
        width: width,
        height: height,
        child: _hasUrl(url)
            ? Image.network(
                url!,
                fit: fit,
                errorBuilder: (_, _, _) => placeholder,
              )
            : placeholder,
      ),
    );
  }
}

enum AppAvatarShape { circle, rounded }

/// A square or circular avatar showing an image, initials or an icon,
/// in that order of preference.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.icon,
    this.size,
    this.shape = AppAvatarShape.circle,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String? imageUrl;
  final String? initials;
  final IconData? icon;

  /// Defaults to [AppTokens.iconBoxSize].
  final double? size;
  final AppAvatarShape shape;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final dimension = size ?? tokens.iconBoxSize;
    final fg = foregroundColor ?? colors.onSurfaceVariant;

    Widget fallback = initials != null && initials!.isNotEmpty
        ? Text(
            initials!,
            style: context.textStyles.titleMedium?.copyWith(color: fg),
          )
        : Icon(icon ?? Icons.person_outline, color: fg);
    fallback = Center(child: fallback);

    return Container(
      width: dimension,
      height: dimension,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceContainerHighest,
        shape: shape == AppAvatarShape.circle
            ? BoxShape.circle
            : BoxShape.rectangle,
        borderRadius: shape == AppAvatarShape.rounded
            ? BorderRadius.circular(tokens.radiusMd)
            : null,
      ),
      child: _hasUrl(imageUrl)
          ? Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            )
          : fallback,
    );
  }
}
