import 'package:flutter_test/flutter_test.dart';
import 'package:iuran_sampah/core/store.dart';
import 'package:iuran_sampah/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('rupiah memformat nominal', () {
    expect(rupiah(15000), 'Rp 15.000');
  });

  testWidgets('layar login warga tampil', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const IuranSampahApp());
    await tester.pumpAndSettle();
    expect(find.text('Login Warga'), findsOneWidget);
    expect(find.text('Iuran Sampah Desa'), findsOneWidget);
  });
}
