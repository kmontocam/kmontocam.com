<script>
  import Layout from '$lib/Layout.svelte';
  import { messages } from '$lib/i18n.js';

  /** @type {{ data: import('./$types').PageData }} */
  let { data } = $props();
  const text = $derived(messages[data.locale]);
</script>

<Layout page="error" locale={data.locale} noindex>
  <main class="flex flex-col justify-center items-center px-8">
    <section class="my-4 mx-0 text-center">
      <h1 class="font-mono text-[64px] font-bold leading-[1em] my-11">{text.errorHeading}</h1>
      <p class="text-2xl max-w-[832px] text-center text-[#161616] dark:text-[#e9e9e9] py-6">
        {text.errorDescription}
      </p>
    </section>
  </main>
</Layout>
