class CariHareket {
  final int? id;

  final String musteri;
  final String hareketTuru;
  final String aciklama;
  final double borc;
  final double alacak;
  final String tarih;

  CariHareket({
    this.id,
    required this.musteri,
    required this.hareketTuru,
    required this.aciklama,
    required this.borc,
    required this.alacak,
    required this.tarih,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'musteri': musteri,
      'hareketTuru': hareketTuru,
      'aciklama': aciklama,
      'borc': borc,
      'alinan': alacak,
      'tarih': tarih,
    };
  }

  factory CariHareket.fromMap(Map<String, dynamic> map) {
    return CariHareket(
      id: map['id'],
      musteri: map['musteri'] ?? '',
      hareketTuru: map['hareketTuru'] ?? '',
      aciklama: map['aciklama'] ?? '',
      borc: (map['borc'] ?? 0).toDouble(),
      alacak: (map['alinan'] ?? 0).toDouble(),
      tarih: map['tarih'] ?? '',
    );
  }
}