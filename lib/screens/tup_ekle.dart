import 'package:flutter/material.dart';
import '../data/veriler.dart';
import '../constants/gazlar.dart';
import '../models/tup_stok.dart';
import '../models/tup_hareket.dart';
import '../database/database_helper.dart';
import '../theme/app_colors.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dropdown.dart';
import '../widgets/app_appbar.dart';

class TupEkle extends StatefulWidget {
  const TupEkle({super.key});

  @override
  State<TupEkle> createState() => _TupEkleState();
}

class _TupEkleState extends State<TupEkle> {
  String gaz = "Oksijen";
  final adetController = TextEditingController();

  Future<void> stokEkle() async {
    int eklenecekAdet = int.tryParse(adetController.text) ?? 0;

    if (eklenecekAdet <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen geçerli bir adet girin")),
      );
      return;
    }

    TupStok? mevcutStok;

    for (var stok in tupStoklari) {
      if (stok.gaz == gaz) {
        mevcutStok = stok;
        break;
      }
    }

    if (mevcutStok == null) {
      await DatabaseHelper.instance.insertTupStok(
        TupStok(gaz: gaz, depoda: eklenecekAdet, musteride: 0),
      );

      tupStoklari = await DatabaseHelper.instance.getTupStoklari();
    } else {
      mevcutStok.depoda += eklenecekAdet;

      await DatabaseHelper.instance.updateTupStok(mevcutStok);

      tupStoklari = await DatabaseHelper.instance.getTupStoklari();
    }
    final hareket = TupHareket(
      gaz: gaz,
      islem: "Stok Eklendi",
      musteri: "-",
      adet: eklenecekAdet,
      tarih: DateTime.now().toString().substring(0, 16),
    );

    await DatabaseHelper.instance.insertTupHareket(hareket);
    tupHareketleri = await DatabaseHelper.instance.getTupHareketleri();

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
  title: "Stok Ekle",
),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),

        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppDropdown(
              label: "Gaz / Tüp Türü",
              value: gaz,
              items: gazListesi,
              onChanged: (value) {
                setState(() {
                  gaz = value!;
                });
              },
            ),

            const SizedBox(height: 15),

            TextField(
              controller: adetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Depoya Eklenecek Tüp Adedi",
                prefixIcon: Icon(Icons.inventory_2),
              ),
            ),
            const SizedBox(height: 30),

            AppButton(
              text: "Stok Ekle",
              icon: Icons.add_box,
              onPressed: stokEkle,
            ),
          ],
        ),
      ),
    );
  }
}
