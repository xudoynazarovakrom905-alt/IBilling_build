import 'package:flutter/material.dart';
import 'package:ibilling/screens/contracts/home/the_top_design.dart';
import 'package:ibilling/screens/create/contract_create_screen.dart';
import 'package:ibilling/screens/create/invoice_create_screen.dart';

class NewScreen extends StatelessWidget {
  const NewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(12, 12, 12, 0.8),
      body: Column(
        children: [
          TheTopDesign(title: 'Contracts'),

          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 10,
                  bottom: 10,
                  left: 30,
                  right: 30,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color.fromRGBO(42, 42, 45, 1),
                  ),
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 16,
                      left: 16,
                      right: 16,
                      bottom: 8,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Что вы хотите создать?",
                            style: TextStyle(
                              fontSize: 18,
                              color: Color.fromRGBO(255, 255, 255, 1),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Contract
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ContractCreateScreen(),
                                ),
                              );
                            },
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: const Color.fromRGBO(78, 78, 78, 1),
                              ),
                              child: const Row(
                                children: [
                                  SizedBox(width: 10),
                                  Icon(
                                    Icons.description,
                                    color: Color.fromRGBO(0, 167, 149, 1),
                                    size: 18,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    "Contract",
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Color.fromRGBO(231, 231, 231, 1),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Invoice
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const InvoiceCreateScreen(),
                                ),
                              );
                            },
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: const Color.fromRGBO(78, 78, 78, 1),
                              ),
                              child: const Row(
                                children: [
                                  SizedBox(width: 10),
                                  Icon(
                                    Icons.description,
                                    color: Color.fromRGBO(0, 167, 149, 1),
                                    size: 18,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    "Invoice",
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Color.fromRGBO(231, 231, 231, 1),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
