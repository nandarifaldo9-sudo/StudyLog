import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/profil_mahasiswa.dart';
import '../theme/desain.dart';
import '../viewmodels/profil_view_model.dart';

class PrestasiPage extends StatelessWidget {
  const PrestasiPage({super.key});

  Future<void> _hapus(BuildContext context, PrestasiMahasiswa prestasi) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus prestasi?'),
        content: Text('"${prestasi.judul}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju != true || !context.mounted) return;
    try {
      await context.read<ProfilViewModel>().hapusPrestasi(prestasi.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Prestasi dihapus')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftar = context.watch<ProfilViewModel>().prestasi;
    return Scaffold(
      appBar: AppBar(title: const Text('Prestasi Saya')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => const UbahPrestasiPage()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah prestasi'),
      ),
      body: daftar.isEmpty
          ? const KeadaanKosong(
              ikon: Icons.emoji_events_outlined,
              judul: 'Belum ada prestasi',
              deskripsi:
                  'Catat lomba, sertifikasi, atau pencapaian akademikmu.',
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: PetunjukHalaman(
                    teks:
                        '${daftar.length} pencapaian tersimpan di perangkat ini.',
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: daftar.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final prestasi = daftar[index];
                      return KartuBerbayang(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const KotakIkon(
                              ikon: Icons.emoji_events_outlined,
                              warna: Color(0xFFAA6B12),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    prestasi.judul,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${prestasi.tingkat} • ${prestasi.tahun}',
                                    style: const TextStyle(
                                      color: Desain.teksRedup,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (prestasi.keterangan.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(prestasi.keterangan),
                                  ],
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 4,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => Navigator.push<void>(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => UbahPrestasiPage(
                                              awal: prestasi,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                        label: const Text('Ubah'),
                                      ),
                                      TextButton.icon(
                                        style: TextButton.styleFrom(
                                          foregroundColor: Theme.of(context)
                                              .colorScheme
                                              .error,
                                        ),
                                        onPressed: () =>
                                            _hapus(context, prestasi),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                        ),
                                        label: const Text('Hapus'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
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

class UbahPrestasiPage extends StatefulWidget {
  final PrestasiMahasiswa? awal;

  const UbahPrestasiPage({super.key, this.awal});

  @override
  State<UbahPrestasiPage> createState() => _UbahPrestasiPageState();
}

class _UbahPrestasiPageState extends State<UbahPrestasiPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _tingkat;
  late final TextEditingController _tahun;
  late final TextEditingController _keterangan;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _judul = TextEditingController(text: widget.awal?.judul ?? '');
    _tingkat = TextEditingController(text: widget.awal?.tingkat ?? '');
    _tahun = TextEditingController(
      text: '${widget.awal?.tahun ?? DateTime.now().year}',
    );
    _keterangan = TextEditingController(text: widget.awal?.keterangan ?? '');
  }

  @override
  void dispose() {
    _judul.dispose();
    _tingkat.dispose();
    _tahun.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate() || _menyimpan) return;
    setState(() => _menyimpan = true);
    try {
      await context.read<ProfilViewModel>().simpanPrestasi(
        id: widget.awal?.id,
        judul: _judul.text.trim(),
        tingkat: _tingkat.text.trim(),
        tahun: int.parse(_tahun.text.trim()),
        keterangan: _keterangan.text.trim(),
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Prestasi berhasil disimpan')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan prestasi: $e')));
      }
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.awal == null ? 'Tambah Prestasi' : 'Ubah Prestasi'),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PetunjukHalaman(
            teks: 'Simpan pencapaian akademik atau kegiatan selama kuliah.',
          ),
          TextFormField(
            controller: _judul,
            decoration: const InputDecoration(labelText: 'Nama prestasi'),
            textCapitalization: TextCapitalization.sentences,
            validator: (nilai) =>
                nilai == null || nilai.trim().isEmpty ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _tingkat,
            decoration: const InputDecoration(
              labelText: 'Tingkat',
              hintText: 'Kampus, kota, nasional...',
            ),
            textCapitalization: TextCapitalization.words,
            validator: (nilai) =>
                nilai == null || nilai.trim().isEmpty ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _tahun,
            decoration: const InputDecoration(labelText: 'Tahun'),
            keyboardType: TextInputType.number,
            validator: (nilai) {
              final tahun = int.tryParse(nilai?.trim() ?? '');
              if (tahun == null ||
                  tahun < 1900 ||
                  tahun > DateTime.now().year + 1) {
                return 'Masukkan tahun yang valid';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _keterangan,
            decoration: const InputDecoration(
              labelText: 'Keterangan (opsional)',
            ),
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _menyimpan ? null : _simpan,
            icon: const Icon(Icons.save_outlined),
            label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan prestasi'),
          ),
        ],
      ),
    ),
  );
}
