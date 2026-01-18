import 'dart:convert';
import 'package:http/http.dart' as http;

class BencanaService {
  // Jika pakai emulator Android, ganti 127.0.0.1 -> 10.0.2.2
  final String baseUrl = "http://127.0.0.1:8000/api/bencana";

  Future<List> getAllBencana() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Gagal mengambil data');
    }
  }

  Future<Map> createBencana(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    if (response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('Gagal menambahkan bencana');
    }
  }

  Future<Map> updateBencana(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Gagal mengupdate bencana');
    }
  }

  Future<void> deleteBencana(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus bencana');
    }
  }
}