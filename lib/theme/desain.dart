import 'package:flutter/material.dart';

/// Token desain bersama agar semua layar tampil konsisten.
class Desain {
  Desain._();

  static const String serif = 'LibreBaskerville';
  static const String sans = 'SourceSans3';
  static const Color utama = Color(0xFF002147);
  static const Color utamaLembut = Color(0xFFE5EBF1);
  static const Color sekunder = Color(0xFF365675);
  static const Color aksen = Color(0xFFA51C30);
  static const Color emas = Color(0xFFB5A27A);
  static const Color latar = Color(0xFFF7F5EF);
  static const Color permukaan = Color(0xFFFFFFFF);
  static const Color teks = Color(0xFF1E1E1E);
  static const Color teksRedup = Color(0xFF626973);
  static const Color garis = Color(0xFFDEDAD2);
  static const Color sukses = Color(0xFF356B50);
  static const Color peringatan = Color(0xFF966819);
  static const Color galat = Color(0xFFB3261E);
  static const double radius = 12;

  /// Bayangan sangat halus untuk kartu.
  static List<BoxShadow> get bayangan => [
    BoxShadow(
      color: utama.withAlpha(9),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
}

/// Kartu putih dengan border tipis dan bayangan halus.
class KartuBerbayang extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const KartuBerbayang({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final bentuk = BorderRadius.circular(Desain.radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: bentuk,
        border: Border.all(color: Desain.garis),
        boxShadow: Desain.bayangan,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: bentuk,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Judul bagian: garis aksen + judul + tombol aksi opsional.
class JudulBagian extends StatelessWidget {
  final String judul;
  final String? aksi;
  final VoidCallback? onAksi;

  const JudulBagian({super.key, required this.judul, this.aksi, this.onAksi});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(top: aksi == null ? 18 : 10, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: Desain.emas,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              judul,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.titleMedium?.copyWith(
                fontFamily: Desain.serif,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (aksi != null) TextButton(onPressed: onAksi, child: Text(aksi!)),
        ],
      ),
    );
  }
}

/// Penjelasan singkat pada layar turunan, dengan jarak dan warna yang seragam.
class PetunjukHalaman extends StatelessWidget {
  final String teks;

  const PetunjukHalaman({super.key, required this.teks});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text(
      teks,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Desain.teksRedup, height: 1.35),
    ),
  );
}

/// Ikon di dalam kotak bersudut membulat dengan warna lembut.
class KotakIkon extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final double ukuran;

  const KotakIkon({
    super.key,
    required this.ikon,
    required this.warna,
    this.ukuran = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: warna.withAlpha(28),
        borderRadius: BorderRadius.circular(ukuran * 0.32),
      ),
      child: Icon(ikon, color: warna, size: ukuran * 0.52),
    );
  }
}

/// Label kecil berbentuk pil (status, nama mata kuliah, dsb).
class Lencana extends StatelessWidget {
  final String teks;
  final Color warna;
  final IconData? ikon;
  final bool terisi;

  const Lencana({
    super.key,
    required this.teks,
    required this.warna,
    this.ikon,
    this.terisi = false,
  });

  @override
  Widget build(BuildContext context) {
    final warnaTeks = terisi ? Colors.white : warna;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: terisi ? warna : warna.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon != null) ...[
            Icon(ikon, size: 14, color: warnaTeks),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              teks,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: warnaTeks,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan kosong: ikon bulat + judul + deskripsi opsional.
class KeadaanKosong extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String? deskripsi;

  const KeadaanKosong({
    super.key,
    required this.ikon,
    required this.judul,
    this.deskripsi,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KotakIkon(ikon: ikon, warna: tema.colorScheme.primary, ukuran: 60),
            const SizedBox(height: 14),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (deskripsi != null) ...[
              const SizedBox(height: 4),
              Text(
                deskripsi!,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: Desain.teksRedup,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
