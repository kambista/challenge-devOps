const os = require('node:os');
const path = require('node:path');

function loadConfig(env) {
  if (!env.MONGODB_URI) {
    throw new Error('Falta la variable de entorno MONGODB_URI');
  }

  return {
    port: Number(env.PORT || 3000),
    mongoUri: env.MONGODB_URI,
    appEnv: env.APP_ENV || 'local',
    reportsDir: path.join(os.tmpdir(), 'reports'),
    reportsBucket: env.REPORTS_BUCKET || null,
  };
}

module.exports = { loadConfig };
