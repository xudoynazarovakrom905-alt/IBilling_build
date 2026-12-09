

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../app_images.dart';

class TheMostTopDesign extends StatelessWidget {
  const TheMostTopDesign({super.key, required this.titles, this.onFilterTap});
  final String titles;
  final VoidCallback? onFilterTap;
  // faqat bir nechta ekranlarda mavjud
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        color: Color.fromRGBO(32, 32, 32, 1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SvgPicture.asset(AppImages.embelemma),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  titles,
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
              GestureDetector(
                onTap: onFilterTap,
                child: SvgPicture.asset(AppImages.filter),
              ),
              const SizedBox(width: 15),
              SvgPicture.asset(AppImages.lines, height: 20, width: 20),
              const SizedBox(width: 15),
              SvgPicture.asset(AppImages.search),
            ],
          ),
        ),
      ),
    );
  }
}
