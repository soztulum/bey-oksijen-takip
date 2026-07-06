import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/tup_hareket.dart';
import '../theme/app_colors.dart';
import '../widgets/app_appbar.dart';

class TupHareketleri extends StatefulWidget {
  const TupHareketleri({super.key});

  @override
  State<TupHareketleri> createState() => _TupHareketleriState();
}

class _TupHareketleriState extends State<TupHareketleri> {
  final aramaController = TextEditingController();

  String filtre = "Tümü";
  List<TupHareket> hareketler = [];

  @override
  void initState() {
    super.initState();
    verileriGetir();
  }

  Future<void> verileriGetir() async {
    final gelenHareketler = await DatabaseHelper.instance.getTupHareketleri();

    setState(() {
      hareketler = gelenHareketler.reversed.toList();
    });
  }

  List<TupHareket> filtreliListe() {
    return hareketler.where((hareket) {
      final gaz = hareket.gaz.toLowerCase();
      final musteri = hareket.musteri.toLowerCase();
      final arama = aramaController.text.toLowerCase();

      final aramaUygun = gaz.contains(arama) || musteri.contains(arama);
      final filtreUygun = filtre == "Tümü" || hareket.islem == filtre;

      return aramaUygun && filtreUygun;
    }).toList();
  }

  Color renk(String islem) {
    if (islem == "Satış") return Colors.orange;
    if (islem == "İade") return Colors.green;
    return Colors.blue;
  }

  IconData icon(String islem) {
    if (islem == "Satış") return Icons.shopping_cart;
    if (islem == "İade") return Icons.assignment_return;
    return Icons.add_box;
  }
  Future<void> hareketSil(TupHareket hareket) async {
  final onay = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Hareketi Sil"),
      content: const Text(
        "Bu hareket silinsin mi? Stok bilgileri de geri alınacaktır.",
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
    ),
  );

  if (onay != true) return;

  final stoklar = await DatabaseHelper.instance.getTupStoklari();
  final takipler = await DatabaseHelper.instance.getMusteriTupTakip();

  final stokIndex = stoklar.indexWhere((e) => e.gaz == hareket.gaz);

  if (stokIndex != -1) {
    final stok = stoklar[stokIndex];

    if (hareket.islem == "Satış") {
      stok.depoda += hareket.adet;
      stok.musteride -= hareket.adet;
    } else if (hareket.islem == "İade") {
      stok.depoda -= hareket.adet;
      stok.musteride += hareket.adet;
    } else if (hareket.islem == "Stok Eklendi") {
      stok.depoda -= hareket.adet;
    }

    if (stok.depoda < 0) stok.depoda = 0;
    if (stok.musteride < 0) stok.musteride = 0;

    await DatabaseHelper.instance.updateTupStok(stok);
  }

  final takipIndex = takipler.indexWhere(
    (e) => e["musteri"] == hareket.musteri && e["gaz"] == hareket.gaz,
  );

  if (takipIndex != -1 && hareket.musteri != "-") {
    final takip = takipler[takipIndex];

    int adet = int.parse(takip["adet"].toString());

    if (hareket.islem == "Satış") {
      adet -= hareket.adet;
    } else if (hareket.islem == "İade") {
      adet += hareket.adet;
    }

    if (adet < 0) adet = 0;

    await DatabaseHelper.instance.updateMusteriTupTakip(
      takip["id"],
      {
        "musteri": takip["musteri"],
        "gaz": takip["gaz"],
        "adet": adet,
      },
    );
  }

  await DatabaseHelper.instance.deleteTupHareket(hareket.id!);

  verileriGetir();

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Hareket başarıyla silindi."),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final liste = filtreliListe();

    return Scaffold(
     appBar: const AppAppBar(
  title: "Tüp Hareketleri",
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
            labelText: "Gaz veya müşteri ara",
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
            DropdownMenuItem(value: "Satış", child: Text("Satış")),
            DropdownMenuItem(value: "İade", child: Text("İade")),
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

              final renk = hareket.islem == "Satış"
                  ? AppColors.orange
                  : hareket.islem == "İade"
                      ? AppColors.green
                      : AppColors.blue;

              final softRenk = hareket.islem == "Satış"
                  ? AppColors.orangeSoft
                  : hareket.islem == "İade"
                      ? AppColors.greenSoft
                      : AppColors.blueSoft;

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
        hareket.islem == "Satış"
            ? Icons.shopping_cart
            : hareket.islem == "İade"
                ? Icons.assignment_return
                : Icons.add_box,
        color: renk,
      ),
    ),

    const SizedBox(width: 14),

    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${hareket.gaz} - ${hareket.islem}",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Müşteri: ${hareket.musteri}\n"
            "Adet: ${hareket.adet}\n"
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
      onPressed: () => hareketSil(hareket),
      icon: const Icon(
        Icons.delete_outline,
        color: Colors.red,
      ),
    ),
  ],
)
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