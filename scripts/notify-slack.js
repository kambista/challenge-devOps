const { appendFileSync } = require('node:fs');

const labels = {
  success: '✅ Despliegue correcto',
  failure: '❌ Despliegue fallido',
  cancelled: '⏹ Despliegue cancelado',
  skipped: '⏭ Despliegue omitido',
};

function message(env) {
  const service = /^[a-z][a-z0-9-]{0,39}$/.test(env.SERVICE) ? env.SERVICE : 'Servicio inválido';
  const target = { qa: 'QA', production: 'Producción simulada' }[env.TARGET] || 'Ambiente inválido';
  const tag = env.VERSION || `v${env.GITHUB_RUN_NUMBER}`;
  const version = /^v[1-9][0-9]*$/.test(tag) ? tag : 'versión inválida';
  const run = `${env.GITHUB_SERVER_URL}/${env.GITHUB_REPOSITORY}/actions/runs/${env.GITHUB_RUN_ID}`;
  return {
    text: [
      `*${labels[env.RESULT] || 'Estado desconocido'}* · ${service}`,
      `${target} · Versión solicitada ${version}`,
      `<${run}|Ver ejecución #${env.GITHUB_RUN_NUMBER}>`,
    ].join('\n'),
    unfurl_links: false,
    unfurl_media: false,
  };
}

async function notify(env, send = fetch) {
  const url = env.SLACK_WEBHOOK_URL;
  if (!url) return 'Omitido porque falta SLACK_WEBHOOK_URL.';
  if (!/^https:\/\/hooks\.slack\.com\/services\/[\w-]+\/[\w-]+\/[\w-]+$/.test(url)) {
    throw new Error('Webhook inválido');
  }
  const response = await send(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(message(env)),
    redirect: 'error',
    signal: AbortSignal.timeout(8000),
  });
  if (!response.ok || (await response.text()).trim() !== 'ok') {
    throw new Error('Slack no confirmó la entrega');
  }
  return 'Slack confirmó la recepción.';
}

if (require.main === module) {
  notify(process.env).then(status => {
    console.log(status);
    if (process.env.GITHUB_STEP_SUMMARY) {
      appendFileSync(process.env.GITHUB_STEP_SUMMARY, `### Slack\n${status}\n`);
    }
  }).catch(() => {
    // Una excepción de red puede incluir la URL secreta o la respuesta del proveedor.
    console.warn('::warning::No se pudo confirmar el aviso de Slack. Revisa el webhook y el canal.');
    process.exitCode = 1;
  });
}

module.exports = { notify };
