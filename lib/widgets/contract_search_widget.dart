import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ibilling/app_images.dart';
import 'package:ibilling/services/api_service.dart';
import 'package:ibilling/widgets/contract_detail_widget.dart';
import 'package:ibilling/screens/contracts/home/contracts_and_incoive_screen.dart';

class ContractSearchWidget extends StatefulWidget {
  const ContractSearchWidget({super.key});

  @override
  State<ContractSearchWidget> createState() => _ContractSearchWidgetState();
}

class _ContractSearchWidgetState extends State<ContractSearchWidget> {
  final TextEditingController searchController = TextEditingController();

  late Future<List<Map<String, dynamic>>> recordsFuture;

  @override
  void initState() {
    super.initState();
    recordsFuture = loadRecords();
  }

  Future<List<Map<String, dynamic>>> loadRecords() async {
    final results = await Future.wait([
      ApiService().getContracts(),
      ApiService().getInvoices(),
    ]);

    final contracts = results[0].map((item) {
      return {...Map<String, dynamic>.from(item), '_recordType': 'contract'};
    });

    final invoices = results[1].map((item) {
      return {...Map<String, dynamic>.from(item), '_recordType': 'invoice'};
    });

    return [...contracts, ...invoices];
  }

  List<Map<String, dynamic>> searchRecords(
    List<Map<String, dynamic>> records,
    String query,
  ) {
    final normalizedQuery = query.trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );

    if (normalizedQuery.isEmpty) return [];

    final words = normalizedQuery.split(' ');

    return records.where((item) {
      final fullName = (item['fish'] ?? '').toString().toLowerCase().replaceAll(
        RegExp(r'\s+'),
        ' ',
      );

      if (fullName.isEmpty) return false;

      return words.every((word) => fullName.contains(word));
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              color: Colors.black,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: TextField(
                      controller: searchController,
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      cursorColor: Colors.white,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      decoration: const InputDecoration(
                        hintText: 'Search by name or surname',
                        hintStyle: TextStyle(
                          color: Color.fromRGBO(153, 153, 153, 1),
                          fontSize: 12,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isCollapsed: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      searchController.clear();
                      setState(() {});
                    },
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: recordsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color.fromRGBO(22, 127, 112, 1),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Loading error',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  final records = snapshot.data ?? [];

                  final results = searchRecords(records, searchController.text);

                  if (searchController.text.trim().isEmpty) {
                    return Center(
                      child: SvgPicture.asset(
                        AppImages.paper,
                        width: 65,
                        height: 65,
                      ),
                    );
                  }

                  if (results.isEmpty) {
                    return const Center(
                      child: Text(
                        'No results found',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final item = results[index];

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ContractDetailWidget(contract: item),
                            ),
                          );
                        },
                        child: ContractsAndIncoiveScreen(
                          nomber: '№ ${item['number'] ?? ''}',
                          fish: 'Fish:',
                          amount: 'Amount:',
                          lastInvoice: 'Last invoice:',
                          aaa: item['fish']?.toString() ?? '',
                          bbb: item['amount']?.toString() ?? '',
                          ccc: '№ ${item['invoice'] ?? ''}',
                          ddd: item['status']?.toString() ?? '',
                          eee: item['invoices']?.toString() ?? '',
                          date: item['date']?.toString() ?? '',
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
