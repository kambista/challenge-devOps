const crypto = require('node:crypto');
const express = require('express');

function createApp({ db, storage, appEnv }) {
  const app = express();

  app.use(express.json());

  app.get('/health', (req, res) => {
    res.json({ status: 'ok' });
  });

  app.get('/ready', async (req, res) => {
    try {
      await db.command({ ping: 1 });
      res.json({ status: 'ready' });
    } catch (error) {
      console.error('MongoDB no disponible:', error.message);
      res.status(503).json({ status: 'unavailable' });
    }
  });

  app.post('/reports', async (req, res) => {
    const report = {
      id: crypto.randomUUID(),
      title: req.body?.title || 'Reporte sin título',
      description: req.body?.description || '',
      environment: appEnv,
      createdAt: new Date().toISOString(),
    };

    const location = await storage.save(`${report.id}.json`, JSON.stringify(report));
    await db.collection('reports').insertOne({ ...report, location });

    console.log('Reporte generado:', report.id);
    res.status(201).json({ ...report, location });
  });

  app.use((error, req, res, _next) => {
    console.error('Error no controlado:', error.message);
    res.status(500).json({ error: 'Error interno' });
  });

  return app;
}

module.exports = { createApp };
