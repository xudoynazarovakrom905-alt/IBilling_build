
class ContractModel {
  final int? id;
  final int number;
  final String fish;
  final String amount;
  final int invoice;
  final int invoices;
  final String status;
  final String date;
  final String address;
  final String organizationType;
  final String createdAt;

  ContractModel({
    this.id,
    required this.number,
    required this.fish,
    required this.amount,
    required this.invoice,
    required this.invoices,
    required this.status,
    required this.date,
    required this.address,
    required this.organizationType,
    required this.createdAt,
  });

  factory ContractModel.fromJson(Map<String, dynamic> json) {
    return ContractModel(
      id: json['id'],
      number: json['number'] ?? 0,
      fish: json['fish'] ?? '',
      amount: json['amount'] ?? '',
      invoice: json['invoice'] ?? 0,
      invoices: json['invoices'] ?? 0,
      status: json['status'] ?? '',
      date: json['date'] ?? '',
      address: json['address'] ?? '',
      organizationType: json['organizationType'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}
