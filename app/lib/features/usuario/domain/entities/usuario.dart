/// Quem usa o app (#9). Guardamos só o nome, e ele fica no celular.
///
/// O nome nunca vai junto com o relato de fumaça, que continua anônimo.
class Usuario {
  const Usuario({required this.nome});

  final String nome;

  static const tamanhoMinimo = 2;
  static const tamanhoMaximo = 40;

  /// Tira os espaços do começo e do fim e os espaços repetidos do meio.
  static String limparNome(String texto) =>
      texto.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Devolve o que está errado no [nome], ou `null` se ele serve.
  ///
  /// A tela usa a mesma regra para mostrar o erro embaixo do campo.
  static String? validarNome(String nome) {
    final limpo = limparNome(nome);
    if (limpo.isEmpty) return 'Digite seu nome para entrar.';
    if (!RegExp(r'\p{L}', unicode: true).hasMatch(limpo)) {
      return 'O nome precisa ter letras.';
    }
    if (limpo.length < tamanhoMinimo) {
      return 'O nome precisa ter pelo menos $tamanhoMinimo letras.';
    }
    if (limpo.length > tamanhoMaximo) {
      return 'Use no máximo $tamanhoMaximo letras.';
    }
    return null;
  }
}
