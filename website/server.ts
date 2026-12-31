import 'dotenv/config';
import express from 'express';
import http from 'http';
import https from 'https';
import path from 'path';
import { createServer as createViteServer } from 'vite';

const PORT = 3000;
const apiUrl = new URL(process.env.API_URL || 'http://localhost:5110');

async function startServer() {
  const app = express();

  // Forward /api to the Bipmunk API so the browser only ever talks to one origin.
  app.use('/api', (req, res) => {
    const forwardedFor = [req.headers['x-forwarded-for'], req.socket.remoteAddress]
      .filter(Boolean)
      .join(', ');

    const upstream = (apiUrl.protocol === 'https:' ? https : http).request(
      {
        hostname: apiUrl.hostname,
        port: apiUrl.port,
        method: req.method,
        path: req.originalUrl,
        headers: { ...req.headers, host: apiUrl.host, 'x-forwarded-for': forwardedFor },
      },
      (apiResponse) => {
        res.writeHead(apiResponse.statusCode ?? 502, apiResponse.headers);
        apiResponse.pipe(res);
      }
    );

    upstream.on('error', (err) => {
      if (res.destroyed) return;
      console.error(`[Bipmunk] API request failed: ${err.message}`);
      if (res.headersSent) {
        res.destroy();
        return;
      }
      res.status(502).json({
        title: 'Bad Gateway',
        status: 502,
        detail: 'The store service is unavailable right now. Please try again shortly.',
      });
    });
    res.on('close', () => upstream.destroy());
    req.pipe(upstream);
  });

  // The admin pages are not linked from the site, so search engines should not list them either.
  app.use('/admin', (_req, res, next) => {
    res.setHeader('X-Robots-Tag', 'noindex, nofollow');
    next();
  });

  if (process.env.NODE_ENV !== 'production') {
    const vite = await createViteServer({
      server: { middlewareMode: true, hmr: false },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distPath = path.join(process.cwd(), 'dist');
    app.use(express.static(distPath));
    app.get('*', (req, res) => {
      res.sendFile(path.join(distPath, 'index.html'));
    });
  }

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`[Bipmunk] Running on http://0.0.0.0:${PORT}, forwarding /api to ${apiUrl.origin}`);
  });
}

startServer().catch((err) => {
  console.error('Failed to start Bipmunk server:', err);
  process.exit(1);
});
