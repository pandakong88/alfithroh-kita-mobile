import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SantriDetailScreen extends StatelessWidget {
  final Map santri; // Data santri yang dikirim dari halaman list

  const SantriDetailScreen({super.key, required this.santri});

  // Fungsi untuk aksi Telepon/WA
  Future<void> _launchAction(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Menghandle jika data dibungkus key 'data' (dari API Resource)
    final item = santri.containsKey('data') ? santri['data'] : santri;

    bool isActive = (item['status'] ?? '').toString().toLowerCase() == 'active';
    String nama = item['nama_lengkap'] ?? item['nama'] ?? "Tanpa Nama";
    final wali = item['wali'];

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        title: const Text(
          "Detail Santri",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HEADER PROFIL
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: isActive
                        ? Colors.blue.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                    child: Text(
                      nama.isNotEmpty ? nama[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: isActive ? Colors.blue : Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    nama,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "NIS: ${item['nis'] ?? '-'}",
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  _buildStatusBadge(isActive, item['status']),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 2. INFORMASI PRIBADI
            _buildSectionTitle("Informasi Pribadi"),
            const SizedBox(height: 10),
            _buildInfoCard([
              _infoTile(
                Icons.person_outline,
                "Jenis Kelamin",
                item['jenis_kelamin'] == 'L' ? 'Laki-laki' : 'Perempuan',
              ),
              _infoTile(
                Icons.location_on_outlined,
                "Tempat Lahir",
                item['tempat_lahir'] ?? "-",
              ),
              _infoTile(
                Icons.calendar_today_outlined,
                "Tanggal Lahir",
                item['tanggal_lahir'] ?? "-",
              ),
              _infoTile(
                Icons.home_outlined,
                "Alamat",
                item['alamat'] ?? "-",
                isLast: true,
              ),
            ]),

            const SizedBox(height: 30),

            // 3. DATA ORANG TUA / WALI
            _buildSectionTitle("Data Orang Tua / Wali"),
            const SizedBox(height: 10),
            if (wali != null)
              _buildWaliCard(context, wali)
            else
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    "Data orang tua belum tersedia",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: Colors.blueAccent,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildWaliCard(BuildContext context, Map waliData) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE8F5E9),
              child: Icon(Icons.people_alt_rounded, color: Colors.green),
            ),
            title: Text(
              waliData['nama'] ?? "-",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              "Orang Tua / Wali",
              style: TextStyle(fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.phone, color: Colors.blue),
                  onPressed: () => _launchAction("tel:${waliData['no_hp']}"),
                ),
                IconButton(
                  icon: const Icon(Icons.message, color: Colors.green),
                  onPressed: () {
                    String phone = waliData['no_hp'] ?? "";
                    if (phone.startsWith('0'))
                      phone = '62${phone.substring(1)}';
                    _launchAction("https://wa.me/$phone");
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          _infoTile(
            Icons.work_outline,
            "Pekerjaan",
            waliData['pekerjaan'] ?? "-",
            isLast: false,
          ),
          _infoTile(
            Icons.location_on_outlined,
            "Alamat Wali",
            waliData['alamat'] ?? "-",
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive, String? status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        (status ?? 'NONAKTIF').toUpperCase(),
        style: TextStyle(
          color: isActive ? Colors.green : Colors.red,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _infoTile(
    IconData icon,
    String label,
    String value, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.1))),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 22),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey[500], fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
