import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/draft_keys.dart';
import '../data/jadwal.dart';
import '../models/catatan.dart';
import '../theme/desain.dart';
import '../viewmodels/catatan_view_model.dart';
import '../viewmodels/jadwal_view_model.dart';
import '../widgets/pemilih_tanggal.dart';

enum HasilSimpanCatatan { berhasil, berhasilDenganDraftTertinggal }

class TambahCatatanPage extends StatefulWidget {
  final String? mataKuliah;
  final DateTime? waktuAwal;
  final String? jam;
  final DateTime Function()? now;
  final HasilCatatan? catatanAwal;

  const TambahCatatanPage({
    super.key,
    this.mataKuliah,
    this.waktuAwal,
    this.jam,
    this.now,
    this.catatanAwal,
  });

  @override
  State<TambahCatatanPage> createState() => _TambahCatatanPageState();
}

class _TambahCatatanPageState extends State<TambahCatatanPage>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _isiController;
  late DateTime _waktuCatatan;
  Timer? _draftTimer;
  String? _mataKuliah;
  bool _draftDipulihkan = false;
  bool _sedangMenyimpan = false;
  bool _mengaturDraft = false;
  int _generasiMuatDraft = 0;
  Future<void> _antrianDraft = Future<void>.value();
  String? _galat;
  DateTime? _draftTerakhirDisimpan;
  bool _draftSedangDisimpan = false;
  bool _draftGagal = false;
  bool _draftBerubah = false;
  bool _sedangKeluar = false;
  bool _bolehKeluar = false;

  bool get _mengubah => widget.catatanAwal != null;

  List<JadwalKuliah> get _jadwalTanggal =>
      context.read<JadwalViewModel>().jadwalUntukTanggal(_waktuCatatan);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _waktuCatatan = widget.waktuAwal ?? (widget.now ?? DateTime.now)();
    final jadwal = _jadwalTanggal;
    _mataKuliah = jadwal.any((j) => j.nama == widget.mataKuliah)
        ? widget.mataKuliah
        : jadwal.isEmpty
        ? null
        : jadwal.first.nama;
    _judulController = TextEditingController(
      text: widget.catatanAwal?.judul ?? '',
    );
    _isiController = TextEditingController(text: widget.catatanAwal?.isi ?? '');
    _judulController.addListener(_saatTeksBerubah);
    _isiController.addListener(_saatTeksBerubah);
    if (!_mengubah && _mataKuliah != null) {
      _muatDraft(_mataKuliah!);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _draftTimer?.cancel();
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _draftTimer?.cancel();
      if (!_mengubah && _mataKuliah != null) unawaited(_simpanDraft());
    }
  }

  void _saatTeksBerubah() {
    if (_mengaturDraft || !mounted) return;
    if (!_mengubah) _jadwalkanSimpanDraft();
    setState(() {
      _draftTerakhirDisimpan = null;
      _draftGagal = false;
      _draftDipulihkan = false;
      if (!_mengubah) _draftBerubah = true;
    });
  }

  bool get _adaPerubahanEdit =>
      _mengubah &&
      (_judulController.text != widget.catatanAwal!.judul ||
          _isiController.text != widget.catatanAwal!.isi);

  bool get _adaIsiDraft =>
      !_mengubah &&
      (_judulController.text.trim().isNotEmpty ||
          _isiController.text.trim().isNotEmpty);

  int get _jumlahKata {
    final isi = _isiController.text.trim();
    return isi.isEmpty ? 0 : isi.split(RegExp(r'\s+')).length;
  }

  Future<void> _muatDraft(String mataKuliah) async {
    final generasi = ++_generasiMuatDraft;
    try {
      await _antrianDraft;
      final prefs = await SharedPreferences.getInstance();
      final judul = prefs.getString(kDraftJudul(mataKuliah)) ?? '';
      final isi = prefs.getString(kDraftIsi(mataKuliah)) ?? '';
      final waktu = DateTime.tryParse(
        prefs.getString(kDraftWaktu(mataKuliah)) ?? '',
      );
      final tanggalDraft = DateTime.tryParse(
        prefs.getString(kDraftTanggal(mataKuliah)) ?? '',
      );
      if (!mounted || generasi != _generasiMuatDraft) return;
      if ((judul.isNotEmpty || isi.isNotEmpty) &&
          _judulController.text.isEmpty &&
          _isiController.text.isEmpty) {
        _mengaturDraft = true;
        _judulController.text = judul;
        _isiController.text = isi;
        _mengaturDraft = false;
        setState(() {
          _draftDipulihkan = true;
          _draftTerakhirDisimpan = waktu;
          _draftBerubah = false;
          if (tanggalDraft != null &&
              context
                  .read<JadwalViewModel>()
                  .jadwalUntukTanggal(tanggalDraft)
                  .any((jadwal) => jadwal.nama == mataKuliah)) {
            _waktuCatatan = tanggalDraft;
          }
        });
      }
    } catch (error) {
      if (!mounted || generasi != _generasiMuatDraft) return;
      setState(() => _galat = 'Gagal memuat draft: $error');
    }
  }

  void _jadwalkanSimpanDraft() {
    if (_mengubah ||
        _mengaturDraft ||
        _sedangMenyimpan ||
        _mataKuliah == null) {
      return;
    }
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 500), _simpanDraft);
  }

  Future<void> _simpanDraft() async {
    final mataKuliah = _mataKuliah;
    if (mataKuliah == null) return;
    await _simpanDraftKonten(
      mataKuliah,
      _judulController.text,
      _isiController.text,
    );
  }

  Future<void> _simpanDraftKonten(
    String mataKuliah,
    String judul,
    String isi, {
    DateTime? tanggal,
  }) {
    final tanggalCatatan = tanggal ?? _waktuCatatan;
    if (mounted && _mataKuliah == mataKuliah) {
      setState(() => _draftSedangDisimpan = true);
    }
    final operasi = _antrianDraft.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      final judulTersimpan = await prefs.setString(
        kDraftJudul(mataKuliah),
        judul,
      );
      final isiTersimpan = await prefs.setString(kDraftIsi(mataKuliah), isi);
      final waktu = (widget.now ?? DateTime.now)();
      final waktuTersimpan = await prefs.setString(
        kDraftWaktu(mataKuliah),
        waktu.toIso8601String(),
      );
      final tanggalTersimpan = await prefs.setString(
        kDraftTanggal(mataKuliah),
        tanggalCatatan.toIso8601String(),
      );
      if (!judulTersimpan ||
          !isiTersimpan ||
          !waktuTersimpan ||
          !tanggalTersimpan) {
        throw StateError('Draft gagal disimpan ke perangkat.');
      }
      if (mounted &&
          _mataKuliah == mataKuliah &&
          _judulController.text == judul &&
          _isiController.text == isi) {
        setState(() {
          _draftTerakhirDisimpan = waktu;
          _draftSedangDisimpan = false;
          _draftGagal = false;
          _draftBerubah = false;
          _galat = null;
        });
      }
    });
    _antrianDraft = operasi.catchError((Object error) {
      if (mounted) {
        setState(() {
          _draftSedangDisimpan = false;
          _draftGagal = true;
          _galat = 'Gagal menyimpan draft: $error';
        });
      }
    });
    return _antrianDraft;
  }

  Future<void> _hapusDraft() async {
    await _antrianDraft;
    final prefs = await SharedPreferences.getInstance();
    final judulDihapus = await prefs.remove(kDraftJudul(_mataKuliah!));
    final isiDihapus = await prefs.remove(kDraftIsi(_mataKuliah!));
    final waktuDihapus = await prefs.remove(kDraftWaktu(_mataKuliah!));
    final tanggalDihapus = await prefs.remove(kDraftTanggal(_mataKuliah!));
    if (!judulDihapus || !isiDihapus || !waktuDihapus || !tanggalDihapus) {
      throw StateError('Draft lama belum dapat dihapus dari perangkat.');
    }
  }

  void _gantiMataKuliah(String? mataKuliah, {DateTime? tanggalSebelumnya}) {
    if (mataKuliah == _mataKuliah) return;
    _draftTimer?.cancel();
    final sebelumnya = _mataKuliah;
    final judulSebelumnya = _judulController.text;
    final isiSebelumnya = _isiController.text;
    if (sebelumnya != null) {
      _simpanDraftKonten(
        sebelumnya,
        judulSebelumnya,
        isiSebelumnya,
        tanggal: tanggalSebelumnya,
      );
    }
    _generasiMuatDraft++;
    _mengaturDraft = true;
    setState(() {
      _mataKuliah = mataKuliah;
      _draftDipulihkan = false;
      _draftTerakhirDisimpan = null;
      _draftSedangDisimpan = false;
      _draftGagal = false;
      _draftBerubah = false;
      _judulController.clear();
      _isiController.clear();
    });
    _mengaturDraft = false;
    if (mataKuliah != null) _muatDraft(mataKuliah);
  }

  Future<void> _pilihTanggal() async {
    final tanggal = await pilihTanggalAkademik(
      context: context,
      tanggalAwal: _waktuCatatan,
      sekarang: (widget.now ?? DateTime.now)(),
    );
    if (tanggal == null || !mounted) return;

    final waktuBaru = DateTime(
      tanggal.year,
      tanggal.month,
      tanggal.day,
      _waktuCatatan.hour,
      _waktuCatatan.minute,
    );
    final jadwalBaru = context.read<JadwalViewModel>().jadwalUntukTanggal(
      waktuBaru,
    );
    final mataKuliahBaru = jadwalBaru.any((j) => j.nama == _mataKuliah)
        ? _mataKuliah
        : jadwalBaru.isEmpty
        ? null
        : jadwalBaru.first.nama;

    final waktuSebelumnya = _waktuCatatan;
    setState(() => _waktuCatatan = waktuBaru);
    _gantiMataKuliah(mataKuliahBaru, tanggalSebelumnya: waktuSebelumnya);
  }

  Future<void> _pilihWaktu() async {
    final waktu = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_waktuCatatan),
      helpText: 'Pilih waktu kuliah',
    );
    if (waktu == null || !mounted) return;
    setState(() {
      _waktuCatatan = DateTime(
        _waktuCatatan.year,
        _waktuCatatan.month,
        _waktuCatatan.day,
        waktu.hour,
        waktu.minute,
      );
    });
  }

  String? _validasiWajib(String? nilai, String pesan) {
    if (nilai == null || nilai.trim().isEmpty) return pesan;
    return null;
  }

  Future<void> _cobaKeluar() async {
    if (_sedangKeluar || _sedangMenyimpan) return;
    _sedangKeluar = true;
    try {
      if (_adaPerubahanEdit) {
        final keluar = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Buang perubahan?'),
            content: const Text('Perubahan catatan belum disimpan.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Lanjut menulis'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Buang perubahan'),
              ),
            ],
          ),
        );
        if (keluar != true || !mounted) return;
      } else if (!_mengubah && _draftBerubah) {
        _draftTimer?.cancel();
        await _simpanDraft();
        if (!mounted) return;
        if (_draftGagal) {
          final keluar = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Draft belum tersimpan'),
              content: const Text(
                'Perubahan terbaru belum aman tersimpan. Keluar tanpa menyimpannya?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Tetap menulis'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Keluar'),
                ),
              ],
            ),
          );
          if (keluar != true || !mounted) return;
        }
      }
      if (!mounted) return;
      setState(() => _bolehKeluar = true);
      Navigator.pop(context);
    } finally {
      _sedangKeluar = false;
    }
  }

  Future<void> _simpan() async {
    if (_sedangMenyimpan || !_formKey.currentState!.validate()) return;
    final store = context.read<CatatanViewModel>();
    if (store.sedangMemuat || store.galat != null) return;

    setState(() {
      _sedangMenyimpan = true;
      _galat = null;
    });
    try {
      final judul = _judulController.text.trim();
      final isi = _isiController.text.trim();
      var draftTertinggal = false;
      if (_mengubah) {
        await store.ubah(widget.catatanAwal!.id, judul: judul, isi: isi);
      } else {
        await store.tambah(
          mataKuliah: _mataKuliah!,
          judul: judul,
          isi: isi,
          waktu: _waktuCatatan,
        );
        _draftTimer?.cancel();
        try {
          await _hapusDraft();
        } catch (_) {
          draftTertinggal = true;
        }
      }
      if (!mounted) return;
      Navigator.pop(
        context,
        draftTertinggal
            ? HasilSimpanCatatan.berhasilDenganDraftTertinggal
            : HasilSimpanCatatan.berhasil,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sedangMenyimpan = false;
        _galat = 'Gagal menyimpan catatan: $e';
      });
    }
  }

  Widget _pilihTanggalDanWaktu() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('pilihTanggal'),
            onPressed: _sedangMenyimpan ? null : _pilihTanggal,
            icon: const Icon(Icons.calendar_today),
            label: Text(
              formatTanggalPendek(_waktuCatatan),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          key: const Key('pilihWaktu'),
          onPressed: _sedangMenyimpan ? null : _pilihWaktu,
          icon: const Icon(Icons.access_time),
          label: Text(formatJam(_waktuCatatan)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final catatanViewModel = context.watch<CatatanViewModel>();
    final jadwalViewModel = context.watch<JadwalViewModel>();
    final jadwalTanggal = jadwalViewModel.jadwalUntukTanggal(_waktuCatatan);
    final jadwalTerpilih = jadwalTanggal.where((j) => j.nama == _mataKuliah);
    final infoLibur = namaHariLibur(_waktuCatatan);
    final infoCuti = namaCutiBersama(_waktuCatatan);
    final infoTanggalMerah = namaTanggalMerah(_waktuCatatan);

    return PopScope(
      canPop:
          !_sedangMenyimpan &&
          (_bolehKeluar || (!_adaPerubahanEdit && !_draftBerubah)),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_cobaKeluar());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_mengubah ? 'Ubah Catatan' : 'Tambah Catatan'),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_mengubah)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.menu_book_outlined),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  widget.catatanAwal!.mataKuliah,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        _pilihTanggalDanWaktu(),
                        if (infoLibur != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Chip(
                              avatar: Icon(
                                Icons.event_busy,
                                size: 18,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              label: Text('Hari libur akademik: $infoLibur'),
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .errorContainer,
                              side: BorderSide.none,
                            ),
                          ),
                        ],
                        if (infoCuti != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Chip(
                              avatar: const Icon(
                                Icons.event_available,
                                size: 18,
                              ),
                              label: Text('Cuti bersama: $infoCuti'),
                            ),
                          ),
                        ],
                        if (infoTanggalMerah != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Chip(
                              avatar: const Icon(Icons.event, size: 18),
                              label: Text('Tanggal merah: $infoTanggalMerah'),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          key: ValueKey(_mataKuliah),
                          initialValue: _mataKuliah,
                          decoration: const InputDecoration(
                            labelText: 'Mata kuliah',
                          ),
                          items: [
                            for (final jadwal in jadwalTanggal)
                              DropdownMenuItem(
                                value: jadwal.nama,
                                child: Text(jadwal.nama),
                              ),
                          ],
                          onChanged:
                              _sedangMenyimpan || jadwalViewModel.sedangMemuat
                              ? null
                              : _gantiMataKuliah,
                          validator: (nilai) => nilai == null
                              ? 'Tidak ada jadwal pada tanggal ini'
                              : null,
                        ),
                        if (jadwalTanggal.isEmpty) ...[
                          const SizedBox(height: 8),
                          const Text('Belum ada mata kuliah pada tanggal ini.'),
                        ],
                        if (jadwalTerpilih.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text('Jadwal: ${jadwalTerpilih.first.jamTeks}'),
                        ],
                      ],
                      if (widget.jam != null && _mengubah) ...[
                        const SizedBox(height: 4),
                        Text(widget.jam!),
                      ],
                      if (!_mengubah && _adaIsiDraft) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              _draftGagal
                                  ? Icons.error_outline
                                  : _draftTerakhirDisimpan != null
                                  ? Icons.cloud_done_outlined
                                  : Icons.sync,
                              size: 16,
                              color: _draftGagal
                                  ? Theme.of(context).colorScheme.error
                                  : Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _draftGagal
                                    ? 'Draft belum tersimpan'
                                    : _draftDipulihkan
                                    ? 'Draft dipulihkan • ${_draftTerakhirDisimpan == null ? 'waktu tidak tersedia' : formatJam(_draftTerakhirDisimpan!)}'
                                    : _draftTerakhirDisimpan != null
                                    ? 'Draft tersimpan • ${formatJam(_draftTerakhirDisimpan!)}'
                                    : _draftSedangDisimpan
                                    ? 'Menyimpan draft...'
                                    : 'Menunggu simpan otomatis...',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_galat != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _galat!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      if (catatanViewModel.galat != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          catatanViewModel.galat!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        TextButton(
                          onPressed: catatanViewModel.sedangMemuat
                              ? null
                              : catatanViewModel.muat,
                          child: const Text('Coba muat ulang'),
                        ),
                      ],
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _judulController,
                        enabled: !_sedangMenyimpan,
                        style: Theme.of(context).textTheme.titleLarge,
                        decoration: const InputDecoration(
                          labelText: 'Judul catatan',
                          hintText: 'Tulis judul yang mudah ditemukan',
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                          border: UnderlineInputBorder(),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Desain.garis),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: Desain.utama,
                              width: 1.5,
                            ),
                          ),
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (nilai) =>
                            _validasiWajib(nilai, 'Judul catatan wajib diisi'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _isiController,
                        enabled: !_sedangMenyimpan,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(fontFamily: Desain.sans, height: 1.55),
                        decoration: const InputDecoration(
                          labelText: 'Isi catatan',
                          alignLabelWithHint: true,
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                          border: UnderlineInputBorder(),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Desain.garis),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: Desain.utama,
                              width: 1.5,
                            ),
                          ),
                        ),
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        minLines: 7,
                        maxLines: 12,
                        validator: (nilai) =>
                            _validasiWajib(nilai, 'Isi catatan wajib diisi'),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '$_jumlahKata kata',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed:
                        _sedangMenyimpan ||
                            jadwalViewModel.sedangMemuat ||
                            catatanViewModel.sedangMemuat ||
                            catatanViewModel.galat != null
                        ? null
                        : _simpan,
                    child: Text(
                      _sedangMenyimpan
                          ? 'Menyimpan...'
                          : _mengubah
                          ? 'Simpan perubahan'
                          : 'Simpan',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
