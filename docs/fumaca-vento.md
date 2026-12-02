# Fumaça estimada pelo vento

Quando o INPE não atualiza, os focos salvos ficam parados no mapa, mas a fumaça continua andando com o vento. Para o alerta de proximidade continuar útil, o app estima para onde a fumaça foi (#25). O código fica em `app/lib/features/focos/domain/usecases/estimar_fumaca.dart`.

## De onde vem o vento

A cada busca de focos, o app pede também o vento atual no centro da área à previsão da [Open-Meteo](https://open-meteo.com/) (velocidade e direção a 10 m do chão, sem chave de API). O vento é guardado junto com os focos. Se a Open-Meteo falhar, os focos aparecem do mesmo jeito, só sem estimativa.

A licença da Open-Meteo (CC BY 4.0) pede o crédito, que aparece no aviso da estimativa.

## Como a estimativa é feita

Só há estimativa quando os focos são os salvos (o INPE falhou) e há vento salvo.

1. **Tempo:** quanto passou desde a última consulta que deu certo, até **6 horas**. Depois disso, o vento já pode ter mudado demais.
2. **Deslocamento:** velocidade do vento × tempo, até **30 km**. Mais longe que isso, a fumaça já se espalhou.
3. **Direção:** a direção do vento diz de onde ele vem, então a fumaça vai para o lado oposto.
4. **Área de fumaça:** a faixa do foco até o ponto aonde a fumaça chegou.
5. **Distância:** a distância da pessoa passa a ser até o ponto mais perto dessa faixa.

A estimativa é refeita a cada atualização dos focos (10 minutos), então a área cresce enquanto o INPE não volta.

## Onde aparece

* **Alerta de proximidade:** usa a distância até a fumaça. O alerta vira "Fumaça de queimada próxima", com o aviso de que é uma estimativa.
* **Mapa:** uma faixa cinza do foco até a ponta da fumaça.
* **Lista e detalhes do foco:** "fumaça estimada a 4,0 km".
* **Aviso dos focos salvos:** diz o vento usado, por exemplo "A fumaça foi estimada pelo vento de 8 km/h vindo do sul (Open-Meteo)".

Os valores ficam em `EstimarFumaca.tempoMaximo` e `EstimarFumaca.alcanceMaximoKm`.

## Testes

* `focos/domain/estimar_fumaca_test.dart`: quando estimar, deslocamento, limites de tempo e distância, distância até a faixa e direção do vento.
* `focos/data/vento_open_meteo_datasource_test.dart`: consulta, leitura e falhas da Open-Meteo.
* `focos/data/focos_repository_impl_test.dart`: o vento é guardado com os focos e volta com os focos salvos; sem vento, os focos aparecem do mesmo jeito.
* `alertas/domain/verificar_proximidade_test.dart`: alerta pela fumaça que o vento trouxe.
* `focos/presentation/focos_proximos_test.dart`: aviso do vento e distância estimada na lista.
