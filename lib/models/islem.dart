class Islem {
  final int? id;

  final String musteri;
  final String gaz;
  final String islemTuru;

  final int adet;

  final double birimUcret;
  final double toplamUcret;
  final double alinanUcret;
  final double kalanBorc;

  final String odemeDurumu;
  final String tarih;

  Islem({
    this.id,
    required this.musteri,
    required this.gaz,
    required this.islemTuru,
    required this.adet,
    required this.birimUcret,
    required this.toplamUcret,
    required this.alinanUcret,
    required this.kalanBorc,
    required this.odemeDurumu,
    required this.tarih,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'musteri': musteri,
      'gaz': gaz,
      'islemTuru': islemTuru,
      'adet': adet,
      'birimUcret': birimUcret,
      'toplamUcret': toplamUcret,
      'alinanUcret': alinanUcret,
      'kalanBorc': kalanBorc,
      'odemeDurumu': odemeDurumu,
      'tarih': tarih,
    };
  }

  factory Islem.fromMap(Map<String, dynamic> map) {
    return Islem(
      id: map['id'],
      musteri: map['musteri'] ?? '',
      gaz: map['gaz'] ?? '',
      islemTuru: map['islemTuru'] ?? '',
      adet: map['adet'] ?? 0,
      birimUcret: (map['birimUcret'] ?? 0).toDouble(),
      toplamUcret: (map['toplamUcret'] ?? 0).toDouble(),
      alinanUcret: (map['alinanUcret'] ?? 0).toDouble(),
      kalanBorc: (map['kalanBorc'] ?? 0).toDouble(),
      odemeDurumu: map['odemeDurumu'] ?? '',
      tarih: map['tarih'] ?? '',
    );
  }
}