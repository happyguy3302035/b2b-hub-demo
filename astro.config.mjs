import { defineConfig } from 'astro/config';
import tailwind from '@astrojs/tailwind';

export default defineConfig({
  site: 'https://b2b-hub-demo.pages.dev',
  base: '/',
  integrations: [tailwind()],
  output: 'static',
});