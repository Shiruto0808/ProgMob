import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/tabungan_model.dart';
import '../../widgets/sidebar.dart';
import '../../constants.dart';
import 'tabungan_form_screen.dart';

class TabunganListScreen extends StatefulWidget {
  const TabunganListScreen({super.key});

  @override
  State<TabunganListScreen> createState() => _TabunganListScreenState();
}

class _TabunganListScreenState extends State<TabunganListScreen> {
  final ApiService _apiService = ApiService();
  List<Tabungan> _list = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get('/tabungan');
      if (response != null && response['data'] != null) {
        List<dynamic> listData = [];
        if (response['data'] is List) {
          listData = response['data'];
        } else if (response['data'] is Map) {
          final mapData = response['data'] as Map<String, dynamic>;
          if (mapData.containsKey('data') && mapData['data'] is List) {
            listData = mapData['data'];
          } else if (mapData.containsKey('tabungan') && mapData['tabungan'] is List) {
            listData = mapData['tabungan'];
          } else {
            for (var value in mapData.values) {
              if (value is List) {
                listData = value;
                break;
              }
            }
          }
        }
        
        setState(() {
          _list = listData.map((i) => Tabungan.fromJson(i)).toList();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteData(int id) async {
    try {
      await _apiService.delete('/tabungan/$id');
      _fetchData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                _buildTopbar(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Data Tabungan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    final result = await showDialog(
                                      context: context,
                                      builder: (context) => const TabunganFormScreen(),
                                    );
                                    if (result == true) _fetchData();
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('Tambah Transaksi'),
                                  style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: _isLoading
                                ? const Center(child: CircularProgressIndicator())
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: SingleChildScrollView(
                                      child: DataTable(
                                        columns: const [
                                          DataColumn(label: Text('ID')),
                                          DataColumn(label: Text('Anggota')),
                                          DataColumn(label: Text('Jenis Transaksi')),
                                          DataColumn(label: Text('Nominal')),
                                          DataColumn(label: Text('Tanggal')),
                                          DataColumn(label: Text('Aksi')),
                                        ],
                                        rows: _list.map((item) {
                                          return DataRow(cells: [
                                            DataCell(Text(item.id.toString())),
                                            DataCell(Text(item.anggota?.nama ?? item.anggotaId.toString())),
                                            DataCell(Text(item.jenisTransaksi?.namaTransaksi ?? item.jenisTransaksiId.toString())),
                                            DataCell(Text('Rp ${item.nominal}')),
                                            DataCell(Text(item.tanggal)),
                                            DataCell(Row(
                                              children: [
                                                IconButton(
                                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                                  onPressed: () async {
                                                    final result = await showDialog(
                                                      context: context,
                                                      builder: (context) => TabunganFormScreen(tabungan: item),
                                                    );
                                                    if (result == true) _fetchData();
                                                  },
                                                ),
                                                IconButton(
                                                  icon: const Icon(Icons.delete, color: Colors.red),
                                                  onPressed: () => _deleteData(item.id!),
                                                ),
                                              ],
                                            )),
                                          ]);
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopbar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      alignment: Alignment.centerLeft,
      child: const Text('Manajemen Tabungan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConstants.textColor)),
    );
  }
}
