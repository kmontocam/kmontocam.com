import { locales } from '$lib/i18n.js';

/** @type {import('@sveltejs/kit').Handle} */
export function handle({ event, resolve }) {
  const locale = locales.find((locale) => locale === event.params.locale) ?? 'en';
  return resolve(event, {
    transformPageChunk: ({ html }) => html.replace('%kmontocam.lang%', locale),
  });
}
