/// Falhas que a camada de domínio entende.
///
/// A camada de dados converte as exceções técnicas (ver `exceptions.dart`)
/// nestas falhas, para que a interface mostre um estado de erro amigável
/// em vez de quebrar.
///
/// Implementa [Exception] para poder ser lançada dentro dos providers: o
/// Riverpod a entrega à tela como `AsyncValue.error`.
sealed class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Sem internet, timeout ou falha de conexão.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sem conexão com a internet.']);
}

/// A API externa respondeu com erro (ex.: INPE retornando 500).
final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'O serviço está indisponível.']);
}

/// Erro ao ler ou gravar dados locais.
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Não foi possível ler os dados salvos.']);
}

/// Qualquer erro não previsto.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Ocorreu um erro inesperado.']);
}

/// A foto está corrompida ou num formato que o app não lê.
final class ImagemFailure extends Failure {
  const ImagemFailure([
    super.message = 'Não foi possível usar esta foto. Tente tirar outra.',
  ]);
}

/// A câmera ou a galeria não abriu, por exemplo sem permissão.
final class CameraFailure extends Failure {
  const CameraFailure([
    super.message = 'Não foi possível adicionar a foto. Tente novamente.',
  ]);
}

/// A fila de relatos sem internet chegou ao limite (#29).
final class FilaCheiaFailure extends Failure {
  const FilaCheiaFailure([
    super.message =
        'Já há relatos demais esperando internet. Conecte-se para enviá-los '
        'antes de relatar de novo.',
  ]);
}

/// Sem permissão de localização ou com o GPS do celular desligado.
final class LocalizacaoFailure extends Failure {
  const LocalizacaoFailure([
    super.message = 'Não foi possível obter sua localização.',
  ]);
}

/// O nome digitado para entrar no app não serve (#9). A mensagem diz o que
/// corrigir.
final class NomeInvalidoFailure extends Failure {
  const NomeInvalidoFailure(super.message);
}
