import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ibilling/screens/contracts/home/contracts_and_incoive_screen.dart';

import 'package:ibilling/screens/contracts/home/the_top_design.dart';
import 'package:ibilling/screens/single/saved_cubit.dart';
import 'package:ibilling/utils/date_formatter.dart';
import 'package:ibilling/widgets/contract_detail_widget.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(20, 20, 22, 1),
      body: Column(
        children: [
          const TheTopDesign(title: 'Saved'),

          Expanded(
            child: BlocBuilder<SavedCubit, List<Map<String, dynamic>>>(
              builder: (context, savedContracts) {
                if (savedContracts.isEmpty) {
                  return const Center(
                    child: Text(
                      'No saved contracts',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: savedContracts.length,
                  itemBuilder: (context, index) {
                    final contract = savedContracts[index];

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ContractDetailWidget(contract: contract),
                          ),
                        );
                      },
                      child: ContractsAndIncoiveScreen(
                        nomber: '№ ${contract['number'] ?? ''}',
                        fish: 'Fish:',
                        amount: 'Amount:',
                        lastInvoice: 'Last invoice:',
                        aaa: contract['fish']?.toString() ?? '',
                        bbb: contract['amount']?.toString() ?? '',
                        ccc: '№ ${contract['invoice'] ?? ''}',
                        ddd: contract['status']?.toString() ?? '',
                        eee: contract['invoices']?.toString() ?? '',
                        date: formatDate(contract['date']),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
