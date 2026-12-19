const files = import.meta.glob('./svgs/**/*.svg', {
  query: '?raw',
  import: 'default',
  eager: true,
});

/**
 * Returns a repository SVG as markup to inline, without its XML declaration.
 *
 * @param {string} name Path under `src/lib/svgs`, without the extension.
 * @returns {string} The SVG markup.
 */
export function svg(name) {
  const file = files[`./svgs/${name}.svg`];
  if (typeof file !== 'string') throw new Error(`Missing SVG: ${name}`);
  return file.replace(/^\s*<\?xml[^>]*\?>\s*/, '');
}
