class Anggota {
  final int? id;
  final String nomorInduk;
  final String nama;
  final String? alamat;
  final String? noHp;
  final String? tglLahir;
  final String? fotoUrl;

  Anggota({this.id, required this.nomorInduk, required this.nama, this.alamat, this.noHp, this.tglLahir, this.fotoUrl});

  factory Anggota.fromJson(Map<String, dynamic> json) {
    return Anggota(
      id: json['id'],
      nomorInduk: json['nomor_induk']?.toString() ?? '',
      nama: json['nama'] ?? '',
      alamat: json['alamat'],
      noHp: json['no_hp'] ?? json['telepon'],
      tglLahir: json['tgl_lahir'],
      fotoUrl: json['foto'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nomor_induk': nomorInduk,
      'nama': nama,
      'alamat': alamat,
      'no_hp': noHp,
      'telepon': noHp,
      'tgl_lahir': tglLahir,
      // foto is usually handled via multipart request
    };
  }
}
