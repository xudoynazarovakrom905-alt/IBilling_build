import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ibilling/screens/contracts/bloc/contract_bloc.dart';
import 'package:ibilling/screens/contracts/bloc/contract_event.dart';

import 'package:ibilling/screens/contracts/home/the_top_design.dart';
import 'package:ibilling/widgets/bottom_buttons.dart';

class ContractCreateScreen extends StatefulWidget {
  const ContractCreateScreen({super.key});

  @override
  State<ContractCreateScreen> createState() => _ContractCreateScreenState();
}

class _ContractCreateScreenState extends State<ContractCreateScreen> {
  String? selectedPerson;
  String? selectedStatus;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController innController = TextEditingController();

  final Color backgroundColor = const Color.fromRGBO(12, 12, 12, 1);
  final Color borderColor = const Color.fromRGBO(55, 55, 55, 1);
  final Color textColor = const Color.fromRGBO(241, 241, 241, 1);
  final Color labelColor = const Color.fromRGBO(110, 110, 110, 1);
  final Color accentColor = const Color.fromRGBO(22, 127, 112, 1);

  bool isSaving = false;

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    innController.dispose();
    super.dispose();
  }

  InputDecoration inputDecoration({Widget? suffixIcon}) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.black,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(5),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: accentColor, width: 1),
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }

  Widget buildLabel(String title) {
    return Text(title, style: TextStyle(fontSize: 12, color: labelColor));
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

  Widget buildPersonDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedPerson,
      isExpanded: true,
      dropdownColor: const Color.fromRGBO(45, 45, 48, 1),
      icon: const Icon(
        Icons.arrow_drop_down_circle,
        color: Color.fromRGBO(100, 100, 100, 1),
        size: 18,
      ),
      decoration: inputDecoration(),
      style: TextStyle(color: textColor, fontSize: 12),
      selectedItemBuilder: (context) {
        return [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Физическое'),
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Юридическое'),
          ),
        ];
      },
      items: [
        DropdownMenuItem(
          value: 'Физическое',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Физическое'),
              buildRadioCircle(selectedPerson == 'Физическое'),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 'Юридическое',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Юридическое'),
              buildRadioCircle(selectedPerson == 'Юридическое'),
            ],
          ),
        ),
      ],
      onChanged: (value) {
        setState(() {
          selectedPerson = value;
        });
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
      selectedItemBuilder: (context) {
        return statuses.map((status) {
          return Align(alignment: Alignment.centerLeft, child: Text(status));
        }).toList();
      },
      items: statuses.map((status) {
        return DropdownMenuItem<String>(
          value: status,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(status),
              buildRadioCircle(selectedStatus == status),
              // shu yerga dumaloq buttonlar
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

  Widget buildTextField({
    required TextEditingController controller,
    Widget? suffixIcon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(color: textColor, fontSize: 12),
      decoration: inputDecoration(suffixIcon: suffixIcon),
    );
  }

  // CONTRACT SAQLASH
  Future<void> saveContract() async {
    if (selectedPerson == null ||
        selectedStatus == null ||
        nameController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Barcha kerakli maydonlarni to'ldiring")),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final contractData = {
        'number': DateTime.now().millisecondsSinceEpoch % 1000000,
        'fish': nameController.text.trim(),
        'amount': '0 UZS',
        'invoice': 0,
        'invoices': 0,
        'status': selectedStatus!,
        'date': DateTime.now().toString().substring(0, 10),
        'address': addressController.text.trim(),
        'organizationType': selectedPerson!,
        'inn': innController.text.trim(),
        'createdAt': DateTime.now().toString(),
      };

      final event = CreateContract(contractData);

      context.read<ContractsBloc>().add(event);

      await event.completer.future;

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contract muvaffaqiyatli yaratildi')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const TheTopDesign(title: 'New contract'),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildLabel('Лицо'),
                    const SizedBox(height: 5),
                    buildPersonDropdown(),

                    const SizedBox(height: 12),

                    buildLabel("Fisher's full name"),
                    const SizedBox(height: 5),
                    buildTextField(controller: nameController),

                    const SizedBox(height: 12),

                    buildLabel('Address of the organization'),
                    const SizedBox(height: 5),
                    buildTextField(controller: addressController, maxLines: 2),

                    const SizedBox(height: 12),

                    buildLabel('ИНН'),
                    const SizedBox(height: 5),
                    buildTextField(
                      controller: innController,
                      suffixIcon: Icon(
                        Icons.help,
                        color: Colors.grey.shade600,
                        size: 16,
                      ),
                    ),

                    const SizedBox(height: 12),

                    buildLabel('Status of the contract'),
                    const SizedBox(height: 5),
                    buildStatusDropdown(),

                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : saveContract,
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
                                'Save contract',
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
