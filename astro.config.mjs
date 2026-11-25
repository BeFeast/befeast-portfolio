// @ts-check
import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

export default defineConfig({
  site: 'https://portfolio.befeast.com',
  output: 'static',
  trailingSlash: 'never',
  // The OK Labs Mesh pages (/mesh/) back a Google OAuth consent screen and are not part of the
  // studio showcase, so they stay out of the sitemap.
  integrations: [sitemap({ filter: (page) => !new URL(page).pathname.startsWith('/mesh') })],
  build: { inlineStylesheets: 'always' },
});
