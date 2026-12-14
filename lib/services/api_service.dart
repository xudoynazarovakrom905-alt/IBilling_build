import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ==================== CONTRACTS ====================

  // GET CONTRACTS
  Future<List<dynamic>> getContracts() async {
    final response = await _supabase
        .from('contracts')
        .select()
        .order('id', ascending: false);

    return response;
  }

  // CREATE CONTRACT
  Future<Map<String, dynamic>> createContract(Map<String, dynamic> data) async {
    final contract = Map<String, dynamic>.from(data);

    contract.remove('id');
    contract.remove('inn');

    final response = await _supabase
        .from('contracts')
        .insert(contract)
        .select()
        .single();

    return Map<String, dynamic>.from(response);
  }

  // DELETE CONTRACT
  Future<void> deleteContract(dynamic id) async {
    await _supabase.from('contracts').delete().eq('id', id);
  }

  // DELETE ALL CONTRACTS
  Future<void> deleteAllContracts() async {
    await _supabase.from('contracts').delete().neq('id', -1);
  }

  // ==================== INVOICES ====================

  // GET INVOICES
  Future<List<dynamic>> getInvoices() async {
    final response = await _supabase
        .from('invoices')
        .select()
        .order('id', ascending: false);

    return response;
  }

  // CREATE INVOICE
  Future<Map<String, dynamic>> createInvoice(Map<String, dynamic> data) async {
    final invoice = Map<String, dynamic>.from(data);

    invoice.remove('id');
    invoice.remove('createdAt');

    if (invoice.containsKey('serviceName')) {
      invoice['description'] = invoice.remove('serviceName');
    }

    final response = await _supabase
        .from('invoices')
        .insert(invoice)
        .select()
        .single();

    return Map<String, dynamic>.from(response);
  }

  // DELETE INVOICE
  Future<void> deleteInvoice(dynamic id) async {
    await _supabase.from('invoices').delete().eq('id', id);
  }

  // DELETE ALL INVOICES
  Future<void> deleteAllInvoices() async {
    await _supabase.from('invoices').delete().neq('id', -1);
  }
}
