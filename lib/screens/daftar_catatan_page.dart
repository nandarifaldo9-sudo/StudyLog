import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/catatan.dart';
import '../theme/desain.dart';
import '../viewmodels/catatan_view_model.dart';
import '../viewmodels/favorit_view_model.dart';
import '../widgets/catatan_card.dart';
import 'detail_catatan_page.dart';
import 'tambah_dari_daftar.dart';

/// Layar Daftar: catatan dengan pencarian, pengurutan, dan filter mata kuliah.
class DaftarCatatanPage extends StatefulWidget {
  /// [now] dipakai pengujian agar hari/jam bisa diatur.
  final DateTime Function()? now;
  final String? mataKuliahAwal;

  const DaftarCatatanPage({super.key, this.now, this.mataKuliahAwal});

  @override
  State<DaftarCatatanPage> createState() => _DaftarCatatanPageState();
}

class _DaftarCatatanPageState extends State<DaftarCatatanPage> {
  final _kolomCari = TextEditingController();
  String _kataKunci = '';
  UrutanCatatan _urutan = UrutanCatatan.terbaru;
  bool _hanyaFavorit = false;
  bool _kelompokkan = false;

  /// null = semua mata kuliah.
  String? _mataKuliah;

  @override
  void initState() {
    super.initState();
    _mataKuliah = widget.mataKuliahAwal;
  }

  @override
  void dispose() {
    _kolomCari.dispose();
    super.dispose();
  }

  void _hapusKataKunci() {
    _kolomCari.clear();
    setState(() => _kataKunci = '');
  }

  Widget _kolomPencarian() {
    return TextField(
      key: const Key('kolomCari'),
      controller: _kolomCari,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari judul, isi, atau mata kuliah',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _kataKunci.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.clear),
                onPressed: _hapusKataKunci,
              ),
      ),
      onChanged: (nilai) => setState(() => _kataKunci = nilai),
    );
  }

  Widget _pesan(String teks) =>
      KeadaanKosong(ikon: Icons.sticky_note_2_outlined, judul: teks);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatatanViewModel>();
    final favoritVm = context.watch<FavoritViewModel>();
    final mataKuliah = {
      ...vm.semua.map((catatan) => catatan.mataKuliah),
      ?_mataKuliah,
    }.toList()..sort();
    final semuaHasil = vm.telusuri(
      _kataKunci,
      urutan: _urutan,
      mataKuliah: _mataKuliah,
    );
    final hasil = _hanyaFavorit
        ? semuaHasil.where((item) => favoritVm.apakahFavorit(item.id)).toList()
        : semuaHasil;
    final mencari = _kataKunci.trim().isNotEmpty;
    final adaFilter = mencari || _mataKuliah != null || _hanyaFavorit;
    final daftarTampil = <Object>[];
    if (_kelompokkan) {
      final kelompok = <String, List<HasilCatatan>>{};
      for (final catatan in hasil) {
        kelompok.putIfAbsent(catatan.mataKuliah, () => []).add(catatan);
      }
      for (final nama in kelompok.keys.toList()..sort()) {
        daftarTampil.add(nama);
        daftarTampil.addAll(kelompok[nama]!);
      }
    } else {
      daftarTampil.addAll(hasil);
    }

    final Widget isi;
    if (vm.sedangMemuat) {
      isi = const Center(child: CircularProgressIndicator());
    } else if (vm.galat != null) {
      isi = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(vm.galat!, textAlign: TextAlign.center),
              TextButton(onPressed: vm.muat, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    } else if (vm.jumlah == 0) {
      isi = KeadaanKosong(
        ikon: Icons.sticky_note_2_outlined,
        judul: _mataKuliah == null
            ? 'Belum ada catatan'
            : 'Belum ada catatan untuk $_mataKuliah',
        deskripsi: _mataKuliah == null
            ? 'Mulai dari jadwal kuliah atau tombol Tambah.'
            : 'Pilih mata kuliah lain atau mulai dari menu Jadwal.',
      );
    } else if (hasil.isEmpty) {
      isi = _pesan(
        _hanyaFavorit
            ? 'Belum ada catatan favorit yang cocok.'
            : mencari
            ? 'Tidak ada catatan yang cocok dengan "${_kataKunci.trim()}".'
            : 'Belum ada catatan untuk $_mataKuliah.',
      );
    } else {
      isi = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: daftarTampil.length,
        itemBuilder: (context, i) {
          final item = daftarTampil[i];
          if (item is String) {
            return Padding(
              key: ValueKey('grup_$item'),
              padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
              child: Text(
                item,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            );
          }
          final catatan = item as HasilCatatan;
          return CatatanCard(
            data: catatan,
            favorit: favoritVm.apakahFavorit(catatan.id),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailCatatanPage(catatan: catatan),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Catatan'),
        actions: [
          IconButton(
            key: const Key('kelompokkanCatatan'),
            tooltip: _kelompokkan
                ? 'Tampilkan urutan tanggal'
                : 'Kelompokkan per mata kuliah',
            onPressed: () => setState(() => _kelompokkan = !_kelompokkan),
            icon: Icon(
              _kelompokkan ? Icons.view_agenda : Icons.view_agenda_outlined,
            ),
          ),
          IconButton(
            key: const Key('filterFavorit'),
            tooltip: _hanyaFavorit
                ? 'Tampilkan semua catatan'
                : 'Tampilkan favorit',
            onPressed: () => setState(() => _hanyaFavorit = !_hanyaFavorit),
            icon: Icon(_hanyaFavorit ? Icons.star_rounded : Icons.star_outline),
          ),
          PopupMenuButton<UrutanCatatan>(
            key: const Key('menuUrutan'),
            tooltip: 'Urutkan',
            icon: const Icon(Icons.sort),
            initialValue: _urutan,
            onSelected: (nilai) => setState(() => _urutan = nilai),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: UrutanCatatan.terbaru,
                child: Text('Terbaru dulu'),
              ),
              PopupMenuItem(
                value: UrutanCatatan.terlama,
                child: Text('Terlama dulu'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (vm.jumlah > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: _kolomPencarian(),
            ),
          if (vm.jumlah > 0 || _mataKuliah != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: DropdownButtonFormField<String>(
                key: ValueKey('filterMataKuliah_$_mataKuliah'),
                initialValue: _mataKuliah ?? '',
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Mata kuliah',
                  prefixIcon: Icon(Icons.filter_list),
                ),
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('Semua mata kuliah'),
                  ),
                  for (final nama in mataKuliah)
                    DropdownMenuItem(
                      value: nama,
                      child: Text(
                        nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (nilai) => setState(
                  () => _mataKuliah = nilai == null || nilai.isEmpty
                      ? null
                      : nilai,
                ),
              ),
            ),
          if (hasil.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  adaFilter
                      ? '${hasil.length} catatan ditemukan'
                      : '${hasil.length} catatan${_kelompokkan ? ' • per mata kuliah' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          Expanded(child: isi),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: vm.sedangMemuat || vm.galat != null
            ? null
            : () => bukaFormDariDaftar(
                context,
                now: widget.now,
                pesanSukses: 'Catatan berhasil disimpan',
              ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}
