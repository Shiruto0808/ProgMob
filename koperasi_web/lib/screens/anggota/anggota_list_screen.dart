import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/anggota_model.dart';
import '../../widgets/sidebar.dart';
import '../../constants.dart';
import 'anggota_form_screen.dart';

class AnggotaListScreen extends StatefulWidget {
  const AnggotaListScreen({super.key});

  @override
  State<AnggotaListScreen> createState() => _AnggotaListScreenState();
}

class _AnggotaListScreenState extends State<AnggotaListScreen> {
  final ApiService _apiService = ApiService();
  List<Anggota> _anggotaList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAnggota();
  }

  Future<void> _fetchAnggota() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get('/anggota');
      if (response != null && response['data'] != null) {
        List<dynamic> listData = [];
        if (response['data'] is List) {
          listData = response['data'];
        } else if (response['data'] is Map) {
          final mapData = response['data'] as Map<String, dynamic>;
          if (mapData.containsKey('data') && mapData['data'] is List) {
            listData = mapData['data'];
          } else if (mapData.containsKey('anggota') && mapData['anggota'] is List) {
            listData = mapData['anggota'];
          } else if (mapData.containsKey('anggotas') && mapData['anggotas'] is List) {
            listData = mapData['anggotas'];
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
          _anggotaList = listData.map((i) => Anggota.fromJson(i)).toList();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteAnggota(int id) async {
    try {
      await _apiService.delete('/anggota/$id');
      _fetchAnggota();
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
                                const Text('Data Anggota', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    final result = await showDialog(
                                      context: context,
                                      builder: (context) => const AnggotaFormScreen(),
                                    );
                                    if (result == true) _fetchAnggota();
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('Tambah Anggota'),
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
                                          DataColumn(label: Text('No Induk')),
                                          DataColumn(label: Text('Nama')),
                                          DataColumn(label: Text('Alamat')),
                                          DataColumn(label: Text('No HP')),
                                          DataColumn(label: Text('Aksi')),
                                        ],
                                        rows: _anggotaList.map((anggota) {
                                          return DataRow(cells: [
                                            DataCell(Text(anggota.id.toString())),
                                            DataCell(Text(anggota.nomorInduk)),
                                            DataCell(Text(anggota.nama)),
                                            DataCell(Text(anggota.alamat ?? '-')),
                                            DataCell(Text(anggota.noHp ?? '-')),
                                            DataCell(Row(
                                              children: [
                                                IconButton(
                                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                                  onPressed: () async {
                                                    final result = await showDialog(
                                                      context: context,
                                                      builder: (context) => AnggotaFormScreen(anggota: anggota),
                                                    );
                                                    if (result == true) _fetchAnggota();
                                                  },
                                                ),
                                                IconButton(
                                                  icon: const Icon(Icons.delete, color: Colors.red),
                                                  onPressed: () => _deleteAnggota(anggota.id!),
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
      child: const Text('Manajemen Anggota', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConstants.textColor)),
    );
  }
}
