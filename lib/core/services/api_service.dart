import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api';
      }
    } catch (_) {}
    return 'http://127.0.0.1:8000/api';
  }

  // Melakukan request GET ke Laravel API
  Future<List<dynamic>> getTargets() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/targets'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        return decoded['data'] ?? [];
      } else {
        throw HttpException('Server error: ${response.statusCode}');
      }
    } on SocketException catch (_) {
      throw const SocketException('Server Laravel tidak terjangkau (Offline)');
    } catch (e) {
      throw Exception('Gagal memuat target: $e');
    }
  }

  // Melakukan request POST untuk membuat target baru
  Future<Map<String, dynamic>> createTarget(String title, String deadline) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/targets'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'title': title,
          'deadline': deadline,
        }),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = json.decode(response.body);
        return decoded['data'] ?? decoded;
      } else {
        throw HttpException('Gagal membuat: ${response.statusCode}');
      }
    } on SocketException catch (_) {
      throw const SocketException('Server Laravel tidak terjangkau (Offline)');
    } catch (e) {
      throw Exception('Gagal menyimpan target: $e');
    }
  }

  // Melakukan request PUT untuk update status target
  Future<void> updateTargetStatus(String id, bool isCompleted) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/targets/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'is_completed': isCompleted ? 1 : 0,
        }),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) {
        throw HttpException('Gagal update: ${response.statusCode}');
      }
    } on SocketException catch (_) {
      throw const SocketException('Server Laravel tidak terjangkau (Offline)');
    } catch (e) {
      throw Exception('Gagal memperbarui status: $e');
    }
  }

  // Melakukan request GET untuk statistik mingguan
  Future<List<dynamic>> getWeeklyStats() async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final response = await http.get(
        Uri.parse('$baseUrl/targets/stats/weekly?t=$timestamp'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        return decoded['data'] ?? [];
      } else {
        throw HttpException('Server error: ${response.statusCode}');
      }
    } on SocketException catch (_) {
      throw const SocketException('Server Laravel tidak terjangkau (Offline)');
    } catch (e) {
      throw Exception('Gagal memuat statistik: $e');
    }
  }
}
