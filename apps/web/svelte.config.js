import assert from 'node:assert/strict';
import adapter from '@sveltejs/adapter-static';
import { locales, messages, pagePath } from './src/lib/i18n.js';

for (const locale of locales) {
  assert.deepEqual(
    Object.keys(messages[locale]).sort(),
    Object.keys(messages.en).sort(),
    `Translation keys differ for ${locale}`,
  );
}

/** @type {import('@sveltejs/kit').Config} */
export default {
  kit: {
    adapter: adapter({ pages: 'dist', assets: 'dist', strict: true }),
    // Cloudflare Pages serves the nearest 404.html at any URL depth.
    paths: { relative: false },
    prerender: {
      entries: locales.flatMap((locale) =>
        /** @type {const} */ (['home', 'live', 'mazatlan', 'error']).map((page) =>
          pagePath(locale, page),
        ),
      ),
    },
  },
};
