import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penanda favorit disimpan terpisah agar tabel catatan lama tidak berubah.
class FavoritViewModel extends ChangeNotifier {
  static const kunciFavorit = 'catatan_favorit_v1';

  Set<int> _ids = {};
  Future<void> _antrian = Future<void>.value();
  bool _disposed = false;
  String? _galat;

  bool apakahFavorit(int id) => _ids.contains(id);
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
    try {
      final prefs = await SharedPreferences.getInstance();
      final tersimpan = prefs.getStringList(kunciFavorit) ?? const <String>[];
      _ids = tersimpan.map(int.parse).toSet();
      _galat = null;
    } catch (_) {
      _galat = 'Penanda favorit gagal dimuat.';
    }
    _beritahu();
  });

  Future<void> ubah(int id) => _serialkan(() async {
    try {
      final baru = Set<int>.from(_ids);
      if (!baru.add(id)) baru.remove(id);
      final prefs = await SharedPreferences.getInstance();
      final berhasil = await prefs.setStringList(
        kunciFavorit,
        baru.map((nilai) => nilai.toString()).toList()..sort(),
      );
      if (!berhasil) throw StateError('Favorit gagal disimpan.');
      _ids = baru;
      _galat = null;
      _beritahu();
    } catch (_) {
      _galat = 'Favorit gagal disimpan.';
      _beritahu();
      rethrow;
    }
  });

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
