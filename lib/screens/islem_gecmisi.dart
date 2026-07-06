import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/cari_hareket.dart';
import '../theme/app_colors.dart';
import '../widgets/app_appbar.dart';

class IslemGecmisi extends StatefulWidget {
  const IslemGecmisi({super.key});

  @override
  State<IslemGecmisi> createState() => _IslemGecmisiState();
}

class _IslemGecmisiState extends State<IslemGecmisi> {
  final aramaController = TextEditingController();
  String filtre = "Tümü";

  List<CariHareket> hareketler = [];

  @override
  void initState() {
    super.initState();
    verileriGetir();
  }

  Future<void> verileriGetir() async {
    final gelenHareketler = await DatabaseHelper.instance.getCariHareketler();

    setState(() {
      hareketler = gelenHareketler.reversed.toList();
    });
  }

  List<CariHareket> filtreliHareketler() {
    return hareketler.where((hareket) {
      final arama = aramaController.text.toLowerCase();
      final kalanBorc = hareket.borc - hareket.alacak;

      final aramaUygun =
          hareket.musteri.toLowerCase().contains(arama) ||
          hareket.aciklama.toLowerCase().contains(arama) ||
          hareket.hareketTuru.toLowerCase().contains(arama);

      final filtreUygun =
          filtre == "Tümü" ||
          hareket.hareketTuru == filtre ||
          (filtre == "Borçta Olanlar" &&
              hareket.borc > 0 &&
              kalanBorc > 0) ||
          (filtre == "Tam Ödenenler" &&
              hareket.borc > 0 &&
              kalanBorc <= 0);

      return aramaUygun && filtreUygun;
    }).toList();
  }

  Future<void> islemSil(CariHareket hareket) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("İşlemi Sil"),
          content: const Text(
            "Bu işlem silinsin mi? Bağlı stok ve cari bilgiler geri alınacak.",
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

    if (onay != true) return;

    if (hareket.hareketTuru == "Tahsilat") {
      await DatabaseHelper.instance.deleteTahsilatByValues(
        musteri: hareket.musteri,
        tutar: hareket.alacak,
        tarih: hareket.tarih,
      );

      await DatabaseHelper.instance.deleteCariHareket(hareket.id!);
      await verileriGetir();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tahsilat silindi")),
      );

      return;
    }

    final parcalar = hareket.aciklama.split("-");
    final gaz = parcalar.isNotEmpty ? parcalar[0].trim() : "";

    int adet = 0;
    if (parcalar.length > 1) {
      final eslesme = RegExp(r'\d+').firstMatch(parcalar[1]);
      adet = int.tryParse(eslesme?.group(0) ?? "0") ?? 0;
    }

    if (hareket.hareketTuru == "Tüp Satış") {
      final stoklar = await DatabaseHelper.instance.getTupStoklari();
      final takipler = await DatabaseHelper.instance.getMusteriTupTakip();

      final stokIndex = stoklar.indexWhere((s) => s.gaz == gaz);

      if (stokIndex != -1) {
        final stok = stoklar[stokIndex];

        stok.depoda += adet;
        stok.musteride -= adet;

        if (stok.musteride < 0) stok.musteride = 0;

        await DatabaseHelper.instance.updateTupStok(stok);
      }

      final takipIndex = takipler.indexWhere(
        (t) => t["musteri"] == hareket.musteri && t["gaz"] == gaz,
      );

      if (takipIndex != -1) {
        final takip = takipler[takipIndex];

        int mevcutAdet = int.tryParse(takip["adet"].toString()) ?? 0;
        mevcutAdet -= adet;

        if (mevcutAdet < 0) mevcutAdet = 0;

        await DatabaseHelper.instance.updateMusteriTupTakip(
          takip["id"],
          {
            "musteri": takip["musteri"],
            "gaz": takip["gaz"],
            "adet": mevcutAdet,
          },
        );
      }

      await DatabaseHelper.instance.deleteTupHareketByValues(
        musteri: hareket.musteri,
        gaz: gaz,
        adet: adet,
        islem: "Satış",
      );
    }

    await DatabaseHelper.instance.deleteIslemByValues(
      musteri: hareket.musteri,
      islemTuru: hareket.hareketTuru,
      gaz: gaz,
      adet: adet,
    );

    await DatabaseHelper.instance.deleteCariHareket(hareket.id!);

    await verileriGetir();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("İşlem silindi")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final liste = filtreliHareketler();

    return Scaffold(
      appBar: const AppAppBar(title: "İşlem Geçmişi"),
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
                  labelText: "Müşteri, işlem veya açıklama ara",
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) {
                  setState(() {});
                },
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: filtre,
                decoration: const InputDecoration(
                  labelText: "İşlem Türü",
                ),
                items: const [
                  DropdownMenuItem(value: "Tümü", child: Text("Tümü")),
                  DropdownMenuItem(value: "Tüp Satış", child: Text("Tüp Satış")),
                  DropdownMenuItem(value: "Tüp Dolum", child: Text("Tüp Dolum")),
                  DropdownMenuItem(value: "Tahsilat", child: Text("Tahsilat")),
                  DropdownMenuItem(
                    value: "Borçta Olanlar",
                    child: Text("Borçta Olanlar"),
                  ),
                  DropdownMenuItem(
                    value: "Tam Ödenenler",
                    child: Text("Tam Ödenenler"),
                  ),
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
                    final hareket = liste[index];

                    final tahsilatMi = hareket.hareketTuru == "Tahsilat";
                    final kalan = hareket.borc - hareket.alacak;

                    final renk = tahsilatMi
                        ? AppColors.green
                        : hareket.hareketTuru == "Tüp Dolum"
                            ? AppColors.blue
                            : AppColors.orange;

                    final softRenk = tahsilatMi
                        ? AppColors.greenSoft
                        : hareket.hareketTuru == "Tüp Dolum"
                            ? AppColors.blueSoft
                            : AppColors.orangeSoft;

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
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: softRenk,
                            child: Icon(
                              tahsilatMi
                                  ? Icons.payments
                                  : hareket.hareketTuru == "Tüp Dolum"
                                      ? Icons.propane
                                      : Icons.shopping_cart,
                              color: renk,
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${hareket.musteri} - ${hareket.hareketTuru}",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Açıklama: ${hareket.aciklama.isEmpty ? "-" : hareket.aciklama}\n"
                                  "${!tahsilatMi ? "İşlem Tutarı: ${hareket.borc} TL\n" : ""}"
                                  "${!tahsilatMi ? "Alınan: ${hareket.alacak} TL\n" : ""}"
                                  "${!tahsilatMi ? "Kalan Borç: ${kalan < 0 ? 0 : kalan} TL\n" : ""}"
                                  "${tahsilatMi ? "Alınan Tutar: ${hareket.alacak} TL\n" : ""}"
                                  "Tarih: ${hareket.tarih}",
                                  style: const TextStyle(
                                    color: AppColors.textGrey,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            onPressed: () => islemSil(hareket),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.red,
                            ),
                          ),
                        ],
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