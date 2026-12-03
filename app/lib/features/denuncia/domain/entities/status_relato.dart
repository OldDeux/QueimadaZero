/// Status de um relato enviado, como a decisão do grupo (opção A) e a tela 12
/// do protótipo (#82).
enum StatusRelato {
  /// Chegou ao servidor, mas ainda não bateu com nada.
  enviado('Enviado'),

  /// Bateu com um foco do INPE ou com outros relatos perto do mesmo lugar.
  confirmado('Confirmado'),

  /// Passaram 24 horas e não apareceu nenhum dado ou relato parecido.
  naoConfirmado('Não confirmado');

  const StatusRelato(this.rotulo);

  final String rotulo;
}
