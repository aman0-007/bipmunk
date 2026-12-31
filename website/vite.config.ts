import tailwindcss from '@tailwindcss/vite';
import react from '@vitejs/plugin-react';
import { defineConfig } from 'vite';

export default defineConfig(({ command }) => ({
  // In development the site runs behind an editor's port proxy, which serves it under this path.
  base: command === 'serve' ? '/proxy/3000/' : '/',
  plugins: [react(), tailwindcss()],
  server: { allowedHosts: true, hmr: false },
}));
