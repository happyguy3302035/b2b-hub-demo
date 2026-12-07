import { defineConfig } from 'astro/config';
import tailwind from '@astrojs/tailwind';

export default defineConfig({
  site: 'https://hub.primelayerai.uk',
  base: '/',
  integrations: [tailwind()],
  output: 'static',
});