import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/musteri.dart';

class MusteriDuzenle extends StatefulWidget {
  final Musteri musteri;

  const MusteriDuzenle({
    super.key,
    required this.musteri,
  });

  @override
  State<MusteriDuzenle> createState() => _MusteriDuzenleState();
}

class _MusteriDuzenleState extends State<MusteriDuzenle> {
  late TextEditingController firmaAdi;
  late TextEditingController unvan;
  late TextEditingController yetkili;
  late TextEditingController telefon;
  late TextEditingController ikinciTelefon;
  late TextEditingController vergiDairesi;
  late TextEditingController vergiNo;
  late TextEditingController adres;
  late TextEditingController email;
  late TextEditingController not;

  @override
  void initState() {
    super.initState();

    firmaAdi = TextEditingController(text: widget.musteri.firmaAdi);
    unvan = TextEditingController(text: widget.musteri.unvan);
    yetkili = TextEditingController(text: widget.musteri.yetkili);
    telefon = TextEditingController(text: widget.musteri.telefon);
    ikinciTelefon = TextEditingController(text: widget.musteri.ikinciTelefon);
    vergiDairesi = TextEditingController(text: widget.musteri.vergiDairesi);
    vergiNo = TextEditingController(text: widget.musteri.vergiNo);
    adres = TextEditingController(text: widget.musteri.adres);
    email = TextEditingController(text: widget.musteri.email);
    not = TextEditingController(text: widget.musteri.not);
  }

  Widget alan({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon == null ? null : Icon(icon),
        ),
      ),
    );
  }

  Future<void> kaydet() async {
    if (firmaAdi.text.isEmpty || yetkili.text.isEmpty || telefon.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Firma ismi, yetkili kişi ve telefon zorunludur"),
        ),
      );
      return;
    }

    final guncelMusteri = Musteri(
      id: widget.musteri.id,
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

    await DatabaseHelper.instance.updateMusteri(guncelMusteri);

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Müşteri Düzenle"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          alan(controller: firmaAdi, label: "Firma İsmi *", icon: Icons.business),
          alan(controller: unvan, label: "Müşteri Ünvanı", icon: Icons.badge),
          alan(controller: yetkili, label: "Yetkili Kişi *", icon: Icons.person),
          alan(
            controller: telefon,
            label: "Telefon *",
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
          ),
          alan(
            controller: ikinciTelefon,
            label: "İkinci Telefon",
            icon: Icons.phone_android,
            keyboardType: TextInputType.phone,
          ),
          alan(controller: vergiDairesi, label: "Vergi Dairesi", icon: Icons.account_balance),
          alan(
            controller: vergiNo,
            label: "Vergi Numarası",
            icon: Icons.numbers,
            keyboardType: TextInputType.number,
          ),
          alan(controller: adres, label: "Adres", icon: Icons.location_on, maxLines: 2),
          alan(
            controller: email,
            label: "E-posta",
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
          ),
          alan(controller: not, label: "Not", icon: Icons.note, maxLines: 3),

          const SizedBox(height: 10),

          ElevatedButton(
            onPressed: kaydet,
            child: const Text("Değişiklikleri Kaydet"),
          ),
        ],
      ),
    );
  }
}