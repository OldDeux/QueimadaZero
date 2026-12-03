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

  /// Confirmação depois de enviar o relato (#81). Use [relatoEnviadoDe] para
  /// montar o caminho.
  static const relatoEnviado = '/relato-enviado';
  static String relatoEnviadoDe(String id, DateTime relatadoEm) => Uri(
    path: relatoEnviado,
    queryParameters: {'id': id, 'em': relatadoEm.toUtc().toIso8601String()},
  ).toString();
  static const alertas = '/alertas';
  static const configuracoes = '/configuracoes';
  static const permissaoLocalizacao = '/permissao-localizacao';

  /// Detalhe de um alerta de proximidade. Use [alerta] para montar o caminho.
  static const alertaProximidade = '/alerta/:focoId';
  static String alerta(String focoId) =>
      '/alerta/${Uri.encodeComponent(focoId)}';
}
