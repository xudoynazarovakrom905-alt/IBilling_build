import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:ibilling/app_images.dart';
import 'package:ibilling/screens/contracts/bloc/contract_bloc.dart';
import 'package:ibilling/screens/contracts/bloc/contract_event.dart';
import 'package:ibilling/screens/histories/history_bloc.dart';
import 'package:ibilling/screens/histories/history_event.dart';
import 'package:ibilling/screens/single/saved_cubit.dart';
import 'package:ibilling/services/api_service.dart';
import 'package:ibilling/utils/date_formatter.dart';
import 'package:ibilling/widgets/bottom_buttons.dart';

class ContractDetailWidget extends StatelessWidget {
  final Map<String, dynamic> contract;

  const ContractDetailWidget({super.key, required this.contract});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(0, 0, 0, 1),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                color: const Color.fromRGBO(20, 20, 22, 1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppImages.document,
                          color: const Color.fromRGBO(0, 167, 149, 1),
                          height: 18,
                          width: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '№ ${contract['number'] ?? ''}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    // SAVE ICON
                    BlocBuilder<SavedCubit, List<Map<String, dynamic>>>(
                      builder: (context, savedContracts) {
                        final isSaved = savedContracts.any(
                          (item) => item['number'] == contract['number'],
                        );

                        return GestureDetector(
                          onTap: () {
                            context.read<SavedCubit>().toggleSaved(contract);
                          },
                          child: SvgPicture.asset(
                            AppImages.bookmark,
                            color: isSaved
                                ? const Color.fromRGBO(0, 167, 149, 1)
                                : Colors.white,
                            height: 20,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // CONTRACT INFORMATION
              Container(
                margin: const EdgeInsets.all(10),
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(40, 40, 42, 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoText(
                      "Fisher's full name:",
                      contract['fish']?.toString() ?? '',
                    ),
                    _infoText(
                      "Status of the contract:",
                      contract['status']?.toString() ?? '',
                    ),
                    _infoText("Amount:", contract['amount']?.toString() ?? ''),
                    _infoText(
                      "Last invoice:",
                      '№ ${contract['invoice'] ?? ''}',
                    ),
                    _infoText(
                      "Number of invoices:",
                      contract['invoices']?.toString() ?? '',
                    ),
                    _infoText(
                      "Address of the organization:",
                      contract['address']?.toString() ?? '',
                    ),
                    _infoText(
                      "ITN/IEC of the organithation:",
                      contract['inn']?.toString() ?? '',
                    ),
                    _infoText("Created at:", formatDate(contract['createdAt'])),
                  ],
                ),
              ),

              // BUTTONS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _actionButton(
                        title: 'Delete contract',
                        color: const Color.fromRGBO(255, 66, 109, 1),
                        onTap: () => _showDeleteDialog(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _actionButton(
                        title: 'Create contract',
                        color: const Color.fromRGBO(0, 143, 127, 1),
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ),

              // OTHER CONTRACTS FROM API
              FutureBuilder<List<dynamic>>(
                future: ApiService().getContracts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(
                          color: Color.fromRGBO(22, 127, 112, 1),
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Padding(
                      padding: EdgeInsets.all(15),
                      child: Text(
                        'Contracts loading error',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  final allContracts = snapshot.data ?? [];

                  final currentFish = (contract['fish'] ?? '')
                      .toString()
                      .trim()
                      .toLowerCase();

                  final currentNumber =
                      (contract['number'] ?? contract['contractNumber'] ?? '')
                          .toString();

                  final otherContracts = allContracts
                      .map((item) => Map<String, dynamic>.from(item))
                      .where((item) {
                        final fish = (item['fish'] ?? '')
                            .toString()
                            .trim()
                            .toLowerCase();

                        final number =
                            (item['number'] ?? item['contractNumber'] ?? '')
                                .toString();

                        return fish == currentFish && number != currentNumber;
                      })
                      .toList();

                  if (otherContracts.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(15),
                      child: Text(
                        'Other contracts not found',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 10,
                          top: 20,
                          bottom: 10,
                        ),
                        child: Text(
                          'Other contracts with ${contract['fish'] ?? ''}',
                          maxLines: 2,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      ...otherContracts.map((item) {
                        final status = (item['status'] ?? '').toString();
                        Color _getStatusColor(String status) {
                          switch (status.trim().toLowerCase()) {
                            case 'paid':
                              return const Color.fromRGBO(22, 127, 112, 1);

                            case 'in process':
                              return const Color.fromRGBO(253, 171, 42, 1);

                            case 'rejected by iq':
                            case 'rejected by payme':
                              return const Color.fromRGBO(248, 83, 121, 1);

                            default:
                              return Colors.white;
                          }
                        }

                        return _contractCard(
                          number:
                              '№ ${item['number'] ?? item['contractNumber'] ?? ''}',
                          name: (item['fish'] ?? '').toString(),
                          amount: (item['amount'] ?? '').toString(),
                          invoice: '№ ${item['invoice'] ?? ''}',
                          invoices: (item['invoices'] ?? '').toString(),
                          date: formatDate(item['createdAt'] ?? item['date']),
                          status: status,
                          statusColor: _getStatusColor(status),
                        );
                      }),
                    ],
                  );
                },
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomButtons(),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context) async {
    final comment = await showDialog<String>(
      context: context,
      builder: (context) {
        return const _DeleteCommentDialog();
      },
    );

    if (comment == null || !context.mounted) return;

    try {
      final apiService = ApiService();

      // contractNumber mavjud bo'lsa, bu invoice hisoblanadi.
      final isInvoice = contract.containsKey('contractNumber');

      // Kerakli API ro'yxatini olamiz.
      final records = isInvoice
          ? await apiService.getInvoices()
          : await apiService.getContracts();

      debugPrint('API RECORDS: $records');

      // Detail oynasidagi number bo'yicha asl API yozuvini topamiz.
      Map<String, dynamic>? apiRecord;

      for (final item in records) {
        final record = Map<String, dynamic>.from(item);

        if (record['number'].toString() == contract['number'].toString()) {
          apiRecord = record;
          break;
        }
      }

      if (apiRecord == null) {
        throw Exception('Yozuv API dan topilmadi');
      }

      // Haqiqiy API ID sini olamiz.
      final id = int.tryParse(apiRecord['id'].toString());

      if (id == null) {
        throw Exception('API yozuvida haqiqiy ID topilmadi');
      }

      // Kerakli collection dan o'chiramiz.
      if (isInvoice) {
        await apiService.deleteInvoice(id);
      } else {
        await apiService.deleteContract(id);
      }

      if (!context.mounted) return;

      // Agar yozuv Saved ichida bo'lsa, undan ham olib tashlaymiz.
      final savedCubit = context.read<SavedCubit>();

      for (final item in List<Map<String, dynamic>>.from(savedCubit.state)) {
        if (item['number'].toString() == contract['number'].toString() &&
            item.containsKey('contractNumber') == isInvoice) {
          savedCubit.toggleSaved(item);
          break;
        }
      }

      // Asosiy ro'yxat va History ni yangilaymiz.
      context.read<ContractsBloc>().add(LoadContracts());
      context.read<HistoryBloc>().add(LoadHistory());

      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("O'chirishda xatolik: $e")));
    }
  }

  // INFORMATION TEXT
  Widget _infoText(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$title ',
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                color: Color.fromRGBO(180, 180, 180, 1),
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BUTTON
  Widget _actionButton({
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 35,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // CONTRACT CARD
  Widget _contractCard({
    required String number,
    required String name,
    required String amount,
    required String invoice,
    required String invoices,
    required String date,
    required String status,
    required Color statusColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      padding: const EdgeInsets.all(10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color.fromRGBO(40, 40, 42, 1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TOP ROW
          Row(
            children: [
              SvgPicture.asset(
                AppImages.document,
                height: 20,
                width: 20,
                color: const Color.fromRGBO(0, 167, 149, 1),
              ),
              const SizedBox(width: 5),
              Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  status,
                  style: TextStyle(color: statusColor, fontSize: 14),
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          _cardInfo('Fish:', name),
          _cardInfo('Amount:', amount),
          _cardInfo('Last invoice:', invoice),
          _cardInfo('Number of invoices:', invoices),
          _cardInfo('Date:', date),
        ],
      ),
    );
  }

  // CONTRACT CARD TEXT
  Widget _cardInfo(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$title ',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                color: Color.fromRGBO(180, 180, 180, 1),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteCommentDialog extends StatefulWidget {
  const _DeleteCommentDialog();

  @override
  State<_DeleteCommentDialog> createState() => _DeleteCommentDialogState();
}

class _DeleteCommentDialogState extends State<_DeleteCommentDialog> {
  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color.fromRGBO(40, 40, 42, 1),
      title: const Text(
        'Leave a comment, why are you deleting this contract?',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: TextField(
        controller: controller,
        maxLines: 3,
        style: const TextStyle(color: Colors.white, fontSize: 12),
        decoration: InputDecoration(
          hintText: 'Type a comment',
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: const Color.fromRGBO(90, 90, 90, 1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFF512D38),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.pinkAccent),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFFF326B),
                ),
                onPressed: () {
                  Navigator.pop(context, controller.text.trim());
                },
                child: const Text(
                  'Done',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
