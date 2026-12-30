/// Distribuição dos pontos de atributo.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/ficha.dart';
import '../dominio/personagem.dart';
import 'tema.dart';

/// Deixa o jogador usar os pontos nos atributos.
///
/// As compras ficam só nesta tela até "Pronto" ([aoConfirmar]) e podem ser
/// desfeitas uma a uma. O reset pede confirmação e vale na hora ([aoResetar]).
class AtributosTela extends StatefulWidget {
  const AtributosTela({
    required this.ficha,
    required this.dica,
    required this.recomendarInteligencia,
    required this.agora,
    required this.aoResetar,
    required this.aoConfirmar,
    super.key,
  });

  final FichaAtributos ficha;
  final String dica;
  final bool recomendarInteligencia;
  final DateTime Function() agora;
  final ValueChanged<FichaAtributos> aoResetar;
  final ValueChanged<FichaAtributos> aoConfirmar;

  @override
  State<AtributosTela> createState() => _AtributosTelaState();
}

class _AtributosTelaState extends State<AtributosTela> {
  /// Largura mínima de um cartão de atributo, com fonte normal.
  static const _larguraDoCartao = 300.0;

  /// Tamanho mínimo, com fonte normal, para o alto e o rodapé ficarem parados.
  static const _larguraFixa = 600.0, _alturaFixa = 320.0;

  final _rolagem = ScrollController();

  /// Última ficha confirmada: o "Desfazer" nunca passa dela.
  late FichaAtributos _confirmada = widget.ficha;
  late FichaAtributos _ficha = widget.ficha;

  /// Fichas anteriores a cada compra ainda não confirmada.
  final _anteriores = <FichaAtributos>[];

  @override
  void didUpdateWidget(AtributosTela anterior) {
    super.didUpdateWidget(anterior);
    // Só adota uma ficha realmente nova; a que a própria tela enviou já vale.
    if (!identical(widget.ficha, anterior.ficha) &&
        !identical(widget.ficha, _confirmada)) {
      _fixar(widget.ficha);
    }
  }

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  void _fixar(FichaAtributos ficha) {
    _confirmada = ficha;
    _ficha = ficha;
    _anteriores.clear();
  }

  void _subir(Atributo atributo) {
    // Dois toques no mesmo quadro: o segundo pode já não ter pontos.
    if (!_ficha.podeSubir(atributo)) return;
    setState(() {
      _anteriores.add(_ficha);
      _ficha = _ficha.subir(atributo);
    });
  }

  void _desfazer() {
    if (_anteriores.isEmpty) return;
    setState(() => _ficha = _anteriores.removeLast());
  }

  void _confirmar() {
    final ficha = _ficha;
    setState(() => _fixar(ficha));
    widget.aoConfirmar(ficha);
  }

  Future<void> _pedirReset() async {
    final sim = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        scrollable: true,
        title: const Text('Recomeçar os pontos?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Todos os pontos usados voltam para você escolher de novo. '
              'Isso gasta um recomeço.',
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                BotaoJogo(
                  texto: 'Voltar',
                  icone: Icons.arrow_back,
                  aoTocar: () => Navigator.of(dialogo).pop(false),
                ),
                BotaoJogo(
                  texto: 'Sim, recomeçar',
                  icone: Icons.restart_alt,
                  aoTocar: () => Navigator.of(dialogo).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (sim != true || !mounted) return;
    final agora = widget.agora();
    if (_confirmada.resetsRestantes(agora) == 0) return;
    final ficha = _confirmada.resetar(agora);
    setState(() => _fixar(ficha));
    widget.aoResetar(ficha);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, limites) {
            final escala = MediaQuery.textScalerOf(context).scale(1);
            final fixo =
                limites.maxWidth >= _larguraFixa * escala &&
                limites.maxHeight >= _alturaFixa * escala;
            final meio = _meio(context, limites.maxWidth - 24, escala);
            final rolavel = Scrollbar(
              controller: _rolagem,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _rolagem,
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    if (!fixo) _topo(context),
                    ...meio,
                    if (!fixo) _rodape(),
                  ],
                ),
              ),
            );
            if (!fixo) return rolavel;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: _topo(context),
                ),
                Expanded(child: rolavel),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: _rodape(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _topo(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 4,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Atributos de ${_ficha.personagem.nome}',
            style: textos.titleLarge,
          ),
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            'Pontos para usar: ${_ficha.pontosDisponiveis}',
            style: textos.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _meio(BuildContext context, double largura, double escala) {
    final textos = Theme.of(context).textTheme;
    final colunas = (largura / (_larguraDoCartao * escala)).floor().clamp(1, 3);
    final larguraDoCartao = (largura - 8 * (colunas - 1)) / colunas;
    return [
      Text(widget.dica, style: textos.bodyMedium),
      if (widget.recomendarInteligencia)
        Text(
          'Você acertou tudo! Que tal usar pontos em Inteligência?',
          style: textos.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final atributo in Atributo.values)
            SizedBox(
              width: larguraDoCartao,
              child: _Cartao(
                atributo: atributo,
                ficha: _ficha,
                recomendado:
                    widget.recomendarInteligencia &&
                    atributo == Atributo.inteligencia,
                botaoAoLado: larguraDoCartao >= 260 * escala,
                aoSubir: () => _subir(atributo),
              ),
            ),
        ],
      ),
    ];
  }

  Widget _rodape() {
    final restantes = _ficha.resetsRestantes(widget.agora());
    // Sem compra confirmada, o "Desfazer" resolve sem gastar um recomeço.
    final podeResetar = _confirmada.pontosGastos > 0 && restantes > 0;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        BotaoJogo(
          texto: 'Desfazer',
          icone: Icons.undo,
          aoTocar: _anteriores.isEmpty ? null : _desfazer,
        ),
        BotaoJogo(
          texto: 'Recomeçar ($restantes)',
          icone: Icons.restart_alt,
          aoTocar: podeResetar ? () => unawaited(_pedirReset()) : null,
        ),
        BotaoJogo(texto: 'Pronto', icone: Icons.check, aoTocar: _confirmar),
      ],
    );
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao({
    required this.atributo,
    required this.ficha,
    required this.recomendado,
    required this.botaoAoLado,
    required this.aoSubir,
  });

  final Atributo atributo;
  final FichaAtributos ficha;
  final bool recomendado;
  final bool botaoAoLado;
  final VoidCallback aoSubir;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final custo = ficha.custoDeSubir(atributo);
    final textoDoCusto = 'Custa $custo ${custo == 1 ? 'ponto' : 'pontos'}';
    final aoTocar = ficha.podeSubir(atributo) ? aoSubir : null;
    final dados = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${atributo.rotulo}: ${ficha.valor(atributo)}',
          style: textos.titleLarge,
        ),
        Text(textoDoCusto, style: textos.bodyMedium),
        if (recomendado)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Icon(Icons.star, color: Theme.of(context).colorScheme.primary),
              Flexible(child: Text('Recomendado', style: textos.bodyMedium)),
            ],
          ),
        Text(atributo.descricao, style: textos.bodyMedium),
      ],
    );
    // O leitor de tela precisa saber qual atributo cada botão sobe.
    final botao = Semantics(
      container: true,
      button: true,
      enabled: aoTocar != null,
      label: 'Subir ${atributo.rotulo} em ${atributo.passo}. $textoDoCusto',
      onTap: aoTocar,
      excludeSemantics: true,
      child: BotaoJogo(
        key: ValueKey('subir_${atributo.name}'),
        texto: '+${atributo.passo}',
        aoTocar: aoTocar,
      ),
    );
    return PainelJogo(
      child: botaoAoLado
          ? Row(
              spacing: 8,
              children: [
                Expanded(child: dados),
                botao,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [dados, botao],
            ),
    );
  }
}
