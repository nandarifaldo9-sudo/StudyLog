import 'package:flutter/foundation.dart';

import '../data/catatan_repository.dart';
import '../models/catatan.dart';

/// Urutan daftar catatan di layar Daftar.
enum UrutanCatatan { terbaru, terlama }

/// Sumber data tunggal untuk semua layar.
///
/// M2: data hanya di memori. M3: setiap perubahan ditulis dulu ke
/// [CatatanRepository] (SQLite), baru daftar di memori diperbarui dan
/// notifyListeners() dipanggil agar Consumer/watch membangun ulang UI.
class CatatanViewModel extends ChangeNotifier {
  CatatanViewModel(this._repository);

  final CatatanRepository _repository;
  final List<HasilCatatan> _data = [];

  bool _sedangMemuat = false;
  String? _galat;
  bool _disposed = false;

  /// Semua catatan, terbaru di atas.
  List<HasilCatatan> get semua => List.unmodifiable(_data);

  int get jumlah => _data.length;

  bool get sedangMemuat => _sedangMemuat;

  /// Pesan galat terakhir saat memuat dari database (null jika baik-baik saja).
  String? get galat => _galat;

  int jumlahUntuk(String mataKuliah) =>
      _data.where((c) => c.mataKuliah == mataKuliah).length;

  /// Jumlah catatan sejak Senin 00:00 pada minggu [sekarang].
  int jumlahMingguIni(DateTime sekarang) {
    final senin = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day - (sekarang.weekday - 1),
    );
    return _data
        .where((c) => !c.waktu.isBefore(senin) && !c.waktu.isAfter(sekarang))
        .length;
  }

  /// Apakah mata kuliah ini sudah punya catatan pada hari [sekarang].
  bool adaCatatanHariIni(String mataKuliah, DateTime sekarang) => _data.any(
    (c) =>
        c.mataKuliah == mataKuliah &&
        c.waktu.year == sekarang.year &&
        c.waktu.month == sekarang.month &&
        c.waktu.day == sekarang.day,
  );

  /// [n] catatan terbaru.
  List<HasilCatatan> terbaru([int n = 3]) =>
      n <= 0 ? const [] : _data.take(n).toList();

  HasilCatatan? cari(int id) {
    for (final c in _data) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Pencarian + filter mata kuliah + urutan. Data di memori selalu
  /// terbaru di atas, jadi "terlama" cukup dengan membalik hasilnya.
  List<HasilCatatan> telusuri(
    String kataKunci, {
    UrutanCatatan urutan = UrutanCatatan.terbaru,
    String? mataKuliah,
  }) {
    final kunci = kataKunci.trim().toLowerCase();
    final hasil = _data.where((c) {
      if (mataKuliah != null && c.mataKuliah != mataKuliah) return false;
      if (kunci.isEmpty) return true;
      return c.judul.toLowerCase().contains(kunci) ||
          c.mataKuliah.toLowerCase().contains(kunci) ||
          c.isi.toLowerCase().contains(kunci);
    }).toList();
    return urutan == UrutanCatatan.terbaru ? hasil : hasil.reversed.toList();
  }

  /// Memuat seluruh catatan dari database. Dipanggil sekali saat app dibuka.
  Future<void> muat() async {
    _sedangMemuat = true;
    _galat = null;
    _beritahu();
    try {
      final hasil = await _repository.semua();
      _data
        ..clear()
        ..addAll(hasil);
      _urutkanTerbaru();
    } catch (e) {
      _galat = 'Gagal memuat catatan: $e';
    } finally {
      _sedangMemuat = false;
      _beritahu();
    }
  }

  Future<void> tambah({
    required String mataKuliah,
    required String judul,
    required String isi,
    required DateTime waktu,
  }) async {
    final baru = await _repository.tambah(
      mataKuliah: mataKuliah,
      judul: judul,
      isi: isi,
      waktu: waktu,
    );
    _data.add(baru);
    _urutkanTerbaru();
    _beritahu();
  }

  Future<void> ubah(
    int id, {
    required String judul,
    required String isi,
  }) async {
    if (cari(id) == null) return;
    await _repository.ubah(id, judul: judul, isi: isi);
    final i = _data.indexWhere((c) => c.id == id);
    if (i == -1) return;
    _data[i] = _data[i].copyWith(judul: judul, isi: isi);
    _beritahu();
  }

  Future<void> hapus(int id) async {
    await _repository.hapus(id);
    _data.removeWhere((c) => c.id == id);
    _beritahu();
  }

  void _beritahu() {
    if (!_disposed) notifyListeners();
  }

  void _urutkanTerbaru() {
    _data.sort((a, b) {
      final waktu = b.waktu.compareTo(a.waktu);
      return waktu != 0 ? waktu : b.id.compareTo(a.id);
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
