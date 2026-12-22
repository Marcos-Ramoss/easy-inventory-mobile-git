import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../controllers/dashboard_controller.dart';
import '../models/dashboard_models.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
  });

  final DashboardController controller;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregar();
    });
  }

  Future<void> _carregar() async {
    await widget.controller.carregarInicial();
    if (mounted && widget.controller.erro != null) {
      AppToast.show(
        context,
        title: 'Erro',
        message: widget.controller.erro!,
        severity: AppToastSeverity.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final resumo = ctrl.resumo;

        return RefreshIndicator(
          onRefresh: _carregar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              _CabecalhoDashboard(
                ctrl: ctrl,
                resumo: resumo,
              ),
              const SizedBox(height: 14),
              if (ctrl.carregando)
                const Column(
                  children: [
                    SkeletonBox(height: 96),
                    SizedBox(height: 10),
                    SkeletonBox(height: 96),
                    SizedBox(height: 10),
                    SkeletonBox(height: 140),
                  ],
                )
              else if (resumo != null) ...[
                _GradeKpis(resumo: resumo),
                const SizedBox(height: 14),
                _ListaItensRecentes(itens: resumo.itensRecentes),
              ] else
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.analytics_outlined,
                          size: 40,
                          color: AppTheme.textMuted,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Nenhum cliente disponível para exibir indicadores.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CabecalhoDashboard extends StatelessWidget {
  const _CabecalhoDashboard({
    required this.ctrl,
    required this.resumo,
  });

  final DashboardController ctrl;
  final DashboardResumo? resumo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Dashboard de Inventário',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                if (resumo != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Acuracidade: ${resumo!.acuracidadePercentual.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
            if (ctrl.clientes.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: ctrl.clienteSelecionadoId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Cliente',
                ),
                items: ctrl.clientes
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(
                          c.nome,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  if (id != null) {
                    ctrl.selecionarCliente(id);
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GradeKpis extends StatelessWidget {
  const _GradeKpis({required this.resumo});

  final DashboardResumo resumo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                titulo: 'Itens previstos',
                valor: '${resumo.totalItensPrevistos}',
                subtitulo:
                    '${resumo.inventariosAtivos} ativo(s) · ${resumo.inventariosFinalizados} fin.',
                corTopo: AppTheme.primary,
                corIconeBg: AppTheme.primarySoft,
                icone: Icons.inventory_2_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                titulo: 'Validados',
                valor: '${resumo.itensValidados}',
                subtitulo: 'Pendentes: ${resumo.itensPendentes}',
                corTopo: AppTheme.success,
                corIconeBg: AppTheme.successSoft,
                icone: Icons.check_circle_outline,
                corValor: AppTheme.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                titulo: 'Faltas / Sobras',
                valor: '-${resumo.totalFaltas} / +${resumo.totalSobras}',
                subtitulo: 'Unidades separadas',
                corTopo: AppTheme.danger,
                corIconeBg: AppTheme.dangerSoft,
                icone: Icons.swap_vert,
                corValor: AppTheme.danger,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                titulo: 'Progresso',
                valor: '${resumo.progressoPercentual.toStringAsFixed(0)}%',
                subtitulo: 'Avanço geral',
                corTopo: const Color(0xFF06B6D4),
                corIconeBg: const Color(0xFFCFFAFE),
                icone: Icons.show_chart,
                corValor: AppTheme.primary,
                progresso: (resumo.progressoPercentual / 100).clamp(0.0, 1.0),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.titulo,
    required this.valor,
    required this.subtitulo,
    required this.corTopo,
    required this.corIconeBg,
    required this.icone,
    this.corValor = AppTheme.textPrimary,
    this.progresso,
  });

  final String titulo;
  final String valor;
  final String subtitulo;
  final Color corTopo;
  final Color corIconeBg;
  final IconData icone;
  final Color corValor;
  final double? progresso;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: corTopo, width: 3)),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: corIconeBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icone, size: 17, color: corTopo),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              valor,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: corValor,
              ),
            ),
            const SizedBox(height: 4),
            if (progresso != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progresso,
                  minHeight: 7,
                  backgroundColor: AppTheme.border,
                  color: AppTheme.primary,
                ),
              )
            else
              Text(
                subtitulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ListaItensRecentes extends StatelessWidget {
  const _ListaItensRecentes({required this.itens});

  final List<ItemDashboardResumo> itens;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Acompanhamento de Itens',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (itens.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 34,
                      color: AppTheme.textMuted,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Nenhum item em acompanhamento ainda.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: itens.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = itens[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.nome,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.endereco != null && item.endereco!.isNotEmpty
                                    ? '${item.inventarioDescricao} · ${item.endereco}'
                                    : item.inventarioDescricao,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusBadge(status: item.status),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (status) {
      case 'VALIDADO':
        bg = AppTheme.successSoft;
        fg = AppTheme.success;
        break;
      case 'RECONTAGEM':
        bg = AppTheme.warningSoft;
        fg = AppTheme.warning;
        break;
      case 'ANALISE_SUPERVISOR':
        bg = AppTheme.dangerSoft;
        fg = AppTheme.danger;
        break;
      default:
        bg = AppTheme.primarySoft;
        fg = AppTheme.primary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
