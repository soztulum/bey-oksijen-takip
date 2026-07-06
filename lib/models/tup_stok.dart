class TupStok {
  final int? id;
  final String gaz;
  int depoda;
  int musteride;

  TupStok({
    this.id,
    required this.gaz,
    required this.depoda,
    required this.musteride,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gaz': gaz,
      'depoda': depoda,
      'musteride': musteride,
    };
  }

  factory TupStok.fromMap(Map<String, dynamic> map) {
    return TupStok(
      id: map['id'],
      gaz: map['gaz'] ?? '',
      depoda: map['depoda'] ?? 0,
      musteride: map['musteride'] ?? 0,
    );
  }
}