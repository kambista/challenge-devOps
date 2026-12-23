const test = require('node:test');
const assert = require('node:assert');
const request = require('supertest');
const { createApp } = require('../src/app');

function fakeDb({ available }) {
  return {
    async command() {
      if (!available) {
        throw new Error('sin conexión');
      }
    },
    collection() {
      return { async insertOne() {} };
    },
  };
}

const storage = {
  async save(name) {
    return `memory/${name}`;
  },
};

test('GET /health responde 200', async () => {
  const app = createApp({ db: fakeDb({ available: false }), storage, appEnv: 'test' });
  const response = await request(app).get('/health');
  assert.strictEqual(response.status, 200);
});

test('GET /ready responde 503 sin MongoDB', async () => {
  const app = createApp({ db: fakeDb({ available: false }), storage, appEnv: 'test' });
  const response = await request(app).get('/ready');
  assert.strictEqual(response.status, 503);
});

test('POST /reports genera un reporte', async () => {
  const app = createApp({ db: fakeDb({ available: true }), storage, appEnv: 'test' });
  const response = await request(app).post('/reports');
  assert.strictEqual(response.status, 201);
  assert.strictEqual(response.body.location, `memory/${response.body.id}.json`);
});
