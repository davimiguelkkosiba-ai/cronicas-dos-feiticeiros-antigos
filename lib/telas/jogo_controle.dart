/// Liga o jogo (regras em `lib/dominio/`) às telas e ao save.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../dados/conteudo.dart';
import '../dados/repositorio_progresso.dart';
import '../dominio/personagem.dart';
import '../dominio/progresso.dart';

/// Guarda o progresso atual, avisa as telas quando ele muda e o salva.
class JogoControle extends ChangeNotifier {
  JogoControle({
    required this._repositorio,
    required this.conteudo,
    Random? sorteio,
    DateTime Function()? agora,
  }) : sorteio = sorteio ?? Random.secure(),
       agora = agora ?? DateTime.now;

  final RepositorioProgresso _repositorio;
  final Conteudo conteudo;
  final Random sorteio;
  final DateTime Function() agora;

  Progresso? _progresso;
  bool _descartado = false;

  /// Nulo enquanto não há jogo.
  Progresso? get progresso => _progresso;

  /// Lê o jogo salvo. Se a leitura falhar, o jogo abre sem progresso.
  Future<void> carregar() async {
    try {
      _progresso = await _repositorio.ler();
    } on Object {
      _progresso = null;
    }
    _avisar();
  }

  /// Começa do zero com o personagem [p]. Chamar de novo só recomeça.
  ///
  /// As duas cópias antigas são apagadas antes, para o jogo descartado não
  /// voltar pela cópia de segurança.
  Future<void> novoJogo(Personagem p) async {
    _progresso = Progresso.novo(p);
    _avisar();
    try {
      await _repositorio.apagar();
    } on Object {
      // Sem apagar, a gravação abaixo ainda substitui a cópia principal.
    }
    await salvar();
  }

  /// Aplica uma ação do jogo. Sem jogo, ou com ação inválida, lança
  /// [StateError] e nada muda. Use [salvar] falso em mudanças a cada quadro.
  void atualizar(Progresso Function(Progresso) mudanca, {bool salvar = true}) {
    final atual = _progresso;
    if (atual == null) throw StateError('Não há jogo em andamento.');
    _progresso = mudanca(atual);
    _avisar();
    if (salvar) unawaited(this.salvar());
  }

  /// Grava o progresso atual. Uma falha ao gravar não derruba o jogo: a próxima
  /// gravação tenta de novo.
  Future<void> salvar() async {
    final atual = _progresso;
    if (atual == null) return;
    try {
      await _repositorio.gravar(atual);
    } on Object {
      // Sem registro em log, para não expor dados do jogador.
    }
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }

  /// Uma leitura pode terminar depois de o controle ser descartado.
  void _avisar() {
    if (!_descartado) notifyListeners();
  }
}
