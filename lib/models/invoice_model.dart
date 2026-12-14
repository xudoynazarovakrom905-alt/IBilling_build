class InvoiceModel {
  final int? id;
  final int number;
  final int contractNumber;
  final String amount;
  final String date;
  final String description;
  final String status;

  InvoiceModel({
    this.id,
    required this.number,
    required this.contractNumber,
    required this.amount,
    required this.date,
    required this.description,
    required this.status,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: (json['id'] as num?)?.toInt(),
      number: (json['number'] as num?)?.toInt() ?? 0,
      contractNumber: (json['contractNumber'] as num?)?.toInt() ?? 0,
      amount: json['amount']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'number': number,
      'contractNumber': contractNumber,
      'amount': amount,
      'date': date,
      'description': description,
      'status': status,
    };
  }
}
