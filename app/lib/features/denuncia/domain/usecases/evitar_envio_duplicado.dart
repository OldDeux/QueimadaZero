import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/identificador_relato.dart';
import '../repositories/envios_repository.dart';

/// Diz se o relato [IdentificadorRelato] já foi enviado. Chame antes de
/// gravar no Firebase (#26) e antes de enviar cada item da fila (#29).
///
/// Se não der para ler o registro, responde que não foi enviado: é melhor
/// tentar e deixar o Firestore recusar o documento repetido do que perder
/// um relato.
class RelatoJaEnviado implements UseCase<bool, IdentificadorRelato> {
  const RelatoJaEnviado(this._repository);

  final EnviosRepository _repository;

  @override
  Future<Result<bool>> call(IdentificadorRelato id) async {
    final resultado = await _repository.jaEnviado(id);
    return switch (resultado) {
      Success() => resultado,
      Failed() => const Success(false),
    };
  }
}

/// Registra que o relato foi enviado, para as próximas tentativas o
/// reconhecerem. Chame depois que o Firebase confirmar a gravação.
class RegistrarEnvio implements UseCase<void, IdentificadorRelato> {
  const RegistrarEnvio(this._repository);

  final EnviosRepository _repository;

  @override
  Future<Result<void>> call(IdentificadorRelato id) =>
      _repository.registrarEnvio(id);
}
