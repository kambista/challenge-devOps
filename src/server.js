const { MongoClient } = require('mongodb');
const { createApp } = require('./app');
const { loadConfig } = require('./config');
const { createStorage } = require('./storage');

const config = loadConfig(process.env);
const client = new MongoClient(config.mongoUri, { serverSelectionTimeoutMS: 2000 });
const app = createApp({
  db: client.db(),
  storage: createStorage(config),
  appEnv: config.appEnv,
});

const server = app.listen(config.port, () => {
  console.log(`API escuchando en el puerto ${config.port} (${config.appEnv})`);
});

function shutdown(signal) {
  console.log(`${signal} recibido, cerrando`);
  server.close(async () => {
    await client.close();
    process.exit(0);
  });
}

process.on('SIGTERM', shutdown);
process.on('SIGINT', shutdown);
