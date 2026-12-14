import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:ibilling/navigation_cubit.dart';
import 'package:ibilling/screens/contracts/bloc/contract_bloc.dart';
import 'package:ibilling/screens/contracts/bloc/contract_event.dart';
import 'package:ibilling/screens/contracts/home/main_screen.dart';
import 'package:ibilling/screens/histories/history_bloc.dart';
import 'package:ibilling/screens/single/saved_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ewbqcvgnwiewbbdwgdzd.supabase.co',
    anonKey: 'sb_publishable_9jVMSDMeMtwXVsh2GzrooA_1PmvyQO_',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => HistoryBloc()),
        BlocProvider(create: (context) => NavigationCubit()),
        BlocProvider(create: (context) => SavedCubit()),
        BlocProvider(
          create: (context) => ContractsBloc()..add(LoadContracts()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MainScreen(isActive: false, onTap: () {}, color: true),
      ),
    );
  }
}
