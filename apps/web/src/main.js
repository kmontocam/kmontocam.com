import spanish from './es.json';

const languageSelect = document.querySelector('[data-language]');
const translations = Array.from(document.querySelectorAll('[data-i18n]'), (element) => ({
  element,
  english: element.innerHTML,
}));
const preferenceKey = 'site-language';

function preferredLanguage() {
  try {
    const saved = localStorage.getItem(preferenceKey);
    if (saved === 'en' || saved === 'es') return saved;
  } catch {
    // The device language still works if browser storage is blocked.
  }

  const locales = navigator.languages.length ? navigator.languages : [navigator.language];
  const supported = locales
    .map((locale) => locale.toLowerCase().split('-')[0])
    .find((language) => language === 'en' || language === 'es');
  return supported ?? 'en';
}

function showLanguage(language) {
  document.documentElement.lang = language;
  languageSelect.value = language;
  languageSelect.setAttribute('aria-label', language === 'es' ? 'Idioma' : 'Language');

  for (const { element, english } of translations) {
    element.innerHTML = language === 'es' ? spanish[element.dataset.i18n] : english;
  }
}

showLanguage(preferredLanguage());

languageSelect.addEventListener('change', () => {
  const language = languageSelect.value;
  showLanguage(language);

  try {
    localStorage.setItem(preferenceKey, language);
  } catch {
    // The selection still applies to the current page.
  }
});

const menu = document.getElementById('toggle-menu');
for (const item of document.querySelectorAll('[data-close-menu]')) {
  item.addEventListener('click', () => {
    menu.checked = false;
  });
}
