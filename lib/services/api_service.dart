import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://00ceefe9f02201ca.mokky.dev';

  Future<List<dynamic>> getData(String endpoint) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception('API error: ${response.statusCode}');
    }
  }

  Future<List<dynamic>> getContracts() {
    return getData('contracts');
  }

  Future<List<dynamic>> getInvoices() {
    return getData('invoices');
  }

  Future<Map<String, dynamic>> createContract(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/contracts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    } else {
      throw Exception('Contract yaratilmadi: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> createInvoice(
    Map<String, dynamic> invoice,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/invoices'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(invoice),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    } else {
      throw Exception('Invoice yaratilmadi: ${response.body}');
    }
  }
  

  Future<void> deleteContract(dynamic id) async {
    final response = await http.delete(Uri.parse('$baseUrl/contracts/$id'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Contract o'chirilmadi: ${response.statusCode}");
    }
  }

  Future<void> deleteInvoice(dynamic id) async {
    final response = await http.delete(Uri.parse('$baseUrl/invoices/$id'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Invoice o'chirilmadi: ${response.statusCode}");
    }
  }

  Future<void> deleteAllContracts() async {
    final contracts = await getContracts();

    for (final contract in contracts) {
      await deleteContract(contract['id']);
    }
  }

  Future<void> deleteAllInvoices() async {
    final invoices = await getInvoices();

    for (final invoice in invoices) {
      await deleteInvoice(invoice['id']);
    }
  }
}
