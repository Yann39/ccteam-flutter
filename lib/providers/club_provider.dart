/*
 * Copyright (c) 2024 by Yann39.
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

import 'package:ccteam/models/club.dart';
import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/providers/message_provider.dart';
import 'package:ccteam/services/club_service.dart';
import 'package:ccteam/utils/app_utils.dart';
import 'package:ccteam/utils/enums.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// Holds the club shown on the club page, with its board and its statistics, loaded each time the page opens.
class ClubProvider extends ChangeNotifier {
  final Logger _log = new Logger('ClubProvider');
  final ClubService _clubService = new ClubService();

  late MessageProvider _messageProvider;
  late LoginProvider _loginProvider;

  Club? _club;
  LoadingStatus _loadingStatus = LoadingStatus.notLoaded;

  // id of the member the cached data was loaded for, the cache is dropped when another member logs in (the demo
  // and the club have different servers)
  int? _memberId;

  /// The club, `null` until loaded.
  Club? get club => _club;

  LoadingStatus get loadingStatus => _loadingStatus;

  /// Update message provider.
  void updateMessageProvider(MessageProvider messageProvider) {
    _messageProvider = messageProvider;
  }

  /// Update login provider.
  void updateLoginProvider(LoginProvider loginProvider) {
    _loginProvider = loginProvider;
    final int? memberId = loginProvider.authStatus == AuthStatus.Authenticated ? loginProvider.loggedMember?.id : null;
    if (memberId != _memberId) {
      _memberId = memberId;
      _club = null;
      _loadingStatus = LoadingStatus.notLoaded;
    }
  }

  /// Load the club. Keeps the club already displayed while reloading, the spinner is only shown on the first load.
  Future<void> load() async {
    if (_loadingStatus == LoadingStatus.loading) return;
    if (_club == null) {
      _loadingStatus = LoadingStatus.loading;
      notifyListeners();
    }
    try {
      _club = await _clubService.getClub();
      _loadingStatus = LoadingStatus.loaded;
    } catch (e) {
      _log.severe("Error loading the club: $e");
      _loadingStatus = _club != null ? LoadingStatus.loaded : LoadingStatus.notLoaded;
      AppUtils.handleServiceException(e, _messageProvider, _loginProvider);
    }
    notifyListeners();
  }

  /// Save the [description], the [foundedYear] and the [website] of the club, `null` removing them. Returns whether it
  /// succeeded.
  Future<bool> saveClub(String? description, int? foundedYear, String? website) async {
    try {
      final Club saved = await _clubService.updateClub(description, foundedYear, website);
      _club?.description = saved.description;
      _club?.foundedYear = saved.foundedYear;
      _club?.website = saved.website;
      _messageProvider.setMessage(AppString.clubSaved, MessageType.SUCCESS);
      notifyListeners();
      return true;
    } catch (e) {
      _log.severe("Error saving the club: $e");
      _messageProvider.setMessage(AppString.error, MessageType.ERROR);
      AppUtils.handleServiceException(e, _messageProvider, _loginProvider);
      return false;
    }
  }
}
