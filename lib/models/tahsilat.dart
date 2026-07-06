class Tahsilat {
  final int? id;

  final String musteri;
  final double tutar;
  final String odemeSekli;
  final String aciklama;
  final String tarih;

  Tahsilat({
    this.id,
    required this.musteri,
    required this.tutar,
    required this.odemeSekli,
    required this.aciklama,
    required this.tarih,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'musteri': musteri,
      'tutar': tutar,
      'odemeSekli': odemeSekli,
      'aciklama': aciklama,
      'tarih': tarih,
    };
  }

  factory Tahsilat.fromMap(Map<String, dynamic> map) {
    return Tahsilat(
      id: map['id'],
      musteri: map['musteri'] ?? '',
      tutar: (map['tutar'] ?? 0).toDouble(),
      odemeSekli: map['odemeSekli'] ?? '',
      aciklama: map['aciklama'] ?? '',
      tarih: map['tarih'] ?? '',
    );
  }
}