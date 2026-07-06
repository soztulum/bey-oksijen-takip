import 'package:flutter/material.dart';
import '../data/veriler.dart';
import '../models/tup_hareket.dart';

class TupTeslim extends StatefulWidget {
  const TupTeslim({super.key});

  @override
  State<TupTeslim> createState() => _TupTeslimState();
}

class _TupTeslimState extends State<TupTeslim> {
  String? seciliMusteri;
  String? seciliGaz;
  final adetController = TextEditingController();

  void teslimEt() {
    int adet = int.tryParse(adetController.text) ?? 0;

    if (seciliMusteri == null || seciliGaz == null || adet <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen müşteri, gaz türü ve adet girin")),
      );
      return;
    }

    final stokIndex = tupStoklari.indexWhere((stok) => stok.gaz == seciliGaz);

    if (stokIndex == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bu gaz türü için stok bulunamadı")),
      );
      return;
    }

    final stok = tupStoklari[stokIndex];

    if (adet > stok.depoda) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Yeterli stok yok. Depoda sadece ${stok.depoda} tüp var."),
        ),
      );
      return;
    }

    stok.depoda -= adet;
    stok.musteride += adet;

    final musteriTupIndex = musteriTupTakip.indexWhere(
      (m) => m["musteri"] == seciliMusteri && m["gaz"] == seciliGaz,
    );

    if (musteriTupIndex == -1) {
      musteriTupTakip.add({
        "musteri": seciliMusteri,
        "gaz": seciliGaz,
        "adet": adet,
      });
    } else {
      musteriTupTakip[musteriTupIndex]["adet"] =
          musteriTupTakip[musteriTupIndex]["adet"] + adet;
    }

    tupHareketleri.add(
      TupHareket(
        gaz: seciliGaz!,
        islem: "Teslim",
        musteri: seciliMusteri!,
        adet: adet,
        tarih: DateTime.now().toString().substring(0, 16),
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final stoktaOlanGazlar =
        tupStoklari.where((stok) => stok.depoda > 0).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Tüp Teslim Et")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DropdownButtonFormField<String>(
            value: seciliMusteri,
            decoration: const InputDecoration(
              labelText: "Müşteri Seç",
              border: OutlineInputBorder(),
            ),
            items: musteriler.map((musteri) {
              return DropdownMenuItem<String>(
                value: musteri.firmaAdi,
                child: Text(musteri.firmaAdi),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                seciliMusteri = value;
              });
            },
          ),

          const SizedBox(height: 15),

          DropdownButtonFormField<String>(
            value: seciliGaz,
            decoration: const InputDecoration(
              labelText: "Gaz / Tüp Türü Seç",
              border: OutlineInputBorder(),
            ),
            items: stoktaOlanGazlar.map((stok) {
              return DropdownMenuItem<String>(
                value: stok.gaz,
                child: Text("${stok.gaz} - Depoda: ${stok.depoda}"),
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
              labelText: "Teslim Edilecek Tüp Adedi",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 30),

          ElevatedButton(
            onPressed: teslimEt,
            child: const Text("Teslim Et"),
          ),
        ],
      ),
    );
  }
}