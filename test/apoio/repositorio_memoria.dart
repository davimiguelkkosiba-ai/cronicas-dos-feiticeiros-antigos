/// Save em memória para os testes de tela e de controle.
library;

import 'package:cronicas_dos_feiticeiros/dados/repositorio_progresso.dart';
import 'package:cronicas_dos_feiticeiros/dominio/progresso.dart';

class RepositorioMemoria implements RepositorioProgresso {
  RepositorioMemoria([this.salvo]);

  Progresso? salvo;

  /// Tudo o que foi gravado, na ordem.
  final gravados = <Progresso>[];

  /// Ligue para fazer as próximas operações falharem.
  bool falhar = false;

  /// Chamado no começo de [apagar].
  void Function()? aoApagar;

  @override
  Future<Progresso?> ler() async {
    _talvezFalhar();
    return salvo;
  }

  @override
  Future<void> gravar(Progresso p) async {
    _talvezFalhar();
    gravados.add(p);
    salvo = p;
  }

  @override
  Future<void> apagar() async {
    aoApagar?.call();
    _talvezFalhar();
    salvo = null;
  }

  void _talvezFalhar() {
    if (falhar) throw Exception('Falha simulada no save.');
  }
}
