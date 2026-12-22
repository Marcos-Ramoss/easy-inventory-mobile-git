import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../../cliente/models/cliente_models.dart';
import '../controllers/inventario_detalhe_controller.dart';
import '../models/inventario_models.dart';

class InventarioDetalheScreen extends StatefulWidget {
  const InventarioDetalheScreen({
    super.key,
    required this.inventarioId,
    required this.controller,
  });

  final String inventarioId;
  final InventarioDetalheController controller;

  @override
  State<InventarioDetalheScreen> createState() =>
      _InventarioDetalheScreenState();
}

class _InventarioDetalheScreenState extends State<InventarioDetalheScreen> {
  final _buscaDivController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.inicializar(widget.inventarioId);
    });
  }

  @override
  void dispose() {
    widget.controller.pararPolling();
    _buscaDivController.dispose();
    super.dispose();
  }

  Future<void> _executarComFeedback(Future<String?> Function() fn) async {
    final okMsg = await fn();
    if (!mounted) return;
    if (okMsg != null) {
      AppToast.show(
        context,
        title: 'Sucesso',
        message: okMsg,
        severity: AppToastSeverity.success,
      );
    } else if (widget.controller.erro != null) {
      AppToast.show(
        context,
        title: 'Atenção',
        message: widget.controller.erro!,
        severity: AppToastSeverity.error,
      );
    }
  }

  Future<void> _abrirSeletorOperadores(RodadaResumo rodada) async {
    final operadores = widget.controller.operadores;
    if (operadores.isEmpty) {
      AppToast.show(
        context,
        title: 'Sem operadores',
        message: 'Nenhum operador ativo cadastrado para este cliente.',
        severity: AppToastSeverity.warn,
      );
      return;
    }

    final selecionados = <String>{};
    final confirmar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Distribuir ${rodada.numeroContagem}ª Rodada',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 320),
                      child: ListView(
                        shrinkWrap: true,
                        children: operadores.map((UsuarioClienteResumo op) {
                          final marcado = selecionados.contains(op.usuarioId);
                          return CheckboxListTile(
                            value: marcado,
                            title: Text(op.nome),
                            subtitle: Text('${op.perfil} · ${op.email}'),
                            onChanged: (v) {
                              setModalState(() {
                                if (v == true) {
                                  selecionados.add(op.usuarioId);
                                } else {
                                  selecionados.remove(op.usuarioId);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: selecionados.isEmpty
                          ? null
                          : () => Navigator.of(ctx).pop(true),
                      icon: const Icon(Icons.group_add),
                      label: Text('Distribuir (${selecionados.length})'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (confirmar == true && selecionados.isNotEmpty && mounted) {
      await _executarComFeedback(
        () => widget.controller.atribuirOperadores(
          rodada.rodadaId,
          selecionados.toList(),
        ),
      );
    }
  }

  Future<void> _abrirHistoricoItem(DivergenciaItem item) async {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FutureBuilder<List<HistoricoMovimentoItem>>(
              future: widget.controller.buscarHistoricoItem(item.itemId),
              builder: (ctx, snap) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Histórico · ${item.nome}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Código: ${item.codigo}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (snap.connectionState == ConnectionState.waiting)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (snap.hasError)
                      const Text('Erro ao carregar histórico.')
                    else if ((snap.data ?? const []).isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Sem movimentos registrados até o momento.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 340),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: snap.data!.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final mov = snap.data![idx];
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${mov.numeroContagem}ª Rodada · ${mov.operadorNome}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Ação: ${mov.acaoAmigavel} · Origem: ${mov.origemAmigavel}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${mov.quantidadeAnterior ?? '—'} → ${mov.quantidadeNova}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final det = ctrl.detalhe;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              det?.resumo.descricao ?? 'Inventário',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            actions: [
              IconButton(
                tooltip: 'Atualizar',
                onPressed: ctrl.carregarTudo,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: ctrl.carregando
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      SkeletonBox(height: 90),
                      SizedBox(height: 12),
                      SkeletonBox(height: 140),
                      SizedBox(height: 12),
                      SkeletonBox(height: 180),
                    ],
                  ),
                )
              : det == null
                  ? const Center(child: Text('Inventário não encontrado.'))
                  : RefreshIndicator(
                      onRefresh: ctrl.carregarTudo,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: [
                          _CardAcoesTopo(
                            detalhe: det,
                            podeFinalizar: ctrl.podeFinalizar,
                            executando: ctrl.executandoAcao,
                            aoLiberar: () => _executarComFeedback(
                              ctrl.liberarParaContagem,
                            ),
                            aoFinalizar: () => _executarComFeedback(
                              ctrl.finalizarInventario,
                            ),
                          ),
                          if (det.resumo.status != 'ABERTO') ...[
                            const SizedBox(height: 12),
                            _CardRodadas(
                              rodadas: ctrl.rodadas,
                              executando: ctrl.executandoAcao,
                              aoDistribuir: _abrirSeletorOperadores,
                              aoFechar: (r) => _executarComFeedback(
                                () => ctrl.fecharRodada(r.rodadaId),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _CardReconciliacao(
                              ctrl: ctrl,
                              buscaController: _buscaDivController,
                              aoAbrirHistorico: _abrirHistoricoItem,
                            ),
                          ],
                          const SizedBox(height: 12),
                          _CardItensImportados(itens: det.itens),
                        ],
                      ),
                    ),
        );
      },
    );
  }
}

class _CardAcoesTopo extends StatelessWidget {
  const _CardAcoesTopo({
    required this.detalhe,
    required this.podeFinalizar,
    required this.executando,
    required this.aoLiberar,
    required this.aoFinalizar,
  });

  final InventarioDetalhe detalhe;
  final bool podeFinalizar;
  final bool executando;
  final VoidCallback aoLiberar;
  final VoidCallback aoFinalizar;

  @override
  Widget build(BuildContext context) {
    final status = detalhe.resumo.status;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${detalhe.itens.length} itens importados',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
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
                    status,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            if (status == 'ABERTO') ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed:
                    (detalhe.itens.isEmpty || executando) ? null : aoLiberar,
                style: FilledButton.styleFrom(backgroundColor: AppTheme.success),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Liberar para contagem'),
              ),
            ] else if (podeFinalizar) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: executando ? null : aoFinalizar,
                style: FilledButton.styleFrom(backgroundColor: AppTheme.success),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Finalizar inventário'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CardRodadas extends StatelessWidget {
  const _CardRodadas({
    required this.rodadas,
    required this.executando,
    required this.aoDistribuir,
    required this.aoFechar,
  });

  final List<RodadaResumo> rodadas;
  final bool executando;
  final ValueChanged<RodadaResumo> aoDistribuir;
  final ValueChanged<RodadaResumo> aoFechar;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Rodadas de Contagem',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ...rodadas.map(
              (r) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${r.numeroContagem}ª Rodada',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          r.fechada ? 'FECHADA' : 'ABERTA',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: r.fechada
                                ? AppTheme.success
                                : AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Atribuídos: ${r.itensAtribuidos}/${r.totalItens} · Contados: ${r.itensContados}/${r.totalItens}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    if (!r.fechada) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: (executando ||
                                      r.itensAtribuidos >= r.totalItens)
                                  ? null
                                  : () => aoDistribuir(r),
                              icon: const Icon(Icons.group_add, size: 18),
                              label: const Text('Distribuir'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: (executando ||
                                      r.itensContados < r.totalItens ||
                                      r.totalItens == 0)
                                  ? null
                                  : () => aoFechar(r),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.warning,
                              ),
                              icon: const Icon(Icons.flag, size: 18),
                              label: const Text('Fechar rodada'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardReconciliacao extends StatelessWidget {
  const _CardReconciliacao({
    required this.ctrl,
    required this.buscaController,
    required this.aoAbrirHistorico,
  });

  final InventarioDetalheController ctrl;
  final TextEditingController buscaController;
  final ValueChanged<DivergenciaItem> aoAbrirHistorico;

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
                const Text(
                  'Reconciliação e Divergências',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                if (ctrl.emContagem)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.successSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      '● Ao vivo',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.success,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _MiniResumo(
                  label: 'Produtos',
                  valor: '${ctrl.totalProdutos}',
                  cor: AppTheme.textPrimary,
                ),
                const SizedBox(width: 8),
                _MiniResumo(
                  label: 'Sem div.',
                  valor: '${ctrl.totalSemDivergencia}',
                  cor: AppTheme.success,
                ),
                const SizedBox(width: 8),
                _MiniResumo(
                  label: 'Com div.',
                  valor: '${ctrl.totalComDivergencia}',
                  cor: AppTheme.danger,
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: buscaController,
              textInputAction: TextInputAction.search,
              onSubmitted: (val) =>
                  ctrl.aplicarFiltrosDivergencias(busca: val),
              decoration: const InputDecoration(
                hintText: 'Buscar produto, código ou endereço',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilterChip(
                    selected: ctrl.somenteDivergencias,
                    label: const Text('Somente divergências'),
                    onSelected: (v) => ctrl.aplicarFiltrosDivergencias(
                      busca: buscaController.text,
                      somenteDivergencias: v,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    buscaController.clear();
                    ctrl.limparFiltrosDivergencias();
                  },
                  child: const Text('Limpar'),
                ),
                FilledButton(
                  onPressed: () => ctrl.aplicarFiltrosDivergencias(
                    busca: buscaController.text,
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(88, 42),
                  ),
                  child: const Text('Filtrar'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...ctrl.divergencias.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.nome,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${item.endereco ?? 'Sem endereço'} · Sist.: ${item.quantidadeSistema}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Histórico de Auditoria',
                          onPressed: () => aoAbrirHistorico(item),
                          icon: const Icon(Icons.history),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _CelulaRodada(
                          titulo: '1ª',
                          qtd: item.contagem1,
                          sistema: item.quantidadeSistema,
                          operador: item.operador1,
                        ),
                        _CelulaRodada(
                          titulo: '2ª',
                          qtd: item.contagem2,
                          sistema: item.quantidadeSistema,
                          operador: item.operador2,
                        ),
                        _CelulaRodada(
                          titulo: '3ª',
                          qtd: item.contagem3,
                          sistema: item.quantidadeSistema,
                          operador: item.operador3,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Validada: ${item.quantidadeValidada ?? '—'}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Dif.: ${item.diferenca ?? '—'} · ${item.status}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: item.diferenca == 0
                                ? AppTheme.success
                                : (item.diferenca != null
                                    ? AppTheme.danger
                                    : AppTheme.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (ctrl.totalPaginasDiv > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: ctrl.pageDiv > 0
                        ? () => ctrl.irParaPaginaDiv(ctrl.pageDiv - 1)
                        : null,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(88, 42),
                    ),
                    child: const Text('Anterior'),
                  ),
                  Text(
                    'Pág. ${ctrl.pageDiv + 1}/${ctrl.totalPaginasDiv}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  OutlinedButton(
                    onPressed: (ctrl.pageDiv + 1) < ctrl.totalPaginasDiv
                        ? () => ctrl.irParaPaginaDiv(ctrl.pageDiv + 1)
                        : null,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(88, 42),
                    ),
                    child: const Text('Próxima'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniResumo extends StatelessWidget {
  const _MiniResumo({
    required this.label,
    required this.valor,
    required this.cor,
  });

  final String label;
  final String valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
            ),
            Text(
              valor,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: cor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CelulaRodada extends StatelessWidget {
  const _CelulaRodada({
    required this.titulo,
    required this.qtd,
    required this.sistema,
    required this.operador,
  });

  final String titulo;
  final int? qtd;
  final int sistema;
  final String? operador;

  @override
  Widget build(BuildContext context) {
    final cor = qtd == null
        ? AppTheme.textPrimary
        : (qtd == sistema ? AppTheme.success : AppTheme.danger);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$titulo Cont.',
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          Text(
            qtd != null ? '$qtd' : '—',
            style: TextStyle(fontWeight: FontWeight.w700, color: cor),
          ),
          if (operador != null)
            Text(
              operador!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
            ),
        ],
      ),
    );
  }
}

class _CardItensImportados extends StatelessWidget {
  const _CardItensImportados({required this.itens});

  final List<InventarioItemResumo> itens;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Itens do inventário (${itens.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (itens.isEmpty)
              const Text(
                'Nenhum item importado ainda.',
                style: TextStyle(color: AppTheme.textSecondary),
              )
            else
              ...itens.take(20).map(
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${i.nome} (${i.codigo})',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Text(
                            'Sist.: ${i.quantidadeSistema}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
