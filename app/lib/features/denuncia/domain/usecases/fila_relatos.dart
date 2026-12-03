import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/foto.dart';
import '../entities/identificador_relato.dart';
import '../entities/relato_pendente.dart';
import '../repositories/envios_repository.dart';
import '../repositories/fila_relatos_repository.dart';
import '../repositories/historico_envios_repository.dart';

final class NovoRelato {
  const NovoRelato({
    required this.foto,
    required this.latitude,
    required this.longitude,
    this.descricao,
  });

  final Foto foto;
  final double latitude;
  final double longitude;
  final String? descricao;
}

/// O que aconteceu ao tocar em "Enviar".
enum ResultadoEnfileirar {
  /// Guardado no celular. Sai na próxima vez que houver conexão.
  naFila,

  /// A mesma foto já estava na fila.
  jaNaFila,

  /// A mesma foto já foi enviada antes (#28).
  jaEnviado,
}

/// Guarda o relato no celular antes de qualquer envio (#29).
///
/// Todo relato passa pela fila, com ou sem internet. Assim existe um só
/// caminho de envio, e nenhum relato se perde se o app fechar no meio.
class EnfileirarRelato implements UseCase<ResultadoEnfileirar, NovoRelato> {
  const EnfileirarRelato(this._fila, this._envios, {DateTime Function()? agora})
    : _agora = agora ?? DateTime.now;

  final FilaRelatosRepository _fila;
  final EnviosRepository _envios;
  final DateTime Function() _agora;

  @override
  Future<Result<ResultadoEnfileirar>> call(NovoRelato novo) async {
    final id = IdentificadorRelato.daFoto(novo.foto);
    if (await _envios.jaEnviado(id) case Success(value: true)) {
      return const Success(ResultadoEnfileirar.jaEnviado);
    }
    final List<RelatoPendente> pendentes;
    switch (await _fila.listar()) {
      case Success(:final value):
        pendentes = value;
      case Failed(:final failure):
        return Failed(failure);
    }
    if (pendentes.any((relato) => relato.id == id)) {
      return const Success(ResultadoEnfileirar.jaNaFila);
    }
    final descricao = novo.descricao?.trim();
    final salvo = await _fila.salvar(
      RelatoPendente(
        id: id,
        foto: novo.foto,
        latitude: novo.latitude,
        longitude: novo.longitude,
        criadoEm: _agora(),
        descricao: descricao == null || descricao.isEmpty ? null : descricao,
      ),
    );
    return switch (salvo) {
      Success() => const Success(ResultadoEnfileirar.naFila),
      Failed(:final failure) => Failed(failure),
    };
  }
}

/// Quantos relatos saíram e quantos continuam na fila.
final class ResumoEnvio {
  const ResumoEnvio({required this.enviados, required this.naFila});

  final int enviados;
  final int naFila;
}

/// Envia os relatos da fila, do mais antigo para o mais novo (#29).
///
/// * Um relato que já consta como enviado (#28) só sai da fila, sem ir de
///   novo ao servidor.
/// * Se o envio der certo, o relato é registrado como enviado e sai da fila.
/// * Se falhar, continua na fila com uma tentativa a mais. Sem conexão, para
///   na hora, porque os próximos também falhariam.
///
/// O id do documento é o hash da foto, então mesmo que o app feche entre o
/// envio e o registro, o reenvio não cria um relato repetido no Firestore.
class EnviarFila implements UseCase<ResumoEnvio, NoParams> {
  const EnviarFila(this._fila, this._envio, this._envios, {this._historico});

  final FilaRelatosRepository _fila;
  final EnvioRelatosRepository _envio;
  final EnviosRepository _envios;

  /// Onde guardar a posição, a hora e a descrição dos enviados (#82). Uma
  /// falha ao guardar não atrapalha o envio.
  final HistoricoEnviosRepository? _historico;

  @override
  Future<Result<ResumoEnvio>> call(NoParams _) async {
    final List<RelatoPendente> pendentes;
    switch (await _fila.listar()) {
      case Success(:final value):
        pendentes = value;
      case Failed(:final failure):
        return Failed(failure);
    }

    var enviados = 0;
    for (final relato in pendentes) {
      if (await _envios.jaEnviado(relato.id) case Success(value: true)) {
        await _historico?.guardarDetalhes(relato);
        await _fila.remover(relato.id);
        continue;
      }
      switch (await _envio.enviar(relato)) {
        case Success():
          await _envios.registrarEnvio(relato.id);
          await _historico?.guardarDetalhes(relato);
          await _fila.remover(relato.id);
          enviados++;
        case Failed(:final failure):
          await _fila.salvar(relato.comMaisUmaTentativa());
          if (failure is NetworkFailure) {
            return Success(
              ResumoEnvio(
                enviados: enviados,
                naFila: pendentes.length - enviados,
              ),
            );
          }
      }
    }
    final restantes = await _fila.listar();
    return Success(
      ResumoEnvio(
        enviados: enviados,
        naFila: switch (restantes) {
          Success(:final value) => value.length,
          Failed() => pendentes.length - enviados,
        },
      ),
    );
  }
}
