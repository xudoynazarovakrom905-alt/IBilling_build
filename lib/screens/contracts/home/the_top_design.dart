import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ibilling/app_images.dart';
import 'package:ibilling/filter/filter_config.dart';
import 'package:ibilling/widgets/contract_search_widget.dart';
import 'package:ibilling/widgets/filter_widget.dart';

class TheTopDesign extends StatelessWidget {
  const TheTopDesign({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 48,
        color: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // LOGO
            SvgPicture.asset(AppImages.embelemma, width: 20, height: 20),

            const SizedBox(width: 10),

            // TITLE
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),

            // FILTER ICON
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FilterWidget(
                      config: FilterConfig(
                        statuses: [
                          'Paid',
                          'In process',
                          'Rejected by IQ',
                          'Rejected by Payme',
                        ],
                      ),
                    ),
                  ),
                );
              },
              child: SvgPicture.asset(AppImages.filter, width: 16, height: 16),
            ),

            const SizedBox(width: 12),

            // DIVIDER
            Container(width: 1, height: 20, color: Colors.white),

            const SizedBox(width: 12),

            // SEARCH ICON
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ContractSearchWidget(),
                  ),
                );
              },
              child: SvgPicture.asset(AppImages.search, width: 20, height: 20),
            ),
          ],
        ),
      ),
    );
  }
}
