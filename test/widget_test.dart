import 'package:brew_craft/app.dart';
import 'package:brew_craft/features/brew_guide/presentation/screens/brew_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('BrewCraftApp Widget Testleri', () {
    testWidgets(
      '3 sekme render edilir, sekmeler arası geçiş yapılır, demleme oturumu açılır ve tohum kayıtları görünür',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(BrewCraftApp(sharedPreferences: prefs));
        await tester.pumpAndSettle();

        // Alt gezinme çubuğundaki 3 sekme doğrulanır.
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.text('Rehber'), findsOneWidget);
        expect(find.text('Günlük'), findsOneWidget);
        expect(find.text('Analiz'), findsOneWidget);

        // Varsayılan sekme: Demleme Rehberi
        expect(find.text('Demleme Rehberi'), findsOneWidget);
        expect(find.text('Hario V60'), findsWidgets);

        // "Demlemeyi Başlat" butonuna kaydırıp dokunarak BrewSessionScreen'e geç.
        final startBrewButton = find.text('Demlemeyi Başlat');
        await tester.ensureVisible(startBrewButton);
        await tester.pumpAndSettle();
        await tester.tap(startBrewButton);
        await tester.pumpAndSettle();

        expect(find.byType(BrewSessionScreen), findsOneWidget);
        expect(find.text('ADIM 1/4'), findsOneWidget);

        // Geri butonuyla ana kabuğa dön.
        await tester.tap(find.byTooltip('Geri'));
        await tester.pumpAndSettle();
        expect(find.byType(BrewSessionScreen), findsNothing);
        expect(find.text('Demleme Rehberi'), findsOneWidget);

        // "Günlük" sekmesine geç ve tohum kayıtların göründüğünü doğrula.
        await tester.tap(find.text('Günlük'));
        await tester.pumpAndSettle();

        expect(find.text('Tadım Günlüğü'), findsOneWidget);
        expect(find.text('4 kayıt'), findsOneWidget);
        expect(find.text('Etiyopya Yirgacheffe Kochere'), findsOneWidget);
        expect(find.text('Kolombiya Huila Pink Bourbon'), findsOneWidget);

        // "Analiz" sekmesine geç ve istatistik başlıklarını doğrula.
        await tester.tap(find.text('Analiz'));
        await tester.pumpAndSettle();

        expect(find.text('İstatistikler'), findsOneWidget);
        expect(find.text('TOPLAM DEMLEME'), findsOneWidget);
        expect(find.text('ORTALAMA PUAN'), findsOneWidget);
      },
    );
  });
}
