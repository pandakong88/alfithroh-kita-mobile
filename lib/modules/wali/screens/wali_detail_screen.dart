import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/wali.dart';
import '../models/santri.dart';
import '../services/wali_service.dart';

class WaliDetailScreen extends StatefulWidget {
  final int id;

  const WaliDetailScreen({super.key, required this.id});

  @override
  State<WaliDetailScreen> createState() => _WaliDetailScreenState();
}

class _WaliDetailScreenState extends State<WaliDetailScreen> {
  Wali? wali;
  List<Santri> santris = [];
  bool loading = true;

  Future loadData() async {
    try {
      final result = await WaliService.getWaliDetail(widget.id);
      setState(() {
        wali = result['wali'];
        santris = result['santris'];
        loading = false;
      });
    } catch (e) {
      debugPrint("Error detail wali: $e");
      setState(() => loading = false);
    }
  }

  // Fungsi untuk aksi Telepon/WA
  Future<void> _launchAction(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        title: const Text(
          "Detail Profil Wali",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SingleChildScrollView(
              child: Column(
                children: [
                  /// 1. HEADER PROFIL (STYLE MODERN)
                  _buildHeaderProfile(),

                  /// 2. DAFTAR ANAK (SANTRI)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(25, 25, 25, 15),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          "Daftar Santri (Anak)",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// LIST ANAK
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: santris.length,
                    itemBuilder: (context, index) =>
                        _buildSantriItem(santris[index]),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderProfile() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: Colors.green.withOpacity(0.1),
            child: const Icon(Icons.person, size: 50, color: Colors.green),
          ),
          const SizedBox(height: 15),
          Text(
            wali!.nama,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            wali!.pekerjaan ?? "Pekerjaan belum diisi",
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 20),

          // Tombol Aksi Cepat
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildQuickAction(
                Icons.phone,
                "Telepon",
                Colors.blue,
                () => _launchAction("tel:${wali!.noHp}"),
              ),
              const SizedBox(width: 20),
              _buildQuickAction(Icons.message, "WhatsApp", Colors.green, () {
                String phone = wali!.noHp ?? "";
                if (phone.startsWith('0')) phone = '62${phone.substring(1)}';
                _launchAction("https://wa.me/$phone");
              }),
            ],
          ),
          const Divider(height: 40),

          // Info Detail
          _buildInfoTile(Icons.credit_card, "NIK", wali!.nik ?? "-"),
          _buildInfoTile(Icons.location_on, "Alamat", wali!.alamat ?? "-"),
        ],
      ),
    );
  }

  Widget _buildQuickAction(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSantriItem(Santri santri) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: santri.jenisKelamin == 'L'
              ? Colors.blue.withOpacity(0.1)
              : Colors.pink.withOpacity(0.1),
          child: Icon(
            santri.jenisKelamin == 'L' ? Icons.male : Icons.female,
            color: santri.jenisKelamin == 'L' ? Colors.blue : Colors.pink,
          ),
        ),
        title: Text(
          santri.nama,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("NIS: ${santri.nis}"),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            santri.status,
            style: const TextStyle(
              color: Colors.green,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
