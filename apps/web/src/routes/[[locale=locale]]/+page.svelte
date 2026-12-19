<script>
  import Layout from '$lib/Layout.svelte';
  import { messages } from '$lib/i18n.js';
  import { svg } from '$lib/svgs.js';

  /** @type {{ data: import('./$types').PageData }} */
  let { data } = $props();
  const text = $derived(messages[data.locale]);

  const card =
    'max-[896px]:w-[64vw] flex flex-col items-center w-[40vw] max-w-lg rounded-[16px] shadow-md px-8 border border-[#e4e4e4] dark:border-[#323232] dark:bg-[#242424]';
  const cardText = 'text-[#161616] dark:text-[#e9e9e9] text-center text-xl my-5';
  const toolkit =
    'inline-flex justify-center items-center mt-auto flex-wrap gap-4 py-4 px-0 my-4 mx-0';
  const body = 'text-[#161616] dark:text-[#e9e9e9] max-w-[1024px] text-xl py-5';
  const avatars = [
    '3e060ace',
    '513f8f7e',
    '3091cd69',
    'a958f17a',
    '375ab366',
    '719c9ff9',
    '5d88ff89',
    '8fbdd1cd',
    '911df03a',
    '927ee273',
    'e8645d44',
  ];
</script>

<!-- eslint-disable svelte/no-at-html-tags -- Trusted repository SVGs and copy. -->

<Layout page="home" locale={data.locale}>
  <main class="flex flex-col justify-center items-center px-8">
    <section class="my-4 mx-0 text-center">
      <h1 class="text-[64px] font-bold leading-[1em] my-11">{text.homeHeading}</h1>
      <p class="text-2xl max-w-[832px] text-center text-[#161616] dark:text-[#e9e9e9] py-6">
        {@html text.homeIntro}
      </p>
      <p class="text-2xl max-w-[832px] text-center text-[#161616] dark:text-[#e9e9e9] py-6">
        {text.homeOutro}
      </p>
    </section>

    <section class="text-center scroll-mt-16 my-4 mx-0" id="studies">
      <h2 class="text-5xl leading-[1em] font-bold py-10">{text.studiesHeading}</h2>
      <p class="text-xl text-[#161616] dark:text-[#e9e9e9]">{@html text.studiesBsIntro}</p>
      <div class="flex flex-row justify-center items-center flex-wrap gap-8 py-4 my-4 mx-0">
        {@html svg('brands/tec')}
        {@html svg('brands/tecnologico-de-monterrey')}
      </div>
      <p class="text-xl max-w-[1024px] text-[#161616] dark:text-[#e9e9e9] py-5">
        {@html text.studiesBsDescription}
      </p>
      <p class="text-xl max-w-[1024px] text-[#161616] dark:text-[#e9e9e9] py-5">
        {text.studiesOutro}
      </p>
    </section>

    <section class="scroll-mt-16 my-4 mx-0" id="experience">
      <h2 class="text-5xl leading-[1em] font-bold py-10 text-center">
        {text.experienceHeading}
      </h2>
      <div class="inline-flex justify-center items-stretch flex-wrap max-w-7xl gap-8 py-4 px-0">
        <div class={card}>
          <div class="py-4">{@html svg('brands/hey')}</div>
          <p class={cardText}>{text.experienceHeyDescription}</p>
          <div class={toolkit}>
            {@html svg('tech/azure')}
            {@html svg('tech/kubernetes')}
            {@html svg('tech/terraform')}
            {@html svg('tech/prometheus')}
          </div>
        </div>
        <div class={card}>
          <div class="py-4">{@html svg('brands/cemex')}</div>
          <p class={cardText}>{text.experienceCemexIntro}</p>
          <p class={cardText}>{text.experienceCemexDescription}</p>
          <div class={toolkit}>
            {@html svg('tech/python')}
            {@html svg('tech/postgresql')}
            {@html svg('tech/nginx')}
            {@html svg('tech/docker')}
          </div>
        </div>
        <div class={card}>
          <h3 class="text-[32px] text-center font-bold leading-[1em] py-8">
            <a
              class="text-inherit font-mono underline"
              href="https://github.com/kmontocam/nvim-conda"
            >
              nvim-conda
            </a>
          </h3>
          <p class={cardText}>{text.experienceNvimCondaDescription}</p>
          <div class={toolkit}>
            {@html svg('tech/lua')}
            {@html svg('tech/bash')}
          </div>
        </div>
      </div>
    </section>

    <section
      class="flex flex-col justify-center items-center text-center scroll-mt-16 my-4 mx-0"
      id="friends"
    >
      <h2 class="text-5xl leading-[1em] font-bold py-10">{text.friendsHeading}</h2>
      <p class={body}>{text.friendsIntro}</p>
      <div
        class="inline-flex flex-row justify-center items-center flex-wrap py-4 px-0 gap-4 max-w-[1024px] my-4 mx-0"
      >
        {#each avatars as avatar (avatar)}
          {@html svg(`avatars/${avatar}`)}
        {/each}
      </div>
      <p class={body}>{text.friendsOutro}</p>
    </section>

    <section class="my-4 mx-0">
      <h2 class="text-5xl leading-[1em] font-bold py-10 text-center">{text.endHeading}</h2>
      <p class={[body, 'text-center']}>{@html text.endDescription}</p>
    </section>
  </main>
</Layout>
