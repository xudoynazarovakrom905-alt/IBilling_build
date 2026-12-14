import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  final SupabaseClient _client = Supabase.instance.client;

  // CONTRACTS — GET
  Future<List<dynamic>> getContracts() async {
    return await _client
        .from('contracts')
        .select()
        .order('id', ascending: false);
  }

  // CONTRACTS — POST
  Future<Map<String, dynamic>> createContract(
    Map<String, dynamic> data,
  ) async {
    final contract = Map<String, dynamic>.from(data);

    contract.remove('id');
    contract.remove('inn');

    final response = await _client
        .from('contracts')
        .insert(contract)
        .select()
        .single();

    return Map<String, dynamic>.from(response);
  }

  // CONTRACTS — DELETE
  Future<void> deleteContract(dynamic id) async {
    await _client.from('contracts').delete().eq('id', id);
  }

  // INVOICES — GET
  Future<List<dynamic>> getInvoices() async {
    return await _client
        .from('invoices')
        .select()
        .order('id', ascending: false);
  }

  // INVOICES — POST
  Future<Map<String, dynamic>> createInvoice(
    Map<String, dynamic> data,
  ) async {
    final invoice = Map<String, dynamic>.from(data);

    invoice.remove('id');
    invoice.remove('createdAt');

    if (invoice.containsKey('serviceName')) {
      invoice['description'] = invoice.remove('serviceName');
    }

    final response = await _client
        .from('invoices')
        .insert(invoice)
        .select()
        .single();

    return Map<String, dynamic>.from(response);
  }

  // INVOICES — DELETE
  Future<void> deleteInvoice(dynamic id) async {
    await _client.from('invoices').delete().eq('id', id);
  }

  // BARCHA CONTRACTLARNI O'CHIRISH
  Future<void> deleteAllContracts() async {
    final contracts = await getContracts();

    for (final contract in contracts) {
      await deleteContract(contract['id']);
    }
  }

  // BARCHA INVOICELARNI O'CHIRISH
  Future<void> deleteAllInvoices() async {
    final invoices = await getInvoices();

    for (final invoice in invoices) {
      await deleteInvoice(invoice['id']);
    }
  }
}
