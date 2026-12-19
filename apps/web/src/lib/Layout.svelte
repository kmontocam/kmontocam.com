<script>
  import { locales, messages, pagePath } from './i18n.js';
  import { svg } from './svgs.js';

  /**
   * @type {{
   *   children: import('svelte').Snippet;
   *   page: import('./i18n.js').Page;
   *   locale: import('./i18n.js').Locale;
   *   stickyHeader?: boolean;
   *   noindex?: boolean;
   * }}
   */
  let { children, page, locale, stickyHeader = true, noindex = false } = $props();
  const text = $derived(messages[locale]);
  const other = $derived(locales.find((code) => code !== locale) ?? 'en');
  const sections = $derived(
    page === 'home'
      ? [
          { id: 'studies', label: text.sectionStudies },
          { id: 'experience', label: text.sectionExperience },
          { id: 'friends', label: text.sectionFriends },
        ]
      : [],
  );
  const pages = $derived([
    {
      name: 'root',
      href: pagePath(locale, 'home'),
      label: page === 'home' ? text.thisPage : text.pageRoot,
      mono: true,
    },
    {
      name: 'live',
      href: pagePath(locale, 'live'),
      label: page === 'live' ? text.thisPage : text.pageLive,
      mono: false,
    },
    { name: 'mle', href: 'https://mle.kmontocam.com/', label: text.pageMle, mono: false },
  ]);

  const item =
    'rounded-lg transition-colors duration-100 ease-in hover:bg-[#f4f4f4] dark:hover:bg-[#363636]';
</script>

<!-- eslint-disable svelte/no-at-html-tags -- Trusted repository SVGs and copy. -->

<svelte:head>
  <title>kmontocam</title>
  <meta name="description" content={text.description} />
  {#if noindex}
    <meta name="robots" content="noindex" />
  {:else}
    <link rel="canonical" href={`https://kmontocam.com${pagePath(locale, page)}`} />
    {#each locales as code (code)}
      <link rel="alternate" hreflang={code} href={`https://kmontocam.com${pagePath(code, page)}`} />
    {/each}
    <link
      rel="alternate"
      hreflang="x-default"
      href={`https://kmontocam.com${pagePath('en', page)}`}
    />
  {/if}
</svelte:head>

<header
  class={[
    'border-b top-0 bg-white dark:bg-[#202020] border-[#e4e4e4] dark:border-[#323232] z-10',
    stickyHeader && 'sticky',
  ]}
>
  <nav class="flex items-center p-4">
    <a
      class="leading-0 text-inherit no-underline"
      href={pagePath(locale, 'home')}
      aria-label="kmontocam"
      data-close-menu
    >
      <span class="inline-flex items-center gap-2">{@html svg('kevin')}</span>
    </a>
    <div class="inline-flex ml-auto">
      <div class="pr-3 hidden sm:flex">
        <ul class="flex bg-white m-0 p-0 list-none dark:bg-[#202020]">
          <li class={['group inline-flex items-center px-3 py-0 gap-2 cursor-pointer', item]}>
            kmontocam {@html svg('common/chevron-down')}
            {@html svg('common/chevron-up')}
            <ul
              class="invisible bg-white absolute -translate-x-31 top-7 mt-4 p-2 shadow-sm opacity-0 transition-opacity duration-200 ease-in-out group-hover:visible group-hover:opacity-[1] dark:bg-[#202020] rounded-lg"
            >
              {#each pages as link (link.name)}
                <li class={['px-2 py-1 cursor-pointer', item]}>
                  <a href={link.href}>
                    <span class={['font-bold block', link.mono && 'font-mono']}>{link.name}</span>
                    <span class="block">{link.label}</span>
                  </a>
                </li>
              {/each}
            </ul>
          </li>
          {#each sections as section (section.id)}
            <li class={['inline-block px-3 py-0', item]}>
              <a href={`#${section.id}`}>{section.label}</a>
            </li>
          {/each}
        </ul>
      </div>
    </div>
    <a
      class={['ml-auto mr-3 inline-flex items-center gap-2 px-2 py-1 text-sm', item]}
      href={pagePath(other, page)}
      lang={other}
      hreflang={other}
      aria-label={`${messages[other].language}: ${messages[other].name}`}
    >
      {@html svg('common/globe')}
      {messages[other].name}
    </a>
    <div class="flex sm:hidden">
      <label>
        <input type="checkbox" class="peer hidden" id="toggle-menu" />
        {@html svg('common/hamburger')}
        {@html svg('common/close')}
        <div
          class="peer-checked:visible absolute top-16 left-0 w-full text-left invisible dark:bg-[#202020] bg-white"
        >
          <span class="font-bold px-4">{text.pagesHeading}</span>
          <ul class="px-2 py-0 my-4">
            {#each pages as link (link.name)}
              <li class={['px-2', item]}>
                <a href={link.href} data-close-menu>
                  <span class={['font-bold block', link.mono && 'font-mono']}>{link.name}</span>
                  <span class="block">{link.label}</span>
                </a>
              </li>
            {/each}
          </ul>
          {#if sections.length}
            <span class="font-bold px-4 py-0">{text.sectionsHeading}</span>
            <ul class="px-2 py-0 my-4">
              {#each sections as section (section.id)}
                <li class={['px-2', item]}>
                  <a class="block" href={`#${section.id}`} data-close-menu>
                    {section.label}
                  </a>
                </li>
              {/each}
            </ul>
          {/if}
        </div>
      </label>
    </div>
  </nav>
</header>

{@render children()}

<footer
  class="bg-white border-t border-t-[#e4e4e4] dark:bg-[#202020] dark:border-t-[#323232] flex items-center p-4 flex-wrap max-[466px]:flex-col max-[466px]:text-center sticky top-[100vh]"
>
  <div class="py-4">
    <p>© 2025 Kevin Montoya.</p>
  </div>
  <div class="inline-flex ml-auto flex-wrap max-[466px]:ml-0 max-[466px]:items-center">
    <ul>
      {#each [{ href: 'mailto:me@kmontocam.com', icon: 'social/mail', label: 'Email' }, { href: 'https://www.linkedin.com/in/kmontocam/', icon: 'social/linkedin', label: 'LinkedIn' }, { href: 'https://github.com/kmontocam', icon: 'social/github', label: 'GitHub' }] as social (social.icon)}
        <li class={['group inline-block', item]}>
          <a
            class="block p-2 text-inherit no-underline"
            href={social.href}
            aria-label={social.label}
          >
            {@html svg(social.icon)}
          </a>
        </li>
      {/each}
    </ul>
  </div>
</footer>
