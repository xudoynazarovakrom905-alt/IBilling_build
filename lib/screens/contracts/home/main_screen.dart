
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../navigation_cubit.dart';
import '../../../widgets/bottom_buttons.dart';
import '../../create/new_screen.dart';
import '../../histories/history_screen.dart';
import '../../profile_screen.dart';
import '../../save_screen.dart';
import '../contracts_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({
    super.key,
    required this.isActive,
    required this.onTap,
    required this.color,
  });

  final bool isActive;
  final bool color;
  final Function onTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Color.fromRGBO(20, 20, 22, 1),

      body: BlocBuilder<NavigationCubit, int>(
        builder: (context, index) {
          switch (index) {
            case 0:
              return const ContractsScreen();

            case 1:
              return const HistoryScreen();

            case 2:
              return const NewScreen();

            case 3:
              return const SavedScreen();

            case 4:
              return const ProfileScreen();

            default:
              return const ContractsScreen();
          }
        },
      ),

      bottomNavigationBar: const BottomButtons(),
    );
  }
}
