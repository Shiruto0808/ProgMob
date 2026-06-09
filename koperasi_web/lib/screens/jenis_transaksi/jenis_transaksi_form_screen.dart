import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/jenis_transaksi_model.dart';
import '../../constants.dart';

class JenisTransaksiFormScreen extends StatefulWidget {
  final JenisTransaksi? jenisTransaksi;
  const JenisTransaksiFormScreen({super.key, this.jenisTransaksi});

  @override
  State<JenisTransaksiFormScreen> createState() => _JenisTransaksiFormScreenState();
}

class _JenisTransaksiFormScreenState extends State<JenisTransaksiFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  String _jenis = 'Pemasukan';
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.jenisTransaksi != null) {
      _namaController.text = widget.jenisTransaksi!.namaTransaksi;
      _jenis = widget.jenisTransaksi!.jenis;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final data = {
        'nama_transaksi': _namaController.text,
        'jenis': _jenis,
      };

      if (widget.jenisTransaksi == null) {
        await _apiService.post('/jenistransaksi', data);
      } else {
        await _apiService.put('/jenistransaksi/${widget.jenisTransaksi!.id}', data);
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
                widget.jenisTransaksi == null ? 'Tambah Jenis Transaksi' : 'Edit Jenis Transaksi',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Transaksi', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _jenis,
                decoration: const InputDecoration(labelText: 'Jenis', border: OutlineInputBorder()),
                items: ['Pemasukan', 'Pengeluaran'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _jenis = newValue!;
                  });
                },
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
