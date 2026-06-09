class SettingBunga {
  final int? id;
  final double persentase;
  final String keterangan;

  SettingBunga({this.id, required this.persentase, required this.keterangan});

  factory SettingBunga.fromJson(Map<String, dynamic> json) {
    return SettingBunga(
      id: json['id'],
      persentase: double.tryParse(json['persentase'].toString()) ?? 0.0,
      keterangan: json['keterangan'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'persentase': persentase,
      'keterangan': keterangan,
    };
  }
}
