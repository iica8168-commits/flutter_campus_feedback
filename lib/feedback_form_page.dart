import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'model/feedback_item.dart';

class FeedbackFormPage extends StatefulWidget {
  const FeedbackFormPage({super.key});

  @override
  State<FeedbackFormPage> createState() => _FeedbackFormPageState();
}

class _FeedbackFormPageState extends State<FeedbackFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _pesanController = TextEditingController();

  String? _fakultasTerpilih;
  final List<String> _daftarFakultas = [
    'Fakultas Syariah',
    'Fakultas Tarbiyah dan Keguruan',
    'Fakultas Ushuluddin dan Studi Agama',
    'Fakultas Adab dan Humaniora',
    'Fakultas Dakwah',
    'Fakultas Ekonomi dan Bisnis Islam',
    'Fakultas Sains dan Teknologi',
  ];

  // Checkbox untuk fasilitas
  final Map<String, bool> _fasilitasDipilih = {
    'Perpustakaan': false,
    'Laboratorium Komputer': false,
    'Ruang Kelas': false,
    'Musholla': false,
    'Kantin': false,
    'WiFi Kampus': false,
  };

  // Slider nilai kepuasan
  double _nilaiKepuasan = 3.0;

  // Radio button jenis feedback
  String _jenisFeedback = 'Saran';

  // Switch setuju syarat
  bool _setujuSyarat = false;

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _pesanController.dispose();
    super.dispose();
  }

  void _simpanFeedback() {
    if (_formKey.currentState!.validate()) {
      // Cek apakah switch sudah diaktifkan
      if (!_setujuSyarat) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Perhatian'),
            content: const Text(
              'Anda harus menyetujui syarat dan ketentuan sebelum menyimpan feedback.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      // Cek apakah fakultas dipilih
      if (_fakultasTerpilih == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih fakultas terlebih dahulu!'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Ambil fasilitas yang dipilih
      List<String> fasilitasTerpilih = _fasilitasDipilih.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      if (fasilitasTerpilih.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal satu fasilitas!'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Buat objek FeedbackItem
      final feedbackItem = FeedbackItem(
        nama: _namaController.text,
        nim: _nimController.text,
        fakultas: _fakultasTerpilih!,
        fasilitasYangDinilai: fasilitasTerpilih,
        nilaiKepuasan: _nilaiKepuasan,
        jenisFeedback: _jenisFeedback,
        pesanTambahan: _pesanController.text,
        setujuSyarat: _setujuSyarat,
      );

      // Kembali ke halaman sebelumnya dengan membawa data
      Navigator.pop(context, feedbackItem);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulir Feedback'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Nama Mahasiswa
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Mahasiswa *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // NIM
            TextFormField(
              controller: _nimController,
              decoration: const InputDecoration(
                labelText: 'NIM *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'NIM wajib diisi';
                }
                if (value.length < 6) {
                  return 'NIM minimal 6 digit';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Dropdown Fakultas
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Fakultas *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.school),
              ),
              value: _fakultasTerpilih,
              items: _daftarFakultas.map((fakultas) {
                return DropdownMenuItem(
                  value: fakultas,
                  child: Text(fakultas),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _fakultasTerpilih = value;
                });
              },
            ),
            const SizedBox(height: 16),

            // Fasilitas yang Dinilai (Checkbox)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'Fasilitas yang Dinilai *',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ..._fasilitasDipilih.keys.map((fasilitas) {
                      return CheckboxListTile(
                        title: Text(fasilitas),
                        value: _fasilitasDipilih[fasilitas],
                        onChanged: (bool? value) {
                          setState(() {
                            _fasilitasDipilih[fasilitas] = value ?? false;
                          });
                        },
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nilai Kepuasan (Slider)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nilai Kepuasan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('Sangat\nBuruk'),
                        Expanded(
                          child: Slider(
                            value: _nilaiKepuasan,
                            min: 1,
                            max: 5,
                            divisions: 4,
                            label: _nilaiKepuasan.round().toString(),
                            onChanged: (value) {
                              setState(() {
                                _nilaiKepuasan = value;
                              });
                            },
                          ),
                        ),
                        const Text('Sangat\nBaik'),
                      ],
                    ),
                    Center(
                      child: Text(
                        'Nilai: ${_nilaiKepuasan.round()}/5',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Jenis Feedback (Radio)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'Jenis Feedback *',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    RadioListTile<String>(
                      title: const Text('Saran'),
                      value: 'Saran',
                      groupValue: _jenisFeedback,
                      onChanged: (value) {
                        setState(() {
                          _jenisFeedback = value!;
                        });
                      },
                    ),
                    RadioListTile<String>(
                      title: const Text('Keluhan'),
                      value: 'Keluhan',
                      groupValue: _jenisFeedback,
                      onChanged: (value) {
                        setState(() {
                          _jenisFeedback = value!;
                        });
                      },
                    ),
                    RadioListTile<String>(
                      title: const Text('Apresiasi'),
                      value: 'Apresiasi',
                      groupValue: _jenisFeedback,
                      onChanged: (value) {
                        setState(() {
                          _jenisFeedback = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Pesan Tambahan (Optional)
            TextFormField(
              controller: _pesanController,
              decoration: const InputDecoration(
                labelText: 'Pesan Tambahan (Opsional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.message),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Switch Setuju Syarat
            Card(
              child: SwitchListTile(
                title: const Text('Setuju Syarat & Ketentuan'),
                subtitle: const Text(
                  'Saya menyetujui bahwa data yang saya berikan adalah benar',
                ),
                value: _setujuSyarat,
                onChanged: (value) {
                  setState(() {
                    _setujuSyarat = value;
                  });
                },
              ),
            ),
            const SizedBox(height: 24),

            // Tombol Simpan
            ElevatedButton(
              onPressed: _simpanFeedback,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Simpan Feedback',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}