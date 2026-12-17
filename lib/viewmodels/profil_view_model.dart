import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/profil_mahasiswa.dart';

/// Menyimpan identitas dan prestasi mahasiswa secara lokal.
class ProfilViewModel extends ChangeNotifier {
  static const kunciProfil = 'profil_mahasiswa_v1';
  static const kunciPrestasi = 'prestasi_mahasiswa_v1';

  ProfilMahasiswa _profil = const ProfilMahasiswa();
  List<PrestasiMahasiswa> _prestasi = [];
  bool _sedangMemuat = false;
  bool _sudahDimuat = false;
  String? _galat;
  bool _disposed = false;
  Future<void> _antrian = Future<void>.value();

  ProfilMahasiswa get profil => _profil;
  List<PrestasiMahasiswa> get prestasi => List.unmodifiable(_prestasi);
  bool get sedangMemuat => _sedangMemuat;
  bool get sudahDimuat => _sudahDimuat;
  String? get galat => _galat;

  void _beritahu() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _serialkan(Future<void> Function() operasi) {
    final selesai = Completer<void>();
    _antrian = _antrian.then((_) async {
      try {
        await operasi();
        selesai.complete();
      } catch (error, stack) {
        selesai.completeError(error, stack);
      }
    });
    return selesai.future;
  }

  Future<void> muat() => _serialkan(() async {
    _sedangMemuat = true;
    _galat = null;
    _beritahu();
    try {
      final prefs = await SharedPreferences.getInstance();
      final profilJson = prefs.getString(kunciProfil);
      final prestasiJson = prefs.getString(kunciPrestasi);
      if (profilJson != null) {
        try {
          _profil = ProfilMahasiswa.fromJson(
            Map<String, dynamic>.from(jsonDecode(profilJson) as Map),
          );
        } catch (_) {
          _galat = 'Data profil tidak dapat dibaca. Isi ulang profilmu.';
        }
      }
      if (prestasiJson != null) {
        try {
          _prestasi = (jsonDecode(prestasiJson) as List)
              .map(
                (item) => PrestasiMahasiswa.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList();
        } catch (_) {
          _galat =
              'Data prestasi tidak dapat dibaca. Tambahkan ulang prestasi.';
        }
      }
    } catch (_) {
      _galat = 'Data akademik lokal gagal dimuat. Coba muat ulang.';
    } finally {
      _sudahDimuat = true;
      _sedangMemuat = false;
      _beritahu();
    }
  });

  Future<void> simpanProfil(ProfilMahasiswa profil) => _serialkan(() async {
    final prefs = await SharedPreferences.getInstance();
    final berhasil = await prefs.setString(
      kunciProfil,
      jsonEncode(profil.toJson()),
    );
    if (!berhasil) throw StateError('Profil gagal disimpan.');
    _profil = profil;
    if (_galat?.startsWith('Data profil') ?? false) _galat = null;
    _beritahu();
  });

  Future<void> simpanPrestasi({
    int? id,
    required String judul,
    required String tingkat,
    required int tahun,
    required String keterangan,
  }) => _serialkan(() async {
    final daftar = List<PrestasiMahasiswa>.from(_prestasi);
    final idBaru =
        id ??
        daftar.fold<int>(0, (maks, item) => item.id > maks ? item.id : maks) +
            1;
    if (id != null && !daftar.any((item) => item.id == id)) {
      throw StateError('Prestasi tidak ditemukan.');
    }
    daftar.removeWhere((item) => item.id == idBaru);
    daftar.add(
      PrestasiMahasiswa(
        id: idBaru,
        judul: judul,
        tingkat: tingkat,
        tahun: tahun,
        keterangan: keterangan,
      ),
    );
    daftar.sort((a, b) {
      final urutanTahun = b.tahun.compareTo(a.tahun);
      return urutanTahun != 0 ? urutanTahun : b.id.compareTo(a.id);
    });
    await _tulisPrestasi(daftar);
  });

  Future<void> hapusPrestasi(int id) => _serialkan(() async {
    final daftar = List<PrestasiMahasiswa>.from(_prestasi);
    if (!daftar.any((item) => item.id == id)) {
      throw StateError('Prestasi tidak ditemukan.');
    }
    daftar.removeWhere((item) => item.id == id);
    await _tulisPrestasi(daftar);
  });

  Future<void> _tulisPrestasi(List<PrestasiMahasiswa> daftar) async {
    final prefs = await SharedPreferences.getInstance();
    final berhasil = await prefs.setString(
      kunciPrestasi,
      jsonEncode(daftar.map((item) => item.toJson()).toList()),
    );
    if (!berhasil) throw StateError('Prestasi gagal disimpan.');
    _prestasi = daftar;
    if (_galat?.startsWith('Data prestasi') ?? false) _galat = null;
    _beritahu();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
