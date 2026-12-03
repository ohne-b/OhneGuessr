<script>
  import { onMount } from 'svelte';
  import { asset } from '$app/paths';
  import { bundledVersion, downloadUrl, fetchDownloads, platforms } from '../../lib/downloads.js';
  import { repository } from '../../lib/project.js';

  let release = $state(null);
  let defaultPlatform = $state('windows');

  onMount(() => {
    // Let the browser restore the selected radio button on back navigation.
    const freshVisit = performance.getEntriesByType('navigation')[0]?.type === 'navigate';
    const agent = navigator.userAgent;
    if (freshVisit && navigator.maxTouchPoints < 2 && !/Android|iPhone|iPad|CrOS/i.test(agent)) {
      if (/Macintosh/i.test(agent)) defaultPlatform = 'macos';
      else if (/Linux/i.test(agent)) defaultPlatform = 'linux';
    }
    fetchDownloads().then(result => { release = result; });
  });
</script>

<svelte:head>
  <title>Download OhneGuessr</title>
  <meta name="description" content="Download the Windows installer, portable EXE, macOS disk image or Linux package for OhneGuessr.">
</svelte:head>

<section class="wrap download-page">
  <div class="download-card">
    <fieldset class="picker">
      <legend class="sr-only">Choose your operating system</legend>
      {#each platforms as platform (platform.id)}
        <input type="radio" id={platform.id} name="os" value={platform.id} defaultChecked={platform.id === defaultPlatform}>
        <label for={platform.id}>
          <img src={asset('assets/platforms/' + platform.icon + '.svg')} alt="">{platform.name}
        </label>
      {/each}
    </fieldset>

    <div class="download-heading">
      <h1>Download OhneGuessr</h1>
      <span id="version">Version {release?.version ?? bundledVersion}</span>
    </div>
    <div class="package-grid">
      <div>
        {#each platforms as platform (platform.id)}
          <section class="package" data-os={platform.id}>
            <h2>{platform.name}</h2>
            <p>{platform.requirements}</p>
            <div class="files">
              {#each platform.files as [suffix, label] (suffix)}
                {@const href = release ? release.files.get(suffix) : downloadUrl(bundledVersion, suffix)}
                {#if href}
                  <a class="button" class:secondary={suffix !== platform.files[0][0]} data-file={suffix} {href}>{label}</a>
                {:else}
                  <span class="unavailable">{label} (unavailable)</span>
                {/if}
              {/each}
            </div>
          </section>
        {/each}
        <a class="text-link install-guide" href="{repository}/blob/main/docs/installation.md">Installation guide</a>
      </div>
      <figure class="download-shot">
        <a href={asset('assets/game-rules.webp')} aria-label="View full-size game settings screenshot">
          <img src={asset('assets/game-rules.webp')} width="1200" height="720" alt="The desktop launcher's round, timer, scoring and movement settings">
        </a>
      </figure>
    </div>
  </div>
</section>
