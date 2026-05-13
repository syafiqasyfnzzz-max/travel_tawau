import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:travel_tawau/config/app_config.dart';

/// A cross-platform network image widget.
/// - On web: uses Image.network with HtmlElementStrategy.always
///   → browser renders via native <img> tag, bypasses CanvasKit CORS restrictions
/// - On mobile: uses CachedNetworkImage (better caching + handles redirects)
class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  Widget _defaultPlaceholder() => Container(
        width: width,
        height: height,
        color: const Color(0xFFE5E7EB),
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );

  Widget _defaultError() => Container(
        width: width,
        height: height,
        color: const Color(0xFFE5E7EB),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.landscape_rounded, size: 48, color: Color(0xFF9CA3AF)),
            SizedBox(height: 4),
            Text('Image unavailable', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 11)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final url = AppConfig.imageUrl(imageUrl);

    if (kIsWeb) {
      // WebHtmlElementStrategy.fallback: tries fetch first (CanvasKit),
      // on CORS/decode failure automatically falls back to browser <img> element
      return Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return placeholder ?? _defaultPlaceholder();
        },
        errorBuilder: (context, error, stackTrace) =>
            errorWidget ?? _defaultError(),
      );
    }

    // On mobile: CachedNetworkImage handles redirects & caching
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => placeholder ?? _defaultPlaceholder(),
      errorWidget: (context, url, error) => errorWidget ?? _defaultError(),
    );
  }
}
