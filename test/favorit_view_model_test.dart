import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studylogform/viewmodels/favorit_view_model.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('favorit bertahan setelah ViewModel dimuat ulang', () async {
    final pertama = FavoritViewModel();
    await pertama.muat();
    await pertama.ubah(7);
    expect(pertama.apakahFavorit(7), isTrue);

    final kedua = FavoritViewModel();
    await kedua.muat();
    expect(kedua.apakahFavorit(7), isTrue);
    await kedua.ubah(7);

    final ketiga = FavoritViewModel();
    await ketiga.muat();
    expect(ketiga.apakahFavorit(7), isFalse);
  });
}
