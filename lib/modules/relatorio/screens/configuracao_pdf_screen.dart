import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../controllers/configuracao_pdf_controller.dart';
import '../models/relatorio_models.dart';

class ConfiguracaoPdfScreen extends StatefulWidget {
  const ConfiguracaoPdfScreen({
    super.key,
    required this.controller,
  });

  final ConfiguracaoPdfController controller;

  @override
  State<ConfiguracaoPdfScreen> createState() => _ConfiguracaoPdfScreenState();
}

class _ConfiguracaoPdfScreenState extends State<ConfiguracaoPdfScreen> {
  final _formKey = GlobalKey<FormState>();
  final _corCtrl = TextEditingController(text: '#1E3A8A');
  final _tituloCtrl = TextEditingController(text: 'Relatório de Inventário Físico');
  final _subtituloCtrl = TextEditingController();
  final _rodapeCtrl = TextEditingController();
  final _ass1Ctrl = TextEditingController(text: 'Gerente Responsável');
  final _ass2Ctrl = TextEditingController(text: 'Auditor / Conferente');

  bool _exibirDivergencias = true;
  String? _logoBase64;
  String? _ultimoClienteSincronizado;

  static const _coresRapidas = [
    '#1E3A8A',
    '#2563EB',
    '#0F766E',
    '#0F172A',
    '#991B1B',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await widget.controller.carregarInicial();
      _sincronizarFormulario();
    });
  }

  @override
  void dispose() {
    _corCtrl.dispose();
    _tituloCtrl.dispose();
    _subtituloCtrl.dispose();
    _rodapeCtrl.dispose();
    _ass1Ctrl.dispose();
    _ass2Ctrl.dispose();
    super.dispose();
  }

  void _sincronizarFormulario() {
    final cfg = widget.controller.configuracao;
    if (cfg == null) return;
    setState(() {
      _ultimoClienteSincronizado = cfg.clienteId;
      _corCtrl.text = cfg.corPrimaria;
      _tituloCtrl.text = cfg.tituloRelatorio;
      _subtituloCtrl.text = cfg.subtituloRelatorio ?? '';
      _rodapeCtrl.text = cfg.textoRodape ?? '';
      _ass1Ctrl.text = cfg.assinatura1Label;
      _ass2Ctrl.text = cfg.assinatura2Label;
      _exibirDivergencias = cfg.exibirDivergencias;
      _logoBase64 = cfg.logoBase64;
    });
  }

  Future<void> _selecionarLogo() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;

    final bytes = await image.readAsBytes();
    if (bytes.lengthInBytes > 1000000) {
      if (mounted) {
        AppToast.show(
          context,
          title: 'Imagem muito grande',
          message: 'A logo deve ter no máximo 1 MB.',
          severity: AppToastSeverity.warn,
        );
      }
      return;
    }

    final lower = image.name.toLowerCase();
    final mime = lower.endsWith('.png') ? 'image/png' : 'image/jpeg';
    setState(() {
      _logoBase64 = 'data:$mime;base64,${base64Encode(bytes)}';
    });
  }

  Future<void> _salvar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final clienteId = widget.controller.clienteSelecionadoId;
    if (clienteId == null) return;

    final ok = await widget.controller.salvar(
      ConfiguracaoPdf(
        clienteId: clienteId,
        corPrimaria: _corCtrl.text.trim().toUpperCase(),
        tituloRelatorio: _tituloCtrl.text.trim(),
        subtituloRelatorio:
            _subtituloCtrl.text.trim().isEmpty ? null : _subtituloCtrl.text.trim(),
        textoRodape:
            _rodapeCtrl.text.trim().isEmpty ? null : _rodapeCtrl.text.trim(),
        assinatura1Label: _ass1Ctrl.text.trim(),
        assinatura2Label: _ass2Ctrl.text.trim(),
        exibirDivergencias: _exibirDivergencias,
        logoBase64: _logoBase64,
      ),
    );

    if (!mounted) return;
    if (ok) {
      AppToast.show(
        context,
        title: 'Sucesso',
        message: 'Tema do relatório PDF salvo com sucesso!',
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

  Future<void> _abrirSeletorCor() async {
    var hsv = HSVColor.fromColor(_parseColor(_corCtrl.text));
    final escolhida = await showDialog<Color>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final corAtual = hsv.toColor();
            return AlertDialog(
              title: const Text('Escolher cor do tema'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 44,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: corAtual,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _toHex(corAtual),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Cor (Matiz)', style: TextStyle(fontSize: 12)),
                  ),
                  Slider(
                    value: hsv.hue,
                    min: 0,
                    max: 360,
                    onChanged: (v) => setModalState(() {
                      hsv = hsv.withHue(v);
                    }),
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Saturação', style: TextStyle(fontSize: 12)),
                  ),
                  Slider(
                    value: hsv.saturation,
                    min: 0,
                    max: 1,
                    onChanged: (v) => setModalState(() {
                      hsv = hsv.withSaturation(v);
                    }),
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Brilho', style: TextStyle(fontSize: 12)),
                  ),
                  Slider(
                    value: hsv.value,
                    min: 0.15,
                    max: 0.9,
                    onChanged: (v) => setModalState(() {
                      hsv = hsv.withValue(v);
                    }),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(corAtual),
                  child: const Text('Aplicar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (escolhida != null && mounted) {
      setState(() {
        _corCtrl.text = _toHex(escolhida);
      });
    }
  }

  String _toHex(Color c) {
    final r = (c.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (c.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (c.b * 255).round().toRadixString(16).padLeft(2, '0');
    return '#$r$g$b'.toUpperCase();
  }

  Color _parseColor(String hex) {
    try {
      final clean = hex.replaceAll('#', '');
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      }
    } catch (_) {}
    return const Color(0xFF1E3A8A);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        if (!ctrl.carregando &&
            ctrl.configuracao != null &&
            ctrl.configuracao!.clienteId != _ultimoClienteSincronizado) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _sincronizarFormulario();
          });
        }

        final corAtual = _parseColor(_corCtrl.text);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            if (ctrl.clientes.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<String>(
                    initialValue: ctrl.clienteSelecionadoId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Cliente'),
                    items: ctrl.clientes
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.nome, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (id) async {
                      if (id != null) {
                        await ctrl.selecionarCliente(id);
                        _sincronizarFormulario();
                      }
                    },
                  ),
                ),
              ),
            const SizedBox(height: 12),
            if (ctrl.carregando)
              const SkeletonBox(height: 220)
            else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Logo e Tema do PDF',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _selecionarLogo,
                                icon: const Icon(Icons.image_outlined),
                                label: const Text('Enviar logo'),
                              ),
                            ),
                            if (_logoBase64 != null) ...[
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    setState(() => _logoBase64 = null),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.danger,
                                ),
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Remover'),
                              ),
                            ],
                          ],
                        ),
                        if (_logoBase64 != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            height: 56,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Image.memory(
                              base64Decode(_logoBase64!.split(',').last),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        const Text(
                          'Cor principal',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: _coresRapidas.map((hex) {
                            final ativa = _corCtrl.text.toUpperCase() == hex;
                            return GestureDetector(
                              onTap: () => setState(() => _corCtrl.text = hex),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: _parseColor(hex),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: ativa
                                        ? Colors.black
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            InkWell(
                              onTap: _abrirSeletorCor,
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: corAtual,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: const Icon(
                                  Icons.colorize,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _corCtrl,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Cor Hex (#RRGGBB)',
                                ),
                                validator: (v) {
                                  if (v == null ||
                                      !RegExp(r'^#[0-9A-Fa-f]{6}$')
                                          .hasMatch(v.trim())) {
                                    return 'Informe uma cor hex válida (ex: #1E3A8A).';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _tituloCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Título do relatório',
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Informe o título.'
                                  : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _subtituloCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Subtítulo (opcional)',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _ass1Ctrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: '1ª Assinatura',
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Obrigatório.'
                                  : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _ass2Ctrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: '2ª Assinatura',
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Obrigatório.'
                                  : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _rodapeCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Texto de rodapé (opcional)',
                          ),
                        ),
                        const SizedBox(height: 6),
                        CheckboxListTile(
                          value: _exibirDivergencias,
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Incluir tabela de itens e divergências no PDF',
                            style: TextStyle(fontSize: 13),
                          ),
                          onChanged: (v) => setState(
                            () => _exibirDivergencias = v ?? true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: ctrl.salvando ? null : _salvar,
                          icon: const Icon(Icons.check),
                          label: Text(
                            ctrl.salvando ? 'Salvando...' : 'Salvar modelo PDF',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Pré-visualização compacta
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: corAtual,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          if (_logoBase64 != null) ...[
                            Container(
                              width: 56,
                              height: 36,
                              color: Colors.white12,
                              padding: const EdgeInsets.all(4),
                              child: Image.memory(
                                base64Decode(_logoBase64!.split(',').last),
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _tituloCtrl.text.isEmpty
                                      ? 'Relatório de Inventário Físico'
                                      : _tituloCtrl.text,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (_subtituloCtrl.text.isNotEmpty)
                                  Text(
                                    _subtituloCtrl.text,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Divider(color: corAtual),
                                Text(
                                  _ass1Ctrl.text,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              children: [
                                Divider(color: corAtual),
                                Text(
                                  _ass2Ctrl.text,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
