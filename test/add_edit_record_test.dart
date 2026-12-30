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

import 'dart:convert';

import 'package:ccteam/models/bike.dart';
import 'package:ccteam/models/member.dart';
import 'package:ccteam/models/record.dart';
import 'package:ccteam/models/track.dart';
import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/providers/message_provider.dart';
import 'package:ccteam/providers/record_creation_provider.dart';
import 'package:ccteam/ui/laprecord/add_edit_record.dart';
import 'package:ccteam/utils/graphql_connection.dart';
import 'package:ccteam/widgets/form_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLoginProvider extends LoginProvider {
  _FakeLoginProvider(this._member);

  final Member _member;

  @override
  Member? get loggedMember => _member;
}

Bike _bike(int id, String model) => Bike.fromJson({'id': id, 'manufacturer': 'Yamaha', 'modelName': model});

Member _member(int id, String name, List<Bike> bikes) => Member.fromJson({'id': id, 'firstName': name})..bikes = bikes;

void main() {
  late List<String> memberQueries;
  String? updatedBikeId;
  late RecordCreationProvider provider;

  final Member admin = _member(1, 'Admin', [_bike(10, 'R1')]);
  final Member jane = _member(2, 'Jane', []);

  /// Open the form on [record] as the admin, the backend knowing two bikes of Jane.
  Future<void> openForm(WidgetTester tester, Record record) async {
    SharedPreferences.setMockInitialValues({});
    memberQueries = [];
    await http.runWithClient(
      () async => GraphQLConnection().rebuildClient(),
      () => MockClient((request) async {
        final Map<String, dynamic> body = json.decode(request.body);
        final bool isMember = (body['query'] as String).contains('getMemberById');
        if (body['variables']['bikeId'] != null) updatedBikeId = body['variables']['bikeId'].toString();
        if (isMember) memberQueries.add(body['variables']['id'].toString());
        return http.Response(
          json.encode({
            'data': isMember
                ? {
                    '__typename': 'Query',
                    'getMemberById': {
                      '__typename': 'Member',
                      'id': '2',
                      'firstName': 'Jane',
                      'bikes': [
                        {'__typename': 'Bike', 'id': '20', 'manufacturer': 'Honda', 'modelName': 'CBR'},
                        {'__typename': 'Bike', 'id': '21', 'manufacturer': 'Suzuki', 'modelName': 'GSXR'},
                      ],
                    },
                  }
                : (body['query'] as String).contains('updateLapRecord')
                ? {
                    '__typename': 'Mutation',
                    'updateLapRecord': {'__typename': 'LapRecord', 'id': '5'},
                  }
                : {
                    '__typename': 'Query',
                    'getAllTracks': [
                      {'__typename': 'Track', 'id': '3'},
                    ],
                  },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final MessageProvider messages = MessageProvider();
    final LoginProvider login = _FakeLoginProvider(admin)..updateMessageProvider(messages);
    provider = RecordCreationProvider()
      ..updateMessageProvider(messages)
      ..updateLoginProvider(login)
      ..setRecordToEdit(record);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MessageProvider>.value(value: messages),
          ChangeNotifierProvider<LoginProvider>.value(value: login),
          ChangeNotifierProvider<RecordCreationProvider>.value(value: provider),
        ],
        child: MaterialApp(home: AddEditRecord()),
      ),
    );
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Labels of the bikes proposed by the form.
  List<int?> proposedBikes(WidgetTester tester) => tester
      .widget<DropdownButton<Bike>>(find.byType(DropdownButton<Bike>))
      .items!
      .map((item) => item.value!.id)
      .toList();

  testWidgets('an admin picks among the bikes of the pilot of the record', (tester) async {
    await openForm(
      tester,
      Record()
        ..id = 5
        ..member = jane
        ..track = Track.fromJson({'id': 3})
        ..recordDate = DateTime(2026, 7, 13)
        ..lapTime = 95120
        ..bike = _bike(20, 'CBR'),
    );

    expect(memberQueries, ['2']);
    expect(proposedBikes(tester), [20, 21]);

    // saving keeps the pilot
    provider.selectBike(_bike(21, 'GSXR'));
    tester.widget<FormScaffold>(find.byType(FormScaffold)).onSave();
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(updatedBikeId, '21');
    expect(provider.record.member!.id, 2);
  });

  testWidgets('the bike of the record stays selectable when the pilot does not own it anymore', (tester) async {
    await openForm(
      tester,
      Record()
        ..id = 5
        ..member = jane
        ..track = Track.fromJson({'id': 3})
        ..bike = _bike(30, 'Old'),
    );

    expect(proposedBikes(tester), [20, 21, 30]);
  });

  testWidgets('a new record proposes the bikes of the logged member', (tester) async {
    await openForm(tester, Record());

    expect(memberQueries, isEmpty);
    expect(proposedBikes(tester), [10]);
  });
}
