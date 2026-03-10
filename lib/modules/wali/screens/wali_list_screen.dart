import 'package:flutter/material.dart';
import 'dart:async';
import '../models/wali.dart';
import '../services/wali_service.dart';
import 'wali_detail_screen.dart';

class WaliListScreen extends StatefulWidget {
  const WaliListScreen({super.key});

  @override
  State<WaliListScreen> createState() => _WaliListScreenState();
}

class _WaliListScreenState extends State<WaliListScreen> {
  List<Wali> walis = [];
  bool loading = true;
  String? _selectedFilter; // Untuk filter Putra/Putri
  Timer? _debounce;
  final searchController = TextEditingController();

  Future loadData() async {
    setState(() => loading = true);
    try {
      // Panggil service dengan search dan filter jk_santri (jika sudah ada di API)
      final data = await WaliService.getWalis(
        search: searchController.text,
        // jk: _selectedFilter, // Tambahkan ini jika WaliService sudah diupdate
      );

      setState(() {
        walis = data;
        loading = false;
      });
    } catch (e) {
      debugPrint("Error load wali: $e");
      setState(() => loading = false);
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      loadData();
    });
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        title: const Text(
          "Manajemen Wali",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          /// SEARCH BAR (Style Santri)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  hintText: "Cari nama wali...",
                  prefixIcon: Icon(Icons.search, color: Colors.green),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          /// FILTER CHIPS (Style Santri)
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterChip("Semua", null),
                const SizedBox(width: 8),
                _buildFilterChip("Wali Putra", "L"),
                const SizedBox(width: 8),
                _buildFilterChip("Wali Putri", "P"),
              ],
            ),
          ),

          /// INFO TOTAL DATA
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: Row(
              children: [
                Text(
                  "Total: ${walis.length} Data",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          /// LIST WALI
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  )
                : RefreshIndicator(
                    onRefresh: loadData,
                    child: walis.isEmpty
                        ? const Center(child: Text("Data tidak ditemukan"))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            itemCount: walis.length,
                            itemBuilder: (context, index) =>
                                _buildWaliItem(walis[index]),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String? value) {
    bool isSelected = _selectedFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = selected ? value : null;
        });
        loadData();
      },
      selectedColor: Colors.green,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _buildWaliItem(Wali wali) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => WaliDetailScreen(id: wali.id)),
          );
        },
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: Colors.green.withOpacity(0.1),
          child: const Icon(Icons.person, color: Colors.green),
        ),
        title: Text(
          wali.nama,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(wali.noHp ?? "-", style: const TextStyle(fontSize: 13)),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.child_care, size: 16, color: Colors.blue),
              Text(
                "${wali.santriCount}",
                style: const TextStyle(
                  color: Colors.blue,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
