import 'package:flutter/material.dart';
import '../data/veriler.dart';
import '../models/musteri.dart';
import '../database/database_helper.dart';
import '../theme/app_colors.dart';
import '../widgets/app_textfield.dart';
import '../widgets/app_button.dart';
import '../widgets/app_appbar.dart';

class MusteriEkle extends StatefulWidget {
  const MusteriEkle({super.key});

  @override
  State<MusteriEkle> createState() => _MusteriEkleState();
}

class _MusteriEkleState extends State<MusteriEkle> {
  final firmaAdi = TextEditingController();
  final unvan = TextEditingController();
  final yetkili = TextEditingController();
  final telefon = TextEditingController();
  final ikinciTelefon = TextEditingController();
  final vergiDairesi = TextEditingController();
  final vergiNo = TextEditingController();
  final adres = TextEditingController();
  final email = TextEditingController();
  final not = TextEditingController();

  Future<void> kaydet() async {
    if (firmaAdi.text.isEmpty || yetkili.text.isEmpty || telefon.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Firma ismi, yetkili kişi ve telefon zorunludur"),
        ),
      );
      return;
    }

  final yeniMusteri = Musteri(
  firmaAdi: firmaAdi.text,
  unvan: unvan.text,
  yetkili: yetkili.text,
  telefon: telefon.text,
  ikinciTelefon: ikinciTelefon.text,
  vergiDairesi: vergiDairesi.text,
  vergiNo: vergiNo.text,
  adres: adres.text,
  email: email.text,
  not: not.text,
);

await DatabaseHelper.instance.insertMusteri(yeniMusteri);

musteriler = await DatabaseHelper.instance.getMusteriler();

Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
  title: "Müşteri Listesi",
),
      body: Container(
  decoration: const BoxDecoration(
    gradient: AppColors.pageGradient,
  ),
  child: ListView(
    padding: const EdgeInsets.all(20),
    children: [
      AppTextField(
        controller: firmaAdi,
        label: "Firma İsmi *",
        icon: Icons.business,
      ),
      AppTextField(
        controller: unvan,
        label: "Müşteri Ünvanı",
        icon: Icons.badge,
      ),
      AppTextField(
        controller: yetkili,
        label: "Yetkili Kişi *",
        icon: Icons.person,
      ),
      AppTextField(
        controller: telefon,
        label: "Telefon *",
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
      ),
      AppTextField(
        controller: ikinciTelefon,
        label: "İkinci Telefon",
        icon: Icons.phone_android,
        keyboardType: TextInputType.phone,
      ),
      AppTextField(
        controller: vergiDairesi,
        label: "Vergi Dairesi",
        icon: Icons.account_balance,
      ),
      AppTextField(
        controller: vergiNo,
        label: "Vergi Numarası",
        icon: Icons.numbers,
        keyboardType: TextInputType.number,
      ),
      AppTextField(
        controller: adres,
        label: "Adres",
        icon: Icons.location_on,
        maxLines: 2,
      ),
      AppTextField(
        controller: email,
        label: "E-posta",
        icon: Icons.email,
        keyboardType: TextInputType.emailAddress,
      ),
      AppTextField(
        controller: not,
        label: "Not",
        icon: Icons.note,
        maxLines: 3,
      ),

      const SizedBox(height: 10),

      AppButton(
        text: "Müşteriyi Kaydet",
        icon: Icons.save,
        onPressed: kaydet,
      ),
    ],
  ),
),
      
      );
  }
}