import 'anggota_model.dart';
import 'jenis_transaksi_model.dart';

class Tabungan {
  final int? id;
  final int anggotaId;
  final int jenisTransaksiId;
  final double nominal;
  final String tanggal;
  final Anggota? anggota;
  final JenisTransaksi? jenisTransaksi;

  Tabungan({
    this.id,
    required this.anggotaId,
    required this.jenisTransaksiId,
    required this.nominal,
    required this.tanggal,
    this.anggota,
    this.jenisTransaksi,
  });

  factory Tabungan.fromJson(Map<String, dynamic> json) {
    return Tabungan(
      id: json['id'],
      anggotaId: json['anggota_id'] ?? 0,
      jenisTransaksiId: json['jenis_transaksi_id'] ?? 0,
      nominal: double.tryParse(json['nominal'].toString()) ?? 0.0,
      tanggal: json['tanggal'] ?? '',
      anggota: json['anggota'] != null ? Anggota.fromJson(json['anggota']) : null,
      jenisTransaksi: json['jenis_transaksi'] != null ? JenisTransaksi.fromJson(json['jenis_transaksi']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'anggota_id': anggotaId,
      'jenis_transaksi_id': jenisTransaksiId,
      'nominal': nominal,
      'tanggal': tanggal,
    };
  }
}
