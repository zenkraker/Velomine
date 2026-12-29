import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

// Built into site/docs/ (the Pages workflow runs `npm run build`); the rest of site/ stays hand-written HTML.
export default defineConfig({
  site: 'https://velomine.eu',
  base: '/docs',
  outDir: '../site/docs',
  // No home page of its own: /docs/ opens the quick start, in each language. The others are pages that moved.
  redirects: {
    '/': '/docs/quick-start/',
    '/it': '/docs/it/quick-start/',
    '/features': '/features/',
    '/it/features': '/features/',
    '/email': '/docs/configuration/#email',
    '/it/email': '/docs/it/configuration/#email',
  },
  integrations: [
    starlight({
      title: 'Velomine docs',
      description: 'How to run Velomine for yourself or your club.',
      defaultLocale: 'root',
      locales: {
        root: { label: 'English', lang: 'en' },
        it: { label: 'Italiano', lang: 'it' },
      },
      social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/zenkraker/Velomine' }],
      // The visit counter every page of the site has (compose.shared.yml).
      head: [
        {
          tag: 'script',
          attrs: {
            'data-goatcounter': 'https://stats.velomine.eu/count',
            src: 'https://stats.velomine.eu/count.js',
            async: true,
          },
        },
      ],
      customCss: ['./src/styles/velomine.css'],
      components: { SiteTitle: './src/components/SiteTitle.astro' },
      sidebar: [
        {
          label: 'Overview',
          translations: { it: 'Panoramica' },
          items: ['quick-start'],
        },
        {
          label: 'Run it',
          translations: { it: 'Installazione' },
          items: ['self-hosting', 'configuration', 'backups-and-upgrades'],
        },
        {
          label: 'Use it',
          translations: { it: 'Uso' },
          items: [
            'activities-and-recording',
            'progress',
            'getting-rides-in',
            'routes',
            'training-and-bikes',
            'goals-and-wellbeing',
            'clubs-and-coaches',
            'privacy-and-sharing',
            'accounts-and-admin',
          ],
        },
      ],
    }),
  ],
});
