const test = require('node:test');
const assert = require('node:assert/strict');
const { notify } = require('../scripts/notify-slack');

const base = {
  SERVICE: 'reports-api',
  TARGET: 'qa',
  RESULT: 'success',
  GITHUB_RUN_NUMBER: '42',
  GITHUB_SERVER_URL: 'https://github.com',
  GITHUB_REPOSITORY: 'example/lab',
  GITHUB_RUN_ID: '123',
  SLACK_WEBHOOK_URL: ['https://hooks.slack.com', 'services', 'team', 'app', 'dummy'].join('/'),
};

// El transporte simulado impide cualquier envío real desde npm test.
for (const [name, changes, expected] of [
  ['push QA', {}, ['correcto', 'QA', 'v42']],
  ['rollback fallido', { TARGET: 'production', VERSION: 'v1', RESULT: 'failure' },
    ['fallido', 'Producción simulada', 'v1']],
  ['entrada inválida', { VERSION: '<!channel>', RESULT: 'failure' }, ['fallido', 'versión inválida']],
]) {
  test(`Slack · ${name}`, async () => {
    let calls = 0;
    const result = await notify({ ...base, ...changes }, async (url, options) => {
      calls++;
      assert.equal(url, base.SLACK_WEBHOOK_URL);
      assert.equal(options.method, 'POST');
      assert.equal(options.redirect, 'error');
      const { text } = JSON.parse(options.body);
      for (const part of [...expected, 'reports-api', 'https://github.com/example/lab/actions/runs/123']) {
        assert.ok(text.includes(part));
      }
      assert.doesNotMatch(text, /dummy|<!channel>/);
      return new Response('ok');
    });
    assert.equal(calls, 1);
    assert.match(result, /confirmó/);
  });
}

test('Slack · sin secreto se omite el envío', async () => {
  assert.match(await notify({}, () => assert.fail()), /Omitido/);
});

test('Slack · rechaza otro destino antes de hacer la petición', async () => {
  await assert.rejects(notify({ ...base, SLACK_WEBHOOK_URL: 'https://example.com' },
    () => assert.fail()), /inválido/);
});

test('Slack · detecta fallos HTTP, respuestas inesperadas y errores de red', async () => {
  for (const status of [403, 429, 500, 200]) {
    await assert.rejects(notify(base, async () => new Response('error', { status })), /no confirmó/);
  }
  await assert.rejects(notify(base, async () => { throw new Error('timeout'); }), /timeout/);
});
