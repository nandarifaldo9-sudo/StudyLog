import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/draft_keys.dart';
import '../data/jadwal.dart';
import '../theme/desain.dart';
import '../viewmodels/catatan_view_model.dart';
import 'daftar_catatan_page.dart';
import 'dashboard_page.dart';
import 'jadwal_page.dart';
import 'tambah_catatan_page.dart';
import '../viewmodels/jadwal_view_model.dart';

/// Kerangka utama: Hari Ini, Jadwal, dan Catatan.
/// Jam "sekarang" dan status draft disimpan di sini supaya semua tab sinkron.
class HomeShell extends StatefulWidget {
  final DateTime Function()? now;

  const HomeShell({super.key, this.now});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _tab = 0;
  late DateTime _sekarang;
  Timer? _jamTimer;
  Set<String> _adaDraft = {};
  (JadwalKuliah, DateTime)? _draftTerakhir;
  late final JadwalViewModel _jadwalViewModel;
  int _generasiMuatDraft = 0;

  DateTime _now() => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _jadwalViewModel = context.read<JadwalViewModel>();
    _jadwalViewModel.addListener(_jadwalBerubah);
    _sekarang = _now();
    _jamTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _perbaruiWaktu(),
    );
    _muatStatusDraft();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _jadwalViewModel.removeListener(_jadwalBerubah);
    _jamTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _perbaruiWaktu();
      _muatStatusDraft();
    }
  }

  void _perbaruiWaktu() {
    if (!mounted) return;
    setState(() => _sekarang = _now());
  }

  Future<void> _muatStatusDraft() async {
    final generasi = ++_generasiMuatDraft;
    try {
      final ada = await muatMataKuliahBerdraft(
        _jadwalViewModel.semuaMataKuliah,
      );
      final prefs = await SharedPreferences.getInstance();
      final daftarDraft =
          [
            for (final nama in ada)
              (
                nama,
                DateTime.tryParse(prefs.getString(kDraftWaktu(nama)) ?? ''),
                DateTime.tryParse(prefs.getString(kDraftTanggal(nama)) ?? ''),
              ),
          ]..sort((a, b) {
            final waktuA = a.$2;
            final waktuB = b.$2;
            if (waktuA == null) return waktuB == null ? 0 : 1;
            if (waktuB == null) return -1;
            return waktuB.compareTo(waktuA);
          });
      (JadwalKuliah, DateTime)? sesiDraft;
      for (final item in daftarDraft) {
        sesiDraft = _temukanSesiDraft(item.$1, tanggalAsal: item.$3);
        if (sesiDraft != null) break;
      }
      if (!mounted || generasi != _generasiMuatDraft) return;
      setState(() {
        _adaDraft = ada;
        _draftTerakhir = sesiDraft;
      });
    } catch (error) {
      if (!mounted || generasi != _generasiMuatDraft) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Status draft gagal dimuat: $error')),
        );
    }
  }

  (JadwalKuliah, DateTime)? _temukanSesiDraft(
    String nama, {
    DateTime? tanggalAsal,
  }) {
    if (tanggalAsal != null) {
      for (final jadwal in _jadwalViewModel.jadwalUntukTanggal(tanggalAsal)) {
        if (jadwal.nama == nama) return (jadwal, tanggalAsal);
      }
    }
    for (final jarak in [0, 1, 2, 3, 4, 5, 6, -1, -2, -3, -4, -5, -6]) {
      final tanggal = DateTime(
        _sekarang.year,
        _sekarang.month,
        _sekarang.day + jarak,
      );
      for (final jadwal in _jadwalViewModel.jadwalUntukTanggal(tanggal)) {
        if (jadwal.nama == nama) return (jadwal, tanggal);
      }
    }
    return null;
  }

  void _jadwalBerubah() {
    unawaited(_muatStatusDraft());
  }

  /// Dipakai Dashboard dan Jadwal: buka form catatan untuk satu mata kuliah.
  Future<void> _bukaForm(JadwalKuliah jadwal, DateTime waktuAwal) async {
    final catatanViewModel = context.read<CatatanViewModel>();
    if (catatanViewModel.sedangMemuat || catatanViewModel.galat != null) {
      return;
    }
    final tanggal = hariSama(waktuAwal, _sekarang);
    final waktuCatatan = tanggal
        ? _sekarang
        : DateTime(
            waktuAwal.year,
            waktuAwal.month,
            waktuAwal.day,
            jadwal.mulai ~/ 60,
            jadwal.mulai % 60,
          );
    final hasil = await Navigator.push<HasilSimpanCatatan>(
      context,
      MaterialPageRoute(
        builder: (_) => TambahCatatanPage(
          mataKuliah: jadwal.nama,
          waktuAwal: waktuCatatan,
          now: widget.now,
        ),
      ),
    );
    if (!mounted) return;
    if (hasil != null) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            hasil == HasilSimpanCatatan.berhasilDenganDraftTertinggal
                ? 'Catatan tersimpan, tetapi draft lama belum terhapus'
                : 'Catatan berhasil disimpan',
          ),
        ),
      );
    }
    await _muatStatusDraft();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          DashboardPage(
            sekarang: _sekarang,
            adaDraft: _adaDraft,
            draftTerakhir: _draftTerakhir,
            onTambahCatatan: _bukaForm,
            onPindahTab: (i) => setState(() => _tab = i),
          ),
          JadwalPage(
            sekarang: _sekarang,
            adaDraft: _adaDraft,
            onTambahCatatan: _bukaForm,
          ),
          DaftarCatatanPage(now: widget.now),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Desain.garis)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) {
                  setState(() => _tab = i);
                  _muatStatusDraft();
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    label: 'Hari Ini',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.calendar_month_outlined),
                    label: 'Jadwal',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.sticky_note_2_outlined),
                    label: 'Catatan',
                  ),
                ],
              ),
              Positioned(
                top: 0,
                left: constraints.maxWidth * (_tab + 0.5) / 3 - 24,
                child: const SizedBox(
                  width: 48,
                  height: 3,
                  child: ColoredBox(color: Desain.emas),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
