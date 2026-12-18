import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/profil_mahasiswa.dart';
import '../theme/desain.dart';
import '../viewmodels/catatan_view_model.dart';
import '../viewmodels/jadwal_view_model.dart';
import '../viewmodels/profil_view_model.dart';
import 'mata_kuliah_page.dart';
import 'prestasi_page.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final profilVm = context.watch<ProfilViewModel>();
    final catatanVm = context.watch<CatatanViewModel>();
    final jadwalVm = context.watch<JadwalViewModel>();
    final profil = profilVm.profil;
    final tema = Theme.of(context);
    final nama = profil.nama.isEmpty ? 'Lengkapi profilmu' : profil.nama;
    final inisial = profil.nama.isEmpty
        ? 'M'
        : profil.nama.trim().substring(0, 1).toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Mahasiswa')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (profilVm.sedangMemuat) const LinearProgressIndicator(),
          if (profilVm.galat != null)
            Card(
              color: tema.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profilVm.galat!),
                    TextButton(
                      onPressed: profilVm.muat,
                      child: const Text('Coba muat ulang'),
                    ),
                  ],
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Desain.radius),
              color: tema.colorScheme.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PROFIL AKADEMIK',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _AvatarProfil(
                      path: profil.fotoPath,
                      inisial: inisial,
                      radius: 24,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nama,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            profil.nim.isEmpty
                                ? 'NIM belum diisi'
                                : 'NIM ${profil.nim}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(color: Colors.white24),
                const SizedBox(height: 8),
                Text(
                  profil.programStudi.isEmpty
                      ? 'Program studi belum diisi'
                      : profil.programStudi,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profil.kampus.isEmpty ? 'Kampus belum diisi' : profil.kampus,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: !profilVm.sudahDimuat || profilVm.sedangMemuat
                ? null
                : () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(builder: (_) => const UbahProfilPage()),
                  ),
            icon: const Icon(Icons.edit_outlined),
            label: Text(profil.nama.isEmpty ? 'Isi profil' : 'Ubah profil'),
          ),
          const JudulBagian(judul: 'Aktivitas akademik'),
          Row(
            children: [
              Expanded(
                child: _StatProfil(
                  nilai: '${jadwalVm.semuaMataKuliah.length}',
                  label: 'Mata kuliah',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatProfil(
                  nilai: '${catatanVm.jumlah}',
                  label: 'Catatan',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatProfil(
                  nilai: '${profilVm.prestasi.length}',
                  label: 'Prestasi',
                ),
              ),
            ],
          ),
          const JudulBagian(judul: 'Jelajahi'),
          _MenuProfil(
            ikon: Icons.menu_book_outlined,
            judul: 'Mata kuliah saya',
            deskripsi: 'Jadwal dan catatan tiap mata kuliah',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const MataKuliahPage()),
            ),
          ),
          const SizedBox(height: 10),
          _MenuProfil(
            ikon: Icons.emoji_events_outlined,
            judul: 'Prestasi saya',
            deskripsi: 'Simpan pencapaian selama kuliah',
            onTap: profilVm.sudahDimuat
                ? () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(builder: (_) => const PrestasiPage()),
                  )
                : null,
          ),
          if (profil.email.isNotEmpty) ...[
            const JudulBagian(judul: 'Kontak'),
            KartuBerbayang(
              child: Row(
                children: [
                  const Icon(Icons.mail_outline, color: Desain.teksRedup),
                  const SizedBox(width: 12),
                  Expanded(child: Text(profil.email)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AvatarProfil extends StatelessWidget {
  const _AvatarProfil({
    required this.path,
    required this.inisial,
    required this.radius,
  });

  final String path;
  final String inisial;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Text(
        inisial,
        style: TextStyle(
          color: Desain.utama,
          fontSize: radius * .85,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    return ClipOval(
      child: ColoredBox(
        color: Colors.white,
        child: SizedBox.square(
          dimension: radius * 2,
          child: path.isEmpty
              ? fallback
              : Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

class _StatProfil extends StatelessWidget {
  final String nilai;
  final String label;

  const _StatProfil({required this.nilai, required this.label});

  @override
  Widget build(BuildContext context) => KartuBerbayang(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    child: Column(
      children: [
        Text(
          nilai,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: Desain.teksRedup),
        ),
      ],
    ),
  );
}

class _MenuProfil extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String deskripsi;
  final VoidCallback? onTap;

  const _MenuProfil({
    required this.ikon,
    required this.judul,
    required this.deskripsi,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => KartuBerbayang(
    onTap: onTap,
    child: Row(
      children: [
        KotakIkon(ikon: ikon, warna: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                deskripsi,
                style: const TextStyle(fontSize: 12, color: Desain.teksRedup),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: Desain.teksRedup),
      ],
    ),
  );
}

class UbahProfilPage extends StatefulWidget {
  const UbahProfilPage({super.key});

  @override
  State<UbahProfilPage> createState() => _UbahProfilPageState();
}

class _UbahProfilPageState extends State<UbahProfilPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _nim;
  late final TextEditingController _prodi;
  late final TextEditingController _kampus;
  late final TextEditingController _email;
  bool _menyimpan = false;
  bool _sedangMengeditFoto = false;
  XFile? _fotoDipilih;
  String? _fotoSumber;
  late String _fotoPath;

  @override
  void initState() {
    super.initState();
    final profil = context.read<ProfilViewModel>().profil;
    _nama = TextEditingController(text: profil.nama);
    _nim = TextEditingController(text: profil.nim);
    _prodi = TextEditingController(text: profil.programStudi);
    _kampus = TextEditingController(text: profil.kampus);
    _email = TextEditingController(text: profil.email);
    _fotoPath = profil.fotoPath;
    _pulihkanFotoTerpilih();
  }

  Future<void> _pulihkanFotoTerpilih() async {
    try {
      final response = await ImagePicker().retrieveLostData();
      if (!mounted ||
          response.isEmpty ||
          response.files == null ||
          response.files!.isEmpty) {
        return;
      }
      await _sesuaikanFoto(response.files!.first.path);
    } catch (_) {
      // Foto lama tetap dapat digunakan jika pemulihan pemilih gambar gagal.
    }
  }

  Future<void> _pilihFoto() async {
    try {
      final foto = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (foto != null && mounted) await _sesuaikanFoto(foto.path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto gagal dipilih. Coba lagi.')),
        );
      }
    }
  }

  Future<void> _sesuaikanFoto(String sourcePath) async {
    if (_sedangMengeditFoto || !mounted) return;
    setState(() => _sedangMengeditFoto = true);
    try {
      final hasil = await ImageCropper().cropImage(
        sourcePath: sourcePath,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        maxWidth: 1024,
        maxHeight: 1024,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 88,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Sesuaikan foto profil',
            toolbarColor: Desain.utama,
            toolbarWidgetColor: Colors.white,
            statusBarLight: false,
            activeControlsWidgetColor: Desain.emas,
            lockAspectRatio: true,
            aspectRatioPresets: [CropAspectRatioPreset.square],
            showCropGrid: true,
          ),
          IOSUiSettings(
            title: 'Sesuaikan foto profil',
            aspectRatioLockEnabled: true,
            aspectRatioPickerButtonHidden: true,
            doneButtonTitle: 'Selesai',
            cancelButtonTitle: 'Batal',
          ),
        ],
      );
      if (hasil != null && mounted) {
        setState(() {
          _fotoDipilih = XFile(hasil.path);
          _fotoSumber = sourcePath;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto gagal disesuaikan. Coba gambar lain.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sedangMengeditFoto = false);
    }
  }

  void _hapusFoto() => setState(() {
    _fotoDipilih = null;
    _fotoSumber = null;
    _fotoPath = '';
  });

  @override
  void dispose() {
    _nama.dispose();
    _nim.dispose();
    _prodi.dispose();
    _kampus.dispose();
    _email.dispose();
    super.dispose();
  }

  String? _wajib(String? nilai) =>
      nilai == null || nilai.trim().isEmpty ? 'Wajib diisi' : null;

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate() || _menyimpan || _sedangMengeditFoto) {
      return;
    }
    setState(() => _menyimpan = true);
    final profilVm = context.read<ProfilViewModel>();
    final fotoSebelumnya = profilVm.profil.fotoPath;
    String? fotoBaru;
    try {
      if (_fotoDipilih != null) {
        final documents = await getApplicationDocumentsDirectory();
        final direktori = Directory(p.join(documents.path, 'foto_profil'));
        await direktori.create(recursive: true);
        final ekstensi = p.extension(_fotoDipilih!.path).toLowerCase();
        final ekstensiAman =
            {'.jpg', '.jpeg', '.png', '.webp'}.contains(ekstensi)
            ? ekstensi
            : '.jpg';
        fotoBaru = p.join(
          direktori.path,
          'profil_${DateTime.now().microsecondsSinceEpoch}$ekstensiAman',
        );
        await File(_fotoDipilih!.path).copy(fotoBaru);
      }
      await profilVm.simpanProfil(
        ProfilMahasiswa(
          nama: _nama.text.trim(),
          nim: _nim.text.trim(),
          programStudi: _prodi.text.trim(),
          kampus: _kampus.text.trim(),
          email: _email.text.trim(),
          fotoPath: fotoBaru ?? _fotoPath,
        ),
      );
      if (fotoSebelumnya.isNotEmpty &&
          fotoSebelumnya != (fotoBaru ?? _fotoPath)) {
        try {
          final documents = await getApplicationDocumentsDirectory();
          final direktori = p.join(documents.path, 'foto_profil');
          if (p.isWithin(direktori, fotoSebelumnya)) {
            await File(fotoSebelumnya).delete();
          }
        } catch (_) {
          // Pembersihan foto lama tidak boleh membatalkan profil yang sudah tersimpan.
        }
      }
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Profil berhasil disimpan')),
      );
    } catch (e) {
      if (fotoBaru != null) {
        try {
          await File(fotoBaru).delete();
        } catch (_) {}
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan profil: $e')));
      }
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ubah Profil')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Identitas mahasiswa',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Data ini tersimpan di perangkat ini.',
            style: TextStyle(color: Desain.teksRedup),
          ),
          const SizedBox(height: 20),
          Center(
            child: _AvatarProfil(
              path: _fotoDipilih?.path ?? _fotoPath,
              inisial: _nama.text.trim().isEmpty
                  ? 'M'
                  : _nama.text.trim().substring(0, 1).toUpperCase(),
              radius: 48,
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: _menyimpan || _sedangMengeditFoto
                      ? null
                      : _pilihFoto,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    _fotoDipilih == null && _fotoPath.isEmpty
                        ? 'Pilih foto profil'
                        : 'Ganti foto',
                  ),
                ),
                if (_fotoDipilih != null || _fotoPath.isNotEmpty)
                  TextButton.icon(
                    onPressed: _menyimpan || _sedangMengeditFoto
                        ? null
                        : () => _sesuaikanFoto(
                            _fotoSumber ?? _fotoDipilih?.path ?? _fotoPath,
                          ),
                    icon: const Icon(Icons.crop_rotate_outlined),
                    label: const Text('Sesuaikan lagi'),
                  ),
                if (_fotoDipilih != null || _fotoPath.isNotEmpty)
                  TextButton.icon(
                    onPressed: _menyimpan || _sedangMengeditFoto
                        ? null
                        : _hapusFoto,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus foto'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nama,
            decoration: const InputDecoration(labelText: 'Nama lengkap'),
            textCapitalization: TextCapitalization.words,
            validator: _wajib,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nim,
            decoration: const InputDecoration(labelText: 'NIM'),
            validator: _wajib,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _prodi,
            decoration: const InputDecoration(labelText: 'Program studi'),
            textCapitalization: TextCapitalization.words,
            validator: _wajib,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _kampus,
            decoration: const InputDecoration(labelText: 'Nama kampus'),
            textCapitalization: TextCapitalization.words,
            validator: _wajib,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email (opsional)'),
            keyboardType: TextInputType.emailAddress,
            validator: (nilai) {
              final email = nilai?.trim() ?? '';
              if (email.isEmpty) return null;
              return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
                  ? null
                  : 'Format email tidak valid';
            },
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _menyimpan || _sedangMengeditFoto ? null : _simpan,
            icon: const Icon(Icons.save_outlined),
            label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan profil'),
          ),
        ],
      ),
    ),
  );
}
