import { locales } from '$lib/i18n.js';

/** @type {import('./$types').LayoutLoad} */
export function load({ params }) {
  return { locale: locales.find((locale) => locale === params.locale) ?? 'en' };
}
