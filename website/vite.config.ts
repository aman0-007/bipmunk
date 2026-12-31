import tailwindcss from '@tailwindcss/vite';
import react from '@vitejs/plugin-react';
import { defineConfig, type Plugin } from 'vite';

// server.ts knows the site's address when someone asks for a page. A site without a server, such as
// GitHub Pages, needs it while building.
const siteAddress = (): Plugin => ({
  name: 'site-address',
  transformIndexHtml: (html) =>
    process.env.SITE_URL
      ? html.replaceAll('%SITE_URL%', process.env.SITE_URL.replace(/\/+$/, ''))
      : html,
});

export default defineConfig(({ command }) => ({
  // In development the site runs behind an editor's port proxy, which serves it under this path.
  base: command === 'serve' ? '/proxy/3000/' : process.env.BASE_PATH || '/',
  plugins: [react(), tailwindcss(), siteAddress()],
  server: { allowedHosts: true, hmr: false },
}));
