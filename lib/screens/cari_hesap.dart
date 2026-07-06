import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/musteri.dart';
import '../models/cari_hareket.dart';
import 'musteri_detay.dart';
import '../theme/app_colors.dart';
import '../widgets/app_appbar.dart';

class CariHesap extends StatefulWidget {
  const CariHesap({super.key});

  @override
  State<CariHesap> createState() => _CariHesapState();
}

class _CariHesapState extends State<CariHesap> {
  final aramaController = TextEditingController();

  List<Musteri> musteriler = [];
  List<CariHareket> cariHareketler = [];
  List<Map<String, dynamic>> musteriTupTakip = [];

  @override
  void initState() {
    super.initState();
    verileriGetir();
  }

  Future<void> verileriGetir() async {
    final db = DatabaseHelper.instance;

    final gelenMusteriler = await db.getMusteriler();
    final gelenCariHareketler = await db.getCariHareketler();
    final gelenTupTakip = await db.getMusteriTupTakip();

    setState(() {
      musteriler = gelenMusteriler;
      cariHareketler = gelenCariHareketler;
      musteriTupTakip = gelenTupTakip;
    });
  }

  double toplamTutar(String firmaAdi) {
    double toplam = 0;

    for (var hareket in cariHareketler) {
      if (hareket.musteri == firmaAdi) {
        toplam += hareket.borc;
      }
    }

    return toplam;
  }

  double tahsilEdilen(String firmaAdi) {
    double toplam = 0;

    for (var hareket in cariHareketler) {
      if (hareket.musteri == firmaAdi) {
        toplam += hareket.alacak;
      }
    }

    return toplam;
  }

  double kalanBorc(String firmaAdi) {
    final borc = toplamTutar(firmaAdi) - tahsilEdilen(firmaAdi);
    return borc < 0 ? 0 : borc;
  }

  String musteridekiTupler(String firmaAdi) {
    final sonuc = musteriTupTakip
        .where(
          (t) =>
              t["musteri"] == firmaAdi &&
              (int.tryParse(t["adet"].toString()) ?? 0) > 0,
        )
        .map((t) => "${t["gaz"]}: ${t["adet"]} adet")
        .join("\n");

    return sonuc.isEmpty ? "Müşteride tüp yok" : sonuc;
  }

  List<Musteri> filtreliMusteriler() {
    final arama = aramaController.text.toLowerCase();

    return musteriler.where((musteri) {
      return musteri.firmaAdi.toLowerCase().contains(arama) ||
          musteri.yetkili.toLowerCase().contains(arama) ||
          musteri.telefon.toLowerCase().contains(arama);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final liste = filtreliMusteriler();

    return Scaffold(
      appBar: const AppAppBar(
  title: "Cari Hesap",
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
            labelText: "Firma, yetkili veya telefon ara",
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (_) {
            setState(() {});
          },
        ),

        const SizedBox(height: 12),

        Expanded(
          child: ListView.builder(
            itemCount: liste.length,
            itemBuilder: (context, index) {
              final musteri = liste[index];
              final borc = kalanBorc(musteri.firmaAdi);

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
                      Icons.account_balance_wallet,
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
                      "Toplam İşlem: ${toplamTutar(musteri.firmaAdi)} TL\n"
                      "Toplam Alınan: ${tahsilEdilen(musteri.firmaAdi)} TL\n"
                      "Kalan Borç: ${kalanBorc(musteri.firmaAdi)} TL\n\n"
                      "Müşterideki Tüpler:\n${musteridekiTupler(musteri.firmaAdi)}",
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