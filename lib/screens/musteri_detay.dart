import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/musteri.dart';
import '../models/cari_hareket.dart';
import 'musteri_duzenle.dart';
import '../theme/app_colors.dart';
import '../widgets/app_appbar.dart';

class MusteriDetay extends StatefulWidget {
  final Musteri musteri;

  const MusteriDetay({super.key, required this.musteri});

  @override
  State<MusteriDetay> createState() => _MusteriDetayState();
}

class _MusteriDetayState extends State<MusteriDetay> {
  List<CariHareket> cariHareketler = [];
  List<Map<String, dynamic>> musteriTupTakip = [];

  @override
  void initState() {
    super.initState();
    verileriGetir();
  }

  Future<void> verileriGetir() async {
    final db = DatabaseHelper.instance;

    final gelenCariHareketler = await db.getCariHareketler();
    final gelenTupTakip = await db.getMusteriTupTakip();

    setState(() {
      cariHareketler = gelenCariHareketler
          .where((h) => h.musteri == widget.musteri.firmaAdi)
          .toList()
          .reversed
          .toList();

      musteriTupTakip = gelenTupTakip
          .where(
            (t) =>
                t["musteri"] == widget.musteri.firmaAdi &&
                (int.tryParse(t["adet"].toString()) ?? 0) > 0,
          )
          .toList();
    });
  }

  double toplamIslem() {
    double toplam = 0;
    for (var hareket in cariHareketler) {
      toplam += hareket.borc;
    }
    return toplam;
  }

  double toplamTahsilat() {
    double toplam = 0;
    for (var hareket in cariHareketler) {
      toplam += hareket.alacak;
    }
    return toplam;
  }

  double kalanBorc() {
    final kalan = toplamIslem() - toplamTahsilat();
    return kalan < 0 ? 0 : kalan;
  }

  String musteridekiTupler() {
    final sonuc = musteriTupTakip
        .map((t) => "${t["gaz"]}: ${t["adet"]} adet")
        .join("\n");

    return sonuc.isEmpty ? "Müşteride tüp bulunmuyor." : sonuc;
  }

  Widget bilgiSatiri(String baslik, String deger) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              baslik,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(deger.isEmpty ? "-" : deger)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final musteri = widget.musteri;

    return Scaffold(
    appBar: AppAppBar(
  title: musteri.firmaAdi,
  actions: [
    IconButton(
      icon: const Icon(Icons.edit),
      onPressed: () async {
        final sonuc = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MusteriDuzenle(musteri: musteri),
          ),
        );

        if (sonuc == true) {
          Navigator.pop(context, true);
        }
      },
    ),
    IconButton(
      icon: const Icon(Icons.delete),
      onPressed: () async {
        final onay = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text("Müşteri Sil"),
              content: const Text(
                "Bu müşteriyi silmek istediğine emin misin?",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("Vazgeç"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("Sil"),
                ),
              ],
            );
          },
        );

        if (onay == true) {
          await DatabaseHelper.instance.deleteMusteri(musteri.id!);
          Navigator.pop(context, true);
        }
      },
    ),
  ],
),
     body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.blueSoft,
                        child: Icon(Icons.business, color: AppColors.blue),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          musteri.firmaAdi,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  bilgiSatiri("Ünvan", musteri.unvan),
                  bilgiSatiri("Yetkili", musteri.yetkili),
                  bilgiSatiri("Telefon", musteri.telefon),
                  bilgiSatiri("2. Telefon", musteri.ikinciTelefon),
                  bilgiSatiri("Vergi Dairesi", musteri.vergiDairesi),
                  bilgiSatiri("Vergi No", musteri.vergiNo),
                  bilgiSatiri("Adres", musteri.adres),
                  bilgiSatiri("E-posta", musteri.email),
                  bilgiSatiri("Not", musteri.not),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.greenSoft,
                  child: Icon(
                    Icons.account_balance_wallet,
                    color: AppColors.green,
                  ),
                ),
                title: const Text(
                  "Cari Durum",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Toplam İşlem: ${toplamIslem()} TL\n"
                  "Toplam Alınan: ${toplamTahsilat()} TL\n"
                  "Kalan Borç: ${kalanBorc()} TL",
                ),
              ),
            ),

            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.blueSoft,
                  child: Icon(Icons.propane, color: AppColors.blue),
                ),
                title: const Text(
                  "Müşterideki Tüpler",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(musteridekiTupler()),
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              "Cari Hareketler",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 8),

            if (cariHareketler.isEmpty)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text("Bu müşteriye ait cari hareket bulunmuyor."),
                ),
              ),

            ...cariHareketler.map((hareket) {
              final tahsilatHareketi = hareket.hareketTuru == "Tahsilat";
              final borcHareketi = !tahsilatHareketi;

              final kronolojikListe = cariHareketler.reversed.toList();

              double oncekiBorc = 0;

              for (var h in kronolojikListe) {
                if (h == hareket) break;

                oncekiBorc += h.borc;
                oncekiBorc -= h.alacak;

                if (oncekiBorc < 0) oncekiBorc = 0;
              }

              double kalanBorc = tahsilatHareketi
                  ? oncekiBorc - hareket.alacak
                  : hareket.borc - hareket.alacak;

              if (kalanBorc < 0) kalanBorc = 0;

              final renk = tahsilatHareketi ? AppColors.green : AppColors.red;
              final softRenk = tahsilatHareketi
                  ? AppColors.greenSoft
                  : AppColors.redSoft;

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: softRenk,
                    child: Icon(
                      tahsilatHareketi ? Icons.payments : Icons.receipt_long,
                      color: renk,
                    ),
                  ),
                  title: Text(
                    hareket.hareketTuru,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  subtitle: Text(
                    "Açıklama: ${hareket.aciklama.isEmpty ? "-" : hareket.aciklama}\n"
                    "${tahsilatHareketi ? "Borç: $oncekiBorc TL\n" : ""}"
                    "${borcHareketi ? "İşlem Tutarı: ${hareket.borc} TL\n" : ""}"
                    "Alınan: ${hareket.alacak} TL\n"
                    "Kalan Borç: $kalanBorc TL\n"
                    "Tarih: ${hareket.tarih}",
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      height: 1.35,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
