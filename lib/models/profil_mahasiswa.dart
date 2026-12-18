class ProfilMahasiswa {
  final String nama;
  final String nim;
  final String programStudi;
  final String kampus;
  final String email;
  final String fotoPath;

  const ProfilMahasiswa({
    this.nama = '',
    this.nim = '',
    this.programStudi = '',
    this.kampus = '',
    this.email = '',
    this.fotoPath = '',
  });

  Map<String, String> toJson() => {
    'nama': nama,
    'nim': nim,
    'programStudi': programStudi,
    'kampus': kampus,
    'email': email,
    'fotoPath': fotoPath,
  };

  factory ProfilMahasiswa.fromJson(Map<String, dynamic> json) =>
      ProfilMahasiswa(
        nama: json['nama'] as String? ?? '',
        nim: json['nim'] as String? ?? '',
        programStudi: json['programStudi'] as String? ?? '',
        kampus: json['kampus'] as String? ?? '',
        email: json['email'] as String? ?? '',
        fotoPath: json['fotoPath'] as String? ?? '',
      );
}

class PrestasiMahasiswa {
  final int id;
  final String judul;
  final String tingkat;
  final int tahun;
  final String keterangan;

  const PrestasiMahasiswa({
    required this.id,
    required this.judul,
    required this.tingkat,
    required this.tahun,
    this.keterangan = '',
  });

  Map<String, Object> toJson() => {
    'id': id,
    'judul': judul,
    'tingkat': tingkat,
    'tahun': tahun,
    'keterangan': keterangan,
  };

  factory PrestasiMahasiswa.fromJson(Map<String, dynamic> json) =>
      PrestasiMahasiswa(
        id: json['id'] as int,
        judul: json['judul'] as String,
        tingkat: json['tingkat'] as String,
        tahun: json['tahun'] as int,
        keterangan: json['keterangan'] as String? ?? '',
      );
}
