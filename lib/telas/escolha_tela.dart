/// Escolha do personagem no começo de um jogo novo.
library;

import 'package:material_ui/material_ui.dart';

import '../dominio/personagem.dart';
import 'tema.dart';

/// Mostra os três personagens com descrição e atributos iniciais.
class EscolhaTela extends StatelessWidget {
  const EscolhaTela({
    required this.aoEscolher,
    required this.aoVoltar,
    super.key,
  });

  final ValueChanged<Personagem> aoEscolher;
  final VoidCallback aoVoltar;

  /// Largura mínima, com fonte normal, para os três ficarem lado a lado.
  static const _larguraLadoALado = 600.0;

  @override
  Widget build(BuildContext context) {
    final cartoes = [
      for (final personagem in Personagem.values)
        _Cartao(personagem: personagem, aoEscolher: aoEscolher),
    ];
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, limites) {
            final escala = MediaQuery.textScalerOf(context).scale(1);
            final ladoALado = limites.maxWidth >= _larguraLadoALado * escala;
            // Celular deitado: menos espaço no alto, para os atributos caberem.
            final respiro = MediaQuery.heightOf(context) < 500 ? 8.0 : 16.0;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: respiro),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      BotaoJogo(
                        texto: 'Voltar',
                        icone: Icons.arrow_back,
                        aoTocar: aoVoltar,
                      ),
                      Semantics(
                        header: true,
                        child: Text(
                          'Escolha seu personagem',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: respiro),
                  if (ladoALado)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        for (final cartao in cartoes) Expanded(child: cartao),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: cartoes,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao({required this.personagem, required this.aoEscolher});

  final Personagem personagem;
  final ValueChanged<Personagem> aoEscolher;

  /// Mesma cor da roupa do modelo 3D.
  Color get _cor => switch (personagem) {
    Personagem.elara => const Color(0xFFB388FF),
    Personagem.lira => const Color(0xFF69D98C),
    Personagem.kael => const Color(0xFF82B1FF),
  };

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final telaBaixa = MediaQuery.heightOf(context) < 500;
    return PainelJogo(
      child: Column(
        children: [
          // Enfeite: sai em tela baixa, para o botão caber.
          if (!telaBaixa) Icon(Icons.face, size: 48, color: _cor),
          Text(
            personagem.nomeCompleto,
            textAlign: TextAlign.center,
            style: textos.titleLarge,
          ),
          const SizedBox(height: 8),
          // Botão e atributos antes da descrição: aparecem sem rolar em tela
          // baixa (celular deitado).
          BotaoJogo(
            texto: 'Jogar com ${personagem.nome}',
            aoTocar: () => aoEscolher(personagem),
          ),
          SizedBox(height: telaBaixa ? 8 : 12),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              for (final atributo in Atributo.values)
                Text(
                  '${atributo.rotulo}: ${personagem.iniciais[atributo]}',
                  style: textos.bodyMedium,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            personagem.descricao,
            textAlign: TextAlign.center,
            style: textos.bodyMedium,
          ),
        ],
      ),
    );
  }
}
