import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/contagem_controller.dart';
import '../models/contagem_models.dart';
import '../widgets/barra_finalizacao.dart';
import '../widgets/camera_scanner_sheet.dart';
import '../widgets/item_ativo_card.dart';
import '../widgets/leitura_codigo_card.dart';
import '../widgets/lista_itens_card.dart';
import '../widgets/minhas_contagens_card.dart';

class ContagemScreen extends StatefulWidget {
  const ContagemScreen({
    super.key,
    required this.authController,
    required this.contagemController,
    this.exibirAppBar = true,
  });

  final AuthController authController;
  final ContagemController contagemController;
  final bool exibirAppBar;

  @override
  State<ContagemScreen> createState() => _ContagemScreenState();
}

class _ContagemScreenState extends State<ContagemScreen> {
  final _codigoController = TextEditingController();
  final _quantidadeController = TextEditingController();
  final _quantidadeFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarInicial();
    });
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _quantidadeController.dispose();
    _quantidadeFocusNode.dispose();
    super.dispose();
  }

  Future<void> _carregarInicial() async {
    final resultado = await widget.contagemController.carregarMinhasContagens();
    if (!resultado.sucesso && mounted && resultado.mensagem != null) {
      AppToast.show(
        context,
        title: resultado.titulo ?? 'Erro',
        message: resultado.mensagem!,
        severity: AppToastSeverity.error,
      );
    }
  }

  Future<void> _abrirCamera() async {
    final codigo = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const CameraScannerSheet(),
      ),
    );
    if (codigo != null && mounted) {
      await _processarCodigoLido(codigo, origem: 'CAMERA');
    }
  }

  Future<void> _buscarPorCodigo() async {
    final codigo = _codigoController.text.trim();
    if (codigo.isEmpty) {
      return;
    }
    _codigoController.clear();
    await _processarCodigoLido(codigo, origem: 'COLETOR');
  }

  Future<void> _processarCodigoLido(
    String codigo, {
    required String origem,
  }) async {
    final resultado = await widget.contagemController.processarCodigoLido(
      codigo,
      origem: origem,
    );
    if (!mounted) {
      return;
    }

    final ativo = widget.contagemController.itemSelecionado;
    if (ativo != null) {
      _preencherQuantidadeAtual(ativo);
      _quantidadeFocusNode.requestFocus();
    }

    AppToast.show(
      context,
      title: resultado.titulo ?? (resultado.sucesso ? 'Registrado' : 'Erro'),
      message: resultado.mensagem ?? '',
      severity:
          resultado.sucesso ? AppToastSeverity.success : AppToastSeverity.error,
    );
  }

  void _aoSelecionarItem(ItemContagemCega item) {
    widget.contagemController.selecionarItem(item);
    _preencherQuantidadeAtual(item);
  }

  void _preencherQuantidadeAtual(ItemContagemCega item) {
    _quantidadeController.text =
        item.quantidade != null ? item.quantidade.toString() : '';
  }

  Future<void> _definirQuantidade(ItemContagemCega item) async {
    final texto = _quantidadeController.text.trim();
    final valor = int.tryParse(texto);
    if (valor == null || valor < 0) {
      AppToast.show(
        context,
        title: 'Quantidade inválida',
        message: 'Digite um número inteiro maior ou igual a zero.',
        severity: AppToastSeverity.warn,
      );
      return;
    }

    if (!widget.contagemController.pularConfirmacaoDefinir) {
      final confirmado = await _confirmarDefinirDialog(item, valor);
      if (!confirmado || !mounted) {
        return;
      }
    }

    final resultado = await widget.contagemController.definirQuantidade(
      item,
      valor,
    );
    if (!mounted) {
      return;
    }

    if (resultado.sucesso) {
      final proximo = widget.contagemController.itemSelecionado;
      if (proximo != null) {
        _preencherQuantidadeAtual(proximo);
      } else {
        _quantidadeController.clear();
      }
      AppToast.show(
        context,
        title: resultado.titulo ?? 'Salvo',
        message: resultado.mensagem ?? '',
        severity: AppToastSeverity.success,
      );
    } else {
      AppToast.show(
        context,
        title: resultado.titulo ?? 'Erro',
        message: resultado.mensagem ?? 'Falha ao salvar quantidade.',
        severity: AppToastSeverity.error,
      );
    }
  }

  Future<bool> _confirmarDefinirDialog(
    ItemContagemCega item,
    int valor,
  ) async {
    var naoPerguntar = false;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Confirmar quantidade'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Deseja registrar a quantidade $valor para ${item.nome}?',
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: naoPerguntar,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text(
                      'Não mostrar esta confirmação novamente',
                      style: TextStyle(fontSize: 13),
                    ),
                    onChanged: (v) {
                      setDialogState(() {
                        naoPerguntar = v ?? false;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Confirmar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmado == true && naoPerguntar) {
      await widget.contagemController.marcarPularConfirmacaoDefinir(true);
    }
    return confirmado == true;
  }

  Future<void> _pegarItem(ItemContagemCega item) async {
    final resultado = await widget.contagemController.pegarItem(item);
    if (!mounted) {
      return;
    }

    final ativo = widget.contagemController.itemSelecionado;
    if (resultado.sucesso && ativo != null) {
      _preencherQuantidadeAtual(ativo);
      _quantidadeFocusNode.requestFocus();
    }

    AppToast.show(
      context,
      title: resultado.titulo ?? (resultado.sucesso ? 'Item assumido' : 'Erro'),
      message: resultado.mensagem ?? '',
      severity:
          resultado.sucesso ? AppToastSeverity.success : AppToastSeverity.error,
    );
  }

  Future<void> _finalizarMinhaContagem() async {
    final resultado =
        await widget.contagemController.finalizarMinhaContagem();
    if (!mounted) {
      return;
    }

    AppToast.show(
      context,
      title: resultado.titulo ?? (resultado.sucesso ? 'Sucesso' : 'Erro'),
      message: resultado.mensagem ?? '',
      severity:
          resultado.sucesso ? AppToastSeverity.success : AppToastSeverity.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.contagemController,
      builder: (context, _) {
        final ctrl = widget.contagemController;
        final rodada = ctrl.rodadaSelecionada;

        return Scaffold(
          appBar: widget.exibirAppBar
              ? AppBar(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Contagem Mobile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (widget.authController.usuario != null)
                        Text(
                          widget.authController.usuario!.nome,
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
                      tooltip: 'Atualizar',
                      onPressed: () =>
                          ctrl.carregarMinhasContagens(preservarSelecao: true),
                      icon: const Icon(Icons.refresh),
                    ),
                    IconButton(
                      tooltip: 'Sair',
                      onPressed: widget.authController.sair,
                      icon: const Icon(Icons.logout),
                    ),
                  ],
                )
              : null,
          body: RefreshIndicator(
            onRefresh: () =>
                ctrl.carregarMinhasContagens(preservarSelecao: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                MinhasContagensCard(
                  carregando: ctrl.carregandoLista,
                  minhasContagens: ctrl.minhasContagens,
                  rodadaSelecionadaId: ctrl.rodadaSelecionadaId,
                  progressoTexto: ctrl.progressoTexto,
                  confirmarAoDefinir: !ctrl.pularConfirmacaoDefinir,
                  aoAlterarConfirmarAoDefinir: (exigir) =>
                      ctrl.marcarPularConfirmacaoDefinir(!exigir),
                  aoTrocarRodada: (id) async {
                    final res = await ctrl.selecionarRodada(id);
                    if (!res.sucesso && context.mounted && res.mensagem != null) {
                      AppToast.show(
                        context,
                        title: res.titulo ?? 'Erro',
                        message: res.mensagem!,
                        severity: AppToastSeverity.error,
                      );
                    }
                    final ativo = ctrl.itemSelecionado;
                    if (ativo != null) {
                      _preencherQuantidadeAtual(ativo);
                    }
                  },
                ),
                if (rodada != null) ...[
                  const SizedBox(height: 12),
                  if (rodada.estaEncerrada)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.successSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.success),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: AppTheme.success,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Contagem finalizada! Você concluiu todos os itens desta rodada.',
                              style: TextStyle(
                                color: AppTheme.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    LeituraCodigoCard(
                      codigoController: _codigoController,
                      aoAbrirCamera: _abrirCamera,
                      aoBuscarCodigo: _buscarPorCodigo,
                    ),
                    const SizedBox(height: 12),
                    if (ctrl.carregandoItens)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: SkeletonBox(height: 112),
                        ),
                      )
                    else if (ctrl.itemSelecionado != null)
                      ItemAtivoCard(
                        item: ctrl.itemSelecionado!,
                        quantidadeController: _quantidadeController,
                        quantidadeFocusNode: _quantidadeFocusNode,
                        salvando: ctrl.salvando,
                        pegando:
                            ctrl.pegandoItemId == ctrl.itemSelecionado!.contagemId,
                        aoDefinir: () =>
                            _definirQuantidade(ctrl.itemSelecionado!),
                        aoPegar: () => _pegarItem(ctrl.itemSelecionado!),
                      ),
                  ],
                  const SizedBox(height: 12),
                  ListaItensCard(
                    meusItens: ctrl.meusItens,
                    itensDisponiveis: ctrl.itensDisponiveis,
                    itemSelecionadoId: ctrl.itemSelecionadoId,
                    pegandoItemId: ctrl.pegandoItemId,
                    rodadaEncerrada: rodada.estaEncerrada,
                    aoSelecionarItem: _aoSelecionarItem,
                    aoPegarItem: _pegarItem,
                  ),
                ],
              ],
            ),
          ),
          bottomNavigationBar: rodada == null
              ? null
              : BarraFinalizacao(
                  progressoTexto: ctrl.progressoTexto,
                  rodadaEncerrada: rodada.estaEncerrada,
                  todosContados: ctrl.todosContados,
                  finalizando: ctrl.finalizando,
                  aoFinalizar: _finalizarMinhaContagem,
                ),
        );
      },
    );
  }
}
