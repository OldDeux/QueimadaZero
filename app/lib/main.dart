import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/focos/data/datasources/mapa_salvo.dart';
import 'features/focos/presentation/widgets/focos_mapa.dart';
import 'firebase_options.dart';

/// Desliga a nova tentativa automática do Riverpod.
///
/// As falhas do app já viram um estado de erro com o botão "Tentar
/// novamente", e a atualização periódica (ex.: AQI a cada 5 minutos) é
/// feita por cada provider. Sem isso, uma API fora do ar seria chamada de
/// novo em segundo plano sem o usuário saber.
Duration? semNovaTentativa(int tentativa, Object erro) => null;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Os relatos sem internet já esperam na fila do app (#29). Sem o cache do
  // Firestore, o envio falha na hora sem rede, em vez de ficar guardado em
  // dois lugares.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );

  // Se não der para abrir o mapa salvo (#19), o mapa só funciona com
  // internet, mas o app abre do mesmo jeito.
  final mapaSalvo = await abrirMapaSalvo().then<CacheStore?>(
    (store) => store,
    onError: (Object _) => null,
  );
  runApp(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: [mapaSalvoProvider.overrideWithValue(mapaSalvo)],
      child: const QueimadaZeroApp(),
    ),
  );
}
