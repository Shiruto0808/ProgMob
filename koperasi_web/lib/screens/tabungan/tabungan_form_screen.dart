import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/tabungan_model.dart';
import '../../models/anggota_model.dart';
import '../../models/jenis_transaksi_model.dart';
import '../../constants.dart';
import 'package:intl/intl.dart';

class TabunganFormScreen extends StatefulWidget {
  final Tabungan? tabungan;
  const TabunganFormScreen({super.key, this.tabungan});

  @override
  State<TabunganFormScreen> createState() => _TabunganFormScreenState();
}

class _TabunganFormScreenState extends State<TabunganFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nominalController = TextEditingController();
  final _tanggalController = TextEditingController();
  int? _selectedAnggota;
  int? _selectedJenis;
  
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  
  List<Anggota> _anggotaList = [];
  List<JenisTransaksi> _jenisList = [];

  @override
  void initState() {
    super.initState();
    if (widget.tabungan != null) {
      _selectedAnggota = widget.tabungan!.anggotaId;
      _selectedJenis = widget.tabungan!.jenisTransaksiId;
      _nominalController.text = widget.tabungan!.nominal.toString();
      _tanggalController.text = widget.tabungan!.tanggal;
    } else {
      _tanggalController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }
    _fetchDependencies();
  }
  
  Future<void> _fetchDependencies() async {
    try {
      final anggotaRes = await _apiService.get('/anggota');
      final jenisRes = await _apiService.get('/jenistransaksi');
      
      setState(() {
        if (anggotaRes != null && anggotaRes['data'] != null) {
          _anggotaList = (anggotaRes['data'] as List).map((i) => Anggota.fromJson(i)).toList();
        }
        if (jenisRes != null && jenisRes['data'] != null) {
          _jenisList = (jenisRes['data'] as List).map((i) => JenisTransaksi.fromJson(i)).toList();
        }
      });
    } catch (e) {
      // Ignore
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedAnggota == null || _selectedJenis == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi semua field dengan benar')));
      return;
    }
    setState(() => _isLoading = true);

    try {
      final data = {
        'anggota_id': _selectedAnggota,
        'jenis_transaksi_id': _selectedJenis,
        'nominal': _nominalController.text,
        'tanggal': _tanggalController.text,
      };

      if (widget.tabungan == null) {
        await _apiService.post('/tabungan', data);
      } else {
        await _apiService.put('/tabungan/${widget.tabungan!.id}', data);
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.tabungan == null ? 'Tambah Transaksi Tabungan' : 'Edit Transaksi Tabungan',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<int>(
                value: _selectedAnggota,
                decoration: const InputDecoration(labelText: 'Anggota', border: OutlineInputBorder()),
                items: _anggotaList.map((a) {
                  return DropdownMenuItem(value: a.id, child: Text(a.nama));
                }).toList(),
                onChanged: (val) => setState(() => _selectedAnggota = val),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedJenis,
                decoration: const InputDecoration(labelText: 'Jenis Transaksi', border: OutlineInputBorder()),
                items: _jenisList.map((j) {
                  return DropdownMenuItem(value: j.id, child: Text(j.namaTransaksi));
                }).toList(),
                onChanged: (val) => setState(() => _selectedJenis = val),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nominalController,
                decoration: const InputDecoration(labelText: 'Nominal', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tanggalController,
                decoration: const InputDecoration(labelText: 'Tanggal (YYYY-MM-DD)', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
                    onPressed: _isLoading ? null : _submit,
                    child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Simpan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
