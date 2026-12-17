import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/jadwal.dart';
import '../theme/desain.dart';
import '../theme/warna_mata_kuliah.dart';
import '../viewmodels/catatan_view_model.dart';
import '../viewmodels/jadwal_view_model.dart';
import 'daftar_catatan_page.dart';

class MataKuliahPage extends StatelessWidget {
  const MataKuliahPage({super.key});

  @override
  Widget build(BuildContext context) {
    final jadwalVm = context.watch<JadwalViewModel>();
    final catatanVm = context.watch<CatatanViewModel>();
    final mataKuliah = {
      ...jadwalVm.semuaMataKuliah,
      ...catatanVm.semua.map((item) => item.mataKuliah),
    }.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: const Text('Mata Kuliah Saya')),
      body: mataKuliah.isEmpty
          ? const KeadaanKosong(
              ikon: Icons.menu_book_outlined,
              judul: 'Belum ada mata kuliah',
              deskripsi: 'Tambahkan kelas melalui menu Jadwal.',
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: PetunjukHalaman(
                    teks:
                        '${mataKuliah.length} mata kuliah dari jadwal dan catatan tersimpan.',
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: mataKuliah.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final nama = mataKuliah[index];
                      final jadwal = <(int, JadwalKuliah)>[
                        for (var hari = 1; hari <= 7; hari++)
                          for (final j in jadwalVm.jadwalUntukHari(hari))
                            if (j.nama == nama) (hari, j),
                      ];
                      final kode = jadwal.isEmpty ? null : jadwal.first.$2.kode;
                      final warna = warnaUntuk(nama);
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailMataKuliahPage(nama: nama),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              children: [
                                Container(width: 4, height: 48, color: warna),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        nama,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${kode ?? 'Kelas khusus / arsip'} • ${catatanVm.jumlahUntuk(nama)} catatan',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: Desain.teksRedup),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Desain.teksRedup,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class DetailMataKuliahPage extends StatelessWidget {
  final String nama;

  const DetailMataKuliahPage({super.key, required this.nama});

  @override
  Widget build(BuildContext context) {
    final jadwalVm = context.watch<JadwalViewModel>();
    final catatanVm = context.watch<CatatanViewModel>();
    final jadwal = <(int, JadwalKuliah)>[
      for (var hari = 1; hari <= 7; hari++)
        for (final j in jadwalVm.jadwalUntukHari(hari))
          if (j.nama == nama) (hari, j),
    ];
    final warna = warnaUntuk(nama);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Mata Kuliah')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: warna.withAlpha(24),
              borderRadius: BorderRadius.circular(Desain.radius),
            ),
            child: Row(
              children: [
                KotakIkon(
                  ikon: Icons.menu_book_outlined,
                  warna: warna,
                  ukuran: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${catatanVm.jumlahUntuk(nama)} catatan tersimpan',
                        style: const TextStyle(color: Desain.teksRedup),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const JudulBagian(judul: 'Jadwal mingguan'),
          if (jadwal.isEmpty)
            const KartuBerbayang(
              child: Text(
                'Tidak ada jadwal mingguan aktif. Periksa tab Jadwal untuk kelas khusus.',
              ),
            )
          else
            for (final item in jadwal) ...[
              KartuBerbayang(
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, color: warna),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            namaHari[item.$1 - 1],
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${item.$2.jamTeks} • ${item.$2.kode}',
                            style: const TextStyle(color: Desain.teksRedup),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => DaftarCatatanPage(mataKuliahAwal: nama),
              ),
            ),
            icon: const Icon(Icons.sticky_note_2_outlined),
            label: const Text('Lihat catatan mata kuliah'),
          ),
        ],
      ),
    );
  }
}
