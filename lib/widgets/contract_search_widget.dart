import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ibilling/app_images.dart';

class ContractSearchWidget extends StatefulWidget {
  const ContractSearchWidget({super.key});

  @override
  State<ContractSearchWidget> createState() => _ContractSearchWidgetState();
}

class _ContractSearchWidgetState extends State<ContractSearchWidget> {
  final TextEditingController searchController = TextEditingController();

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
            // SEARCH HEADER
            Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              color: Colors.black,
              child: Row(
                children: [
                  // BACK ICON
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),

                  const SizedBox(width: 15),

                  // SEARCH FIELD
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      autofocus: true,
                      cursorColor: Colors.white,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      decoration: const InputDecoration(
                        hintText: 'Search by keywords',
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

                  // CLEAR ICON
                  GestureDetector(
                    onTap: () {
                      searchController.clear();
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

            // EMPTY CONTENT
            Expanded(
              child: Center(
                child: SvgPicture.asset(AppImages.paper, width: 65, height: 65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
