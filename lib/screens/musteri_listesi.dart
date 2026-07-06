import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/musteri.dart';
import '../models/cari_hareket.dart';
import 'musteri_detay.dart';
import '../theme/app_colors.dart';
import '../widgets/app_appbar.dart';

class MusteriListesi extends StatefulWidget {
  const MusteriListesi({super.key});

  @override
  State<MusteriListesi> createState() => _MusteriListesiState();
}

class _MusteriListesiState extends State<MusteriListesi> {
  final aramaController = TextEditingController();
  String filtre = "Tümü";

  List<Musteri> musteriler = [];
  List<CariHareket> cariHareketler = [];

  @override
  void initState() {
    super.initState();
    verileriGetir();
  }

  Future<void> verileriGetir() async {
    final db = DatabaseHelper.instance;

    final gelenMusteriler = await db.getMusteriler();
    final gelenCariHareketler = await db.getCariHareketler();

    setState(() {
      musteriler = gelenMusteriler;
      cariHareketler = gelenCariHareketler;
    });
  }

  double toplamBorc(String firmaAdi) {
    double borc = 0;
    double alacak = 0;

    for (var hareket in cariHareketler) {
      if (hareket.musteri == firmaAdi) {
        borc += hareket.borc;
        alacak += hareket.alacak;
      }
    }

    final kalan = borc - alacak;
    return kalan < 0 ? 0 : kalan;
  }

  double toplamOdeme(String firmaAdi) {
    double toplam = 0;

    for (var hareket in cariHareketler) {
      if (hareket.musteri == firmaAdi) {
        toplam += hareket.alacak;
      }
    }

    return toplam;
  }

  List<Musteri> filtreliMusteriler() {
    return musteriler.where((musteri) {
      final arama = aramaController.text.toLowerCase();

      final aramaUygun =
          musteri.firmaAdi.toLowerCase().contains(arama) ||
          musteri.yetkili.toLowerCase().contains(arama) ||
          musteri.telefon.toLowerCase().contains(arama);

      final borc = toplamBorc(musteri.firmaAdi);

      final filtreUygun =
          filtre == "Tümü" ||
          (filtre == "Borçlu" && borc > 0) ||
          (filtre == "Borçsuz" && borc == 0);

      return aramaUygun && filtreUygun;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final liste = filtreliMusteriler();

    return Scaffold(
     appBar: const AppAppBar(
  title: "Müşteri Listesi",
),
      body: Container(
  decoration: const BoxDecoration(
    gradient: AppColors.pageGradient,
  ),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        TextField(
          controller: aramaController,
          decoration: const InputDecoration(
            labelText: "Müşteri ara...",
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (_) {
            setState(() {});
          },
        ),

        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          initialValue: filtre,
          decoration: const InputDecoration(
            labelText: "Filtre",
          ),
          items: const [
            DropdownMenuItem(value: "Tümü", child: Text("Tümü")),
            DropdownMenuItem(value: "Borçlu", child: Text("Borçlu")),
            DropdownMenuItem(value: "Borçsuz", child: Text("Borçsuz")),
          ],
          onChanged: (value) {
            setState(() {
              filtre = value!;
            });
          },
        ),

        const SizedBox(height: 12),

        Expanded(
          child: ListView.builder(
            itemCount: liste.length,
            itemBuilder: (context, index) {
              final musteri = liste[index];
              final borc = toplamBorc(musteri.firmaAdi);
              final odeme = toplamOdeme(musteri.firmaAdi);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 26,
                    backgroundColor:
                        borc > 0 ? AppColors.redSoft : AppColors.greenSoft,
                    child: Icon(
                      Icons.business,
                      color: borc > 0 ? AppColors.red : AppColors.green,
                    ),
                  ),
                  title: Text(
                    musteri.firmaAdi,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      "Yetkili: ${musteri.yetkili}\n"
                      "Telefon: ${musteri.telefon}\n"
                      "Toplam Alınan: $odeme TL\n"
                      "Kalan Borç: $borc TL",
                      style: const TextStyle(
                        color: AppColors.textGrey,
                        height: 1.35,
                      ),
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.textGrey,
                  ),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MusteriDetay(musteri: musteri),
                      ),
                    );

                    verileriGetir();
                  },
                ),
              );
            },
          ),
        ),
      ],
    ),
  ),
),
         );
  }
}