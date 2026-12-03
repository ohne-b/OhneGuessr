<script>
  import { asset, resolve } from '$app/paths';
  import { repository } from '../lib/project.js';
</script>

<svelte:head>
  <title>OhneGuessr</title>
  <meta name="description" content="A free desktop geography game. Play Street View maps on Windows, macOS and Linux.">
</svelte:head>

<section class="hero">
  <div class="wrap hero-inner">
    <div class="intro">
      <h1>OhneGuessr</h1>
      <p>A free desktop geography game. Look around in Street View, mark your guess on the map and see how close you were.</p>
      <a class="button hero-download" href={resolve('/download/')}>
        <img src={asset('assets/download.svg')} alt="" width="20" height="20">Download OhneGuessr
      </a>
      <small>For Windows, macOS and Linux</small>
    </div>
  </div>
</section>
<section class="wrap library">
  <div class="section-copy">
    <h2>Play your maps</h2>
    <p>Drop a map file into your library and choose how you want to play. Follow the road, look around from a fixed spot, or try NMPZ with the view locked.</p>
    <p>You can set the round count and timer before you start.</p>
    <a class="text-link" href="{repository}/blob/main/docs/usage.md#start-a-game">Map and game guide</a>
  </div>
  <figure class="library-shot">
    <a href={asset('assets/launcher.webp')} aria-label="View full-size launcher screenshot">
      <img src={asset('assets/launcher.webp')} loading="lazy" width="1200" height="720" alt="Three imported maps in the OhneGuessr launcher, including A Community World">
    </a>
  </figure>
</section>
<section class="friends">
  <div class="wrap friends-inner">
    <h2>Play with friends</h2>
    <div>
      <p>Send a friend a challenge file to compare guesses on the same rounds. In the same room? Host a local party and everyone can guess on their phone.</p>
      <a class="text-link" href="{repository}/blob/main/docs/usage.md#game-modes">Challenges and local party</a>
    </div>
  </div>
</section>
