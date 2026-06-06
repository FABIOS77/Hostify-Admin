import 'package:app_vendedor/repositories/auth_repository.dart';
import 'package:app_vendedor/repositories/place_repository.dart';
import 'package:app_vendedor/repositories/reserva_repository.dart';
import 'package:app_vendedor/screens/login_screen.dart';
import 'package:app_vendedor/services/api_service.dart';
import 'package:app_vendedor/viewmodes/auth_viewmodel.dart';
import 'package:app_vendedor/viewmodes/home_viewmodel.dart';
import 'package:app_vendedor/viewmodes/place_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const AppState());
}

class AppState extends StatelessWidget {
  const AppState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => ApiService()),

        ProxyProvider<ApiService, AuthRepository>(
          update: (_, api, __) => AuthRepository(api),
        ),
        ProxyProvider<ApiService, PlaceRepository>(
          update: (_, api, __) => PlaceRepository(api),
        ),
        ProxyProvider<ApiService, ReservaRepository>(
          update: (_, api, __) => ReservaRepository(api),
        ),

        ChangeNotifierProvider<AuthViewModel>(
          create: (context) => AuthViewModel(
            context.read<AuthRepository>(),
          ),
        ),

        ChangeNotifierProvider<PlaceViewModel>(
          create: (context) => PlaceViewModel(
            context.read<PlaceRepository>(),
          ),
        ),

        ChangeNotifierProvider<HomeViewModel>(
          create: (context) => HomeViewModel(
            context.read<AuthRepository>(),
            context.read<PlaceRepository>(),
          ),
        ),
      ],
      child: const MyApp(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hostify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const LoginScreen(),
    );
  }
}
