class JenisTransaksi {
  final int? id;
  final String namaTransaksi;
  final String jenis; // e.g. "Pemasukan", "Pengeluaran"

  JenisTransaksi({this.id, required this.namaTransaksi, required this.jenis});

  factory JenisTransaksi.fromJson(Map<String, dynamic> json) {
    return JenisTransaksi(
      id: json['id'],
      namaTransaksi: json['nama_transaksi'] ?? '',
      jenis: json['jenis'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nama_transaksi': namaTransaksi,
      'jenis': jenis,
    };
  }
}
