// Stub for non-web platforms — should never be called since kIsWeb guards it
import 'package:flutter/material.dart';

Widget buildWebImage({
  required String url,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  Widget? errorWidget,
}) {
  // This is never called on mobile; kIsWeb guard in AppNetworkImage handles it
  return errorWidget ??
      Container(
        width: width,
        height: height,
        color: const Color(0xFFE5E7EB),
        child: const Icon(Icons.landscape_rounded, size: 60, color: Color(0xFF9CA3AF)),
      );
}
