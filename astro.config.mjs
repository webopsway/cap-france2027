// @ts-check
import { defineConfig } from 'astro/config';

// Site 100 % statique : aucun code serveur, rien à exécuter chez o2switch.
export default defineConfig({
  site: 'https://cap-france2027.fr',
  output: 'static',
  trailingSlash: 'ignore',
  build: {
    format: 'directory',
    // Jamais de CSS en ligne : permet une CSP stricte (style-src 'self').
    inlineStylesheets: 'never',
  },
});
