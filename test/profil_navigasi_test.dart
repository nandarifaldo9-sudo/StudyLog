import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studylogform/data/memori_catatan_repository.dart';
import 'package:studylogform/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('profil dapat diisi dan membuka catatan mata kuliah', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StudyLogApp(
        now: () => DateTime(2026, 10, 26, 8),
        repository: MemoriCatatanRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Buka profil mahasiswa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Isi profil'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih foto profil'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama lengkap'),
      'Alya Putri',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'NIM'),
      '2411001',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Program studi'),
      'Informatika',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama kampus'),
      'Universitas Mulia',
    );
    await tester.tap(find.text('Simpan profil'));
    await tester.pumpAndSettle();
    expect(find.text('Alya Putri'), findsOneWidget);

    await tester.tap(find.text('Mata kuliah saya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sistem Manajemen Basis Data'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Mata Kuliah'), findsOneWidget);
    await tester.tap(find.text('Lihat catatan mata kuliah'));
    await tester.pumpAndSettle();
    expect(find.text('Semua Catatan'), findsOneWidget);
    expect(
      find.byKey(
        const ValueKey('filterMataKuliah_Sistem Manajemen Basis Data'),
      ),
      findsOneWidget,
    );
  });
}
