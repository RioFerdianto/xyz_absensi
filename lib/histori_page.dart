import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Histori Absensi"),
        backgroundColor: Colors.blue,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(user!.uid)
            .collection("absensi")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Terjadi kesalahan"));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("Belum ada data absensi"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final tipe =
                  data["tipe"] ?? "Tidak diketahui"; // <-- diambil di sini
              final waktu = (data["timestamp"] as Timestamp).toDate();
              final formatTgl = DateFormat("dd MMM yyyy, HH:mm").format(waktu);

              return ListTile(
                leading: Icon(
                  tipe == "masuk" ? Icons.login : Icons.logout,
                  color: tipe == "masuk" ? Colors.green : Colors.red,
                ),
                title: Text("Absen $tipe"),
                subtitle: Text(formatTgl),
              );
            },
          );
        },
      ),
    );
  }
}
