<script lang="ts">
  import Spinner from '../../components/Spinner.svelte';
  import { onMount, tick } from 'svelte';
  import { requestJSON as request } from '../../platform/http.js';
  import { formatDistance } from '../game/scoring.js';
  import { GuessMap, createRevealMaps } from '../../rendering/map/map.js';
  import { applyAccentColor, normalizeLauncherTheme } from '../../styles/theme.js';
  import type { Point } from '../../shared/geo.js';
  import type { PartyGuestState } from './types.js';
  import './local-party.css';

  let { join }: { join: string } = $props();
  let party = $state<PartyGuestState | null>(null);
  let username = $state('');
  let color = $state('');
  let error = $state('');
  let connectionLost = $state(false);
  let joining = $state(false);
  let pendingGuess = $state.raw<AbortController | null>(null);
  let hasGuess = $state(false);
  let now = $state(Date.now());
  let guessMap = $state.raw<GuessMap>();
  let resultMap: ReturnType<typeof createRevealMaps>['resultMap'];
  let events: EventSource | null = null;

  const availableColors = $derived(party?.colors?.filter((item) => item.available) || []);
  const theme = $derived(normalizeLauncherTheme(party?.theme));
  const remaining = $derived(party?.deadline
    ? Math.max(0, Math.ceil((party.deadline - now) / 1000))
    : 0);
  const timerText = $derived(`${Math.floor(remaining / 60)}:${String(remaining % 60).padStart(2, '0')}`);

  function openEvents() {
    if (events || !party?.joined) return;
    events = new EventSource('/api/events');
    events.addEventListener('state', (event) => {
      connectionLost = false;
      void applyState(JSON.parse((event as MessageEvent).data) as PartyGuestState);
    });
    events.onopen = () => { connectionLost = false; };
    events.onerror = () => { connectionLost = true; };
  }

  async function applyState(next: PartyGuestState) {
    const previous = party;
    const phaseOrRoundChanged = previous?.phase !== next.phase || previous.round !== next.round;
    // The event stream can confirm the guess or start a new round before the POST finishes.
    if (party?.phase === 'guessing' && (phaseOrRoundChanged || next.locked)) {
      pendingGuess?.abort();
      pendingGuess = null;
      error = '';
    }
    applyAccentColor(next.accentColor);
    party = next;
    if (next.color) color = next.color;
    else if (!next.colors?.some((item) => item.value === color && item.available)) {
      color = next.colors?.find((item) => item.available)?.value || '';
    }
    if (next.phase === 'closed') {
      events?.close();
      events = null;
      connectionLost = false;
    } else if (next.joined) {
      openEvents();
    }
    await tick();
    if (next.phase === 'guessing') {
      guessMap ||= new GuessMap('partyGuessMap', placeGuess, next.mapStyle, { navigation: true });
      if (phaseOrRoundChanged) {
        hasGuess = false;
        guessMap!.reset();
      }
      if (next.mapStyle) guessMap!.setStyle(next.mapStyle);
      if (next.color) guessMap!.setAccent(next.color);
      if (next.guess) {
        guessMap!.setGuess(next.guess);
        hasGuess = true;
      }
      guessMap!.resize();
    }
    if (next.phase === 'result' && next.result && (phaseOrRoundChanged || !previous?.result)) {
      if (!resultMap) {
        ({ resultMap } = createRevealMaps('partyRevealMap', 'partyFinalMap', next.mapStyle));
      }
      if (next.mapStyle) resultMap.setStyle(next.mapStyle);
      if (next.color) resultMap.setAccent(next.color);
      resultMap.show({
        guess: next.result.guess || null,
        actual: next.result.actual
      });
    }
  }

  async function joinParty() {
    if (joining) return;
    joining = true;
    error = '';
    try {
      await applyState(await request<PartyGuestState>('/api/join', {
        method: 'POST',
        body: JSON.stringify({ join, name: username, color })
      }));
    } catch (reason) {
      error = reason instanceof Error ? reason.message : 'Could not join the party.';
      try {
        await applyState(await request<PartyGuestState>(`/api/state?join=${encodeURIComponent(join)}`));
      } catch { /* retain the useful join error */ }
    } finally {
      joining = false;
    }
  }

  function placeGuess(_point: Point) {
    hasGuess = true;
    error = '';
  }

  async function lockGuess() {
    const guess = guessMap?.guess;
    if (!guess || party?.phase !== 'guessing' || party.locked || pendingGuess) return;
    const round = party.round;
    // Clicks on a repeated world can fall outside the host's [-180, 180] range.
    const lng = guess.lng - 360 * Math.round(guess.lng / 360);
    const controller = new AbortController();
    pendingGuess = controller;
    error = '';
    try {
      const next = await request<PartyGuestState>('/api/guess', {
        method: 'POST',
        signal: controller.signal,
        body: JSON.stringify({ round, lat: guess.lat, lng })
      });
      if (pendingGuess === controller) await applyState(next);
    } catch (reason) {
      if (pendingGuess === controller) {
        error = reason instanceof Error ? reason.message : 'Could not lock that guess.';
      }
    } finally {
      if (pendingGuess === controller) pendingGuess = null;
    }
  }

  onMount(() => {
    const clock = setInterval(() => { now = Date.now(); }, 250);
    void request<PartyGuestState>(`/api/state?join=${encodeURIComponent(join)}`)
      .then(applyState)
      .catch((reason) => { error = reason instanceof Error ? reason.message : 'This party link is unavailable.'; });
    return () => {
      clearInterval(clock);
      pendingGuess?.abort();
      pendingGuess = null;
      events?.close();
    };
  });
</script>

<main class="party-guest launcher-shell" data-theme={theme}>
  {#if !party}
    <section class="party-guest-card party-guest-center">
      <Spinner />
      <p>{error || 'Opening party…'}</p>
    </section>
  {:else if !party.joined}
    <form class="party-guest-card party-join-form" onsubmit={(event) => { event.preventDefault(); void joinParty(); }}>
      <h1>Join the game</h1>
      {#if party.message}
        <p class="party-error" role="alert">{party.message}</p>
      {:else}
        <label>
          <span>Username</span>
          <input bind:value={username} maxlength="20" autocomplete="nickname" required />
        </label>
        <fieldset>
          <legend>Pin color</legend>
          <div class="party-color-picker">
            {#each party.colors || [] as option}
              <button type="button" class:selected={color === option.value}
                      style={`--player-color:${option.value}`}
                      disabled={!option.available}
                      aria-label={option.available ? `Choose ${option.value}` : `${option.value} is taken`}
                      aria-pressed={color === option.value}
                      onclick={() => { color = option.value; }}></button>
            {/each}
          </div>
        </fieldset>
        <button class="party-primary" disabled={joining || !username.trim() || !color || !availableColors.length}>
          {joining ? 'Joining…' : 'Join'}
        </button>
      {/if}
      {#if error}<p class="party-error" role="alert">{error}</p>{/if}
    </form>
  {:else if party.phase === 'lobby'}
    <section class="party-guest-card party-guest-center">
      <Spinner aria-hidden="true" />
      <h1>You're in</h1>
      <p>Waiting for the host to start.</p>
      <small>{party.playerCount} / {party.capacity} joined</small>
    </section>
  {:else if party.phase === 'guessing'}
    <section class="party-phone-game">
      <div class="party-phone-round party-map-surface">
        <strong>Round {party.round + 1}{#if party.rounds} <span>/ {party.rounds}</span>{/if}</strong>
        {#if party.rounds}
          <div class="party-phone-progress" aria-hidden="true"
               class:segmented={party.rounds <= 10} style:--rounds={party.rounds}>
            <div style:width={`${100 * (party.round + 1) / party.rounds}%`}></div>
          </div>
        {/if}
      </div>
      {#if party.deadline}
        <b class="party-phone-timer party-map-surface" class:low={remaining <= 10}>{timerText}</b>
      {/if}
      {#if party.locked}
        <div class="party-map-lock party-map-surface" role="status">
          <strong>Guess locked</strong>
          <span>Waiting for everyone else.</span>
        </div>
      {:else}
        <button class="party-world-view party-map-surface" aria-label="World view" title="World view"
                disabled={!!pendingGuess} onclick={() => guessMap?.resetView()}>
          <span class="svg-icon party-world-icon" aria-hidden="true"></span>
        </button>
        <button class="party-lock-guess" disabled={!!pendingGuess || !hasGuess} onclick={lockGuess}>
          <span class="svg-icon party-lock-icon" aria-hidden="true"></span>
          {pendingGuess ? 'Locking…' : 'Lock in guess'}
        </button>
      {/if}
    </section>
  {:else if party.phase === 'scoring'}
    <section class="party-guest-card party-guest-center">
      <Spinner />
      <h1>Revealing…</h1>
    </section>
  {:else if party.phase === 'result' && party.result}
    <section class="party-phone-result">
      <div class="party-phone-result-card">
        <strong>{party.result.points}</strong>
        <span>points</span>
        <small>{party.result.distanceKm == null ? 'No guess' : `${formatDistance(party.result.distanceKm)} away`}</small>
        <p>Waiting for the host…</p>
      </div>
    </section>
  {:else if party.phase === 'final'}
    <section class="party-guest-card party-phone-final party-guest-center">
      <strong>#{party.place}</strong>
      <h1>{party.total} points</h1>
      <p>Look at the shared screen for the leaderboard.</p>
    </section>
  {:else}
    <section class="party-guest-card party-guest-center">
      <h1>Party ended</h1>
      <p>{party.message || 'The host closed this game.'}</p>
    </section>
  {/if}

  <div id="partyGuessMap" class="party-phone-map party-persistent-map"
       inert={!!pendingGuess || party?.locked}
       class:hidden={party?.phase !== 'guessing'}></div>
  <div id="partyRevealMap" class="party-phone-map party-persistent-map"
       class:hidden={party?.phase !== 'result'}></div>
  <div id="partyFinalMap" hidden></div>
  {#if connectionLost}<p class="party-connection" role="status">Reconnecting…</p>{/if}
  {#if party?.joined && error}<p class="party-floating-error" role="alert">{error}</p>{/if}
</main>
