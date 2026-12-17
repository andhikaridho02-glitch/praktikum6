import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan06/pages/home_page.dart';

void main() {
  group('Widget Test: HomePage Dashboard', () {
    testWidgets('1. Merender AppBar dan teks judul dengan benar', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      expect(find.text('Pertemuan 06: Hardware & Testing'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('2. Menampilkan 4 kartu menu hardware dan 1 menu testing', (
      WidgetTester tester,
    ) async {
      // Set ukuran layar test agar seluruh listview terlihat
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      expect(find.text('1. Runtime Permissions'), findsOneWidget);
      expect(find.text('2. Akses Kamera & Galeri'), findsOneWidget);
      expect(find.text('3. Geolocation (GPS)'), findsOneWidget);
      expect(find.text('4. Sensor Akselerometer & Giroskop'), findsOneWidget);
      expect(find.text('5. Unit & Widget Testing'), findsOneWidget);
    });

    testWidgets('3. Menekan kartu testing memunculkan dialog informasi test', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      // Temukan kartu testing dan tekan
      final testingCardFinder = find.text('5. Unit & Widget Testing');
      expect(testingCardFinder, findsOneWidget);

      await tester.tap(testingCardFinder);
      await tester.pumpAndSettle(); // Tunggu animasi dialog

      // Verifikasi dialog muncul
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('flutter test test/pertemuan_06/'), findsOneWidget);

      // Tekan tombol tutup
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Dialog seharusnya hilang
      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
