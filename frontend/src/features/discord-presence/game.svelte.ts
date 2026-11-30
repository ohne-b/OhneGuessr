import { countryStreakGame } from '../country-streak/state.svelte.js';
import { gameMode } from '../game/game-mode.svelte.js';
import { settings, state } from '../game/state.svelte.js';
import { setDiscordGame } from './client.js';

export function trackGamePresence() {
  const mapID = new URLSearchParams(location.search).get('map');
  const mode = gameMode.current?.id ?? '';
  if (!mapID || (mode !== '' && mode !== 'country-streak')) return;
  const playing = $derived(state.phase !== 'booting' && state.phase !== 'empty' && state.phase !== 'error');
  $effect(() => {
    const movement = playing && !mode ? settings.movement : '';
    const streak = playing && mode === 'country-streak' ? countryStreakGame.current : -1;
    setDiscordGame(mapID, mode, movement, streak);
  });
}
