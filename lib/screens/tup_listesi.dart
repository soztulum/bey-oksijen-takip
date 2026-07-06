import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/tup_stok.dart';
import '../theme/app_colors.dart';
import '../widgets/app_appbar.dart';

class TupListesi extends StatefulWidget {
  const TupListesi({super.key});

  @override
  State<TupListesi> createState() => _TupListesiState();
}

class _TupListesiState extends State<TupListesi> {
  final aramaController = TextEditingController();

  String filtre = "Tümü";
  List<TupStok> tupStoklari = [];

  @override
  void initState() {
    super.initState();
    verileriGetir();
  }

  Future<void> verileriGetir() async {
    final gelenStoklar = await DatabaseHelper.instance.getTupStoklari();

    setState(() {
      tupStoklari = gelenStoklar;
    });
  }

  int toplamDepoda() {
    int toplam = 0;

    for (var stok in tupStoklari) {
      toplam += stok.depoda;
    }

    return toplam;
  }

  int toplamMusteride() {
    int toplam = 0;

    for (var stok in tupStoklari) {
      toplam += stok.musteride;
    }

    return toplam;
  }

  List<TupStok> filtreliStoklar() {
    return tupStoklari.where((stok) {
      final gaz = stok.gaz.toLowerCase();
      final arama = aramaController.text.toLowerCase();

      final aramaUygun = gaz.contains(arama);

      final filtreUygun =
          filtre == "Tümü" ||
          (filtre == "Depoda" && stok.depoda > 0) ||
          (filtre == "Müşteride" && stok.musteride > 0);

      return aramaUygun && filtreUygun;
    }).toList();
  }

 Future<void> stokSil(stok) async {
  final onay = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Stok Kaydını Sil"),
        content: Text(
          "${stok.gaz} stok kaydı silinsin mi?\n\n"
          "Depodaki ve müşterideki bu gaz stok bilgisi de silinir.",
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
    await DatabaseHelper.instance.deleteTupStok(stok.id!);
    await verileriGetir();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Stok kaydı silindi")),
    );
  }
}  @override
  Widget build(BuildContext context) {
    final liste = filtreliStoklar();

    return Scaffold(
      appBar: const AppAppBar(title: "Tüp Stok Listesi"),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(22),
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
                    const CircleAvatar(
                      backgroundColor: AppColors.blueSoft,
                      child: Icon(Icons.inventory_2, color: AppColors.blue),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        "Depoda: ${toplamDepoda()} tüp\n"
                        "Müşteride: ${toplamMusteride()} tüp\n"
                        "Toplam: ${toplamDepoda() + toplamMusteride()} tüp",
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              TextField(
                controller: aramaController,
                decoration: const InputDecoration(
                  labelText: "Gaz / tüp türü ara",
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) {
                  setState(() {});
                },
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: filtre,
                decoration: const InputDecoration(labelText: "Filtre"),
                items: const [
                  DropdownMenuItem(value: "Tümü", child: Text("Tümü")),
                  DropdownMenuItem(
                    value: "Depoda",
                    child: Text("Depoda olanlar"),
                  ),
                  DropdownMenuItem(
                    value: "Müşteride",
                    child: Text("Müşteride olanlar"),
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
                    final stok = liste[index];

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
                            backgroundColor: stok.depoda > 0
                                ? AppColors.greenSoft
                                : AppColors.orangeSoft,
                            child: Icon(
                              Icons.propane,
                              color: stok.depoda > 0
                                  ? AppColors.green
                                  : AppColors.orange,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stok.gaz,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Depoda: ${stok.depoda}\n"
                                  "Müşteride: ${stok.musteride}\n"
                                  "Toplam: ${stok.depoda + stok.musteride}",
                                  style: const TextStyle(
                                    color: AppColors.textGrey,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.red,
                            ),
                            onPressed: () => stokSil(stok),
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
