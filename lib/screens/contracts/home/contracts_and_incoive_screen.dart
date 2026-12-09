

import 'package:flutter/material.dart';

class ContractsAndIncoiveScreen extends StatelessWidget {
  const ContractsAndIncoiveScreen({
    super.key,
    required this.nomber,
    required this.fish,
    required this.amount,
    required this.lastInvoice,
    required this.aaa,
    required this.bbb,
    required this.ccc,
    required this.ddd,
    required this.eee,
    this.date = '31.01.2021',
  });

  final String nomber;
  final String fish;
  final String amount;
  final String lastInvoice;

  final String aaa;
  final String bbb;
  final String ccc;
  final String ddd;
  final String eee;
  final String date;

  Color getStatusColor(String status) {
    if (status == 'Paid') {
      return const Color.fromRGBO(22, 127, 112, 1);
    }

    if (status == 'In process') {
      return const Color.fromRGBO(253, 171, 42, 1);
    }

    return const Color.fromRGBO(248, 83, 121, 1);
  }

  Color getStatusBackground(String status) {
    if (status == 'Paid') {
      return const Color.fromRGBO(22, 127, 112, 0.25);
    }

    if (status == 'In process') {
      return const Color.fromRGBO(253, 171, 42, 0.25);
    }

    return const Color.fromRGBO(248, 83, 121, 0.25);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(42, 42, 45, 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Number va status
          Row(
            children: [
              const Icon(
                Icons.description,
                color: Color.fromRGBO(22, 127, 112, 1),
                size: 16,
              ),

              const SizedBox(width: 7),

              Text(
                nomber,
                style: const TextStyle(
                  color: Color.fromRGBO(220, 220, 220, 1),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const Spacer(),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: getStatusBackground(ddd),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  ddd,
                  style: TextStyle(
                    color: getStatusColor(ddd),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Fish
          _buildInfoRow(fish, aaa),

          const SizedBox(height: 3),

          // Amount
          _buildInfoRow(amount, bbb),

          const SizedBox(height: 3),

          // Last invoice
          _buildInfoRow(lastInvoice, ccc),

          const SizedBox(height: 3),

          // Number of invoices va date
          Row(
            children: [
              Expanded(child: _buildInfoRow('Number of invoices:', eee)),

              Text(
                date,
                style: const TextStyle(
                  color: Color.fromRGBO(150, 150, 150, 1),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color.fromRGBO(220, 220, 220, 1),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color.fromRGBO(160, 160, 160, 1),
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}
