import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../controllers/clientes_controller.dart';
import '../models/cliente_models.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({
    super.key,
    required this.controller,
  });

  final ClientesController controller;

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final _buscaController = TextEditingController();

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

  Future<void> _abrirFormulario([ClienteResumo? cliente]) async {
    final nomeCtrl = TextEditingController(text: cliente?.nome ?? '');
    final cnpjCtrl = TextEditingController(text: cliente?.cnpj ?? '');
    var status = cliente?.status ?? 'ATIVO';
    final formKey = GlobalKey<FormState>();
    final emEdicao = cliente != null;

    final salvou = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      emEdicao ? 'Editar Cliente' : 'Novo Cliente',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: nomeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nome da Empresa',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Informe o nome.'
                              : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: cnpjCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'CNPJ (14 dígitos, opcional)',
                      ),
                    ),
                    if (emEdicao) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem(
                            value: 'ATIVO',
                            child: Text('Ativo'),
                          ),
                          DropdownMenuItem(
                            value: 'INATIVO',
                            child: Text('Inativo'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setModalState(() => status = v);
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () async {
                        if (!(formKey.currentState?.validate() ?? false)) return;
                        final ok = await widget.controller.salvar(
                          clienteId: cliente?.id,
                          nome: nomeCtrl.text,
                          cnpj: cnpjCtrl.text,
                          status: status,
                        );
                        if (ctx.mounted && ok) {
                          Navigator.of(ctx).pop(true);
                        } else if (ctx.mounted &&
                            widget.controller.erro != null) {
                          AppToast.show(
                            context,
                            title: 'Erro',
                            message: widget.controller.erro!,
                            severity: AppToastSeverity.error,
                          );
                        }
                      },
                      icon: const Icon(Icons.check),
                      label: Text(
                        emEdicao ? 'Salvar alterações' : 'Cadastrar cliente',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    nomeCtrl.dispose();
    cnpjCtrl.dispose();

    if (salvou == true && mounted) {
      AppToast.show(
        context,
        title: 'Sucesso',
        message: emEdicao
            ? 'Cliente atualizado com sucesso.'
            : 'Cliente cadastrado com sucesso.',
        severity: AppToastSeverity.success,
      );
    }
  }

  Future<void> _confirmarExclusao(ClienteResumo cliente) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text('Deseja excluir o cliente "${cliente.nome}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    final ok = await widget.controller.excluir(cliente.id);
    if (!mounted) return;
    if (ok) {
      AppToast.show(
        context,
        title: 'Sucesso',
        message: 'Cliente excluído com sucesso.',
        severity: AppToastSeverity.success,
      );
    } else if (widget.controller.erro != null) {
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
        return RefreshIndicator(
          onRefresh: ctrl.recarregar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _abrirFormulario(),
                        icon: const Icon(Icons.add_business),
                        label: const Text('Novo cliente'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _buscaController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: ctrl.aplicarBusca,
                        decoration: const InputDecoration(
                          hintText: 'Buscar por nome ou CNPJ',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () =>
                                  ctrl.aplicarBusca(_buscaController.text),
                              icon: const Icon(Icons.search, size: 18),
                              label: const Text('Pesquisar'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () {
                              _buscaController.clear();
                              ctrl.limparBusca();
                            },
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
              ),
              const SizedBox(height: 12),
              if (ctrl.carregando)
                const Column(
                  children: [
                    SkeletonBox(height: 92),
                    SizedBox(height: 10),
                    SkeletonBox(height: 92),
                  ],
                )
              else if (ctrl.clientes.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Nenhum cliente encontrado.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              else ...[
                ...ctrl.clientes.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.nome,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        'CNPJ: ${c.cnpj ?? 'Não informado'}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.status == 'ATIVO'
                                        ? AppTheme.successSoft
                                        : AppTheme.border,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    c.status,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: c.status == 'ATIVO'
                                          ? AppTheme.success
                                          : AppTheme.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _abrirFormulario(c),
                                    icon: const Icon(Icons.edit, size: 17),
                                    label: const Text('Editar'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _confirmarExclusao(c),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppTheme.danger,
                                    ),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 17,
                                    ),
                                    label: const Text('Excluir'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (ctrl.totalPaginas > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton(
                        onPressed: ctrl.page > 0
                            ? () => ctrl.irParaPagina(ctrl.page - 1)
                            : null,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(88, 44),
                        ),
                        child: const Text('Anterior'),
                      ),
                      Text(
                        'Pág. ${ctrl.page + 1}/${ctrl.totalPaginas}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      OutlinedButton(
                        onPressed: (ctrl.page + 1) < ctrl.totalPaginas
                            ? () => ctrl.irParaPagina(ctrl.page + 1)
                            : null,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(88, 44),
                        ),
                        child: const Text('Próxima'),
                      ),
                    ],
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
