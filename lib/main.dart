import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KemahKita',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      // Agar carousel bisa digeser pakai mouse di web
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      // Di web (layar lebar), tampilkan di dalam bingkai HP
      builder: (context, child) {
        final layar = MediaQuery.of(context);
        if (!kIsWeb || layar.size.width < 600) return child!;
        return PhoneFrame(child: child!);
      },
      home: const LoginPage(),
    );
  }
}

// ================= BINGKAI HP UNTUK WEB =================
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const ukuranHp = Size(390, 844);
    return ColoredBox(
      color: Colors.grey.shade900,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          // Otomatis mengecil kalau jendela browser pendek
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(48),
                border: Border.all(color: Colors.grey.shade700, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: SizedBox.fromSize(
                  size: ukuranHp,
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(size: ukuranHp),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================= HALAMAN LOGIN & DAFTAR =================
// Akun disimpan sementara: email -> password
final Map<String, String> akun = {};

// Akun admin contoh, silakan ganti
const adminEmail = 'admin@kemahkita.com';
const adminPassword = 'admin123';

// Email pengguna yang sedang login
String emailAktif = '';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  bool sembunyi = true;

  bool modeDaftar = false;
  bool modeAdmin = false;
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  void pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  void gantiMode() {
    formKey.currentState!.reset();
    passCtrl.clear();
    setState(() => modeDaftar = !modeDaftar);
  }

  void gantiPeran(bool admin) {
    if (admin == modeAdmin) return;
    formKey.currentState!.reset();
    emailCtrl.clear();
    passCtrl.clear();
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      modeAdmin = admin;
      modeDaftar = false;
    });
  }

  void kirim() {
    if (!formKey.currentState!.validate()) return;
    final email = emailCtrl.text.trim().toLowerCase();
    final password = passCtrl.text;

    if (modeAdmin) {
      if (email == adminEmail && password == adminPassword) {
        emailAktif = email;
        ScaffoldMessenger.of(context).clearSnackBars();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminPage()),
        );
      } else {
        pesan('Email atau password admin salah');
      }
    } else if (modeDaftar) {
      if (email == adminEmail || akun.containsKey(email)) {
        pesan('Email sudah terdaftar');
        return;
      }
      akun[email] = password;
      gantiMode();
      emailCtrl.text = email;
      pesan('Akun berhasil dibuat, silakan masuk');
    } else if (akun[email] != password) {
      pesan('Email atau password salah, atau akun belum terdaftar');
    } else {
      emailAktif = email;
      ScaffoldMessenger.of(context).clearSnackBars();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LandingPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.cabin, size: 80, color: Colors.green),
                  const Text('KemahKita',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                          value: false,
                          icon: Icon(Icons.person),
                          label: Text('Pengguna')),
                      ButtonSegment(
                          value: true,
                          icon: Icon(Icons.admin_panel_settings),
                          label: Text('Admin')),
                    ],
                    selected: {modeAdmin},
                    onSelectionChanged: (v) => gantiPeran(v.first),
                  ),
                  const SizedBox(height: 24),
                  Text(
                      modeAdmin
                          ? 'Masuk Admin'
                          : (modeDaftar ? 'Daftar Akun' : 'Masuk'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v != null && v.contains('@')
                        ? null
                        : 'Masukkan email yang valid',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: passCtrl,
                    obscureText: sembunyi,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(sembunyi
                            ? Icons.visibility
                            : Icons.visibility_off),
                        onPressed: () => setState(() => sembunyi = !sembunyi),
                      ),
                    ),
                    validator: (v) => v != null && v.length >= 6
                        ? null
                        : 'Password minimal 6 karakter',
                    onFieldSubmitted: (_) => kirim(),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: kirim,
                    child: Text(modeDaftar ? 'Daftar' : 'Masuk'),
                  ),
                  if (!modeAdmin)
                    TextButton(
                    onPressed: gantiMode,
                    child: Text(modeDaftar
                        ? 'Sudah punya akun? Masuk'
                        : 'Belum punya akun? Daftar akun'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final berandaKey = GlobalKey();
  final aboutKey = GlobalKey();
  final contactKey = GlobalKey();
  int menuAktif = 0;

  void scrollKe(GlobalKey key) {
    Scrollable.ensureVisible(
      key.currentContext!,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final kunci = [berandaKey, aboutKey, contactKey];

    return Scaffold(
      appBar: AppBar(
        title: const Text('KemahKita',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          ValueListenableBuilder(
            valueListenable: daftarSewa,
            builder: (context, daftar, _) => IconButton(
              tooltip: 'Daftar Sewa',
              icon: Badge(
                isLabelVisible: daftar.isNotEmpty,
                label: Text('${daftar.length}'),
                child: const Icon(Icons.shopping_bag),
              ),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DaftarSewaPage())),
            ),
          ),
          IconButton(
            tooltip: 'Riwayat Sewa',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RiwayatPage())),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () {
              daftarSewa.value = [];
              emailAktif = '';
              ScaffoldMessenger.of(context).clearSnackBars();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      // NAVBAR DI BAWAH
      bottomNavigationBar: NavigationBar(
        selectedIndex: menuAktif,
        onDestinationSelected: (i) {
          setState(() => menuAktif = i);
          scrollKe(kunci[i]);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.info), label: 'About'),
          NavigationDestination(icon: Icon(Icons.call), label: 'Contact'),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            PromoCarousel(key: berandaKey),
            const ProductSection(),
            AboutSection(key: aboutKey),
            ContactSection(key: contactKey),
          ],
        ),
      ),
    );
  }
}

// ================= CAROUSEL IKLAN / PROMO =================
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key});

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final controller = PageController();
  Timer? timer;
  int halaman = 0;

  final promo = const [
    ('Libur Akhir Tahun', 'Diskon sewa 20%', Icons.terrain, Colors.green),
    ('Paket Berdua', 'Tenda + 2 sleeping bag', Icons.cabin, Colors.teal),
    ('Penyewa Baru', 'Voucher Rp25.000', Icons.card_giftcard, Colors.deepOrange),
  ];

  @override
  void initState() {
    super.initState();
    mulaiTimer();
  }

  // Geser otomatis tiap 4 detik
  void mulaiTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 4), (_) {
      pindah((halaman + 1) % promo.length);
    });
  }

  void pindah(int index) {
    if (!controller.hasClients) return;
    controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: controller,
            itemCount: promo.length,
            onPageChanged: (i) {
              setState(() => halaman = i);
              mulaiTimer();
            },
            itemBuilder: (context, i) {
              final (judul, teks, ikon, warna) = promo[i];
              return Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [warna.shade700, warna.shade300],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(ikon, size: 56, color: Colors.white),
                    const SizedBox(height: 8),
                    Text(judul,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text(teks,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white)),
                  ],
                ),
              );
            },
          ),
        ),
        // Titik indikator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < promo.length; i++)
              GestureDetector(
                onTap: () => pindah(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.all(4),
                  width: halaman == i ? 24 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: halaman == i ? Colors.green : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ================= JELAJAH PERLENGKAPAN =================
class ProductSection extends StatefulWidget {
  const ProductSection({super.key});

  @override
  State<ProductSection> createState() => _ProductSectionState();
}

class _ProductSectionState extends State<ProductSection> {
  String cari = '';
  String kategori = 'Semua';

  void segarkan() => setState(() {});

  @override
  void initState() {
    super.initState();
    daftarProduk.addListener(segarkan);
  }

  @override
  void dispose() {
    daftarProduk.removeListener(segarkan);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasil = daftarProduk.value
        .where((p) =>
            (kategori == 'Semua' || p.kategori == kategori) &&
            p.nama.toLowerCase().contains(cari.toLowerCase()))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Jelajah Perlengkapan',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Cari perlengkapan...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => cari = v),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in ['Semua', 'Tenda', 'Tidur', 'Masak', 'Lainnya'])
                ChoiceChip(
                  label: Text(k),
                  selected: kategori == k,
                  onSelected: (_) => setState(() => kategori = k),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (hasil.isEmpty) const Text('Perlengkapan tidak ditemukan'),
          LayoutBuilder(
            builder: (context, box) {
              // HP: 2 kolom, layar lebar: 4 kolom
              final kolom = box.maxWidth < 600 ? 2 : 4;
              final lebar = (box.maxWidth - (kolom - 1) * 12) / kolom;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final p in hasil)
                    SizedBox(
                      width: lebar,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ProductDetailPage(p.nama)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                FotoProduk(p, tinggi: 100),
                                const SizedBox(height: 8),
                                Text(p.nama,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                Text('${rupiah(p.harga)}/hari'),
                                Text(
                                  p.stok > 0 ? 'Stok: ${p.stok}' : 'Stok habis',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: p.stok > 0
                                          ? Colors.green.shade800
                                          : Colors.red),
                                ),
                                const SizedBox(height: 8),
                                FilledButton(
                                  onPressed: () => sewaProduk(context, p),
                                  child: const Text('Sewa'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ================= ABOUT =================
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.green.shade50,
      padding: const EdgeInsets.all(24),
      child: const Column(
        children: [
          Text('About',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text(
            'KemahKita menyewakan perlengkapan camping '
            'yang bersih dan terawat dengan harga terjangkau.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ================= CONTACT =================
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          Text('Contact',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ListTile(
              leading: Icon(Icons.email), title: Text('halo@example.com')),
          ListTile(
              leading: Icon(Icons.phone), title: Text('08xx-xxxx-xxxx')),
          ListTile(
              leading: Icon(Icons.location_on), title: Text('Indonesia')),
        ],
      ),
    );
  }
}

// ================= DATA SEWA (hilang jika aplikasi ditutup) =================
class ItemSewa {
  const ItemSewa(this.nama, this.harga, this.jumlah);
  final String nama;
  final int harga; // per hari
  final int jumlah;
}

class Transaksi {
  const Transaksi(this.tanggal, this.items, this.hari, this.total,
      {this.selesai = false,
      this.tanggalKembali,
      this.kondisi = '',
      this.denda = 0,
      this.pemesan = '',
      this.metode = 'Tunai di tempat',
      this.lunas = false});
  final DateTime tanggal;
  final List<ItemSewa> items;
  final int hari;
  final int total;
  final bool selesai;
  final DateTime? tanggalKembali;
  final String kondisi;
  final int denda;
  final String pemesan;
  final String metode;
  final bool lunas;

  Transaksi salin(
          {bool? selesai,
          DateTime? tanggalKembali,
          String? kondisi,
          int? denda,
          bool? lunas}) =>
      Transaksi(tanggal, items, hari, total,
          selesai: selesai ?? this.selesai,
          tanggalKembali: tanggalKembali ?? this.tanggalKembali,
          kondisi: kondisi ?? this.kondisi,
          denda: denda ?? this.denda,
          pemesan: pemesan,
          metode: metode,
          lunas: lunas ?? this.lunas);
}

String teksBayar(Transaksi t) =>
    '${t.metode} - ${t.lunas ? 'Lunas' : 'Belum lunas'}';

void gantiTransaksi(Transaksi lama, Transaksi baru) {
  riwayatSewa.value = [
    for (final x in riwayatSewa.value)
      if (identical(x, lama)) baru else x,
  ];
}

// Metode pembayaran: nama -> (petunjuk, ikon). Nomor rekening hanya contoh.
const metodeBayar = <String, (String, IconData)>{
  'Tunai di tempat': ('Bayar tunai saat mengambil barang.', Icons.payments),
  'Transfer bank': (
    'Transfer ke BCA 1234567890 a.n. KemahKita (contoh).',
    Icons.account_balance
  ),
  'QRIS': ('Scan QRIS dari admin saat pengambilan (contoh).', Icons.qr_code),
  'DANA': (
    'Kirim ke DANA 08xx-xxxx-xxxx a.n. KemahKita (contoh).',
    Icons.account_balance_wallet
  ),
  'OVO': (
    'Kirim ke OVO 08xx-xxxx-xxxx a.n. KemahKita (contoh).',
    Icons.account_balance_wallet
  ),
};

final daftarSewa = ValueNotifier<List<ItemSewa>>([]);
final riwayatSewa = ValueNotifier<List<Transaksi>>([]);

// Mengembalikan false kalau stok tidak cukup
bool tambahSewa(Produk p) {
  final lama = daftarSewa.value.where((e) => e.nama == p.nama).toList();
  final sudah = lama.isEmpty ? 0 : lama.first.jumlah;
  if (sudah + 1 > p.stok) return false;
  if (lama.isEmpty) {
    daftarSewa.value = [...daftarSewa.value, ItemSewa(p.nama, p.harga, 1)];
  } else {
    ubahJumlah(p.nama, 1);
  }
  return true;
}

void sewaProduk(BuildContext context, Produk p) {
  final ok = tambahSewa(p);
  info(context,
      ok ? '${p.nama} ditambahkan ke daftar sewa' : 'Stok ${p.nama} tidak cukup');
}

void info(BuildContext context, String teks) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(teks)));
}

// Jumlah 0 berarti item dihapus
void ubahJumlah(String nama, int selisih) {
  daftarSewa.value = [
    for (final e in daftarSewa.value)
      if (e.nama != nama)
        e
      else if (e.jumlah + selisih > 0)
        ItemSewa(e.nama, e.harga, e.jumlah + selisih),
  ];
}

String rupiah(int n) =>
    'Rp${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')}';

// ================= HALAMAN DAFTAR SEWA =================
class DaftarSewaPage extends StatefulWidget {
  const DaftarSewaPage({super.key});

  @override
  State<DaftarSewaPage> createState() => _DaftarSewaPageState();
}

class _DaftarSewaPageState extends State<DaftarSewaPage> {
  int hari = 1;
  String metode = metodeBayar.keys.first;

  void konfirmasi(List<ItemSewa> daftar, int total) {
    for (final e in daftar) {
      if (e.jumlah > stokTersedia(e.nama)) {
        info(context, 'Stok ${e.nama} tidak cukup');
        return;
      }
    }
    // Stok berkurang saat sewa dikonfirmasi, kembali saat dikembalikan
    for (final e in daftar) {
      ubahStok(e.nama, -e.jumlah);
    }
    riwayatSewa.value = [
      Transaksi(DateTime.now(), daftar, hari, total,
          pemesan: emailAktif, metode: metode),
      ...riwayatSewa.value,
    ];
    daftarSewa.value = [];
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RiwayatPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Sewa')),
      body: ValueListenableBuilder(
        valueListenable: daftarSewa,
        builder: (context, daftar, _) {
          if (daftar.isEmpty) {
            return const Center(child: Text('Belum ada barang yang disewa'));
          }
          final total =
              daftar.fold(0, (t, e) => t + e.harga * e.jumlah) * hari;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final e in daftar)
                Card(
                  child: ListTile(
                    title: Text(e.nama),
                    subtitle: Text(
                        '${rupiah(e.harga)}/hari - stok ${stokTersedia(e.nama)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => ubahJumlah(e.nama, -1),
                        ),
                        Text('${e.jumlah}'),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () {
                            if (e.jumlah >= stokTersedia(e.nama)) {
                              info(context, 'Stok ${e.nama} tidak cukup');
                              return;
                            }
                            ubahJumlah(e.nama, 1);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ListTile(
                title: const Text('Lama sewa'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed:
                          hari > 1 ? () => setState(() => hari--) : null,
                    ),
                    Text('$hari hari'),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => setState(() => hari++),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8, bottom: 4),
                child: Text('Metode pembayaran',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              for (final m in metodeBayar.entries) ...[
                Card(
                  color: metode == m.key ? Colors.green.shade50 : null,
                  child: ListTile(
                    leading: Icon(m.value.$2),
                    title: Text(m.key),
                    subtitle: metode == m.key ? Text(m.value.$1) : null,
                    trailing: Icon(metode == m.key
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off),
                    onTap: () => setState(() => metode = m.key),
                  ),
                ),
                if (metode == m.key && m.key == 'QRIS')
                  Center(
                    child: Image.asset(
                      'assets/images/qris.png',
                      height: 280,
                      errorBuilder: (context, error, stack) => const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Taruh gambar QRIS di assets/images/qris.png'),
                      ),
                    ),
                  ),
              ],
              ListTile(
                title: const Text('Total'),
                trailing: Text(rupiah(total),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              FilledButton(
                onPressed: () => konfirmasi(daftar, total),
                child: const Text('Konfirmasi Sewa'),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ================= HALAMAN RIWAYAT SEWA =================
class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Sewa')),
      body: ValueListenableBuilder(
        valueListenable: riwayatSewa,
        builder: (context, semua, _) {
          final riwayat =
              semua.where((t) => t.pemesan == emailAktif).toList();
          if (riwayat.isEmpty) {
            return const Center(child: Text('Belum ada riwayat sewa'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final t in riwayat)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            '${t.tanggal.day}/${t.tanggal.month}/${t.tanggal.year} - ${t.hari} hari',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        for (final e in t.items) Text('${e.jumlah}x ${e.nama}'),
                        const SizedBox(height: 8),
                        Text('Total: ${rupiah(t.total)}'),
                        Text('Pembayaran: ${teksBayar(t)}'),
                        Text(t.selesai
                            ? 'Status: Selesai'
                            : 'Status: Sedang disewa'),
                        if (t.selesai) ...[
                          Text('Dikembalikan: ${tgl(t.tanggalKembali!)}'),
                          Text('Kondisi: ${t.kondisi}'),
                          Text('Denda: ${rupiah(t.denda)}'),
                        ] else
                          TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => PengembalianPage(t)),
                            ),
                            child: const Text('Kembalikan Barang'),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ================= HALAMAN PENGEMBALIAN =================
String tgl(DateTime d) => '${d.day}/${d.month}/${d.year}';

class PengembalianPage extends StatefulWidget {
  const PengembalianPage(this.transaksi, {super.key});

  final Transaksi transaksi;

  @override
  State<PengembalianPage> createState() => _PengembalianPageState();
}

class _PengembalianPageState extends State<PengembalianPage> {
  // Contoh tarif denda kerusakan, silakan disesuaikan
  static const dendaRusak = {
    'Baik': 0,
    'Rusak ringan': 25000,
    'Rusak berat': 100000,
  };

  DateTime tanggalKembali = DateUtils.dateOnly(DateTime.now());
  String kondisi = 'Baik';

  @override
  Widget build(BuildContext context) {
    final t = widget.transaksi;
    final mulai = DateUtils.dateOnly(t.tanggal);
    final batas = DateUtils.addDaysToDate(mulai, t.hari);
    final selisih = tanggalKembali.difference(batas).inDays;
    final telat = selisih > 0 ? selisih : 0;
    // Denda telat = tarif sewa per hari x jumlah hari telat
    final dendaTelat = telat * (t.total ~/ t.hari);
    final denda = dendaTelat + dendaRusak[kondisi]!;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengembalian')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final e in t.items) Text('${e.jumlah}x ${e.nama}'),
          const SizedBox(height: 8),
          Text('Batas kembali: ${tgl(batas)}'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tanggal dikembalikan'),
            subtitle: Text(tgl(tanggalKembali)),
            trailing: const Icon(Icons.calendar_month),
            onTap: () async {
              final pilih = await showDatePicker(
                context: context,
                initialDate: tanggalKembali,
                firstDate: mulai,
                lastDate: DateUtils.addDaysToDate(batas, 30),
              );
              if (pilih != null && mounted) {
                setState(() => tanggalKembali = pilih);
              }
            },
          ),
          const Text('Kondisi barang'),
          Wrap(
            spacing: 8,
            children: [
              for (final k in dendaRusak.keys)
                ChoiceChip(
                  label: Text(k),
                  selected: kondisi == k,
                  onSelected: (_) => setState(() => kondisi = k),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Terlambat: $telat hari (${rupiah(dendaTelat)})'),
          Text('Denda kerusakan: ${rupiah(dendaRusak[kondisi]!)}'),
          Text('Total denda: ${rupiah(denda)}',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              gantiTransaksi(
                  t,
                  t.salin(
                      selesai: true,
                      tanggalKembali: tanggalKembali,
                      kondisi: kondisi,
                      denda: denda));
              // Barang kembali ke stok
              for (final e in t.items) {
                ubahStok(e.nama, e.jumlah);
              }
              Navigator.pop(context);
            },
            child: const Text('Konfirmasi Pengembalian'),
          ),
        ],
      ),
    );
  }
}

// ================= DATA PERLENGKAPAN (diatur admin) =================
const kategoriIkon = {
  'Tenda': Icons.cabin,
  'Tidur': Icons.bed,
  'Masak': Icons.local_fire_department,
  'Lainnya': Icons.backpack,
};

class Produk {
  const Produk(this.nama, this.harga, this.kategori,
      {this.ikon, this.stok = 5, this.deskripsi = '', this.fotoUrl = ''});
  final String nama;
  final int harga; // per hari
  final String kategori;
  final IconData? ikon;
  final int stok;
  final String deskripsi;
  // Alamat gambar (https://...) atau file aset (assets/images/tenda.jpg)
  final String fotoUrl;

  IconData get gambar => ikon ?? kategoriIkon[kategori]!;

  Produk salin({int? stok}) => Produk(nama, harga, kategori,
      ikon: ikon,
      stok: stok ?? this.stok,
      deskripsi: deskripsi,
      fotoUrl: fotoUrl);
}

final daftarProduk = ValueNotifier<List<Produk>>([
  const Produk('Tenda 4 Orang', 50000, 'Tenda',
      fotoUrl: 'assets/images/tenda_4.png',
      stok: 5,
      deskripsi:
          'Tenda dome kapasitas 4 orang, tahan hujan, lengkap dengan flysheet, pasak, dan tas.'),
  const Produk('Tenda 2 Orang', 35000, 'Tenda',
      fotoUrl: 'assets/images/tenda_2.png',
      stok: 6,
      deskripsi: 'Tenda ringkas untuk 2 orang, mudah dipasang dan dibawa.'),
  const Produk('Sleeping Bag', 10000, 'Tidur',
      fotoUrl: 'assets/images/sleeping_bag.png',
      stok: 10,
      deskripsi: 'Sleeping bag hangat untuk suhu dingin, sudah dicuci bersih.'),
  const Produk('Matras', 5000, 'Tidur',
      fotoUrl: 'assets/images/matras.png',
      ikon: Icons.airline_seat_flat,
      stok: 10,
      deskripsi: 'Matras lipat sebagai alas tidur agar tidak dingin dari tanah.'),
  const Produk('Kompor Portable', 15000, 'Masak',
      fotoUrl: 'assets/images/kompor.png',
      stok: 4,
      deskripsi: 'Kompor gas portable, gas tidak termasuk dalam sewa.'),
  const Produk('Nesting', 10000, 'Masak',
      fotoUrl: 'assets/images/nesting.png',
      ikon: Icons.soup_kitchen,
      stok: 6,
      deskripsi: 'Set panci dan wajan lipat untuk memasak di gunung.'),
  const Produk('Carrier 60L', 25000, 'Lainnya',
      fotoUrl: 'assets/images/carrier.png',
      stok: 5,
      deskripsi: 'Tas gunung 60 liter dengan rain cover dan punggung empuk.'),
  const Produk('Lampu Tenda', 7000, 'Lainnya',
      fotoUrl: 'assets/images/lampu.png',
      ikon: Icons.lightbulb,
      stok: 8,
      deskripsi: 'Lampu LED gantung untuk tenda, memakai baterai.'),
]);

Produk? cariProduk(String nama) {
  for (final p in daftarProduk.value) {
    if (p.nama == nama) return p;
  }
  return null;
}

int stokTersedia(String nama) => cariProduk(nama)?.stok ?? 0;

void ubahStok(String nama, int selisih) {
  daftarProduk.value = [
    for (final p in daftarProduk.value)
      if (p.nama == nama)
        p.salin(stok: (p.stok + selisih).clamp(0, 9999).toInt())
      else
        p,
  ];
}

// Gambar perlengkapan: foto jika ada, kalau tidak ikon
class FotoProduk extends StatelessWidget {
  const FotoProduk(this.p, {super.key, this.tinggi = 100});

  final Produk p;
  final double tinggi;

  Widget cadangan() => Container(
        height: tinggi,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(p.gambar, size: tinggi * 0.5, color: Colors.green),
      );

  @override
  Widget build(BuildContext context) {
    if (p.fotoUrl.isEmpty) return cadangan();
    final gambar = p.fotoUrl.startsWith('assets/')
        ? Image.asset(p.fotoUrl,
            height: tinggi,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => cadangan())
        : Image.network(p.fotoUrl,
            height: tinggi,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => cadangan());
    return ClipRRect(borderRadius: BorderRadius.circular(8), child: gambar);
  }
}

// ================= HALAMAN DETAIL PERLENGKAPAN =================
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage(this.nama, {super.key});

  final String nama;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: daftarProduk,
      builder: (context, semua, _) {
        final p = cariProduk(nama);
        if (p == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Perlengkapan sudah tidak tersedia')),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(p.nama)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FotoProduk(p, tinggi: 220),
              const SizedBox(height: 16),
              Text(p.nama,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              Text('${p.kategori} - ${rupiah(p.harga)}/hari'),
              const SizedBox(height: 8),
              Text(
                p.stok > 0 ? 'Stok tersedia: ${p.stok}' : 'Stok habis',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: p.stok > 0 ? Colors.green.shade800 : Colors.red),
              ),
              const SizedBox(height: 16),
              const Text('Detail',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(p.deskripsi.isEmpty ? 'Belum ada deskripsi.' : p.deskripsi),
              const SizedBox(height: 16),
              const Text('Ketentuan sewa',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text('- Harga dihitung per hari.\n'
                  '- Terlambat dikenai denda sebesar tarif sewa per hari.\n'
                  '- Kerusakan dikenai denda sesuai kondisi saat dikembalikan.'),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => sewaProduk(context, p),
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Tambah ke Daftar Sewa'),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ================= HALAMAN ADMIN =================
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KemahKita Admin',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () {
              emailAktif = '';
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: const [
        AdminBeranda(),
        AdminProduk(),
        AdminTransaksi(),
      ][tab],
      floatingActionButton: tab == 1
          ? FloatingActionButton(
              tooltip: 'Tambah perlengkapan',
              onPressed: () => dialogTambahProduk(context),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2), label: 'Perlengkapan'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long), label: 'Transaksi'),
        ],
      ),
    );
  }
}

Future<void> dialogTambahProduk(BuildContext context) {
  final nama = TextEditingController();
  final harga = TextEditingController();
  final stok = TextEditingController(text: '1');
  final deskripsi = TextEditingController();
  final foto = TextEditingController();
  String kategori = 'Tenda';
  String? galat;

  return showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        title: const Text('Tambah perlengkapan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nama,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: harga,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Harga per hari (Rp)'),
              ),
              TextField(
                controller: stok,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stok'),
              ),
              TextField(
                controller: deskripsi,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Detail'),
              ),
              TextField(
                controller: foto,
                decoration: const InputDecoration(
                    labelText: 'Alamat gambar (opsional)',
                    hintText: 'https://...'),
              ),
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: kategori,
                isExpanded: true,
                items: [
                  for (final k in kategoriIkon.keys)
                    DropdownMenuItem(value: k, child: Text(k)),
                ],
                onChanged: (v) => setD(() => kategori = v!),
              ),
              if (galat != null)
                Text(galat!,
                    style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final n = nama.text.trim();
              final h = int.tryParse(harga.text.trim());
              final st = int.tryParse(stok.text.trim());
              if (n.isEmpty || h == null || h <= 0 || st == null || st < 0) {
                setD(() => galat = 'Isi nama, harga, dan stok dengan benar');
                return;
              }
              final ada = daftarProduk.value
                  .any((p) => p.nama.toLowerCase() == n.toLowerCase());
              if (ada) {
                setD(() => galat = 'Nama sudah ada');
                return;
              }
              daftarProduk.value = [
                ...daftarProduk.value,
                Produk(n, h, kategori,
                    stok: st,
                    deskripsi: deskripsi.text.trim(),
                    fotoUrl: foto.text.trim()),
              ];
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}

class AdminProduk extends StatelessWidget {
  const AdminProduk({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: daftarProduk,
      builder: (context, daftar, _) {
        if (daftar.isEmpty) {
          return const Center(child: Text('Belum ada perlengkapan'));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final p in daftar)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(width: 72, child: FotoProduk(p, tinggi: 72)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.nama,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                Text(
                                    '${p.kategori} - ${rupiah(p.harga)}/hari'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Text('Stok'),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () => ubahStok(p.nama, -1),
                          ),
                          Text('${p.stok}'),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () => ubahStok(p.nama, 1),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Hapus',
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              daftarProduk.value =
                                  daftar.where((x) => x != p).toList();
                              info(context, '${p.nama} dihapus');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class AdminTransaksi extends StatelessWidget {
  const AdminTransaksi({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: riwayatSewa,
      builder: (context, semua, _) {
        if (semua.isEmpty) {
          return const Center(child: Text('Belum ada transaksi'));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final t in semua)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.pemesan,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('${tgl(t.tanggal)} - ${t.hari} hari'),
                      for (final e in t.items) Text('${e.jumlah}x ${e.nama}'),
                      const SizedBox(height: 8),
                      Text('Total: ${rupiah(t.total)}'),
                      Text('Pembayaran: ${teksBayar(t)}'),
                      if (!t.lunas)
                        TextButton(
                          onPressed: () =>
                              gantiTransaksi(t, t.salin(lunas: true)),
                          child: const Text('Tandai Lunas'),
                        ),
                      if (t.selesai) ...[
                        const Text('Status: Selesai'),
                        Text('Dikembalikan: ${tgl(t.tanggalKembali!)}'),
                        Text('Kondisi: ${t.kondisi}'),
                        Text('Denda: ${rupiah(t.denda)}'),
                      ] else ...[
                        const Text('Status: Sedang disewa'),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => PengembalianPage(t)),
                          ),
                          child: const Text('Proses Pengembalian'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class AdminBeranda extends StatelessWidget {
  const AdminBeranda({super.key});

  Widget kotak(String judul, String nilai, IconData ikon) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(ikon, size: 32, color: Colors.green),
              const SizedBox(height: 8),
              Text(nilai,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              Text(judul, textAlign: TextAlign.center),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: daftarProduk,
      builder: (context, produk, _) => ValueListenableBuilder(
        valueListenable: riwayatSewa,
        builder: (context, trx, _) {
          final disewa = trx.where((t) => !t.selesai).length;
          final denda = trx.fold(0, (j, t) => j + t.denda);
          final kartu = [
            kotak('Perlengkapan', '${produk.length}', Icons.inventory_2),
            kotak('Transaksi', '${trx.length}', Icons.receipt_long),
            kotak('Sedang disewa', '$disewa', Icons.hourglass_top),
            kotak('Total denda', rupiah(denda), Icons.payments),
          ];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Ringkasan',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: kartu,
              ),
            ],
          );
        },
      ),
    );
  }
}