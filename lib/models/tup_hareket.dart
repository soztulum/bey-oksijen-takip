class TupHareket {
  final int? id;

  final String gaz;
  final String islem;
  final String musteri;
  final int adet;
  final String tarih;

  TupHareket({
    this.id,
    required this.gaz,
    required this.islem,
    required this.musteri,
    required this.adet,
    required this.tarih,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gaz': gaz,
      'islem': islem,
      'musteri': musteri,
      'adet': adet,
      'tarih': tarih,
    };
  }

  factory TupHareket.fromMap(Map<String, dynamic> map) {
    return TupHareket(
      id: map['id'],
      gaz: map['gaz'] ?? '',
      islem: map['islem'] ?? '',
      musteri: map['musteri'] ?? '',
      adet: map['adet'] ?? 0,
      tarih: map['tarih'] ?? '',
    );
  }
}