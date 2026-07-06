class Musteri {
  final int? id;
  final String firmaAdi;
  final String unvan;
  final String yetkili;
  final String telefon;
  final String ikinciTelefon;
  final String vergiDairesi;
  final String vergiNo;
  final String adres;
  final String email;
  final String not;

  Musteri({
    this.id,
    required this.firmaAdi,
    required this.unvan,
    required this.yetkili,
    required this.telefon,
    required this.ikinciTelefon,
    required this.vergiDairesi,
    required this.vergiNo,
    required this.adres,
    required this.email,
    required this.not,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firmaAdi': firmaAdi,
      'unvan': unvan,
      'yetkili': yetkili,
      'telefon': telefon,
      'ikinciTelefon': ikinciTelefon,
      'vergiDairesi': vergiDairesi,
      'vergiNo': vergiNo,
      'adres': adres,
      'email': email,
      'notBilgisi': not,
    };
  }

  factory Musteri.fromMap(Map<String, dynamic> map) {
    return Musteri(
      id: map['id'],
      firmaAdi: map['firmaAdi'] ?? '',
      unvan: map['unvan'] ?? '',
      yetkili: map['yetkili'] ?? '',
      telefon: map['telefon'] ?? '',
      ikinciTelefon: map['ikinciTelefon'] ?? '',
      vergiDairesi: map['vergiDairesi'] ?? '',
      vergiNo: map['vergiNo'] ?? '',
      adres: map['adres'] ?? '',
      email: map['email'] ?? '',
      not: map['notBilgisi'] ?? '',
    );
  }
}