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

import 'package:ccteam/models/event.dart';
import 'package:ccteam/models/event_session.dart';
import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/providers/message_provider.dart';
import 'package:ccteam/services/events_service.dart';
import 'package:ccteam/utils/app_utils.dart';
import 'package:ccteam/utils/enums.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

class EventCreationProvider extends ChangeNotifier {
  final Logger _log = new Logger('EventCreationProvider');
  final EventsService _eventsService = new EventsService();

  // message provider that can be set from the proxy provider
  late MessageProvider _messageProvider;

  // login provider that can be set from the proxy provider
  late LoginProvider _loginProvider;

  // current event
  Event _event = new Event();

  // current loading status
  LoadingStatus _loadingStatus = LoadingStatus.notLoaded;

  Event get event => _event;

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

  /// Set the [Event] to be edited.
  void setEventToEdit(Event event) {
    _event = event;
    _updateStatus(LoadingStatus.loaded);
  }

  /// Create the current event being edited. Returns whether the server created it.
  Future<bool> createEvent() async {
    _updateStatus(LoadingStatus.loading);
    return _eventsService
        .createEvent(_event)
        .then(
          (value) async {
            _log.fine("Event created successfully");
            _event = value;
            _updateStatus(LoadingStatus.loaded);
            _messageProvider.setMessage(AppString.eventCreated, MessageType.SUCCESS);
            return true;
          },
          onError: (error) {
            _log.warning("Error when creating event ($error)");
            _messageProvider.setMessage(AppString.eventCreationFailed, MessageType.ERROR);
            AppUtils.handleServiceException(error, _messageProvider, _loginProvider);
            // the form stays open with the entered values
            _updateStatus(LoadingStatus.loaded);
            return false;
          },
        );
  }

  /// Update the current event being edited. Returns whether the server updated it.
  Future<bool> updateEvent() async {
    _updateStatus(LoadingStatus.loading);
    return _eventsService
        .updateEvent(_event)
        .then(
          (value) async {
            _log.fine("Event successfully updated : ${_event.title}");
            _event = value;
            _updateStatus(LoadingStatus.loaded);
            _messageProvider.setMessage(AppString.eventUpdated, MessageType.SUCCESS);
            await _refreshLoggedMemberIfParticipant(value);
            return true;
          },
          onError: (error) {
            // todo here we should reload the original event as it has not been updated in db ?
            _log.warning("Error when updating event ($error)");
            _messageProvider.setMessage(AppString.eventUpdateFailed, MessageType.ERROR);
            AppUtils.handleServiceException(error, _messageProvider, _loginProvider);
            // the form stays open with the entered values
            _updateStatus(LoadingStatus.loaded);
            return false;
          },
        );
  }

  /// Replace the session schedule of the current event with the specified
  /// [groups] of identical sessions, which the server expands into
  /// individual sessions. Pass an empty list to clear the schedule.
  ///
  /// Kept separate from [createEvent] / [updateEvent] because the schedule
  /// hangs off the event id, so on a creation it can only be sent once the
  /// event exists.
  Future<void> setEventSessions(List<EventSessionGroup> groups) async {
    if (_event.id == null) {
      _log.warning("Cannot set sessions, the event has no id yet");
      return;
    }
    await _eventsService
        .setEventSessions(_event.id!, groups)
        .then(
          (value) async {
            _log.fine("Sessions successfully updated on event : ${_event.title}");
            _event = value;
            _updateStatus(LoadingStatus.loaded);
            await _refreshLoggedMemberIfParticipant(value);
          },
          onError: (error) {
            _log.warning("Error when updating event sessions ($error)");
            _messageProvider.setMessage(AppString.eventSessionsUpdateFailed, MessageType.ERROR);
            AppUtils.handleServiceException(error, _messageProvider, _loginProvider);
          },
        );
  }

  /// Refresh the logged member when they take part in [event]: their participations embed a copy of the event
  /// (dates, track, session schedule), which the statistics are computed from (km and riding time of the bike...),
  /// so an edit of the event must be reflected there too.
  Future<void> _refreshLoggedMemberIfParticipant(Event event) async {
    final int? memberId = _loginProvider.loggedMember?.id;
    if (memberId != null && (event.participants?.any((p) => p.member?.id == memberId) ?? false)) {
      await _loginProvider.refreshLoggedMember();
    }
  }

  /// Notify all the registered listeners of this provider.
  void _notifyListeners() {
    _log.info("Notifying listeners of EventCreationProvider");
    notifyListeners();
  }

  /// Update the current loading [status].
  void _updateStatus(LoadingStatus status) {
    _loadingStatus = status;
    _notifyListeners();
  }
}
