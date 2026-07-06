
import 'package:flutter/material.dart';
import '../data/veriler.dart';
import '../models/islem.dart';
import '../models/tup_hareket.dart';
import '../constants/gazlar.dart';
import '../models/cari_hareket.dart';
import '../database/database_helper.dart';
import '../theme/app_colors.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dropdown.dart';
import '../widgets/app_appbar.dart';

class IslemEkle extends StatefulWidget {
  const IslemEkle({super.key});

 

  @override
  State<IslemEkle> createState() => _IslemEkleState();
}

class _IslemEkleState extends State<IslemEkle> {
  String? seciliMusteri;

  String gaz = "Oksijen";
  String islemTuru = "Tüp Dolum";
  String odemeDurumu = "Ödendi";

  final adetController = TextEditingController();
  final birimUcretController = TextEditingController();
  final alinanUcretController = TextEditingController();

  double toplamUcret = 0;
  double kalanBorc = 0;

  void toplamHesapla() {
    int adet = int.tryParse(adetController.text) ?? 0;
    double birimUcret = double.tryParse(birimUcretController.text) ?? 0;
    double alinanUcret = double.tryParse(alinanUcretController.text) ?? 0;

    setState(() {
      toplamUcret = adet * birimUcret;

      if (odemeDurumu == "Ödendi") {
        alinanUcretController.text = toplamUcret.toString();
        kalanBorc = 0;
      } else if (odemeDurumu == "Borçta") {
        alinanUcretController.text = "0";
        kalanBorc = toplamUcret;
      } else {
        kalanBorc = toplamUcret - alinanUcret;
        if (kalanBorc < 0) {
          kalanBorc = 0;
        }
      }
    });
  }

  Future<bool> satisStokDus(int adet) async {
    final stokIndex = tupStoklari.indexWhere((stok) => stok.gaz == gaz);

    if (stokIndex == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bu gaz türü için stok bulunamadı")),
      );
      return false;
    }

    final stok = tupStoklari[stokIndex];

    if (adet > stok.depoda) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Yeterli stok yok. Depoda sadece ${stok.depoda} tüp var.",
          ),
        ),
      );
      return false;
    }

    stok.depoda -= adet;
    stok.musteride += adet;

    await DatabaseHelper.instance.updateTupStok(stok);
    tupStoklari = await DatabaseHelper.instance.getTupStoklari();

    final musteriTupIndex = musteriTupTakip.indexWhere(
      (m) => m["musteri"] == seciliMusteri && m["gaz"] == gaz,
    );

    if (musteriTupIndex == -1) {
      await DatabaseHelper.instance.insertMusteriTupTakip({
        "musteri": seciliMusteri,
        "gaz": gaz,
        "adet": adet,
      });
    } else {
      final eskiKayit = musteriTupTakip[musteriTupIndex];
      final yeniAdet = (int.tryParse(eskiKayit["adet"].toString()) ?? 0) + adet;

      await DatabaseHelper.instance.updateMusteriTupTakip(eskiKayit["id"], {
        "musteri": seciliMusteri,
        "gaz": gaz,
        "adet": yeniAdet,
      });
    }

    musteriTupTakip = await DatabaseHelper.instance.getMusteriTupTakip();

    final hareket = TupHareket(
      gaz: gaz,
      islem: "Satış",
      musteri: seciliMusteri!,
      adet: adet,
      tarih: DateTime.now().toString().substring(0, 16),
    );

    await DatabaseHelper.instance.insertTupHareket(hareket);
    tupHareketleri = await DatabaseHelper.instance.getTupHareketleri();

    return true;
  }

  Future<void> kaydet() async {
    int adet = int.tryParse(adetController.text) ?? 0;
    double birimUcret = double.tryParse(birimUcretController.text) ?? 0;
    double alinanUcret = double.tryParse(alinanUcretController.text) ?? 0;

    if (seciliMusteri == null || adet <= 0 || birimUcret <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Lütfen müşteri, adet ve birim ücret alanlarını doldurun",
          ),
        ),
      );
      return;
    }

    if (islemTuru == "Tüp Satış") {
      bool stokDusuldu = await satisStokDus(adet);
      if (!stokDusuldu) return;
    }

    final yeniIslem = Islem(
      musteri: seciliMusteri!,
      gaz: gaz,
      islemTuru: islemTuru,
      adet: adet,
      birimUcret: birimUcret,
      toplamUcret: toplamUcret,
      alinanUcret: alinanUcret,
      kalanBorc: kalanBorc,
      odemeDurumu: odemeDurumu,
      tarih: DateTime.now().toString().substring(0, 10),
    );

    await DatabaseHelper.instance.insertIslem(yeniIslem);

    islemler = await DatabaseHelper.instance.getIslemler();

    final yeniCariHareket = CariHareket(
      musteri: seciliMusteri!,
      hareketTuru: islemTuru,
      aciklama: "$gaz - $adet adet",
      borc: toplamUcret,
      alacak: alinanUcret,
      tarih: DateTime.now().toString().substring(0, 16),
    );

    await DatabaseHelper.instance.insertCariHareket(yeniCariHareket);

    cariHareketler = await DatabaseHelper.instance.getCariHareketler();

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: const AppAppBar(
  title: "Tüp İşlemi",
),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: ListView(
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
              value: gaz,
              decoration: const InputDecoration(
                labelText: "Gaz / Tüp Türü",
                border: OutlineInputBorder(),
              ),
              items: gazListesi.map((gazAdi) {
                return DropdownMenuItem<String>(
                  value: gazAdi,
                  child: Text(gazAdi),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  gaz = value!;
                });
              },
            ),

            const SizedBox(height: 15),

            AppDropdown(
              label: "İşlem Türü",
              value: islemTuru,
              items: const ["Tüp Dolum", "Tüp Satış"],
              onChanged: (value) {
                setState(() {
                  islemTuru = value!;
                });
              },
            ),

            const SizedBox(height: 15),

           TextField(
  controller: adetController,
  keyboardType: TextInputType.number,
  onChanged: (_) => toplamHesapla(),
  decoration: const InputDecoration(
    labelText: "Tüp Adedi",
    prefixIcon: Icon(Icons.numbers),
  ),
),

            const SizedBox(height: 15),

TextField(
  controller: birimUcretController,
  keyboardType: TextInputType.number,
  onChanged: (_) => toplamHesapla(),
  decoration: const InputDecoration(
    labelText: "Birim Ücret",
    prefixIcon: Icon(Icons.attach_money),
  ),
),

            const SizedBox(height: 15),

            AppDropdown(
              label: "Ödeme Durumu",
              value: odemeDurumu,
              items: const ["Ödendi", "Borçta", "Kısmi Ödeme"],
              onChanged: (value) {
                setState(() {
                  odemeDurumu = value!;
                });
                toplamHesapla();
              },
            ),

            const SizedBox(height: 15),

            if (odemeDurumu == "Kısmi Ödeme")
              TextField(
  controller: alinanUcretController,
  keyboardType: TextInputType.number,
  onChanged: (_) => toplamHesapla(),
  decoration: const InputDecoration(
    labelText: "Alınan Ücret",
    prefixIcon: Icon(Icons.payments),
  ),
),

            Card(
              child: ListTile(
                leading: const Icon(Icons.calculate),
                title: const Text("Toplam Ücret"),
                trailing: Text(
                  "$toplamUcret TL",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.money_off),
                title: const Text("Kalan Borç"),
                trailing: Text(
                  "$kalanBorc TL",
                  style: TextStyle(
                    color: kalanBorc > 0 ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            AppButton(
              text: "İşlemi Kaydet",
              icon: Icons.save,
              onPressed: kaydet,
            ),
          ],
        ),
      ),
    );
  }
}

