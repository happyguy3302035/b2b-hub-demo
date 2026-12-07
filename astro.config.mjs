import { defineConfig } from 'astro/config';
import tailwind from '@astrojs/tailwind';

export default defineConfig({
  site: 'https://happyguy3302035.github.io',
  base: '/b2b-exec-hub-demo',
  integrations: [tailwind()],
  output: 'static',
});
