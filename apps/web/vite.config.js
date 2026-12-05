import fs from 'fs';
import tailwindcss from '@tailwindcss/vite';
import { defineConfig } from 'vite';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));

/**
 * @param {Record<string, string>} data
 * @returns {import('vite').Plugin}
 */
const transformHtmlPlugin = (data) => ({
  name: 'transform-html',
  transformIndexHtml: {
    order: 'pre',
    /**
     * @param {string} html
     */
    handler(html) {
      return html.replace(/<%-\s*(\w+)\s*%>/gi, (_, p1) => data[p1] || '');
    },
  },
});

/** @type {import('vite').UserConfig} */
export default defineConfig({
  appType: 'mpa',
  plugins: [
    tailwindcss(),
    transformHtmlPlugin({
      /*
       * Avatars
       */
      avatar3091cd69: fs.readFileSync('./src/svgs/avatars/3091cd69.svg', 'utf8'),
      avatar375ab366: fs.readFileSync('./src/svgs/avatars/375ab366.svg', 'utf8'),
      avatar3e060ace: fs.readFileSync('./src/svgs/avatars/3e060ace.svg', 'utf8'),
      avatar513f8f7e: fs.readFileSync('./src/svgs/avatars/513f8f7e.svg', 'utf8'),
      avatar5d88ff89: fs.readFileSync('./src/svgs/avatars/5d88ff89.svg', 'utf8'),
      avatar719c9ff9: fs.readFileSync('./src/svgs/avatars/719c9ff9.svg', 'utf8'),
      avatar8fbdd1cd: fs.readFileSync('./src/svgs/avatars/8fbdd1cd.svg', 'utf8'),
      avatar911df03a: fs.readFileSync('./src/svgs/avatars/911df03a.svg', 'utf8'),
      avatar927ee273: fs.readFileSync('./src/svgs/avatars/927ee273.svg', 'utf8'),
      avatara958f17a: fs.readFileSync('./src/svgs/avatars/a958f17a.svg', 'utf8'),
      avatare8645d44: fs.readFileSync('./src/svgs/avatars/e8645d44.svg', 'utf8'),
      /*
       * Common
       */
      chevronDownIcon: fs.readFileSync('./src/svgs/common/chevron-down.svg', 'utf8'),
      chevronUpIcon: fs.readFileSync('./src/svgs/common/chevron-up.svg', 'utf8'),
      closeIcon: fs.readFileSync('./src/svgs/common/close.svg', 'utf8'),
      globeIcon: fs.readFileSync('./src/svgs/common/globe.svg', 'utf8'),
      hamburgerIcon: fs.readFileSync('./src/svgs/common/hamburger.svg', 'utf8'),
      /*
       * Social media
       */
      githubIcon: fs.readFileSync('./src/svgs/social/github.svg', 'utf8'),
      linkedinIcon: fs.readFileSync('./src/svgs/social/linkedin.svg', 'utf8'),
      mailIcon: fs.readFileSync('./src/svgs/social/mail.svg', 'utf8'),
      /*
       * Technology
       */
      azureIcon: fs.readFileSync('./src/svgs/tech/azure.svg', 'utf8'),
      bashIcon: fs.readFileSync('./src/svgs/tech/bash.svg', 'utf8'),
      dockerIcon: fs.readFileSync('./src/svgs/tech/docker.svg', 'utf8'),
      kubernetesIcon: fs.readFileSync('./src/svgs/tech/kubernetes.svg', 'utf8'),
      luaIcon: fs.readFileSync('./src/svgs/tech/lua.svg', 'utf8'),
      nginxIcon: fs.readFileSync('./src/svgs/tech/nginx.svg', 'utf8'),
      postgresqlIcon: fs.readFileSync('./src/svgs/tech/postgresql.svg', 'utf8'),
      prometheusIcon: fs.readFileSync('./src/svgs/tech/prometheus.svg', 'utf8'),
      pythonIcon: fs.readFileSync('./src/svgs/tech/python.svg', 'utf8'),
      terraformIcon: fs.readFileSync('./src/svgs/tech/terraform.svg', 'utf8'),
      /*
       * Companies and institutions
       */
      tecIcon: fs.readFileSync('./src/svgs/brands/tec.svg', 'utf8'),
      tecnologicoDeMonterreyIcon: fs.readFileSync(
        './src/svgs/brands/tecnologico-de-monterrey.svg',
        'utf8',
      ),
      heyIcon: fs.readFileSync('./src/svgs/brands/hey.svg', 'utf8'),
      cemexIcon: fs.readFileSync('./src/svgs/brands/cemex.svg', 'utf8'),
      /*
       * Self
       */
      kevinIcon: fs.readFileSync('./src/svgs/kevin.svg', 'utf8'),
    }),
  ],
  build: {
    rollupOptions: {
      input: {
        error: resolve(__dirname, 'error.html'),
        live: resolve(__dirname, 'live/index.html'),
        main: resolve(__dirname, 'index.html'),
        mazatlan: resolve(__dirname, 'mazatlan/index.html'),
      },
    },
  },
  server: {
    proxy: {
      '/api': {
        /*
         * Proxying backend server through Vite to prevent Access-Control-Allow-Origin issues.
         * Ensure the backend server is running and accessible at the specified URL.
         */
        changeOrigin: true,
        target: process.env.PROXY_VITE_BACKEND_URL || 'http://localhost:3000', // eslint-disable-line
        ws: true,
        rewrite: (path) => path.replace(/^\/api/, ''),
      },
    },
  },
});
