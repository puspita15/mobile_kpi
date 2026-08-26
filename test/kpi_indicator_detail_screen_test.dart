import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mobile_kpi/screens/kpi/kpi_dashboard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _indicator(String title) => {
  'title': title,
  'score': 85,
  'weight': '15%',
  'color': const Color(0xFF4CAF50),
  'icon': FontAwesomeIcons.calendarCheck,
};

void main() {
  const historyTitles = {
    'Disiplin Kehadiran': 'Riwayat Kehadiran',
    'Penyelesaian Proyek': 'Riwayat Penyelesaian Proyek',
    'Ketepatan Deadline': 'Riwayat Deadline',
    'Kualitas Kerja': 'Riwayat Evaluasi',
    'Double Job': 'Riwayat Penugasan Tambahan',
  };

  for (final entry in historyTitles.entries) {
    testWidgets('${entry.key} hanya menampilkan dua tab', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(
        MaterialApp(
          home: KpiIndicatorDetailScreen(indicator: _indicator(entry.key)),
        ),
      );
      await tester.pump();

      expect(find.text('Ringkasan'), findsOneWidget);
      expect(find.text('Penilaian'), findsNothing);
      expect(find.text('Riwayat'), findsOneWidget);

      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();

      expect(find.text(entry.value), findsOneWidget);
    });
  }

  testWidgets('Kerja Sama Tim tetap menampilkan dan membuka Penilaian', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'kpi_kerja_sama_evaluation': jsonEncode({
        'year': 2026,
        'scores': [1, 2, 3, 4],
        'final_score': 2.5,
        'notes': 'Kolaborasi berjalan baik.',
      }),
    });

    await tester.pumpWidget(
      MaterialApp(
        home: KpiIndicatorDetailScreen(indicator: _indicator('Kerja Sama Tim')),
      ),
    );
    await tester.pump();

    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Penilaian'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);

    await tester.tap(find.text('Penilaian'));
    await tester.pumpAndSettle();

    expect(find.text('Penilaian Komponen'), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);
    expect(find.text('2/4'), findsOneWidget);
    expect(find.text('3/4'), findsOneWidget);
    expect(find.text('4/4'), findsOneWidget);
    expect(find.text('Catatan Evaluasi'), findsOneWidget);
    expect(find.text('"Kolaborasi berjalan baik."'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Evaluasi Tim'), findsOneWidget);
  });
}
