import 'package:flutter/material.dart';
import '../database/database_helper.dart';

import '../models/musteri.dart';
import '../models/islem.dart';
import '../models/tup_stok.dart';
import '../models/cari_hareket.dart';
import '../theme/app_colors.dart';

import 'musteri_ekle.dart';
import 'musteri_listesi.dart';
import 'islem_ekle.dart';
import 'islem_gecmisi.dart';
import 'tup_ekle.dart';
import 'tup_listesi.dart';
import 'tup_iade.dart';
import 'tup_hareketleri.dart';
import 'cari_hesap.dart';
import 'tahsilat_ekle.dart';
import '../widgets/app_appbar.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  int seciliIndex = 0;

  List<Musteri> musteriler = [];
  List<Islem> islemler = [];
  List<TupStok> tupStoklari = [];
  List<CariHareket> cariHareketler = [];

  @override
  void initState() {
    super.initState();
    verileriGetir();
  }

  Future<void> verileriGetir() async {
    final db = DatabaseHelper.instance;

    final gelenMusteriler = await db.getMusteriler();
    final gelenIslemler = await db.getIslemler();
    final gelenStoklar = await db.getTupStoklari();
    final gelenCari = await db.getCariHareketler();

    setState(() {
      musteriler = gelenMusteriler;
      islemler = gelenIslemler;
      tupStoklari = gelenStoklar;
      cariHareketler = gelenCari;
    });
  }

  double toplamTutar() {
    double toplam = 0;

    for (var hareket in cariHareketler) {
      toplam += hareket.borc;
    }

    return toplam;
  }

  double toplamBorc() {
    double borc = 0;
    double alacak = 0;

    for (var hareket in cariHareketler) {
      borc += hareket.borc;
      alacak += hareket.alacak;
    }

    final kalan = borc - alacak;
    return kalan < 0 ? 0 : kalan;
  }

  int depodakiTup() {
    int toplam = 0;

    for (var stok in tupStoklari) {
      toplam += stok.depoda;
    }

    return toplam;
  }

  int musteridekiTup() {
    int toplam = 0;

    for (var stok in tupStoklari) {
      toplam += stok.musteride;
    }

    return toplam;
  }

  void sayfaAc(Widget sayfa) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => sayfa));

    verileriGetir();
  }

  Widget menuKart(String baslik, String aciklama, IconData icon, Widget sayfa) {
    return AppCard(
      onTap: () => sayfaAc(sayfa),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.blueSoft,
            child: Icon(icon, color: AppColors.blue, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  aciklama,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: AppColors.textGrey,
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title, {String? actionText, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          if (actionText != null)
            InkWell(
              onTap: onTap,
              child: Text(
                actionText,
                style: const TextStyle(
                  color: AppColors.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget dashboardStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Expanded(
      child: AppCard(
        margin: const EdgeInsets.all(6),
        child: Row(
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget quickActionCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget page,
  }) {
    return Expanded(
      child: AppCard(
        onTap: () => sayfaAc(page),
        margin: const EdgeInsets.all(6),
        child: Column(
          children: [
            Icon(icon, color: color, size: 31),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget lastMovementCard() {
    final sonHareketler = cariHareketler.reversed.take(3).toList();

    return AppCard(
      child: Column(
        children: [
          if (sonHareketler.isEmpty)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                "Henüz hareket bulunmuyor.",
                style: TextStyle(color: AppColors.textGrey),
              ),
            ),

          ...sonHareketler.map((hareket) {
            final tahsilatMi = hareket.hareketTuru == "Tahsilat";

            final renk = tahsilatMi
                ? AppColors.green
                : hareket.hareketTuru == "Tüp Dolum"
                ? AppColors.blue
                : AppColors.orange;

            final icon = tahsilatMi
                ? Icons.payments
                : hareket.hareketTuru == "Tüp Dolum"
                ? Icons.propane
                : Icons.receipt_long;

            final tutar = tahsilatMi ? hareket.alacak : hareket.borc;

            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: renk.withOpacity(0.14),
                child: Icon(icon, color: renk),
              ),
              title: Text(
                hareket.hareketTuru,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              subtitle: Text(
                hareket.aciklama.isEmpty ? hareket.musteri : hareket.aciklama,
                style: const TextStyle(color: AppColors.textGrey),
              ),
              trailing: Text(
                "₺$tutar",
                style: TextStyle(fontWeight: FontWeight.bold, color: renk),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget dashboard() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.pageGradient),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 22,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hoş geldin Patron 👋",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Ahmet Muhammet Öztulum",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.eco,
                  color: AppColors.green.withOpacity(0.9),
                  size: 54,
                ),
              ],
            ),
          ),

          sectionTitle("Genel Durum"),

          Row(
            children: [
              dashboardStatCard(
                title: "Toplam Müşteri",
                value: musteriler.length.toString(),
                icon: Icons.people,
                color: AppColors.green,
                subtitle: "Tüm müşteriler",
              ),
              dashboardStatCard(
                title: "Tüpler Depoda",
                value: depodakiTup().toString(),
                icon: Icons.inventory_2,
                color: AppColors.blue,
                subtitle: "Toplam stok",
              ),
            ],
          ),

          Row(
            children: [
              dashboardStatCard(
                title: "Tahsilatlar",
                value: "₺${toplamTutar() - toplamBorc()}",
                icon: Icons.payments,
                color: AppColors.turquoise,
                subtitle: "Toplam alınan",
              ),
              dashboardStatCard(
                title: "Borçlar",
                value: "₺${toplamBorc()}",
                icon: Icons.warning_amber,
                color: AppColors.red,
                subtitle: "Toplam borç",
              ),
            ],
          ),

          sectionTitle("Hızlı İşlemler"),

          Row(
            children: [
              quickActionCard(
                title: "Müşteri Ekle",
                icon: Icons.person_add,
                color: AppColors.blue,
                page: const MusteriEkle(),
              ),
              quickActionCard(
                title: "Tüp İşlemi",
                icon: Icons.propane,
                color: AppColors.green,
                page: const IslemEkle(),
              ),
              quickActionCard(
                title: "Tahsilat Ekle",
                icon: Icons.account_balance_wallet,
                color: AppColors.turquoise,
                page: const TahsilatEkle(),
              ),
              quickActionCard(
                title: "Raporlar",
                icon: Icons.assessment,
                color: AppColors.orange,
                page: const CariHesap(),
              ),
            ],
          ),

          sectionTitle(
            "Son Hareketler",
            actionText: "Tümünü Gör",
            onTap: () => sayfaAc(const IslemGecmisi()),
          ),

          lastMovementCard(),
        ],
      ),
    );
  }

  Widget musteriSayfasi() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        menuKart(
          "Müşteri Ekle",
          "Yeni müşteri kaydı oluştur",
          Icons.person_add,
          const MusteriEkle(),
        ),
        menuKart(
          "Müşteri Listesi",
          "Müşteri bilgileri, borç ve tüp detayları",
          Icons.people,
          const MusteriListesi(),
        ),
        menuKart(
          "Tüp İşlemi Ekle",
          "Tüp dolum veya tüp satış işlemi",
          Icons.receipt_long,
          const IslemEkle(),
        ),
        menuKart(
          "Tahsilat Yap",
          "Müşteri borcundan ödeme düş",
          Icons.payments,
          const TahsilatEkle(),
        ),
        menuKart(
          "İşlem Geçmişi",
          "Tüm ücret ve dolum işlemlerini görüntüle",
          Icons.history,
          const IslemGecmisi(),
        ),
      ],
    );
  }

  Widget tupSayfasi() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        menuKart(
          "Tüp Stok Ekle",
          "Depoya gaz/tüp adedi ekle",
          Icons.add_box,
          const TupEkle(),
        ),
        menuKart(
          "Tüp Stok Listesi",
          "Depoda ve müşteride olan tüpleri gör",
          Icons.inventory,
          const TupListesi(),
        ),
        menuKart(
          "Tüp İade Al",
          "Müşteriden tüp iadesi al",
          Icons.assignment_return,
          const TupIade(),
        ),
        menuKart(
          "Tüp Hareketleri",
          "Satış, iade ve stok geçmişini görüntüle",
          Icons.timeline,
          const TupHareketleri(),
        ),
      ],
    );
  }

  Widget raporSayfasi() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        menuKart(
          "Cari Hesap",
          "Müşteri bazlı borç, tahsilat ve tüp durumu",
          Icons.account_balance_wallet,
          const CariHesap(),
        ),
        menuKart(
          "İşlem Geçmişi",
          "Tüm finansal işlemleri incele",
          Icons.receipt,
          const IslemGecmisi(),
        ),
        menuKart(
          "Tüp Hareketleri",
          "Tüp satış ve iade geçmişini incele",
          Icons.timeline,
          const TupHareketleri(),
        ),
      ],
    );
  }

  Widget aktifSayfa() {
    if (seciliIndex == 0) return dashboard();
    if (seciliIndex == 1) return musteriSayfasi();
    if (seciliIndex == 2) return tupSayfasi();
    return raporSayfasi();
  }

  String baslik() {
    if (seciliIndex == 0) return "Ana Sayfa";
    if (seciliIndex == 1) return "Müşteriler";
    if (seciliIndex == 2) return "Tüpler";
    return "Raporlar";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
  title: "Bey Oksijen Takip",
),
      body: aktifSayfa(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: seciliIndex,
        selectedItemColor: const Color(0xFF73BF44),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            seciliIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Ana Sayfa",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Müşteri"),
          BottomNavigationBarItem(icon: Icon(Icons.propane), label: "Tüp"),
          BottomNavigationBarItem(icon: Icon(Icons.assessment), label: "Rapor"),
        ],
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border, width: 0.7),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        margin: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(
                subtitle!,
                style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
