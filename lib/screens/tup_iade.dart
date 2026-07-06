import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/tup_stok.dart';
import '../models/tup_hareket.dart';

class TupIade extends StatefulWidget {
  const TupIade({super.key});

  @override
  State<TupIade> createState() => _TupIadeState();
}

class _TupIadeState extends State<TupIade> {
  List<TupStok> stoklar = [];
  List<Map<String, dynamic>> musteriTupTakip = [];

  String? seciliMusteri;
  String? seciliGaz;

  final adetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    verileriGetir();
  }

  Future<void> verileriGetir() async {
    final gelenStoklar = await DatabaseHelper.instance.getTupStoklari();
    final gelenTakip = await DatabaseHelper.instance.getMusteriTupTakip();

    setState(() {
      stoklar = gelenStoklar;
      musteriTupTakip = gelenTakip;
    });
  }

  Future<void> iadeAl() async {
    int adet = int.tryParse(adetController.text) ?? 0;

    if (seciliMusteri == null || seciliGaz == null || adet <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen müşteri, gaz türü ve adet girin")),
      );
      return;
    }

    final stokIndex = stoklar.indexWhere((stok) => stok.gaz == seciliGaz);
    final musteriTupIndex = musteriTupTakip.indexWhere(
      (t) => t["musteri"] == seciliMusteri && t["gaz"] == seciliGaz,
    );

    if (stokIndex == -1 || musteriTupIndex == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bu müşteride bu tüp görünmüyor")),
      );
      return;
    }

    final stok = stoklar[stokIndex];
    final takip = musteriTupTakip[musteriTupIndex];

    int mevcutAdet = int.tryParse(takip["adet"].toString()) ?? 0;

    if (adet > mevcutAdet) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Bu müşteride sadece $mevcutAdet adet var.")),
      );
      return;
    }

    stok.depoda += adet;
    stok.musteride -= adet;

    await DatabaseHelper.instance.updateTupStok(stok);

    await DatabaseHelper.instance.updateMusteriTupTakip(
      takip["id"],
      {
        "musteri": seciliMusteri,
        "gaz": seciliGaz,
        "adet": mevcutAdet - adet,
      },
    );

    await DatabaseHelper.instance.insertTupHareket(
      TupHareket(
        gaz: seciliGaz!,
        islem: "İade",
        musteri: seciliMusteri!,
        adet: adet,
        tarih: DateTime.now().toString().substring(0, 16),
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final musterideTupuOlanMusteriler = musteriTupTakip
        .where((t) => (int.tryParse(t["adet"].toString()) ?? 0) > 0)
        .map((t) => t["musteri"].toString())
        .toSet()
        .toList();

    final seciliMusterininTupleri = musteriTupTakip
        .where(
          (t) =>
              t["musteri"] == seciliMusteri &&
              (int.tryParse(t["adet"].toString()) ?? 0) > 0,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tüp İade Al"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DropdownButtonFormField<String>(
            value: seciliMusteri,
            decoration: const InputDecoration(
              labelText: "Müşteri Seç",
              border: OutlineInputBorder(),
            ),
            items: musterideTupuOlanMusteriler.map((musteriAdi) {
              return DropdownMenuItem<String>(
                value: musteriAdi,
                child: Text(musteriAdi),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                seciliMusteri = value;
                seciliGaz = null;
              });
            },
          ),

          const SizedBox(height: 15),

          DropdownButtonFormField<String>(
            value: seciliGaz,
            decoration: const InputDecoration(
              labelText: "İade Alınacak Gaz / Tüp Türü",
              border: OutlineInputBorder(),
            ),
            items: seciliMusterininTupleri.map((tup) {
              return DropdownMenuItem<String>(
                value: tup["gaz"].toString(),
                child: Text("${tup["gaz"]} - Müşteride: ${tup["adet"]}"),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                seciliGaz = value;
              });
            },
          ),

          const SizedBox(height: 15),

          TextField(
            controller: adetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "İade Alınacak Tüp Adedi",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 30),

          ElevatedButton(
            onPressed: iadeAl,
            child: const Text("İade Al"),
          ),
        ],
      ),
    );
  }
}