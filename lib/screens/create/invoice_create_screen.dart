import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ibilling/screens/contracts/bloc/contract_bloc.dart';
import 'package:ibilling/screens/contracts/bloc/contract_event.dart';
import 'package:ibilling/screens/contracts/bloc/contract_state.dart';
import 'package:ibilling/screens/contracts/home/the_top_design.dart';
import 'package:ibilling/widgets/bottom_buttons.dart';

class InvoiceCreateScreen extends StatefulWidget {
  const InvoiceCreateScreen({super.key});

  @override
  State<InvoiceCreateScreen> createState() => _InvoiceCreateScreenState();
}

class _InvoiceCreateScreenState extends State<InvoiceCreateScreen> {
  final serviceNameController = TextEditingController();
  final amountController = TextEditingController();

  String? selectedStatus;
  int? selectedContractNumber;

  final Color backgroundColor = const Color.fromRGBO(12, 12, 12, 1);
  final Color borderColor = const Color.fromRGBO(55, 55, 55, 1);
  final Color textColor = const Color.fromRGBO(241, 241, 241, 1);
  final Color labelColor = const Color.fromRGBO(110, 110, 110, 1);
  final Color accentColor = const Color.fromRGBO(22, 127, 112, 1);

  bool isSaving = false;

  @override
  void dispose() {
    serviceNameController.dispose();
    amountController.dispose();
    super.dispose();
  }

  // INVOICE SAQLASH

  // INVOICE SAQLASH
  Future<void> saveInvoice() async {
    if (selectedContractNumber == null ||
        serviceNameController.text.trim().isEmpty ||
        amountController.text.trim().isEmpty ||
        selectedStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Barcha kerakli maydonlarni to'ldiring")),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final invoiceData = {
        'number': DateTime.now().millisecondsSinceEpoch % 1000000,
        'contractNumber': selectedContractNumber!,
        'serviceName': serviceNameController.text.trim(),
        'amount': amountController.text.trim(),
        'status': selectedStatus!,
        'date': DateTime.now().toString().substring(0, 10),
      };

      final event = CreateInvoice(invoiceData);

      context.read<ContractsBloc>().add(event);

      await event.completer.future;

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invoice muvaffaqiyatli yaratildi')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Xatolik: $e')));
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  InputDecoration inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.black,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor),
        borderRadius: BorderRadius.circular(5),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: accentColor),
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }

  Widget buildLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(title, style: TextStyle(fontSize: 12, color: labelColor)),
    );
  }

  Widget buildTextField(
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: textColor, fontSize: 12),
      decoration: inputDecoration(),
    );
  }

  Widget buildContractDropdown() {
    return BlocBuilder<ContractsBloc, ContractsState>(
      builder: (context, state) {
        final contracts = context.read<ContractsBloc>().availableContracts;

        if (contracts.isEmpty) {
          return const Text(
            'Avval contract yarating',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          );
        }

        final selectedExists = contracts.any(
          (contract) =>
              (contract['number'] as num?)?.toInt() == selectedContractNumber,
        );

        return DropdownButtonFormField<int>(
          value: selectedExists ? selectedContractNumber : null,
          isExpanded: true,
          dropdownColor: const Color.fromRGBO(45, 45, 48, 1),
          icon: const Icon(
            Icons.arrow_drop_down_circle,
            color: Color.fromRGBO(100, 100, 100, 1),
            size: 18,
          ),
          decoration: inputDecoration(),
          style: TextStyle(color: textColor, fontSize: 12),
          hint: const Text(
            'Contractni tanlang',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          items: contracts.map((contract) {
            final number = (contract['number'] as num?)?.toInt();
            return DropdownMenuItem<int>(
              value: number,
              child: Text(
                '№ ${number ?? ''} — ${contract['fish'] ?? ''}',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).where((item) => item.value != null).toList(),
          onChanged: (value) {
            setState(() {
              selectedContractNumber = value;
            });
          },
        );
      },
    );
  }

  Widget buildStatusDropdown() {
    final statuses = [
      'Paid',
      'In process',
      'Rejected by Payme',
      'Rejected by IQ',
    ];

    return DropdownButtonFormField<String>(
      value: selectedStatus,
      isExpanded: true,
      dropdownColor: const Color.fromRGBO(45, 45, 48, 1),
      icon: const Icon(
        Icons.arrow_drop_down_circle,
        color: Color.fromRGBO(100, 100, 100, 1),
        size: 18,
      ),
      decoration: inputDecoration(),
      style: TextStyle(color: textColor, fontSize: 12),
      items: statuses.map((status) {
        return DropdownMenuItem<String>(
          value: status,
          child: Row(
            children: [
              buildRadioCircle(selectedStatus == status),
              const SizedBox(width: 10),
              Text(status),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedStatus = value;
        });
      },
    );
  }

  Widget buildRadioCircle(bool isSelected) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? accentColor : const Color.fromRGBO(80, 80, 80, 1),
          width: 2,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const TheTopDesign(title: 'New invoice'),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildLabel('Contract'),
                    buildContractDropdown(),

                    const SizedBox(height: 12),

                    buildLabel('Xizmat nomi'),
                    buildTextField(serviceNameController),

                    const SizedBox(height: 12),

                    buildLabel('Invoice summasi'),
                    buildTextField(
                      amountController,
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 12),

                    buildLabel('Status of the invoice'),
                    buildStatusDropdown(),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : saveInvoice,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Save invoice',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomButtons(),
    );
  }
}
