import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studylogform/models/profil_mahasiswa.dart';
import 'package:studylogform/viewmodels/profil_view_model.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'profil dan prestasi tersimpan setelah ViewModel dibuat ulang',
    () async {
      final pertama = ProfilViewModel();
      await pertama.muat();
      await pertama.simpanProfil(
        const ProfilMahasiswa(
          nama: 'Alya Putri',
          nim: '2411001',
          programStudi: 'Informatika',
          kampus: 'Universitas Mulia',
          email: 'alya@example.com',
          fotoPath: '/data/foto_profil/profil.jpg',
        ),
      );
      await pertama.simpanPrestasi(
        judul: 'Juara lomba karya ilmiah',
        tingkat: 'Kampus',
        tahun: 2026,
        keterangan: 'Kategori teknologi',
      );

      final kedua = ProfilViewModel();
      await kedua.muat();
      expect(kedua.profil.nama, 'Alya Putri');
      expect(kedua.profil.nim, '2411001');
      expect(kedua.profil.fotoPath, '/data/foto_profil/profil.jpg');
      expect(kedua.prestasi.single.judul, 'Juara lomba karya ilmiah');

      await kedua.simpanPrestasi(
        id: kedua.prestasi.single.id,
        judul: 'Finalis karya ilmiah',
        tingkat: 'Nasional',
        tahun: 2026,
        keterangan: '',
      );
      expect(kedua.prestasi, hasLength(1));
      expect(kedua.prestasi.single.judul, 'Finalis karya ilmiah');

      await kedua.hapusPrestasi(kedua.prestasi.single.id);
      final ketiga = ProfilViewModel();
      await ketiga.muat();
      expect(ketiga.prestasi, isEmpty);
    },
  );

  test('prestasi tetap terbaca saat data profil rusak', () async {
    SharedPreferences.setMockInitialValues({
      ProfilViewModel.kunciProfil: '{rusak',
      ProfilViewModel.kunciPrestasi: '[{"id":1,"judul":"Juara","tingkat":"Kampus","tahun":2026,"keterangan":""}]',
    });
    final vm = ProfilViewModel();
    await vm.muat();
    expect(vm.sudahDimuat, isTrue);
    expect(vm.galat, isNotNull);
    expect(vm.prestasi.single.judul, 'Juara');
  });
}
