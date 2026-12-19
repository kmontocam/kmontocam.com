<script>
  import Layout from '$lib/Layout.svelte';
  import { messages } from '$lib/i18n.js';

  /** @type {{ data: import('./$types').PageData }} */
  let { data } = $props();
  const text = $derived(messages[data.locale]);

  /** @type {import('svelte/attachments').Attachment<HTMLElement>} */
  function graph(container) {
    /** @type {{ kill(): void } | undefined} */
    let sigma;
    let stopped = false;
    // Sigma needs WebGL, so it loads only in the browser.
    import('$lib/mazatlan-graph.js').then(({ renderGraph }) => {
      if (!stopped) sigma = renderGraph(container);
    });
    return () => {
      stopped = true;
      sigma?.kill();
    };
  }
</script>

<Layout page="mazatlan" locale={data.locale} stickyHeader={false} noindex>
  <main class="flex flex-col px-8">
    <section class="my-4 mx-0 text-center items-center">
      <h1 class="font-mono text-[64px] font-bold leading-[1em] my-11">mazaGraph</h1>
      <div
        {@attach graph}
        class="hidden h-[64vh] mx-[8vw] border border-[#e4e4e4] dark:border-[#323232] rounded-lg shadow-md sm:block"
      ></div>
      <div class="block mx-[8vw] sm:hidden">
        <span class="text-xl max-w-[1024px] text-[#161616] dark:text-[#e9e9e9] py-5">
          {text.graphHint}
        </span>
      </div>
    </section>
  </main>
</Layout>
