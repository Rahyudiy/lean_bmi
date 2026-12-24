import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lean_bmi_calc/core/utils/bmi_calculator.dart';
import 'package:lean_bmi_calc/core/utils/validators.dart';
import 'package:lean_bmi_calc/main.dart';
import 'package:lean_bmi_calc/models/bmi_record.dart';
import 'package:lean_bmi_calc/screens/history_list_screen.dart';
import 'package:lean_bmi_calc/services/bmi_export_service.dart';
import 'package:lean_bmi_calc/services/bmi_storage_service.dart';
import 'package:lean_bmi_calc/widgets/delete_confirm_dialog.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('BmiCalculator', () {
    test('calculates BMI rounded to 1 decimal place', () {
      expect(BmiCalculator.calculate(54, 163), 20.3);
      expect(BmiCalculator.calculate(70, 172), 23.7);
      expect(BmiCalculator.calculate(80, 172), 27.0);
      expect(BmiCalculator.calculate(82.5, 174), 27.2);
      expect(BmiCalculator.calculate(0, 170), 0);
    });

    test('classifies 4-tier Indonesian BMI categories', () {
      expect(BmiCalculator.classify(18.4), 'Kurus');
      expect(BmiCalculator.classify(18.5), 'Normal');
      expect(BmiCalculator.classify(24.9), 'Normal');
      expect(BmiCalculator.classify(25.0), 'Gemuk');
      expect(BmiCalculator.classify(29.9), 'Gemuk');
      expect(BmiCalculator.classify(30.0), 'Obesitas');
    });

    test('computes average BMI and category counts', () {
      final records = [
        BmiRecord(
          id: '1',
          name: 'A',
          weightKg: 54,
          heightCm: 163,
          date: DateTime(2026, 11, 25),
          bmi: 20.3,
          category: 'Normal',
        ),
        BmiRecord(
          id: '2',
          name: 'B',
          weightKg: 96,
          heightCm: 172,
          date: DateTime(2026, 11, 26),
          bmi: 32.4,
          category: 'Obesitas',
        ),
      ];

      expect(BmiCalculator.averageBmi(records), 26.4);
      expect(BmiCalculator.averageBmi([]), 0);
      expect(BmiCalculator.countByCategory(records), {
        'Kurus': 0,
        'Normal': 1,
        'Gemuk': 0,
        'Obesitas': 1,
      });
    });
  });

  group('Validators', () {
    test('rejects empty or whitespace-only names', () {
      expect(Validators.validateName(null), isNotNull);
      expect(Validators.validateName('   '), isNotNull);
      expect(Validators.validateName('Nadia'), isNull);
    });

    test('validates positive decimal numbers with dot or comma', () {
      expect(Validators.validatePositiveNumber('', 'Berat'), isNotNull);
      expect(Validators.validatePositiveNumber('0', 'Berat'), isNotNull);
      expect(Validators.validatePositiveNumber('-5', 'Berat'), isNotNull);
      expect(Validators.validatePositiveNumber('62,5', 'Berat'), isNull);
      expect(Validators.parsePositiveNumber('62,5'), 62.5);
    });
  });

  group('BmiStorageService', () {
    const storage = BmiStorageService();

    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('performs full CRUD lifecycle via SharedPreferences', () async {
      expect(await storage.loadRecords(), isEmpty);

      final first = BmiRecord(
        id: 'rec-1',
        name: 'Nadia Putri',
        weightKg: 54,
        heightCm: 163,
        date: DateTime(2026, 12, 1),
        bmi: 20.3,
        category: 'Normal',
      );

      final afterAdd = await storage.addRecord(first);
      expect(afterAdd.length, 1);
      expect(afterAdd.first.name, 'Nadia Putri');

      final updated = first.copyWith(
        weightKg: 82,
        bmi: 30.9,
        category: 'Obesitas',
      );
      final afterUpdate = await storage.updateRecord(updated);
      expect(afterUpdate.first.category, 'Obesitas');
      expect(afterUpdate.first.bmi, 30.9);

      final afterDelete = await storage.deleteRecord('rec-1');
      expect(afterDelete, isEmpty);
    });
  });

  group('Lean E2E UI Flows', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets(
      'empty state, form validation, create in ListView.builder, detail update, filter state & delete dialog',
      (tester) async {
        await tester.pumpWidget(const MyApp());
        expect(find.text('Lean'), findsOneWidget);
        expect(find.text('Mulai Sekarang'), findsOneWidget);

        await tester.tap(find.text('Mulai Sekarang'));
        await tester.pumpAndSettle();

        // 1. Empty state awal
        expect(find.text('Riwayat Pengukuran'), findsOneWidget);
        expect(find.text('0 catatan'), findsOneWidget);
        expect(find.text('Belum ada data'), findsOneWidget);

        // 2. Buka form & uji validasi kosong serta input non-angka / <= 0
        await tester.tap(find.text('Hitung BMI'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Simpan Hasil BMI'));
        await tester.tap(find.text('Simpan Hasil BMI'));
        await tester.pump();

        expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
        expect(find.text('Berat badan wajib diisi'), findsOneWidget);
        expect(find.text('Tinggi badan wajib diisi'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField).at(0), 'Andi');
        await tester.enterText(find.byType(TextFormField).at(1), 'abc');
        await tester.enterText(find.byType(TextFormField).at(2), '0');
        await tester.tap(find.text('Simpan Hasil BMI'));
        await tester.pump();

        expect(find.text('Berat badan wajib diisi'), findsOneWidget);
        expect(
          find.text('Tinggi badan harus berupa angka lebih dari 0'),
          findsOneWidget,
        );

        await tester.enterText(find.byType(TextFormField).at(1), '0');
        await tester.enterText(find.byType(TextFormField).at(2), '12.3.4');
        await tester.tap(find.text('Simpan Hasil BMI'));
        await tester.pump();

        expect(
          find.text('Berat badan harus berupa angka lebih dari 0'),
          findsOneWidget,
        );
        expect(
          find.text('Tinggi badan harus berupa angka lebih dari 0'),
          findsOneWidget,
        );

        // 3. Tambah data valid & cek ListView.builder
        await tester.enterText(find.byType(TextFormField).at(1), '70');
        await tester.enterText(find.byType(TextFormField).at(2), '172');
        await tester.pump();

        expect(find.text('23.7'), findsOneWidget);
        expect(find.text('Normal'), findsOneWidget);

        await tester.tap(find.text('Simpan Hasil BMI'));
        await tester.pumpAndSettle();

        final historyListView = find.byWidgetPredicate(
          (widget) =>
              widget is ListView && widget.scrollDirection == Axis.vertical,
        );
        expect(historyListView, findsOneWidget);
        expect(
          find.descendant(of: historyListView, matching: find.text('Andi')),
          findsOneWidget,
        );
        expect(find.text('1 catatan'), findsOneWidget);

        // Cek konsistensi filter kosong saat data tersimpan ada (FIX-03)
        await tester.tap(find.text('Obesitas').first);
        await tester.pumpAndSettle();
        expect(find.text('0 dari 1 catatan'), findsOneWidget);
        expect(find.text('Tidak ada data kategori Obesitas'), findsOneWidget);
        await tester.ensureVisible(find.text('Tampilkan Semua'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tampilkan Semua'));
        await tester.pumpAndSettle();
        expect(find.text('1 catatan'), findsOneWidget);

        // 4. Buka Detail -> Ubah Data -> cek hitung ulang 27.0 (Gemuk)
        await tester.tap(
          find.descendant(of: historyListView, matching: find.text('Andi')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Detail Pengukuran'), findsOneWidget);
        expect(find.text('23.7'), findsOneWidget);
        expect(find.text('Bagikan Kartu'), findsOneWidget);

        await tester.tap(find.text('Ubah Data'));
        await tester.pumpAndSettle();

        expect(find.text('Ubah Data BMI'), findsOneWidget);
        expect(find.text('Andi'), findsOneWidget);
        expect(find.text('70'), findsOneWidget);
        expect(find.text('172'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField).at(1), '80');
        await tester.pump();
        expect(find.text('27.0'), findsOneWidget);

        await tester.ensureVisible(find.text('Simpan Hasil BMI'));
        await tester.tap(find.text('Simpan Hasil BMI'));
        await tester.pumpAndSettle();

        expect(find.text('27.0'), findsOneWidget);
        expect(find.text('Gemuk'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();

        expect(
          find.descendant(of: historyListView, matching: find.text('27.0')),
          findsOneWidget,
        );

        // 5. Hapus dengan DeleteConfirmDialog (Batal lalu Hapus)
        final cardDeleteButton = find.descendant(
          of: historyListView,
          matching: find.text('Hapus'),
        );
        await tester.ensureVisible(cardDeleteButton);
        await tester.pumpAndSettle();
        await tester.tap(cardDeleteButton);
        await tester.pumpAndSettle();

        expect(find.byType(DeleteConfirmDialog), findsOneWidget);
        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(of: historyListView, matching: find.text('Andi')),
          findsOneWidget,
        );

        await tester.ensureVisible(cardDeleteButton);
        await tester.pumpAndSettle();
        await tester.tap(cardDeleteButton);
        await tester.pumpAndSettle();

        await tester.tap(
          find.descendant(
            of: find.byType(DeleteConfirmDialog),
            matching: find.text('Hapus'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Belum ada data'), findsOneWidget);
        expect(find.text('0 catatan'), findsOneWidget);
      },
    );

    testWidgets(
      'persists records across simulated restart and opens BMI guide bottom sheet without overflow',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: HistoryListScreen()),
        );
        await tester.pumpAndSettle();

        // Tambah 1 data lalu cek persistence melalui storage & re-pump screen
        await tester.tap(find.text('Hitung BMI'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).at(0), 'Sinta');
        await tester.enterText(find.byType(TextFormField).at(1), '54');
        await tester.enterText(find.byType(TextFormField).at(2), '163');
        await tester.ensureVisible(find.text('Simpan Hasil BMI'));
        await tester.tap(find.text('Simpan Hasil BMI'));
        await tester.pumpAndSettle();

        final saved = await const BmiStorageService().loadRecords();
        expect(saved.length, 1);
        expect(saved.first.name, 'Sinta');

        // Simulasi buka ulang aplikasi tanpa mereset SharedPreferences mock
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.pumpWidget(
          const MaterialApp(home: HistoryListScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sinta'), findsOneWidget);

        // 7. Cek Bottom Sheet Panduan Kategori BMI tanpa overflow
        await tester.tap(find.text('Info Kategori'));
        await tester.pumpAndSettle();

        expect(find.text('Panduan Kategori BMI'), findsOneWidget);
        expect(find.text('Obesitas'), findsWidgets);
      },
    );

    testWidgets(
      'supports search, sort, swipe-to-delete with undo, and PDF generation',
      (tester) async {
        final records = [
          BmiRecord(
            id: 'r1',
            name: 'Andi',
            weightKg: 70,
            heightCm: 172,
            date: DateTime(2026, 12, 20),
            bmi: 23.7,
            category: 'Normal',
          ),
          BmiRecord(
            id: 'r2',
            name: 'Budi',
            weightKg: 95,
            heightCm: 172,
            date: DateTime(2026, 12, 21),
            bmi: 32.1,
            category: 'Obesitas',
          ),
        ];

        final pdfBytes = await BmiExportService.buildHistoryPdfBytes(records);
        expect(pdfBytes.length, greaterThan(100));
        expect(utf8.decode(pdfBytes.take(5).toList()), '%PDF-');

        await tester.pumpWidget(
          const MaterialApp(home: HistoryListScreen()),
        );
        await tester.pumpAndSettle();

        // Ekspor PDF saat kosong memunculkan SnackBar informatif
        await tester.tap(find.byTooltip('Ekspor Laporan PDF'));
        await tester.pump();
        expect(find.text('Belum ada data untuk diekspor'), findsOneWidget);

        // Simpan 2 catatan lalu muat ulang layar
        await const BmiStorageService().saveRecords(records);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.pumpWidget(
          const MaterialApp(home: HistoryListScreen()),
        );
        await tester.pumpAndSettle();

        // Search nama
        await tester.enterText(find.byType(TextField), 'budi');
        await tester.pumpAndSettle();
        expect(find.text('1 dari 2 catatan'), findsOneWidget);

        await tester.tap(find.byTooltip('Hapus pencarian'));
        await tester.pumpAndSettle();
        expect(find.text('2 catatan'), findsOneWidget);

        // Sort BMI Tertinggi -> Budi (32.1) muncul sebelum Andi (23.7)
        await tester.tap(find.byIcon(Icons.swap_vert_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('BMI Tertinggi'));
        await tester.pumpAndSettle();

        final budiTop = tester.getTopLeft(find.text('Budi').last).dy;
        final andiTop = tester.getTopLeft(find.text('Andi').last).dy;
        expect(budiTop, lessThan(andiTop));

        // Swipe-to-delete pada item pertama (Budi) + Undo
        final firstDismissible = find.byType(Dismissible).first;
        await tester.ensureVisible(firstDismissible);
        await tester.pumpAndSettle();
        await tester.drag(firstDismissible, const Offset(-500, 0));
        await tester.pumpAndSettle();

        expect(find.text('Data "Budi" dihapus'), findsOneWidget);
        expect(find.text('Urungkan'), findsOneWidget);

        await tester.tap(find.text('Urungkan'));
        await tester.pumpAndSettle();

        final restored = await const BmiStorageService().loadRecords();
        expect(restored.length, 2);
      },
    );
  });
}
