class Wali {
  final int id;
  final String nama;
  final String? nik;
  final String? noHp;
  final String? alamat;
  final String? pekerjaan;
  final int santriCount;

  Wali({
    required this.id,
    required this.nama,
    this.nik,
    this.noHp,
    this.alamat,
    this.pekerjaan,
    required this.santriCount,
  });

  factory Wali.fromJson(Map<String, dynamic> json) {
    return Wali(
      id: json['id'],
      nama: json['nama'] ?? '',
      nik: json['nik'],
      noHp: json['no_hp'],
      alamat: json['alamat'],
      pekerjaan: json['pekerjaan'],
      santriCount: json['santri_count'] ?? 0,
    );
  }
}
