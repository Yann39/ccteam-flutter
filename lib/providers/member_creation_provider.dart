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

import 'dart:async';

import 'package:ccteam/models/member.dart';
import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/providers/message_provider.dart';
import 'package:ccteam/services/members_service.dart';
import 'package:ccteam/utils/app_utils.dart';
import 'package:ccteam/utils/enums.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';

class MemberCreationProvider extends ChangeNotifier {
  final Logger _log = new Logger('MemberCreationProvider');
  final MembersService _membersService = new MembersService();

  // message provider that can be set from the proxy provider
  late MessageProvider _messageProvider;

  // login provider that can be set from the proxy provider
  late LoginProvider _loginProvider;

  // current member
  late Member _currentMember;

  // current loading status
  LoadingStatus _loadingStatus = LoadingStatus.notLoaded;

  Member get currentMember => _currentMember;

  LoadingStatus get loadingStatus => _loadingStatus;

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

  /// Set the [member] to be edited.
  void setMemberToEdit(Member member) {
    _currentMember = member;
    _updateStatus(LoadingStatus.loaded);
  }

  /// Update the avatar of the current member being edited and notify
  /// listeners so widgets watching this provider (e.g. the profile edit
  /// page) refresh after the user picks / resets a photo.
  ///
  /// Both fields are updated together because they are always set in
  /// pairs (a non-null avatar without an avatarName, or vice-versa, is
  /// not a valid state).
  void setCurrentMemberAvatar(String? avatar, String? avatarName) {
    _currentMember.avatar = avatar;
    _currentMember.avatarName = avatarName;
    _notifyListeners();
  }

  /// Create the current member being edited. Returns whether the server created it.
  Future<bool> createMember() async {
    _updateStatus(LoadingStatus.loading);
    return _membersService
        .createMember(_currentMember)
        .then(
          (value) async {
            _log.fine("Member ${_currentMember.email} created successfully");
            _currentMember = value;
            _updateStatus(LoadingStatus.loaded);
            _messageProvider.setMessage(AppString.memberCreated, MessageType.SUCCESS);
            return true;
          },
          onError: (error) {
            _log.warning("Error when creating member ($error)");
            _messageProvider.setMessage(AppString.memberCreationFailed, MessageType.ERROR);
            AppUtils.handleServiceException(error, _messageProvider, _loginProvider);
            _updateStatus(LoadingStatus.notLoaded);
            return false;
          },
        );
  }

  /// Update the current member being edited. Returns whether the server updated it.
  Future<bool> updateMember() async {
    _updateStatus(LoadingStatus.loading);
    return _membersService
        .updateMember(_currentMember)
        .then(
          (value) {
            _log.fine("Member successfully updated : ${_currentMember.email}");
            _currentMember = value;
            _updateStatus(LoadingStatus.loaded);
            _messageProvider.setMessage(AppString.memberUpdated, MessageType.SUCCESS);
            return true;
          },
          onError: (error) {
            // todo here we should reload the member as it has not been updated in db ?
            _log.warning("Error when updating member ($error)");
            _messageProvider.setMessage(AppString.memberUpdateFailed, MessageType.ERROR);
            AppUtils.handleServiceException(error, _messageProvider, _loginProvider);
            _updateStatus(LoadingStatus.notLoaded);
            return false;
          },
        );
  }

  /// Assign (or clear) the executive board role of the current member.
  /// Uses the dedicated server-side mutation that enforces uniqueness.
  /// Persist the header-palette choice for the current member.
  /// Called from the profile edit form's submitForm after
  /// [updateMember] succeeds, only when the value actually changed.
  /// Refreshes the logged member when the edited member is the same
  /// person — so the home stats and other listeners pick up the new
  /// colours immediately.
  Future<void> setHeaderPalette(int? headerPalette) async {
    if (_currentMember.id == null) return;
    try {
      await _membersService.setMemberPalette(_currentMember.id!, headerPalette);
      _currentMember.headerPalette = headerPalette;
      _notifyListeners();
      if (_currentMember.id == _loginProvider.loggedMember?.id) {
        await _loginProvider.refreshLoggedMember();
      }
    } catch (error) {
      _log.warning("Error when setting header palette ($error)");
      _messageProvider.setMessage(AppString.memberUpdateFailed, MessageType.ERROR);
      AppUtils.handleServiceException(error, _messageProvider, _loginProvider);
    }
  }

  Future<void> setBoardRole(BoardRole? newBoardRole) async {
    _updateStatus(LoadingStatus.loading);
    await _membersService
        .setBoardRole(_currentMember, newBoardRole)
        .then(
          (value) async {
            _log.fine("Board role of ${_currentMember.email} set to $newBoardRole");
            _currentMember.boardRole = value.boardRole;
            _updateStatus(LoadingStatus.loaded);
            // if the admin just changed their own board role, refresh
            // LoginProvider so the cached loggedMember reflects it
            if (_currentMember.id == _loginProvider.loggedMember?.id) {
              await _loginProvider.refreshLoggedMember();
            }
          },
          onError: (error) {
            _log.warning("Error when setting board role ($error)");
            _messageProvider.setMessage(AppString.memberUpdateFailed, MessageType.ERROR);
            AppUtils.handleServiceException(error, _messageProvider, _loginProvider);
            _updateStatus(LoadingStatus.notLoaded);
          },
        );
  }

  /// Notify all the registered listeners of this provider.
  void _notifyListeners() {
    _log.info("Notifying listeners of MemberCreationProvider");
    notifyListeners();
  }

  /// Update the current loading status
  void _updateStatus(LoadingStatus status) {
    _loadingStatus = status;
    _log.info("Notifying listeners of MemberCreationProvider");
    _notifyListeners();
  }
}
