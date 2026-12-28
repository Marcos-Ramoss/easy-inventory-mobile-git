import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../controllers/usuarios_controller.dart';
import '../models/cliente_models.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({
    super.key,
    required this.controller,
  });

  final UsuariosController controller;

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  final _buscaController = TextEditingController();
  String? _statusFiltro;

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

  Future<void> _abrirFormulario([UsuarioClienteResumo? usuario]) async {
    final nomeCtrl = TextEditingController(text: usuario?.nome ?? '');
    final cpfCtrl = TextEditingController(text: usuario?.cpf ?? '');
    final emailCtrl = TextEditingController(text: usuario?.email ?? '');
    final senhaCtrl = TextEditingController();
    var perfil = usuario?.perfil ?? 'OPERADOR';
    var status = usuario?.status ?? 'ATIVO';
    final formKey = GlobalKey<FormState>();
    final emEdicao = usuario != null;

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
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        emEdicao ? 'Editar Usuário' : 'Novo Usuário',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: nomeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nome completo',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Informe o nome.'
                                : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: cpfCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'CPF (opcional)',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: emailCtrl,
                        enabled: !emEdicao,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'E-mail',
                        ),
                        validator: (v) {
                          if (emEdicao) return null;
                          if (v == null || !v.contains('@')) {
                            return 'Informe um e-mail válido.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: senhaCtrl,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: emEdicao
                              ? 'Nova senha (opcional)'
                              : 'Senha inicial',
                        ),
                        validator: (v) {
                          final txt = v?.trim() ?? '';
                          if (!emEdicao && txt.length < 6) {
                            return 'Mínimo 6 caracteres.';
                          }
                          if (emEdicao && txt.isNotEmpty && txt.length < 6) {
                            return 'Mínimo 6 caracteres.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: perfil,
                        decoration: const InputDecoration(labelText: 'Perfil'),
                        items: const [
                          DropdownMenuItem(
                            value: 'OPERADOR',
                            child: Text('Operador (Contagem cega)'),
                          ),
                          DropdownMenuItem(
                            value: 'GERENTE',
                            child: Text('Gerente'),
                          ),
                          DropdownMenuItem(
                            value: 'ADMIN',
                            child: Text('Administrador'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setModalState(() => perfil = v);
                        },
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
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final ok = emEdicao
                              ? await widget.controller.atualizarUsuario(
                                  usuarioId: usuario.usuarioId,
                                  nome: nomeCtrl.text,
                                  cpf: cpfCtrl.text,
                                  perfil: perfil,
                                  status: status,
                                  novaSenha: senhaCtrl.text,
                                )
                              : await widget.controller.criarUsuario(
                                  nome: nomeCtrl.text,
                                  cpf: cpfCtrl.text,
                                  email: emailCtrl.text,
                                  senha: senhaCtrl.text,
                                  perfil: perfil,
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
                          emEdicao ? 'Salvar alterações' : 'Cadastrar usuário',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nomeCtrl.dispose();
    cpfCtrl.dispose();
    emailCtrl.dispose();
    senhaCtrl.dispose();

    if (salvou == true && mounted) {
      AppToast.show(
        context,
        title: 'Sucesso',
        message: emEdicao
            ? 'Usuário atualizado com sucesso.'
            : 'Usuário cadastrado com sucesso.',
        severity: AppToastSeverity.success,
      );
    }
  }

  Future<void> _alternarStatus(UsuarioClienteResumo user) async {
    final novoStatus = user.estaAtivo ? 'INATIVO' : 'ATIVO';
    final ok = await widget.controller.atualizarUsuario(
      usuarioId: user.usuarioId,
      nome: user.nome,
      cpf: user.cpf,
      perfil: user.perfil,
      status: novoStatus,
    );
    if (!mounted) return;
    if (ok) {
      AppToast.show(
        context,
        title: 'Sucesso',
        message: 'Usuário ${novoStatus == 'ATIVO' ? 'ativado' : 'inativado'}.',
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
                      if (ctrl.clientes.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          initialValue: ctrl.clienteSelecionadoId,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Cliente'),
                          items: ctrl.clientes
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(
                                    c.nome,
                                    overflow: TextOverflow.ellipsis,
                                  ),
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
                        onPressed: ctrl.clienteSelecionadoId == null
                            ? null
                            : () => _abrirFormulario(),
                        icon: const Icon(Icons.person_add_alt_1),
                        label: const Text('Novo usuário'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _buscaController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => ctrl.aplicarFiltros(
                          busca: _buscaController.text,
                          status: _statusFiltro,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Buscar por nome, CPF ou e-mail',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String?>(
                        initialValue: _statusFiltro,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Todos')),
                          DropdownMenuItem(value: 'ATIVO', child: Text('Ativo')),
                          DropdownMenuItem(
                            value: 'INATIVO',
                            child: Text('Inativo'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _statusFiltro = v),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => ctrl.aplicarFiltros(
                                busca: _buscaController.text,
                                status: _statusFiltro,
                              ),
                              icon: const Icon(Icons.search, size: 18),
                              label: const Text('Pesquisar'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () {
                              _buscaController.clear();
                              setState(() => _statusFiltro = null);
                              ctrl.limparFiltros();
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
              else if (ctrl.usuarios.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Nenhum usuário encontrado.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              else ...[
                ...ctrl.usuarios.map(
                  (u) => Padding(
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
                                        u.nome,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        u.email,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _TagSimples(
                                  texto: u.perfil,
                                  cor: AppTheme.primary,
                                  bg: AppTheme.primarySoft,
                                ),
                                const SizedBox(width: 6),
                                _TagSimples(
                                  texto: u.status,
                                  cor: u.estaAtivo
                                      ? AppTheme.success
                                      : AppTheme.textMuted,
                                  bg: u.estaAtivo
                                      ? AppTheme.successSoft
                                      : AppTheme.border,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _abrirFormulario(u),
                                    icon: const Icon(Icons.edit, size: 17),
                                    label: const Text('Editar'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _alternarStatus(u),
                                    icon: Icon(
                                      u.estaAtivo
                                          ? Icons.block
                                          : Icons.check_circle_outline,
                                      size: 17,
                                    ),
                                    label: Text(
                                      u.estaAtivo ? 'Inativar' : 'Ativar',
                                    ),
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

class _TagSimples extends StatelessWidget {
  const _TagSimples({
    required this.texto,
    required this.cor,
    required this.bg,
  });

  final String texto;
  final Color cor;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: cor,
        ),
      ),
    );
  }
}
