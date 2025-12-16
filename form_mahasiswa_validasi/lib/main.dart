import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const FormMahasiswa(),
    );
  }
}

class FormMahasiswa extends StatefulWidget {
  const FormMahasiswa({super.key});

  @override
  State<FormMahasiswa> createState() => _FormMahasiswaState();
}

class _FormMahasiswaState extends State<FormMahasiswa> {
  final _formKey = GlobalKey<FormState>();

  final namaC = TextEditingController();
  final emailC = TextEditingController();
  final hpC = TextEditingController();

  int _step = 0;
  String jurusan = '';
  double semester = 1;

  bool hobiCoding = false;
  bool hobiDesain = false;
  bool setuju = false;

  bool get hobiValid => hobiCoding || hobiDesain;

  Widget cardWrap(Widget child) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Form Mahasiswa'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: Stepper(
          type: StepperType.horizontal,
          currentStep: _step,
          onStepContinue: () {
            if (_step < 2) {
              setState(() => _step++);
            } else {
              if (_formKey.currentState!.validate() &&
                  hobiValid &&
                  setuju) {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Sukses'),
                    content: const Text('Data mahasiswa berhasil disimpan'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      )
                    ],
                  ),
                );
              }
            }
          },
          onStepCancel: () {
            if (_step > 0) setState(() => _step--);
          },
          steps: [
            /// STEP 1
            Step(
              isActive: _step >= 0,
              title: const Text('Data'),
              content: cardWrap(
                Column(
                  children: [
                    TextFormField(
                      controller: namaC,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (v) =>
                          v!.isEmpty ? 'Nama tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: emailC,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email),
                      ),
                      validator: (v) {
                        if (v!.isEmpty) return 'Email wajib diisi';
                        if (!v.contains('@')) return 'Email tidak valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: hpC,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nomor HP',
                        prefixIcon: Icon(Icons.phone),
                      ),
                      validator: (v) {
                        if (v!.isEmpty) return 'Nomor HP wajib diisi';
                        if (int.tryParse(v) == null) return 'Harus angka';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),

            /// STEP 2
            Step(
              isActive: _step >= 1,
              title: const Text('Akademik'),
              content: cardWrap(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      value: jurusan.isEmpty ? null : jurusan,
                      decoration:
                          const InputDecoration(labelText: 'Jurusan'),
                      items: const [
                        DropdownMenuItem(value: 'TI', child: Text('Teknik Informatika')),
                        DropdownMenuItem(value: 'SI', child: Text('Sistem Informasi')),
                        DropdownMenuItem(value: 'MI', child: Text('Manajemen Informatika')),
                      ],
                      onChanged: (v) => setState(() => jurusan = v!),
                      validator: (v) =>
                          v == null ? 'Jurusan wajib dipilih' : null,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Semester: ${semester.toInt()}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Slider(
                      min: 1,
                      max: 8,
                      divisions: 7,
                      label: semester.toInt().toString(),
                      value: semester,
                      onChanged: (v) => setState(() => semester = v),
                    ),
                  ],
                ),
              ),
            ),

            /// STEP 3
            Step(
              isActive: _step >= 2,
              title: const Text('Lainnya'),
              content: cardWrap(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hobi',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    CheckboxListTile(
                      title: const Text('Coding'),
                      value: hobiCoding,
                      onChanged: (v) => setState(() => hobiCoding = v!),
                    ),
                    CheckboxListTile(
                      title: const Text('Desain'),
                      value: hobiDesain,
                      onChanged: (v) => setState(() => hobiDesain = v!),
                    ),
                    if (!hobiValid)
                      const Text(
                        'Minimal pilih satu hobi',
                        style: TextStyle(color: Colors.red),
                      ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('Saya menyetujui syarat & ketentuan'),
                      value: setuju,
                      onChanged: (v) => setState(() => setuju = v),
                    ),
                    if (!setuju)
                      const Text(
                        'Persetujuan wajib diaktifkan',
                        style: TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
