import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/musteri.dart';
import '../models/islem.dart';
import '../models/tup_stok.dart';
import '../models/tup_hareket.dart';
import '../models/tahsilat.dart';
import '../models/cari_hareket.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('bey_oksijen.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE musteriler (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firmaAdi TEXT NOT NULL,
        unvan TEXT,
        yetkili TEXT NOT NULL,
        telefon TEXT NOT NULL,
        ikinciTelefon TEXT,
        vergiDairesi TEXT,
        vergiNo TEXT,
        adres TEXT,
        email TEXT,
        notBilgisi TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE islemler (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        musteri TEXT NOT NULL,
        gaz TEXT NOT NULL,
        islemTuru TEXT NOT NULL,
        adet INTEGER NOT NULL,
        birimUcret REAL NOT NULL,
        toplamUcret REAL NOT NULL,
        alinanUcret REAL NOT NULL,
        kalanBorc REAL NOT NULL,
        odemeDurumu TEXT NOT NULL,
        tarih TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tup_stoklari (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        gaz TEXT NOT NULL,
        depoda INTEGER NOT NULL,
        musteride INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tup_hareketleri (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        gaz TEXT NOT NULL,
        islem TEXT NOT NULL,
        musteri TEXT NOT NULL,
        adet INTEGER NOT NULL,
        tarih TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tahsilatlar (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        musteri TEXT NOT NULL,
        tutar REAL NOT NULL,
        odemeSekli TEXT NOT NULL,
        aciklama TEXT,
        tarih TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cari_hareketler (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        musteri TEXT NOT NULL,
        hareketTuru TEXT NOT NULL,
        aciklama TEXT,
        borc REAL NOT NULL,
        alacak REAL NOT NULL,
        tarih TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE musteri_tup_takip (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        musteri TEXT NOT NULL,
        gaz TEXT NOT NULL,
        adet INTEGER NOT NULL
      )
    ''');
  }

  // MÜŞTERİ
  Future<int> insertMusteri(Musteri musteri) async {
    final db = await database;
    return await db.insert('musteriler', musteri.toMap());
  }

  Future<List<Musteri>> getMusteriler() async {
    final db = await database;
    final result = await db.query('musteriler');
    return result.map((e) => Musteri.fromMap(e)).toList();
  }

  // İŞLEM
  Future<int> insertIslem(Islem islem) async {
    final db = await database;
    return await db.insert('islemler', islem.toMap());
  }

  Future<List<Islem>> getIslemler() async {
    final db = await database;
    final result = await db.query('islemler');
    return result.map((e) => Islem.fromMap(e)).toList();
  }

  // TÜP STOK
  Future<int> insertTupStok(TupStok stok) async {
    final db = await database;
    return await db.insert('tup_stoklari', stok.toMap());
  }

  Future<int> updateTupStok(TupStok stok) async {
    final db = await database;
    return await db.update(
      'tup_stoklari',
      stok.toMap(),
      where: 'id = ?',
      whereArgs: [stok.id],
    );
  }

  Future<List<TupStok>> getTupStoklari() async {
    final db = await database;
    final result = await db.query('tup_stoklari');
    return result.map((e) => TupStok.fromMap(e)).toList();
  }

  // TÜP HAREKET
  Future<int> insertTupHareket(TupHareket hareket) async {
    final db = await database;
    return await db.insert('tup_hareketleri', hareket.toMap());
  }

  Future<List<TupHareket>> getTupHareketleri() async {
    final db = await database;
    final result = await db.query('tup_hareketleri');
    return result.map((e) => TupHareket.fromMap(e)).toList();
  }

  // TAHSİLAT
  Future<int> insertTahsilat(Tahsilat tahsilat) async {
    final db = await database;
    return await db.insert('tahsilatlar', tahsilat.toMap());
  }

  Future<List<Tahsilat>> getTahsilatlar() async {
    final db = await database;
    final result = await db.query('tahsilatlar');
    return result.map((e) => Tahsilat.fromMap(e)).toList();
  }

  // CARİ HAREKET
  Future<int> insertCariHareket(CariHareket hareket) async {
    final db = await database;
    return await db.insert('cari_hareketler', hareket.toMap());
  }

  Future<List<CariHareket>> getCariHareketler() async {
    final db = await database;
    final result = await db.query('cari_hareketler');
    return result.map((e) => CariHareket.fromMap(e)).toList();
  }

  // MÜŞTERİ TÜP TAKİP
  Future<int> insertMusteriTupTakip(Map<String, dynamic> takip) async {
    final db = await database;
    return await db.insert('musteri_tup_takip', takip);
  }

  Future<int> updateMusteriTupTakip(int id, Map<String, dynamic> takip) async {
    final db = await database;
    return await db.update(
      'musteri_tup_takip',
      takip,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getMusteriTupTakip() async {
    final db = await database;
    return await db.query('musteri_tup_takip');
  }

  // MÜŞTERİ DÜZENLE / SİL
  Future<int> updateMusteri(Musteri musteri) async {
    final db = await database;
    return await db.update(
      'musteriler',
      musteri.toMap(),
      where: 'id = ?',
      whereArgs: [musteri.id],
    );
  }

  Future<int> deleteMusteri(int id) async {
    final db = await database;
    return await db.delete('musteriler', where: 'id = ?', whereArgs: [id]);
  }

  // İŞLEM SİL
  Future<int> deleteIslem(int id) async {
    final db = await database;
    return await db.delete('islemler', where: 'id = ?', whereArgs: [id]);
  }

  // TAHSİLAT SİL
  Future<int> deleteTahsilat(int id) async {
    final db = await database;
    return await db.delete('tahsilatlar', where: 'id = ?', whereArgs: [id]);
  }

  // CARİ HAREKET SİL
  Future<int> deleteCariHareket(int id) async {
    final db = await database;
    return await db.delete('cari_hareketler', where: 'id = ?', whereArgs: [id]);
  }

  // TÜP STOK SİL
  Future<int> deleteTupStok(int id) async {
    final db = await database;
    return await db.delete('tup_stoklari', where: 'id = ?', whereArgs: [id]);
  }

  // TÜP HAREKET SİL
  Future<int> deleteTupHareket(int id) async {
    final db = await database;
    return await db.delete('tup_hareketleri', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteIslemByValues({
    required String musteri,
    required String islemTuru,
    required String gaz,
    required int adet,
  }) async {
    final db = await database;
    return await db.delete(
      'islemler',
      where: 'musteri = ? AND islemTuru = ? AND gaz = ? AND adet = ?',
      whereArgs: [musteri, islemTuru, gaz, adet],
    );
  }

  Future<int> deleteTupHareketByValues({
    required String musteri,
    required String gaz,
    required int adet,
    required String islem,
  }) async {
    final db = await database;
    return await db.delete(
      'tup_hareketleri',
      where: 'musteri = ? AND gaz = ? AND adet = ? AND islem = ?',
      whereArgs: [musteri, gaz, adet, islem],
    );
  }

  Future<int> deleteTahsilatByValues({
    required String musteri,
    required double tutar,
    required String tarih,
  }) async {
    final db = await database;
    return await db.delete(
      'tahsilatlar',
      where: 'musteri = ? AND tutar = ? AND tarih = ?',
      whereArgs: [musteri, tutar, tarih],
    );
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
