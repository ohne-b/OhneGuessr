<script>
  import { asset, resolve } from '$app/paths';
  import { page } from '$app/state';
  import { repository } from '../lib/project.js';

  let { children } = $props();
</script>

<a class="skip" href="#main">Skip to content</a>
<header>
  <div class="wrap bar">
    <a class="brand" href={resolve('/')} aria-label="OhneGuessr home">
      <img src={asset('assets/logo.svg')} width="772" height="1044" alt="">
      <span>OhneGuessr</span>
    </a>
    <nav aria-label="Main navigation">
      <a href="{repository}/tree/main/docs">Guide</a>
      <a class="github" href={repository} aria-label="Source on GitHub">
        <img src={asset('assets/github.svg')} width="20" height="20" alt="">
        <span>GitHub</span>
      </a>
      <a class="nav-download" href={resolve('/download/')} aria-current={page.route.id === '/download' ? 'page' : undefined}>Download</a>
    </nav>
  </div>
</header>
<main id="main">{@render children()}</main>
<footer>
  <div class="wrap foot">
    <span>OhneGuessr by <a href="https://github.com/ohne-b">ohne-b</a></span>
    <a href="{repository}/issues">Report a bug</a>
    <a href={asset('assets/credits.txt')}>Credits</a>
    <a href="{repository}/blob/main/LICENSE.md">License</a>
  </div>
</footer>
