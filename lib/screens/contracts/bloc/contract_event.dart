import 'dart:async';
import '../../../filter/filter_result.dart';

abstract class ContractsEvent {}

class LoadContracts extends ContractsEvent {}

class LoadMoreContracts extends ContractsEvent {}

class ChangeContractsTab extends ContractsEvent {
  final int tabIndex;

  ChangeContractsTab(this.tabIndex);
}

class ApplyContractsFilter extends ContractsEvent {
  final FilterResult result;

  ApplyContractsFilter(this.result);
}

class CreateContract extends ContractsEvent {
  final Map<String, dynamic> contract;
  final Completer<Map<String, dynamic>> completer;

  CreateContract(this.contract) : completer = Completer<Map<String, dynamic>>();
}

class CreateInvoice extends ContractsEvent {
  final Map<String, dynamic> invoice;
  final Completer<Map<String, dynamic>> completer;

  CreateInvoice(this.invoice) : completer = Completer<Map<String, dynamic>>();
}

class DeleteContract extends ContractsEvent {
  final int id;

  DeleteContract(this.id);
}
