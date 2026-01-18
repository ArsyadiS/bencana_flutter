import 'package:flutter/material.dart';
import 'services/bencana_services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bencana Alam',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const BencanaPage(),
    );
  }
}

class BencanaPage extends StatefulWidget {
  const BencanaPage({super.key});

  @override
  State<BencanaPage> createState() => _BencanaPageState();
}

class _BencanaPageState extends State<BencanaPage> {
  final BencanaService service = BencanaService();
  List bencanaList = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchBencana();
  }

  // Fungsi ambil data dari API
  void fetchBencana() async {
    setState(() {
      loading = true;
    });
    try {
      final data = await service.getAllBencana();
      setState(() {
        bencanaList = data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil data: $e')),
      );
    }
  }

  // Fungsi hapus bencana
  void deleteBencana(int id) async {
    try {
      await service.deleteBencana(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bencana berhasil dihapus')),
      );
      fetchBencana(); // refresh list
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  void showAddEditDialog({Map? bencana}) {
    final TextEditingController namaController =
        TextEditingController(text: bencana?['nama_bencana'] ?? '');
    final TextEditingController lokasiController =
        TextEditingController(text: bencana?['lokasi'] ?? '');
    final TextEditingController tanggalController =
        TextEditingController(text: bencana?['tanggal'] ?? '');
    final TextEditingController deskripsiController =
        TextEditingController(text: bencana?['deskripsi'] ?? '');
    final TextEditingController statusController =
        TextEditingController(text: bencana?['status'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(bencana == null ? 'Tambah Bencana' : 'Edit Bencana'),
        content: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Bencana',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: lokasiController,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: tanggalController,
                  keyboardType: TextInputType.datetime,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal (YYYY-MM-DD)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: deskripsiController,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: statusController,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Validasi sederhana
              if (namaController.text.isEmpty ||
                  lokasiController.text.isEmpty ||
                  tanggalController.text.isEmpty ||
                  deskripsiController.text.isEmpty ||
                  statusController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Semua field harus diisi!')),
                );
                return;
              }

              Map<String, dynamic> data = {
                'nama_bencana': namaController.text,
                'lokasi': lokasiController.text,
                'tanggal': tanggalController.text,
                'deskripsi': deskripsiController.text,
                'status': statusController.text,
              };

              try {
                if (bencana == null) {
                  // Tambah baru
                  await service.createBencana(data);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bencana berhasil ditambahkan')),
                  );
                } else {
                  // Update
                  await service.updateBencana(bencana['id'], data);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bencana berhasil diupdate')),
                  );
                }
                Navigator.pop(context); // tutup popup
                fetchBencana(); // refresh list
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan data: $e')),
                );
              }
            },
            child: Text(bencana == null ? 'Tambah' : 'Update'),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Bencana Alam'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchBencana,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              showAddEditDialog(); // popup kosong untuk tambah
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : bencanaList.isEmpty
              ? const Center(child: Text('Tidak ada data bencana'))
              : ListView.builder(
                  itemCount: bencanaList.length,
                  itemBuilder: (context, index) {
                    final bencana = bencanaList[index];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(bencana['nama_bencana']),
                        subtitle: Text('${bencana['lokasi']} - ${bencana['tanggal']}'),
                        onTap: () {
                          // Klik item → popup edit muncul
                          showAddEditDialog(bencana: bencana);
                        },
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            deleteBencana(bencana['id']);
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
