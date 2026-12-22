import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../controllers/inventario_detalhe_controller.dart';
import '../controllers/inventarios_controller.dart';
import '../models/inventario_models.dart';
import 'inventario_detalhe_screen.dart';

class InventariosScreen extends StatefulWidget {
  const InventariosScreen({
    super.key,
    required this.controller,
    required this.detalheController,
  });

  final InventariosController controller;
  final InventarioDetalheController detalheController;

  @override
  State<InventariosScreen> createState() => _InventariosScreenState();
}

class _InventariosScreenState extends State<InventariosScreen> {
  final _buscaController = TextEditingController();
  String? _statusSelecionado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.carregarInicial();
    });
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _abrirNovoInventario() async {
    final agora = DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: agora,
      firstDate: DateTime(agora.year - 1),
      lastDate: DateTime(agora.year + 2),
      helpText: 'Data do inventário',
    );
    if (escolhida == null || !mounted) return;

    final criado = await widget.controller.criarInventario(escolhida);
    if (!mounted) return;

    if (criado != null) {
      AppToast.show(
        context,
        title: 'Sucesso',
        message: 'Inventário criado com sucesso.',
        severity: AppToastSeverity.success,
      );
      _abrirDetalhe(criado.id);
    } else if (widget.controller.erro != null) {
      AppToast.show(
        context,
        title: 'Erro',
        message: widget.controller.erro!,
        severity: AppToastSeverity.error,
      );
    }
  }

  void _abrirDetalhe(String inventarioId) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => InventarioDetalheScreen(
              inventarioId: inventarioId,
              controller: widget.detalheController,
            ),
          ),
        )
        .then((_) {
      widget.detalheController.pararPolling();
      widget.controller.recarregar();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        return RefreshIndicator(
          onRefresh: ctrl.recarregar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              _CabecalhoInventarios(
                ctrl: ctrl,
                aoNovo: _abrirNovoInventario,
              ),
              const SizedBox(height: 12),
              _FiltrosInventarios(
                buscaController: _buscaController,
                statusSelecionado: _statusSelecionado,
                aoMudarStatus: (s) => setState(() => _statusSelecionado = s),
                aoPesquisar: () => ctrl.aplicarFiltros(
                  busca: _buscaController.text,
                  status: _statusSelecionado,
                ),
                aoLimpar: () {
                  _buscaController.clear();
                  setState(() => _statusSelecionado = null);
                  ctrl.limparFiltros();
                },
              ),
              const SizedBox(height: 12),
              if (ctrl.carregando)
                const Column(
                  children: [
                    SkeletonBox(height: 84),
                    SizedBox(height: 10),
                    SkeletonBox(height: 84),
                    SizedBox(height: 10),
                    SkeletonBox(height: 84),
                  ],
                )
              else if (ctrl.inventarios.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 38,
                          color: AppTheme.textMuted,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Nenhum inventário encontrado para os filtros informados.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                ...ctrl.inventarios.map(
                  (inv) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _InventarioCard(
                      inventario: inv,
                      onTap: () => _abrirDetalhe(inv.id),
                    ),
                  ),
                ),
                if (ctrl.totalPaginas > 1)
                  _BarraPaginacao(
                    paginaAtual: ctrl.page,
                    totalPaginas: ctrl.totalPaginas,
                    totalElementos: ctrl.totalElementos,
                    aoMudarPagina: ctrl.irParaPagina,
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CabecalhoInventarios extends StatelessWidget {
  const _CabecalhoInventarios({
    required this.ctrl,
    required this.aoNovo,
  });

  final InventariosController ctrl;
  final VoidCallback aoNovo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ctrl.clientes.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                initialValue: ctrl.clienteSelecionadoId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Cliente'),
                items: ctrl.clientes
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(c.nome, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  if (id != null) ctrl.selecionarCliente(id);
                },
              ),
              const SizedBox(height: 12),
            ],
            FilledButton.icon(
              onPressed:
                  (ctrl.clienteSelecionadoId == null || ctrl.salvando)
                      ? null
                      : aoNovo,
              icon: const Icon(Icons.add),
              label: Text(ctrl.salvando ? 'Criando...' : 'Novo inventário'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltrosInventarios extends StatelessWidget {
  const _FiltrosInventarios({
    required this.buscaController,
    required this.statusSelecionado,
    required this.aoMudarStatus,
    required this.aoPesquisar,
    required this.aoLimpar,
  });

  final TextEditingController buscaController;
  final String? statusSelecionado;
  final ValueChanged<String?> aoMudarStatus;
  final VoidCallback aoPesquisar;
  final VoidCallback aoLimpar;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: buscaController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => aoPesquisar(),
              decoration: const InputDecoration(
                hintText: 'Buscar por descrição do inventário',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String?>(
              initialValue: statusSelecionado,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem<String?>(value: null, child: Text('Todos')),
                DropdownMenuItem<String?>(
                  value: 'ABERTO',
                  child: Text('Aberto'),
                ),
                DropdownMenuItem<String?>(
                  value: 'EM_CONTAGEM',
                  child: Text('Em Contagem'),
                ),
                DropdownMenuItem<String?>(
                  value: 'FINALIZADO',
                  child: Text('Finalizado'),
                ),
              ],
              onChanged: aoMudarStatus,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: aoPesquisar,
                    icon: const Icon(Icons.search, size: 18),
                    label: const Text('Pesquisar'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: aoLimpar,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(96, 48),
                  ),
                  child: const Text('Limpar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InventarioCard extends StatelessWidget {
  const _InventarioCard({
    required this.inventario,
    required this.onTap,
  });

  final InventarioResumo inventario;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = _corStatus(inventario.status);
    final bg = _bgStatus(inventario.status);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inventario.descricao,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_formatarData(inventario.data)} · ${inventario.totalItens} itens',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  inventario.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: cor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AppTheme.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  String _formatarData(String iso) {
    final partes = iso.split('-');
    if (partes.length == 3) {
      return '${partes[2]}/${partes[1]}/${partes[0]}';
    }
    return iso;
  }

  Color _corStatus(String s) {
    switch (s) {
      case 'FINALIZADO':
        return AppTheme.success;
      case 'EM_CONTAGEM':
        return AppTheme.warning;
      default:
        return AppTheme.primary;
    }
  }

  Color _bgStatus(String s) {
    switch (s) {
      case 'FINALIZADO':
        return AppTheme.successSoft;
      case 'EM_CONTAGEM':
        return AppTheme.warningSoft;
      default:
        return AppTheme.primarySoft;
    }
  }
}

class _BarraPaginacao extends StatelessWidget {
  const _BarraPaginacao({
    required this.paginaAtual,
    required this.totalPaginas,
    required this.totalElementos,
    required this.aoMudarPagina,
  });

  final int paginaAtual;
  final int totalPaginas;
  final int totalElementos;
  final ValueChanged<int> aoMudarPagina;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OutlinedButton.icon(
          onPressed: paginaAtual > 0 ? () => aoMudarPagina(paginaAtual - 1) : null,
          style: OutlinedButton.styleFrom(minimumSize: const Size(100, 44)),
          icon: const Icon(Icons.chevron_left, size: 18),
          label: const Text('Anterior'),
        ),
        Text(
          'Pág. ${paginaAtual + 1}/$totalPaginas ($totalElementos)',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        OutlinedButton.icon(
          onPressed: (paginaAtual + 1) < totalPaginas
              ? () => aoMudarPagina(paginaAtual + 1)
              : null,
          style: OutlinedButton.styleFrom(minimumSize: const Size(100, 44)),
          icon: const Icon(Icons.chevron_right, size: 18),
          label: const Text('Próxima'),
        ),
      ],
    );
  }
}
