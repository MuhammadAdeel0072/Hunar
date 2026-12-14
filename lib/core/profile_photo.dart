import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

/// Profile photo sync without Firebase Storage (v5.1.11).
///
/// Storage needs the Blaze plan, so the photo itself travels inside
/// Firestore as a base64 JPEG data URI in `users/{uid}.photoData`
/// (mirrored to `workers/{uid}.photoData` for the public worker card
/// and to `chats/{id}.participantPhotos` for chat). The image is
/// centre-cropped square, resized and JPEG-compressed on the phone
/// first, so the stored bytes never exceed [maxPhotoBytes] and the
/// data URI never exceeds [maxPhotoDataLength] characters — the same
/// cap firestore.rules enforces.

/// Hard cap for the compressed JPEG bytes (150 KB).
const int maxPhotoBytes = 150 * 1024;

const String photoDataPrefix = 'data:image/jpeg;base64,';

/// Longest valid photoData string: prefix + base64 of [maxPhotoBytes].
const int maxPhotoDataLength = 23 + ((maxPhotoBytes + 2) ~/ 3) * 4;

/// Compresses [input] (any image the picker returned) to a square
/// JPEG of at most [maxPhotoBytes]. Returns null when the bytes are
/// not a readable image.
Uint8List? compressProfilePhoto(Uint8List input) {
  final decoded = img.decodeImage(input);
  if (decoded == null) return null;
  var image = img.bakeOrientation(decoded);
  // Centre-crop square: avatars are circles everywhere in the app.
  final side = image.width < image.height ? image.width : image.height;
  if (image.width != image.height) {
    image = img.copyCrop(image,
        x: (image.width - side) ~/ 2,
        y: (image.height - side) ~/ 2,
        width: side,
        height: side);
  }
  for (final size in const [512, 448, 384, 320, 256, 192]) {
    final resized = image.width > size
        ? img.copyResize(image,
            width: size, height: size, interpolation: img.Interpolation.average)
        : image;
    for (final quality in const [82, 72, 62, 52, 42]) {
      final jpeg = img.encodeJpg(resized, quality: quality);
      if (jpeg.length <= maxPhotoBytes) return Uint8List.fromList(jpeg);
    }
  }
  return null;
}

/// Data URI for already-compressed JPEG [bytes]; null when oversized.
String? photoDataUri(Uint8List bytes) =>
    bytes.length > maxPhotoBytes ? null : '$photoDataPrefix${base64Encode(bytes)}';

/// Decodes a stored photoData value. Anything that is not a capped
/// JPEG data URI (missing, cleared with '', oversized, corrupt)
/// returns null so callers fall back to initials.
Uint8List? decodePhotoData(String? data) {
  if (data == null || data.isEmpty || data.length > maxPhotoDataLength) {
    return null;
  }
  if (!data.startsWith(photoDataPrefix)) return null;
  try {
    final bytes = base64Decode(data.substring(photoDataPrefix.length));
    if (bytes.length > maxPhotoBytes || bytes.length < 3) return null;
    // JPEG magic bytes; a renamed non-JPEG must not render as a photo.
    if (bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
    return bytes;
  } catch (_) {
    return null;
  }
}

bool isValidPhotoData(String? data) => decodePhotoData(data) != null;

/// Small decode cache so worker/chat lists do not re-decode the same
/// base64 string on every rebuild.
final Map<String, Uint8List?> _decodeCache = {};

Uint8List? cachedPhotoBytes(String? data) {
  if (data == null || data.isEmpty) return null;
  if (_decodeCache.containsKey(data)) return _decodeCache[data];
  if (_decodeCache.length >= 24) _decodeCache.clear();
  return _decodeCache[data] = decodePhotoData(data);
}

/// Avatar from a synced photoData URI (preferred) or a legacy http
/// photoUrl, falling back to the name initial.
class PhotoAvatar extends StatelessWidget {
  const PhotoAvatar({
    super.key,
    required this.name,
    this.photoData,
    this.photoBytes,
    this.photoUrl,
    this.radius = 20,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String name;
  final String? photoData;
  final Uint8List? photoBytes;
  final String? photoUrl;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final bytes = photoBytes ?? cachedPhotoBytes(photoData);
    final url = (photoUrl != null && photoUrl!.startsWith('http'))
        ? photoUrl
        : null;
    final ImageProvider? image = bytes != null
        ? MemoryImage(bytes)
        : (url != null ? NetworkImage(url) : null);
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? const Color(0xFFE8F5EE),
      backgroundImage: image,
      child: image != null
          ? null
          : Text(name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
              style: TextStyle(
                  fontSize: radius * 0.8,
                  fontWeight: FontWeight.w700,
                  color: foregroundColor ?? const Color(0xFF0A5C35))),
    );
  }
}
