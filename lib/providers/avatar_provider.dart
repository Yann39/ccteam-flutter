/*
 * Copyright (c) 2019 by Yann39.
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

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

import 'login_provider.dart';
import 'message_provider.dart';

class AvatarProvider extends ChangeNotifier {
  final Logger _log = new Logger('AvatarProvider');

  // chosen image file representing the avatar
  File? _pickedImage;
  String? _pickedImageName;

  // cropped image of the avatar
  Uint8List? _croppedImage;

  // login provider that can be set from the proxy provider
  late LoginProvider _loginProvider;

  // message provider that can be set from the proxy provider
  late MessageProvider _messageProvider;

  File? get pickedImage => _pickedImage;

  String? get pickedImageName => _pickedImageName;

  Uint8List? get croppedImage => _croppedImage;

  /// Set the specified [imageFile] representing the avatar
  void setPickedImage(File? imageFile) async {
    _pickedImage = imageFile;
    _notifyListeners();
  }

  /// Set the specified [imageFileName] representing the avatar image file name
  void setPickedImageName(String? imageFileName) async {
    _pickedImageName = imageFileName;
    _notifyListeners();
  }

  /// Load the specified [croppedImage] representing the cropped image avatar
  void setCroppedImage(Uint8List? croppedImage) async {
    _croppedImage = croppedImage;
    _notifyListeners();
  }

  /// Set the [croppedImage] produced by the crop page, and give the image name the extension of its actual format:
  /// the crop encodes the image again (a GIF or a WebP becomes a PNG), and the server deduces the Content-Type of the
  /// avatar from the extension of its name.
  void setCropResult(Uint8List croppedImage) {
    _croppedImage = croppedImage;
    final String? extension = _imageExtension(croppedImage);
    if (extension != null) {
      _pickedImageName = p.setExtension(_pickedImageName ?? 'avatar', extension);
    }
    _notifyListeners();
  }

  /// Get the file extension of the image format of [bytes], read from its signature, or null if not recognised.
  static String? _imageExtension(Uint8List bytes) {
    bool startsWith(List<int> signature, [int offset = 0]) {
      if (bytes.length < offset + signature.length) return false;
      for (int i = 0; i < signature.length; i++) {
        if (bytes[offset + i] != signature[i]) return false;
      }
      return true;
    }

    if (startsWith([0xFF, 0xD8, 0xFF])) return '.jpg';
    if (startsWith([0x89, 0x50, 0x4E, 0x47])) return '.png';
    if (startsWith([0x47, 0x49, 0x46, 0x38])) return '.gif';
    if (startsWith([0x52, 0x49, 0x46, 0x46]) && startsWith([0x57, 0x45, 0x42, 0x50], 8)) return '.webp';
    return null;
  }

  /// Update message provider with the specified [messageProvider].
  void updateMessageProvider(MessageProvider messageProvider) {
    _messageProvider = messageProvider;
    _notifyListeners();
  }

  /// Update login provider with the specified [loginProvider].
  void updateLoginProvider(LoginProvider loginProvider) {
    _loginProvider = loginProvider;
    _notifyListeners();
  }

  /// Notify all the registered listeners of this provider.
  void _notifyListeners() {
    _log.info("Notifying listeners of MemberCreationProvider");
    notifyListeners();
  }
}
