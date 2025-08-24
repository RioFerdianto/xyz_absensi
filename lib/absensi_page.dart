import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AbsensiPage extends StatefulWidget {
  const AbsensiPage({super.key});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  final user = FirebaseAuth.instance.currentUser;
  bool sudahAbsenMasuk = false;
  bool sudahAbsenPulang = false;

  @override
  void initState() {
    super.initState();
    _cekAbsensiHariIni();
  }

  /// Mengecek apakah user sudah absen masuk/pulang hari ini
  Future<void> _cekAbsensiHariIni() async {
    if (user == null) return;
    final today = DateTime.now();
    final awalHari = DateTime(today.year, today.month, today.day);

    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("absensi")
        .where("timestamp", isGreaterThanOrEqualTo: awalHari)
        .get();

    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data["tipe"] == "masuk") {
        sudahAbsenMasuk = true;
      }
      if (data["tipe"] == "pulang") {
        sudahAbsenPulang = true;
      }
    }
    setState(() {});
  }

  /// Fungsi untuk absen
  Future<void> _absen(String tipe) async {
    if (user == null) return;

    // Cek kondisi
    if (tipe == "masuk" && sudahAbsenMasuk) {
      _showMessage("Anda sudah absen masuk hari ini");
      return;
    }
    if (tipe == "pulang" && sudahAbsenPulang) {
      _showMessage("Anda sudah absen pulang hari ini");
      return;
    }

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("absensi")
        .add({
      "tipe": tipe,
      "timestamp": DateTime.now(),
    });

    _showMessage("Absen $tipe berhasil");
    _cekAbsensiHariIni();
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Absensi"),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _absen("masuk"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text("Absen Masuk"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _absen("pulang"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text("Absen Pulang"),
            ),
          ],
        ),
      ),
    );
  }
}
