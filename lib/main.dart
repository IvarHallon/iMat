import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'pages/main_navigation.dart';
import 'model/imat_data_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Fixar datum
  await initializeDateFormatting('sv_SE', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ImatDataHandler(),

      child: MaterialApp(
        title: 'iMat',
        debugShowCheckedModeBanner: false,
        locale: const Locale('sv', 'SE'),

        home: const MainNavigation(),
      ),
    );
  }
}
