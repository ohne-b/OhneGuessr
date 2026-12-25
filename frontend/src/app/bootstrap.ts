import { mount } from 'svelte';
// DOM-based plugins share these control styles without mounting Svelte components.
import '../components/SelectControl.svelte';
import '../components/RangeControl.svelte';
import '../components/IconButton.svelte';
import '../components/Spinner.svelte';
import { parseRoute } from './route.js';
import { handleExternalLink } from '../platform/external-links.js';

document.addEventListener('click', handleExternalLink);
document.addEventListener('auxclick', handleExternalLink);

try { localStorage.removeItem('ohneguessr.game'); } catch { /* storage unavailable */ }

const route = parseRoute(location.search);
const target = document.getElementById('app')!;

async function setupMapSources() {
  const [{ setupMapMakingApp }, { setupLearnableMetaMapSource }] = await Promise.all([
    import('../features/map-making-app/setup.js'),
    import('../features/learnable-meta/setup.js')
  ]);
  setupMapMakingApp();
  setupLearnableMetaMapSource();
}

if (route.view === 'game') {
  await Promise.all([import('./app.css'), setupMapSources()]);
  const { setupChallengeGame } = await import('../features/challenges/setup.js');
  setupChallengeGame(route.mode === 'challenge' ? route.challenge : '');
  if (route.mode === 'local-party') {
    await import('./launcher/launcher.css');
    const { setupLocalPartyHost } = await import('../features/local-party/host-game.js');
    setupLocalPartyHost(route.party);
  } else if (route.mode === 'country-streak') {
    const { installCountryStreakGame } = await import(
      '../features/country-streak/game.svelte.js'
    );
    installCountryStreakGame();
  }
  const { default: GameApp } = await import('./game/GameApp.svelte');
  mount(GameApp, { target, props: { mapID: route.map } });
} else if (route.view === 'party') {
  await Promise.all([import('./app.css'), import('./launcher/launcher.css')]);
  document.title = '';
  document.querySelector('link[rel~="icon"]')?.remove();
  const { default: PartyGuestApp } = await import('../features/local-party/PartyGuestApp.svelte');
  mount(PartyGuestApp, { target, props: { join: route.join } });
} else {
  await Promise.all([import('./app.css'), import('./launcher/launcher.css')]);
  await setupMapSources();
  const { default: LauncherApp } = await import('./launcher/LauncherApp.svelte');
  mount(LauncherApp, { target });
  const { setupChallengeLauncher } = await import('../features/challenges/setup.js');
  setupChallengeLauncher();
}
