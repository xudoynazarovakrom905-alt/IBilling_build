import 'package:flutter/material.dart';
import 'package:ibilling/screens/contracts/bloc/contract_bloc.dart';
import 'package:ibilling/screens/contracts/bloc/contract_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ibilling/utils/date_formatter.dart';

class ContractDetailsScreen extends StatelessWidget {
  final Map<String, String> contract;
  final List<Map<String, String>> allContracts;

  const ContractDetailsScreen({
    super.key,
    required this.contract,
    required this.allContracts,
  });

  final Color backgroundColor = const Color(0xFF000000);
  final Color cardColor = const Color(0xFF2A2A2D);
  final Color greyColor = const Color(0xFF999999);

  Color getStatusColor(String status) {
    if (status == 'Paid') {
      return const Color(0xFF168F80);
    }

    if (status == 'In process') {
      return const Color(0xFFF5A623);
    }

    return const Color(0xFFF85379);
  }

  @override
  Widget build(BuildContext context) {
    // Shu mijozning boshqa shartnomalarini topamiz.
    final relatedContracts = allContracts.where((item) {
      return item['fish'] == contract['fish'] && !identical(item, contract);
    }).toList();

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // TOP BAR
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              color: const Color(0xFF141416),
              child: Row(
                children: [
                  const Icon(
                    Icons.description,
                    color: Color(0xFF00A795),
                    size: 19,
                  ),

                  const SizedBox(width: 10),

                  Text(
                    '№ ${contract['number']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const Spacer(),

                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.bookmark_border,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // MAIN CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CONTRACT INFORMATION CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          detailRow(
                            'Fisher`s full name:',
                            contract['fish'] ?? '',
                          ),

                          detailRow(
                            'Status of the contract:',
                            contract['status'] ?? '',
                          ),

                          detailRow('Amount:', contract['amount'] ?? ''),

                          detailRow(
                            'Last invoice:',
                            '№ ${contract['invoice'] ?? ''}',
                          ),

                          detailRow(
                            'Number of invoices:',
                            contract['invoices'] ?? '',
                          ),

                          detailRow(
                            'Address of the organization:',
                            contract['address']?.isNotEmpty == true
                                ? contract['address']!
                                : 'Not specified',
                          ),

                          detailRow(
                            'ITN/IEC of the organization:',
                            contract['itn']?.isNotEmpty == true
                                ? contract['itn']!
                                : 'Not specified',
                          ),

                          detailRow(
                            'Created at:',
                            contract['createdAt']?.isNotEmpty == true
                                ? formatDate(contract['createdAt'])
                                : 'Not specified',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // DELETE AND CREATE BUTTONS
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () {
                                final id = int.tryParse(contract['id'] ?? '');

                                if (id == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Contract ID topilmadi'),
                                    ),
                                  );
                                  return;
                                }

                                context.read<ContractsBloc>().add(
                                  DeleteContract(id),
                                );

                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF49111D),
                                foregroundColor: const Color(0xFFFF315B),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: const Text(
                                'Delete contract',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Create contract function is not connected yet',
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF009F8D),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: const Text(
                                'Create contract',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // OTHER CONTRACTS TITLE
                    Text(
                      'Other contracts with ${contract['fish']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // OTHER CONTRACTS LIST
                    if (relatedContracts.isEmpty)
                      Text(
                        'No other contracts',
                        style: TextStyle(color: greyColor, fontSize: 14),
                      )
                    else
                      ...relatedContracts.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: relatedContractCard(context, item),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MAIN INFORMATION ROW
  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$title ',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),

            TextSpan(
              text: value,
              style: TextStyle(color: greyColor, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // OTHER CONTRACT CARD
  Widget relatedContractCard(BuildContext context, Map<String, String> item) {
    final status = item['status'] ?? '';

    return InkWell(
      borderRadius: BorderRadius.circular(7),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ContractDetailsScreen(
              contract: item,
              allContracts: allContracts,
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.description,
                  color: Color(0xFF00A795),
                  size: 16,
                ),

                const SizedBox(width: 5),

                Text(
                  '№ ${item['number']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const Spacer(),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(status).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: getStatusColor(status),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 9),

            detailRow('Fish:', item['fish'] ?? ''),

            detailRow('Amount', item['amount'] ?? ''),

            detailRow('Last invoice:', '№ ${item['invoice'] ?? ''}'),

            Row(
              children: [
                Text(
                  'Number of invoices: ${item['invoices'] ?? ''}',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),

                const Spacer(),

                Text(
                  formatDate(item['date']),
                  style: TextStyle(color: greyColor, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
