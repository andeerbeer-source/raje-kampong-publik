import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl =
      'https://rajekampong.dprd.beltim.go.id/api/public';
  static const String _historyKey = 'riwayat_tiket_pengaduan';

  // Ambil data dropdown Tujuan & Bidang.
  static Future<Map<String, dynamic>> getReferensi() async {
    final response = await http.get(
      Uri.parse('$baseUrl/referensi'),
      headers: {'Accept': 'application/json'},
    );

    final body = _decodeResponse(response);
    if (response.statusCode == 200 && body is Map<String, dynamic>) {
      return body;
    }
    throw Exception(_message(body, 'Gagal memuat data referensi'));
  }

  // Kirim Pengaduan Baru.
  static Future<Map<String, dynamic>> kirimPengaduan({
    required Map<String, String> fields,
    required File fileKtp,
    File? filePhoto,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/pengaduan'),
    );
    request.headers['Accept'] = 'application/json';
    request.fields.addAll(fields);
    request.files.add(await http.MultipartFile.fromPath('ktp', fileKtp.path));

    if (filePhoto != null) {
      request.files
          .add(await http.MultipartFile.fromPath('photo', filePhoto.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final body = _decodeResponse(response);

    if (response.statusCode == 201 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      final data = body['data'];
      if (data is Map && data['kode'] != null) {
        await simpanRiwayatTiket(data['kode'].toString());
      }
      return body;
    }

    throw Exception(_message(body, 'Gagal mengirim pengaduan'));
  }

  // Cari Pengaduan berdasarkan Kode Tiket.
  static Future<Map<String, dynamic>> cariPengaduan(String kode) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/pengaduan/cari/${Uri.encodeComponent(kode.trim())}',
      ),
      headers: {'Accept': 'application/json'},
    );
    final body = _decodeResponse(response);

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true &&
        body['data'] is Map<String, dynamic>) {
      final data = body['data'] as Map<String, dynamic>;
      if (data['kode'] != null) {
        await simpanRiwayatTiket(data['kode'].toString());
      }
      return data;
    }

    throw Exception(_message(body, 'Tiket tidak ditemukan'));
  }

  // Update / Edit Pengaduan.
  static Future<Map<String, dynamic>> updatePengaduan({
    required int id,
    required Map<String, String> fields,
    File? fileKtp,
    File? filePhoto,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/pengaduan/$id/update'),
    );
    request.headers['Accept'] = 'application/json';
    request.fields.addAll(fields);

    if (fileKtp != null) {
      request.files.add(await http.MultipartFile.fromPath('ktp', fileKtp.path));
    }
    if (filePhoto != null) {
      request.files
          .add(await http.MultipartFile.fromPath('photo', filePhoto.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final body = _decodeResponse(response);

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return body;
    }

    throw Exception(_message(body, 'Gagal memperbarui pengaduan'));
  }

  // Hapus Pengaduan.
  static Future<String> hapusPengaduan(int id, String kode) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/pengaduan/$id'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'kode': kode}),
    );
    final body = _decodeResponse(response);

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      await hapusRiwayatTiket(kode);
      return body['message']?.toString() ?? 'Berhasil dihapus';
    }

    throw Exception(_message(body, 'Gagal menghapus pengaduan'));
  }

  // Simpan riwayat kode tiket lokal di HP.
  static Future<void> simpanRiwayatTiket(String kode) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_historyKey) ?? <String>[];
    list.remove(kode);
    list.insert(0, kode);

    if (list.length > 20) {
      list.removeRange(20, list.length);
    }
    await prefs.setStringList(_historyKey, list);
  }

  static Future<List<String>> ambilRiwayatTiket() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? <String>[];
  }

  static Future<void> hapusRiwayatTiket(String kode) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_historyKey) ?? <String>[];
    list.remove(kode);
    await prefs.setStringList(_historyKey, list);
  }

  static dynamic _decodeResponse(http.Response response) {
    if (response.body.isEmpty) return <String, dynamic>{};
    try {
      return jsonDecode(response.body);
    } on FormatException {
      return <String, dynamic>{
        'message': 'Server mengirim respons yang tidak valid '
            '(HTTP ${response.statusCode}).',
      };
    }
  }

  static String _message(dynamic body, String fallback) {
    if (body is Map && body['message'] != null) {
      return body['message'].toString();
    }
    return fallback;
  }
}
