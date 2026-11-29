import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

import 'helpers/education_navigation.dart';

void main() {
  testWidgets(
    'edit menjaga isian, mengirim perubahan saja, dan memuat ulang daftar',
    (tester) async {
      var record = <String, dynamic>{
        'id': 'sekolah-1',
        'nama_sekolah': 'SMA Melati',
        'tingkat': 'sma',
        'tahun_masuk': 2020,
        'tahun_lulus': 2023,
        'jurusan': '',
      };
      var reads = 0;
      var edits = 0;
      var logins = 0;
      final api = ApiClient(
        client: MockClient((request) async {
          switch (request.url.path) {
            case '/api/v1/auth/token/':
              logins++;
              return http.Response(jsonEncode({'token': 'sesi-$logins'}), 200);
            case '/api/v1/educations/':
              expect(request.method, 'GET');
              expect(request.headers.containsKey('Authorization'), isFalse);
              reads++;
              return http.Response(jsonEncode([record]), 200);
            case '/api/v1/educations/sekolah-1/':
              if (request.method == 'GET') {
                return http.Response(jsonEncode(record), 200);
              }
              expect(request.method, 'PATCH');
              expect(request.headers['Authorization'], 'Token sesi-$logins');
              final changes = jsonDecode(request.body) as Map<String, dynamic>;
              expect(changes, {
                'nama_sekolah': 'SMA Cempaka',
                'tahun_lulus': null,
              });
              edits++;
              if (edits == 1) return http.Response('', 403);
              if (edits == 2) return http.Response('', 401);
              record = {...record, ...changes};
              return http.Response(jsonEncode(record), 200);
            default:
              throw StateError('Permintaan di luar skenario: ${request.url}');
          }
        }),
      );
      addTearDown(api.close);
      await tester.pumpWidget(MyApp(apiClient: api));
      final list = find.text('Daftar Pendidikan');
      await tester.ensureVisible(list);
      await tester.tap(list);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SMA Melati'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit Pendidikan'));
      await tester.pumpAndSettle();
      await login(tester);
      expect(find.widgetWithText(TextFormField, 'SMA Melati'), findsOneWidget);
      expect(find.text('SMA/SMK').hitTestable(), findsOneWidget);
      await saveForm(tester);
      expect(edits, 0);
      expect(find.text('Belum ada perubahan.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await enterField(tester, 'Nama Sekolah / Universitas', 'SMA Cempaka');
      await enterField(tester, 'Tahun Lulus (opsional)', '');
      await saveForm(tester);
      expect(find.textContaining('HTTP 403'), findsOneWidget);
      expect(logins, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await saveForm(tester);
      await login(tester);
      expect(edits, 2);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, 'SMA Cempaka'), findsOneWidget);
      await saveForm(tester);
      expect(find.text('Detail Pendidikan'), findsOneWidget);
      expect(find.text('SMA Cempaka'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(Card, 'SMA Cempaka'), findsOneWidget);
      expect(find.text('SMA Melati'), findsNothing);
      expect(reads, 2);
      expect(edits, 3);
      expect(logins, 2);
    },
  );
}
