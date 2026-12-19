import { locales } from '$lib/i18n.js';

/** @type {import('@sveltejs/kit').ParamMatcher} */
export function match(value) {
  return locales.some((locale) => locale !== 'en' && locale === value);
}
