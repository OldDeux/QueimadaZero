import assert from 'node:assert/strict';
import { createHash, randomUUID } from 'node:crypto';
import { before, test } from 'node:test';

const projeto = 'demo-queimadazero';
const auth = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';
const banco = `projects/${projeto}/databases/(default)`;
const documentos = `http://127.0.0.1:8080/v1/${banco}/documents`;
const limiteFoto = 500 * 1024;

const campos = {
  hash: { stringValue: 'ab'.repeat(32) },
  localizacao: { geoPointValue: { latitude: 1, longitude: 2 } },
  registradaEm: { timestampValue: '2026-01-01T00:00:00Z' },
};

let token;
before(async () => {
  const resposta = await fetch(`${auth}/accounts:signUp?key=demo-key`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ returnSecureToken: true }),
  });
  assert.equal(resposta.status, 200, 'Falha ao criar a sessão anônima local');
  ({ idToken: token } = await resposta.json());
  assert.ok(token);
});

function camposOcorrencia(denuncia) {
  const { hash, localizacao, registradaEm } = denuncia;
  return { hash, localizacao, registradaEm };
}

function gravacao(colecao, id, fields) {
  return { update: { name: `${banco}/documents/${colecao}/${id}`, fields } };
}

function gravacaoDenuncia(id, denuncia) {
  const escrita = gravacao('denuncias', id, denuncia);
  escrita.updateTransforms = [{ fieldPath: 'recebidaEm', setToServerValue: 'REQUEST_TIME' }];
  return escrita;
}

async function enviar(writes, sessao = token) {
  const headers = { 'Content-Type': 'application/json' };
  if (sessao) headers.Authorization = `Bearer ${sessao}`;
  const resposta = await fetch(`${documentos}:commit`, {
    method: 'POST', headers, body: JSON.stringify({ writes }),
  });
  return resposta.status;
}

function criar(denuncia, {
  id = denuncia.hash.stringValue,
  ocorrencia = camposOcorrencia(denuncia),
  sessao = token,
} = {}) {
  return enviar([
    gravacaoDenuncia(id, denuncia),
    gravacao('ocorrencias', id, ocorrencia),
  ], sessao);
}

function ler(caminho, sessao) {
  const headers = sessao ? { Authorization: `Bearer ${sessao}` } : {};
  return fetch(`${documentos}/${caminho}`, { headers });
}

test('cria os dois documentos, limita a leitura e recusa reenvio', async () => {
  const denuncia = { ...campos, descricao: { stringValue: 'a'.repeat(200) } };
  const id = denuncia.hash.stringValue;
  assert.equal(await criar(denuncia), 200);
  const leitura = await ler(`ocorrencias/${id}`, token);
  assert.equal(leitura.status, 200);
  assert.deepEqual((await leitura.json()).fields, camposOcorrencia(denuncia));
  assert.equal((await ler('ocorrencias', token)).status, 200);
  assert.equal((await ler(`ocorrencias/${id}`)).status, 403);
  assert.equal((await ler(`denuncias/${id}`, token)).status, 403);
  assert.equal(await criar(denuncia), 403);
});

test('recusa denúncia sem sessão', async () => {
  assert.equal(await criar(denunciaSemFoto(), { sessao: null }), 403);
});

test('recusa hash inválido', async () => {
  assert.equal(await criar({ ...campos, hash: { stringValue: 'invalido' } }), 403);
});

test('recusa documento que inclui UID', async () => {
  assert.equal(await criar({ ...denunciaSemFoto(), uid: { stringValue: 'uid-ficticio' } }), 403);
});

function denunciaSemFoto() {
  return { ...campos, hash: { stringValue: createHash('sha256').update(randomUUID()).digest('hex') } };
}

test('recusa ID diferente do hash', async () => {
  assert.equal(await criar(denunciaSemFoto(), { id: '0'.repeat(64) }), 403);
});

test('recusa denúncia e ocorrência criadas separadamente', async () => {
  const denuncia = denunciaSemFoto();
  const id = denuncia.hash.stringValue;
  assert.equal(await enviar([gravacaoDenuncia(id, denuncia)]), 403);
  assert.equal(await enviar([gravacao('ocorrencias', id, camposOcorrencia(denuncia))]), 403);
});

test('recusa ocorrência com dados divergentes ou campos privados', async () => {
  const denuncia = denunciaSemFoto();
  const campos = camposOcorrencia(denuncia);
  const localizacao = { geoPointValue: { latitude: 3, longitude: 4 } };
  assert.equal(await criar(denuncia, { ocorrencia: { ...campos, localizacao } }), 403);
  const foto = { bytesValue: 'AA==' };
  assert.equal(await criar(denuncia, { ocorrencia: { ...campos, foto } }), 403);
});

test('recusa registro futuro e horário de recebimento informado pelo cliente', async () => {
  const denuncia = denunciaSemFoto();
  const futura = { ...denuncia, registradaEm: { timestampValue: '2100-01-01T00:00:00Z' } };
  assert.equal(await criar(futura), 403);
  const id = denuncia.hash.stringValue;
  const ocorrencia = gravacao('ocorrencias', id, camposOcorrencia(denuncia));
  assert.equal(await enviar([gravacao('denuncias', id, denuncia), ocorrencia]), 403);
  const recebidaEm = { timestampValue: '2026-01-02T00:00:00Z' };
  assert.equal(await enviar([gravacao('denuncias', id, { ...denuncia, recebidaEm }), ocorrencia]), 403);
});

test('recusa descrição acima de 200 caracteres', async () => {
  assert.equal(await criar({ ...denunciaSemFoto(), descricao: { stringValue: 'a'.repeat(201) } }), 403);
});

function camposComFoto(bytes) {
  return {
    ...campos,
    hash: { stringValue: createHash('sha256').update(bytes).digest('hex') },
    foto: { bytesValue: bytes.toString('base64') },
  };
}

test('preserva os bytes da foto no limite de 500 KiB quando o hash corresponde', async () => {
  const denuncia = camposComFoto(Buffer.alloc(limiteFoto, 0x5a));
  assert.equal(await criar(denuncia), 200);
  const resposta = await ler(`denuncias/${denuncia.hash.stringValue}`, 'owner');
  assert.equal(resposta.status, 200);
  assert.equal((await resposta.json()).fields.foto.bytesValue, denuncia.foto.bytesValue);
});

test('recusa hash bem formado que corresponde a outra foto', async () => {
  const denuncia = camposComFoto(Buffer.from('foto original'));
  denuncia.foto.bytesValue = Buffer.from('foto alterada').toString('base64');
  assert.equal(await criar(denuncia), 403);
});

test('recusa foto acima de 500 KiB', async () => {
  assert.equal(await criar(camposComFoto(Buffer.alloc(limiteFoto + 1))), 403);
});

test('recusa foto vazia ou enviada como texto', async () => {
  assert.equal(await criar(camposComFoto(Buffer.alloc(0))), 403);
  assert.equal(await criar({ ...denunciaSemFoto(), foto: { stringValue: 'foto' } }), 403);
});
