import 'package:flutter/material.dart';
import 'core/network/dio_client.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'modules/auth/controllers/auth_controller.dart';
import 'modules/auth/repositories/auth_repository.dart';
import 'modules/auth/screens/login_screen.dart';
import 'modules/auth/services/auth_service.dart';
import 'modules/contagem/controllers/contagem_controller.dart';
import 'modules/contagem/repositories/contagem_repository.dart';
import 'modules/contagem/screens/contagem_screen.dart';
import 'modules/contagem/services/contagem_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EasyInventoryMobileApp());
}

class EasyInventoryMobileApp extends StatefulWidget {
  const EasyInventoryMobileApp({super.key});

  @override
  State<EasyInventoryMobileApp> createState() => _EasyInventoryMobileAppState();
}

class _EasyInventoryMobileAppState extends State<EasyInventoryMobileApp> {
  late final SecureStorageService _storageService;
  late final DioClient _dioClient;
  late final AuthController _authController;
  late final ContagemController _contagemController;

  @override
  void initState() {
    super.initState();
    _storageService = SecureStorageService();
    _dioClient = DioClient(
      storageService: _storageService,
      onUnauthorized: () => _authController.invalidarSessaoPorExpiracao(),
    );
    _authController = AuthController(
      AuthService(
        repository: AuthRepository(_dioClient),
        storage: _storageService,
      ),
    );
    _contagemController = ContagemController(
      ContagemService(
        repository: ContagemRepository(_dioClient),
      ),
    );
    _authController.inicializarSessao();
  }

  @override
  void dispose() {
    _authController.dispose();
    _contagemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Easy Inventory',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: AnimatedBuilder(
        animation: _authController,
        builder: (context, _) {
          if (_authController.inicializando) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!_authController.autenticado) {
            return LoginScreen(authController: _authController);
          }

          return ContagemScreen(
            authController: _authController,
            contagemController: _contagemController,
          );
        },
      ),
    );
  }
}
