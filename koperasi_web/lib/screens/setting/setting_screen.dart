import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/setting_bunga_model.dart';
import '../../widgets/sidebar.dart';
import '../../constants.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  final _persentaseController = TextEditingController();
  final _keteranganController = TextEditingController();
  SettingBunga? _currentSetting;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get('/settingbunga');
      if (response != null && response['data'] != null && (response['data'] as List).isNotEmpty) {
        setState(() {
          _currentSetting = SettingBunga.fromJson((response['data'] as List).first);
          _persentaseController.text = _currentSetting!.persentase.toString();
          _keteranganController.text = _currentSetting!.keterangan;
        });
      }
    } catch (e) {
      // It's fine if it's empty
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final data = {
        'persentase': _persentaseController.text,
        'keterangan': _keteranganController.text,
      };

      await _apiService.post('/addsettingbunga', data);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Setting Bunga berhasil disimpan')));
      _fetchData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isSaving = false);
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
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Pengaturan Bunga', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppConstants.primaryColor)),
                                  const SizedBox(height: 32),
                                  SizedBox(
                                    width: 400,
                                    child: TextFormField(
                                      controller: _persentaseController,
                                      decoration: const InputDecoration(
                                        labelText: 'Persentase Bunga (%)',
                                        border: OutlineInputBorder(),
                                      ),
                                      keyboardType: TextInputType.number,
                                      validator: (v) => v!.isEmpty ? 'Required' : null,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: 400,
                                    child: TextFormField(
                                      controller: _keteranganController,
                                      decoration: const InputDecoration(
                                        labelText: 'Keterangan',
                                        border: OutlineInputBorder(),
                                      ),
                                      validator: (v) => v!.isEmpty ? 'Required' : null,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppConstants.primaryColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                    ),
                                    onPressed: _isSaving ? null : _submit,
                                    child: _isSaving
                                        ? const CircularProgressIndicator(color: Colors.white)
                                        : const Text('Simpan Pengaturan', style: TextStyle(fontSize: 16)),
                                  ),
                                ],
                              ),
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
      child: const Text('Manajemen Setting Bunga', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConstants.textColor)),
    );
  }
}
