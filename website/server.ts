import 'dotenv/config';
import express from 'express';
import { readFileSync } from 'fs';
import http from 'http';
import https from 'https';
import path from 'path';
import { createServer as createViteServer } from 'vite';

const PORT = 3000;
const apiUrl = new URL(process.env.API_URL || 'http://localhost:5110');

/** The address visitors use, such as https://bipmunk.example. Without the setting, as they asked for it. */
const siteUrl = (req: express.Request) =>
  process.env.SITE_URL?.replace(/\/+$/, '') ||
  `${req.get('x-forwarded-proto')?.split(',')[0] || req.protocol}://${req.get('host') ?? ''}`.replace(
    /[^\w.:/[\]-]/g,
    ''
  );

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

  app.get('/robots.txt', (req, res) => {
    res.type('text/plain').send(`User-agent: *\nAllow: /\nDisallow: /api/\n\nSitemap: ${siteUrl(req)}/sitemap.xml\n`);
  });
  app.get('/sitemap.xml', (req, res) => {
    res
      .type('application/xml')
      .send(
        `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><url><loc>${siteUrl(req)}/</loc></url></urlset>\n`
      );
  });

  // Only the front page belongs in search results. The rest is for people who already have a link.
  app.use(['/admin', '/forgot-password', '/reset-password'], (_req, res, next) => {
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
    const page = readFileSync(path.join(distPath, 'index.html'), 'utf8');
    app.use(express.static(distPath, { index: false }));
    app.get('*', (req, res) => {
      res.setHeader('Cache-Control', 'no-cache');
      res.type('html').send(page.replaceAll('%SITE_URL%', siteUrl(req)));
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
