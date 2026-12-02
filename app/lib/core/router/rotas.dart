/// Caminhos das telas do app. Use sempre estas constantes, nunca o texto.
abstract final class Rotas {
  /// Tela de entrada, com o nome (#9). Aparece até a pessoa entrar.
  static const entrar = '/entrar';

  // Abas do menu inferior.
  static const mapa = '/mapa';
  static const relatos = '/relatos';
  static const qualidadeAr = '/qualidade-ar';
  static const dicas = '/dicas';

  // Telas que abrem por cima do menu, com botão de voltar.
  static const relatar = '/relatar';
  static const alertas = '/alertas';
  static const configuracoes = '/configuracoes';
  static const permissaoLocalizacao = '/permissao-localizacao';

  /// Detalhe de um alerta de proximidade. Use [alerta] para montar o caminho.
  static const alertaProximidade = '/alerta/:focoId';
  static String alerta(String focoId) =>
      '/alerta/${Uri.encodeComponent(focoId)}';
}
