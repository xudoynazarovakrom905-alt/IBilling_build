import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ibilling/app_images.dart';
import 'package:ibilling/navigation_cubit.dart';

class BottomButtons extends StatelessWidget {
  const BottomButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'image': AppImages.document,
        'activeImage': AppImages.activeContract,
        'name': 'Contracts',
      },
      {
        'image': AppImages.time,
        'activeImage': AppImages.activeTime,
        'name': 'History',
      },
      {
        'image': AppImages.plus,
        'activeImage': AppImages.activePlus,
        'name': 'New',
      },
      {
        'image': AppImages.bookmark,
        'activeImage': AppImages.activeBookmark,
        'name': 'Saved',
      },
      {
        'image': AppImages.profile,
        'activeImage': AppImages.activeProfile,
        'name': 'Profile',
      },
    ];

    return BlocBuilder<NavigationCubit, int>(
      builder: (context, selectedIndex) {
        return SafeArea(
          child: Container(
            height: 65,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: const BoxDecoration(
              color: Color.fromRGBO(20, 20, 22, 1),
            ),
            child: Row(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = selectedIndex == index;

                return Expanded(
                  child: InkWell(
                    onTap: () {
                      context.read<NavigationCubit>().changeTab(index);

                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          isSelected ? item['activeImage']! : item['image']!,
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item['name']!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color.fromRGBO(153, 153, 153, 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
