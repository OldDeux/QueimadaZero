import assert from 'node:assert/strict';
import { createHash, randomUUID } from 'node:crypto';
import { before, test } from 'node:test';

const projeto = 'demo-queimadazero';
const auth = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';
const denuncias = `http://127.0.0.1:8080/v1/projects/${projeto}/databases/(default)/documents/denuncias`;
const limiteFoto = 500 * 1024;

const campos = {
  hash: { stringValue: 'ab'.repeat(32) },
  localizacao: { geoPointValue: { latitude: 0, longitude: 0 } },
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

function enviarDenuncia(camposDaDenuncia, sessao) {
  const headers = { 'Content-Type': 'application/json' };
  if (sessao) headers.Authorization = `Bearer ${sessao}`;
  return fetch(`${denuncias}?documentId=${randomUUID()}`, {
    method: 'POST',
    headers,
    body: JSON.stringify({ fields: camposDaDenuncia }),
  });
}

async function criar(camposDaDenuncia, sessao) {
  return (await enviarDenuncia(camposDaDenuncia, sessao)).status;
}

test('aceita denúncia válida de uma sessão anônima', async () => {
  assert.equal(await criar(campos, token), 200);
});

test('recusa denúncia sem sessão', async () => {
  assert.equal(await criar(campos), 403);
});

test('recusa hash inválido', async () => {
  assert.equal(await criar({ ...campos, hash: { stringValue: 'invalido' } }, token), 403);
});

test('recusa documento que inclui UID', async () => {
  assert.equal(await criar({ ...campos, uid: { stringValue: 'uid-ficticio' } }, token), 403);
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
  const resposta = await enviarDenuncia(denuncia, token);
  assert.equal(resposta.status, 200);
  assert.equal((await resposta.json()).fields.foto.bytesValue, denuncia.foto.bytesValue);
});

test('recusa hash bem formado que corresponde a outra foto', async () => {
  const denuncia = camposComFoto(Buffer.from('foto original'));
  denuncia.foto.bytesValue = Buffer.from('foto alterada').toString('base64');
  assert.equal(await criar(denuncia, token), 403);
});

test('recusa foto acima de 500 KiB', async () => {
  assert.equal(await criar(camposComFoto(Buffer.alloc(limiteFoto + 1)), token), 403);
});

test('recusa foto vazia ou enviada como texto', async () => {
  assert.equal(await criar(camposComFoto(Buffer.alloc(0)), token), 403);
  assert.equal(await criar({ ...campos, foto: { stringValue: 'foto' } }, token), 403);
});
