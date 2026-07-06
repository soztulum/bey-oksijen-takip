import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/musteri.dart';
import '../models/tahsilat.dart';
import '../models/cari_hareket.dart';
import '../theme/app_colors.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dropdown.dart';
import '../widgets/app_textfield.dart';
import '../widgets/app_appbar.dart';

class TahsilatEkle extends StatefulWidget {
  const TahsilatEkle({super.key});

  @override
  State<TahsilatEkle> createState() => _TahsilatEkleState();
}

class _TahsilatEkleState extends State<TahsilatEkle> {
  List<Musteri> musteriler = [];

  String? seciliMusteri;
  String odemeSekli = "Nakit";

  final tutarController = TextEditingController();
  final aciklamaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    verileriGetir();
  }

  Future<void> verileriGetir() async {
    final gelenMusteriler = await DatabaseHelper.instance.getMusteriler();

    setState(() {
      musteriler = gelenMusteriler;
    });
  }

  Future<double> toplamBorc(String firmaAdi) async {
    final hareketler = await DatabaseHelper.instance.getCariHareketler();

    double borc = 0;
    double alacak = 0;

    for (var hareket in hareketler) {
      if (hareket.musteri == firmaAdi) {
        borc += hareket.borc;
        alacak += hareket.alacak;
      }
    }

    final kalan = borc - alacak;
    return kalan < 0 ? 0 : kalan;
  }

  Future<void> tahsilEt() async {
    double tutar = double.tryParse(tutarController.text) ?? 0;

    if (seciliMusteri == null || tutar <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen müşteri ve tutar girin")),
      );
      return;
    }

    final mevcutBorc = await toplamBorc(seciliMusteri!);

    if (tutar > mevcutBorc) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Tahsilat borçtan fazla olamaz. Borç: $mevcutBorc TL"),
        ),
      );
      return;
    }

    await DatabaseHelper.instance.insertTahsilat(
      Tahsilat(
        musteri: seciliMusteri!,
        tutar: tutar,
        odemeSekli: odemeSekli,
        aciklama: aciklamaController.text,
        tarih: DateTime.now().toString().substring(0, 16),
      ),
    );

    await DatabaseHelper.instance.insertCariHareket(
      CariHareket(
        musteri: seciliMusteri!,
        hareketTuru: "Tahsilat",
        aciklama: "$odemeSekli - ${aciklamaController.text}",
        borc: 0,
        alacak: tutar,
        tarih: DateTime.now().toString().substring(0, 16),
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: const AppAppBar(
  title: "Tahsilat",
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

            if (seciliMusteri != null)
              FutureBuilder<double>(
                future: toplamBorc(seciliMusteri!),
                builder: (context, snapshot) {
                  final borc = snapshot.data ?? 0;

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.warning, color: Colors.red),
                      title: const Text("Mevcut Borç"),
                      trailing: Text(
                        "$borc TL",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 15),

            AppTextField(
              controller: tutarController,
              label: "Alınan Tutar",
              icon: Icons.payments,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 15),

          AppDropdown(
  label: "Ödeme Şekli",
  value: odemeSekli,
  items: const [
    "Nakit",
    "Kredi Kartı",
    "Havale/EFT",
    "Çek",
    "Senet",
  ],
  onChanged: (value) {
    setState(() {
      odemeSekli = value!;
    });
  },
),
            const SizedBox(height: 15),

            AppTextField(
              controller: aciklamaController,
              label: "Açıklama",
              icon: Icons.note,
              maxLines: 3,
            ),

            const SizedBox(height: 25),

           AppButton(
  text: "Tahsilatı Kaydet",
  icon: Icons.save,
  onPressed: tahsilEt,
),
          ],
        ),
      ),
    );
  }
}
