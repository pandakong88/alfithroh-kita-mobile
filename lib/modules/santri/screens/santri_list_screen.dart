import 'package:flutter/material.dart';
import 'dart:async';
import 'santri_detail_screen.dart';
import '../services/santri_api.dart';

class SantriListScreen extends StatefulWidget {
  const SantriListScreen({super.key});

  @override
  State<SantriListScreen> createState() => _SantriListScreenState();
}

class _SantriListScreenState extends State<SantriListScreen> {
  List _santri = [];
  bool _isLoading = true;
  bool _isFetchingMore = false;
  int _totalData = 0;

  // Pagination State
  int _currentPage = 1;
  int _lastPage = 1;
  final ScrollController _scrollController = ScrollController();

  // Search & Filter State
  String _searchQuery = "";
  String? _selectedJk;
  String? _selectedStatus;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadData();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent * 0.9 &&
          !_isFetchingMore &&
          _currentPage < _lastPage) {
        _loadMoreData();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadData({String search = ""}) async {
    setState(() => _isLoading = true);
    try {
      final response = await SantriApi.getSantri(
        page: 1,
        search: search,
        jk: _selectedJk,
        status: _selectedStatus,
      );

      if (response != null && response['success'] == true) {
        setState(() {
          _santri = List.from(response['data']);
          if (response['meta'] != null) {
            _currentPage = int.parse(
              response['meta']['current_page'].toString(),
            );
            _lastPage = int.parse(response['meta']['last_page'].toString());
            _totalData = int.parse(response['meta']['total'].toString());
          }
          _isLoading = false;
        });
      } else {
        setState(() {
          _santri = [];
          _isLoading = false;
          _totalData = 0;
        });
      }
    } catch (e) {
      debugPrint("ERROR LOAD DATA: $e");
      setState(() {
        _isLoading = false;
        _santri = [];
      });
    }
  }

  Future<void> _loadMoreData() async {
    if (_isFetchingMore) return;
    setState(() => _isFetchingMore = true);

    try {
      final nextPage = _currentPage + 1;
      final response = await SantriApi.getSantri(
        page: nextPage,
        search: _searchQuery,
        jk: _selectedJk,
        status: _selectedStatus,
      );

      if (response != null && response['data'] != null) {
        setState(() {
          _santri.addAll(response['data']);
          _currentPage = int.parse(response['meta']['current_page'].toString());
          _isFetchingMore = false;
        });
      } else {
        setState(() => _isFetchingMore = false);
      }
    } catch (e) {
      debugPrint("ERROR FETCH MORE: $e");
      setState(() => _isFetchingMore = false);
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchQuery = query;
      _loadData(search: query);
    });
  }

  Widget _buildFilterSection() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: Row(
        children: [
          _filterChip(
            "Laki-laki",
            "L",
            _selectedJk,
            (val) => _selectedJk = val,
          ),
          _filterChip(
            "Perempuan",
            "P",
            _selectedJk,
            (val) => _selectedJk = val,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.more_vert, size: 16, color: Colors.grey),
          ),
          _filterChip(
            "Aktif",
            "active",
            _selectedStatus,
            (val) => _selectedStatus = val,
          ),
          _filterChip(
            "Nonaktif",
            "nonaktif",
            _selectedStatus,
            (val) => _selectedStatus = val,
          ),
        ],
      ),
    );
  }

  Widget _filterChip(
    String label,
    String value,
    String? groupValue,
    Function(String?) onSelected,
  ) {
    bool isSelected = groupValue == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        selected: isSelected,
        selectedColor: Colors.blueAccent,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onSelected: (selected) {
          setState(() {
            onSelected(selected ? value : null);
          });
          _loadData(search: _searchQuery);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        title: const Text(
          "Data Santri",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. Search Bar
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
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  hintText: "Cari nama atau NIS...",
                  prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          // 2. Filter Section
          _buildFilterSection(),

          // 3. Teks Informasi Hasil (Total Data)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            child: Row(
              children: [
                Text(
                  _searchQuery.isEmpty
                      ? "Total Santri: $_totalData"
                      : "Hasil Pencarian: $_totalData",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),

          // 4. List Data
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _santri.isEmpty
                ? const Center(child: Text("Data tidak ditemukan"))
                : RefreshIndicator(
                    onRefresh: () => _loadData(search: _searchQuery),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      itemCount: _santri.length + (_isFetchingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _santri.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(12.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        return _buildSantriItem(_santri[index]);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSantriItem(Map item) {
    String nama = item['nama_lengkap'] ?? item['nama'] ?? "Tanpa Nama";
    String status = item['status'] ?? 'nonaktif';
    bool isActive = status == 'active';
    String initial = nama.isNotEmpty ? nama[0].toUpperCase() : '?';

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Material(
        // Ditambah Material agar InkWell terlihat rapi
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SantriDetailScreen(santri: item),
              ),
            );
          },
          // Efek "Hover/Click" indikasi data ditekan
          splashColor: Colors.blueAccent.withOpacity(0.1),
          highlightColor: Colors.blueAccent.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black.withOpacity(0.03)),
              // Background dibuat sedikit transparan agar efek splash Material terlihat
              color: Colors.white.withOpacity(0.9),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: isActive
                      ? Colors.blue.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: isActive ? Colors.blue : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "NIS: ${item['nis']}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: isActive ? Colors.green : Colors.red,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
