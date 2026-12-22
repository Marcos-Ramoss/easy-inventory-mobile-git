import 'package:flutter/material.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/contagem/controllers/contagem_controller.dart';
import '../../modules/contagem/screens/contagem_screen.dart';
import '../../modules/dashboard/controllers/dashboard_controller.dart';
import '../../modules/dashboard/screens/dashboard_screen.dart';
import '../../modules/inventario/controllers/inventario_detalhe_controller.dart';
import '../../modules/inventario/controllers/inventarios_controller.dart';
import '../../modules/inventario/screens/inventarios_screen.dart';
import '../theme/app_theme.dart';

class AppShellScreen extends StatefulWidget {
  const AppShellScreen({
    super.key,
    required this.authController,
    required this.dashboardController,
    required this.inventariosController,
    required this.inventarioDetalheController,
    required this.contagemController,
  });

  final AuthController authController;
  final DashboardController dashboardController;
  final InventariosController inventariosController;
  final InventarioDetalheController inventarioDetalheController;
  final ContagemController contagemController;

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  int _abaAtual = 0;

  @override
  Widget build(BuildContext context) {
    final usuario = widget.authController.usuario;
    final perfil = usuario?.perfil ?? 'OPERADOR';

    if (perfil == 'OPERADOR') {
      return ContagemScreen(
        authController: widget.authController,
        contagemController: widget.contagemController,
      );
    }

    final tituloAba = switch (_abaAtual) {
      0 => 'Dashboard',
      1 => 'Inventários',
      _ => 'Contagem Mobile',
    };

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tituloAba,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            if (usuario != null)
              Text(
                '${usuario.nome} · ${usuario.perfil}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: widget.authController.sair,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: _DrawerGestao(
        nomeUsuario: usuario?.nome ?? '',
        emailUsuario: usuario?.email ?? '',
        perfil: perfil,
        abaAtual: _abaAtual,
        aoSelecionarAba: (idx) {
          setState(() => _abaAtual = idx);
          Navigator.of(context).pop();
        },
        aoSair: widget.authController.sair,
      ),
      body: IndexedStack(
        index: _abaAtual,
        children: [
          DashboardScreen(controller: widget.dashboardController),
          InventariosScreen(
            controller: widget.inventariosController,
            detalheController: widget.inventarioDetalheController,
          ),
          ContagemScreen(
            authController: widget.authController,
            contagemController: widget.contagemController,
            exibirAppBar: false,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _abaAtual,
        onDestinationSelected: (idx) => setState(() => _abaAtual = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventários',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner),
            label: 'Contagem',
          ),
        ],
      ),
    );
  }
}

class _DrawerGestao extends StatelessWidget {
  const _DrawerGestao({
    required this.nomeUsuario,
    required this.emailUsuario,
    required this.perfil,
    required this.abaAtual,
    required this.aoSelecionarAba,
    required this.aoSair,
  });

  final String nomeUsuario;
  final String emailUsuario;
  final String perfil;
  final int abaAtual;
  final ValueChanged<int> aoSelecionarAba;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0F172A),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF06B6D4)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.qr_code_2, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Easy Inventory',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'CONTAGEM INTELIGENTE',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 10,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white12, height: 1),
            ListTile(
              leading: const Icon(Icons.bar_chart, color: Colors.white70),
              title: const Text(
                'Dashboard',
                style: TextStyle(color: Colors.white),
              ),
              selected: abaAtual == 0,
              selectedTileColor: AppTheme.primary.withValues(alpha: 0.35),
              onTap: () => aoSelecionarAba(0),
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2, color: Colors.white70),
              title: const Text(
                'Inventários',
                style: TextStyle(color: Colors.white),
              ),
              selected: abaAtual == 1,
              selectedTileColor: AppTheme.primary.withValues(alpha: 0.35),
              onTap: () => aoSelecionarAba(1),
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner, color: Colors.white70),
              title: const Text(
                'Contagem Mobile',
                style: TextStyle(color: Colors.white),
              ),
              selected: abaAtual == 2,
              selectedTileColor: AppTheme.primary.withValues(alpha: 0.35),
              onTap: () => aoSelecionarAba(2),
            ),
            const Spacer(),
            const Divider(color: Colors.white12, height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    nomeUsuario,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$emailUsuario · $perfil',
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: aoSair,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                    ),
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Sair'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
