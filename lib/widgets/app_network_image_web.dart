// Web implementation: uses HtmlElementView to render <img> tag directly
// This bypasses CanvasKit CORS restrictions for cross-origin images like Google Drive
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui;

/// Builds a web-native <img> element via HtmlElementView
/// <img> tags bypass the CORS issue that affects CanvasKit canvas rendering
Widget buildWebImage({
  required String url,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  Widget? errorWidget,
}) {
  // Use unique view type per URL to avoid conflicts
  final viewType = 'img-${url.hashCode.abs()}';

  // Register only if not already registered
  // ignore: undefined_prefixed_name
  try {
    ui.platformViewRegistry.registerViewFactory(
      viewType,
      (int viewId) {
        final img = html.ImageElement()
          ..src = url
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.objectFit = _cssFit(fit)
          ..crossOrigin = 'anonymous';
        return img;
      },
    );
  } catch (_) {
    // Already registered — ignore
  }

  return SizedBox(
    width: width,
    height: height,
    child: HtmlElementView(viewType: viewType),
  );
}

String _cssFit(BoxFit fit) {
  switch (fit) {
    case BoxFit.cover:
      return 'cover';
    case BoxFit.contain:
      return 'contain';
    case BoxFit.fill:
      return 'fill';
    case BoxFit.fitHeight:
      return 'contain';
    case BoxFit.fitWidth:
      return 'contain';
    case BoxFit.none:
      return 'none';
    default:
      return 'cover';
  }
}
