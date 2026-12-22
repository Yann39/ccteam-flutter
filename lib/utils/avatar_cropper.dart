/*
 * Copyright (c) 2026 by Yann39.
 *
 * This file is part of CCTeam application.
 *
 * CCTeam is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * CCTeam is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with CCTeam. If not, see <http://www.gnu.org/licenses/>.
 */

import 'dart:typed_data';
import 'dart:ui';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:image/image.dart' as img;

/// Crops the avatars on the crop page, in place of the default cropper of `crop_your_image`, which encodes the JPEG
/// images again with the maximum quality (the file is about twice as heavy as needed).
///
/// The avatar is cropped as a square, the app displays it in circles anyway, then encoded:
///  - in JPEG with the [jpegQuality] quality when no pixel is transparent: the photos and most of the pictures,
///  - in PNG otherwise, to keep the transparency (a logo, for instance).
///
/// The metadata of the picked image (EXIF: GPS position, camera...) are not kept.
///
/// `crop_your_image` calls it through `compute()`, in another isolate: it must stay a const object without state.
class AvatarCropper extends ImageCropper<img.Image> {
  const AvatarCropper();

  /// JPEG quality of the avatars, plenty for an image of 768 pixels at most displayed in a small circle.
  static const int jpegQuality = 85;

  @override
  RectValidator<img.Image> get rectValidator => defaultRectValidator;

  @override
  RectCropper<img.Image> get rectCropper => _cropRect;

  @override
  CircleCropper<img.Image> get circleCropper => _cropCircle;
}

/// Crop the square of [size] at [topLeft] in [original] and encode it, see [AvatarCropper].
Uint8List _cropRect(
  img.Image original, {
  required Offset topLeft,
  required Size size,
  required ImageFormat? outputFormat,
}) {
  final img.Image cropped = img.copyCrop(
    original,
    x: topLeft.dx.toInt(),
    y: topLeft.dy.toInt(),
    width: size.width.toInt(),
    height: size.height.toInt(),
  );
  // drop the metadata of the picked image: the GPS position must not be shared with the other members, and the
  // avatars are displayed from their pixels only (an orientation tag would turn them a second time)
  cropped.exif = img.ExifData();
  return _hasTransparency(cropped)
      ? img.encodePng(cropped)
      : img.encodeJpg(cropped, quality: AvatarCropper.jpegQuality);
}

/// Crop the circle of [radius] around [center] in [original], as a PNG for its transparent corners. The crop page
/// crops a square, this one only completes the contract of [ImageCropper].
Uint8List _cropCircle(
  img.Image original, {
  required Offset center,
  required double radius,
  required ImageFormat? outputFormat,
}) {
  final img.Image rgba = original.numChannels == 4 ? original : original.convert(numChannels: 4);
  return img.encodePng(
    img.copyCropCircle(rgba, centerX: center.dx.toInt(), centerY: center.dy.toInt(), radius: radius.toInt()),
  );
}

/// Get if at least one pixel of [image] is not fully opaque. A PNG often has an alpha channel without using it
/// (a screenshot, for instance), it can then become a much lighter JPEG.
bool _hasTransparency(img.Image image) {
  if (!image.hasAlpha) return false;
  final num opaque = image.maxChannelValue;
  for (final img.Pixel pixel in image) {
    if (pixel.a < opaque) return true;
  }
  return false;
}
