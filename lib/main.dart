import 'package:flutter/material.dart';
import 'core/layout/app_shell_screen.dart';
import 'core/network/dio_client.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'modules/auth/controllers/auth_controller.dart';
import 'modules/auth/repositories/auth_repository.dart';
import 'modules/auth/screens/login_screen.dart';
import 'modules/auth/services/auth_service.dart';
import 'modules/cliente/controllers/clientes_controller.dart';
import 'modules/cliente/controllers/usuarios_controller.dart';
import 'modules/cliente/repositories/cliente_repository.dart';
import 'modules/cliente/services/cliente_service.dart';
import 'modules/contagem/controllers/contagem_controller.dart';
import 'modules/contagem/repositories/contagem_repository.dart';
import 'modules/contagem/services/contagem_service.dart';
import 'modules/dashboard/controllers/dashboard_controller.dart';
import 'modules/dashboard/repositories/dashboard_repository.dart';
import 'modules/dashboard/services/dashboard_service.dart';
import 'modules/inventario/controllers/inventario_detalhe_controller.dart';
import 'modules/inventario/controllers/inventarios_controller.dart';
import 'modules/inventario/repositories/inventario_repository.dart';
import 'modules/inventario/services/inventario_service.dart';
import 'modules/relatorio/controllers/configuracao_pdf_controller.dart';
import 'modules/relatorio/repositories/relatorio_repository.dart';
import 'modules/relatorio/services/relatorio_service.dart';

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
  late final DashboardController _dashboardController;
  late final InventariosController _inventariosController;
  late final InventarioDetalheController _inventarioDetalheController;
  late final UsuariosController _usuariosController;
  late final ClientesController _clientesController;
  late final ConfiguracaoPdfController _configuracaoPdfController;
  late final ContagemController _contagemController;

  @override
  void initState() {
    super.initState();
    _storageService = SecureStorageService();
    _dioClient = DioClient(
      storageService: _storageService,
      onUnauthorized: () => _authController.invalidarSessaoPorExpiracao(),
    );
    final clienteService = ClienteService(ClienteRepository(_dioClient));
    final inventarioService =
        InventarioService(InventarioRepository(_dioClient));
    final relatorioService = RelatorioService(RelatorioRepository(_dioClient));

    _authController = AuthController(
      AuthService(
        repository: AuthRepository(_dioClient),
        storage: _storageService,
      ),
    );
    _dashboardController = DashboardController(
      clienteService: clienteService,
      dashboardService: DashboardService(DashboardRepository(_dioClient)),
    );
    _inventariosController = InventariosController(
      clienteService: clienteService,
      inventarioService: inventarioService,
    );
    _inventarioDetalheController = InventarioDetalheController(
      inventarioService: inventarioService,
      clienteService: clienteService,
    );
    _usuariosController = UsuariosController(clienteService);
    _clientesController = ClientesController(clienteService);
    _configuracaoPdfController = ConfiguracaoPdfController(
      clienteService: clienteService,
      relatorioService: relatorioService,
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
    _dashboardController.dispose();
    _inventariosController.dispose();
    _inventarioDetalheController.dispose();
    _usuariosController.dispose();
    _clientesController.dispose();
    _configuracaoPdfController.dispose();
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

          return AppShellScreen(
            authController: _authController,
            dashboardController: _dashboardController,
            inventariosController: _inventariosController,
            inventarioDetalheController: _inventarioDetalheController,
            usuariosController: _usuariosController,
            clientesController: _clientesController,
            configuracaoPdfController: _configuracaoPdfController,
            contagemController: _contagemController,
          );
        },
      ),
    );
  }
}
