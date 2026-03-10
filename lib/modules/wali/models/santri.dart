class Santri {
  final int id;
  final String nama;
  final String nis;
  final String jenisKelamin;
  final String status;

  Santri({
    required this.id,
    required this.nama,
    required this.nis,
    required this.jenisKelamin,
    required this.status,
  });

  factory Santri.fromJson(Map<String, dynamic> json) {
    return Santri(
      id: json['id'],
      nama: json['nama'] ?? '',
      nis: json['nis'] ?? '',
      jenisKelamin: json['jenis_kelamin'] ?? '',
      status: json['status'] ?? '',
    );
  }
}
