<script>
  import Layout from '$lib/Layout.svelte';
  import { messages } from '$lib/i18n.js';

  /** @type {{ data: import('./$types').PageData }} */
  let { data } = $props();
  const text = $derived(messages[data.locale]);
</script>

<Layout page="live" locale={data.locale}>
  <main class="mx-auto max-w-3xl px-8 py-16">
    <h1 class="font-mono text-4xl font-bold">{text.activityHeading}</h1>
    <p class="mt-4">{text.activityStatus}</p>
  </main>
</Layout>
