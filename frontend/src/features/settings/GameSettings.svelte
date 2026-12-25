<script lang="ts">
  import CustomNumberInput from '../../components/CustomNumberInput.svelte';
  import SettingsPage from './SettingsPage.svelte';
  import SegmentedControl from '../../components/SegmentedControl.svelte';
  import ToggleSwitch from '../../components/ToggleSwitch.svelte';
  import { ROUND_PRESETS, TIMER_PRESETS } from './settings.js';
  import { settings, updateSettings } from './store.svelte.js';
  import type { MovementMode } from '../../rendering/panorama/panorama.js';
  import type { ScoringMode } from '../game/types.js';

  let {
    roundsDraft = $bindable(),
    timerDraft = $bindable()
  }: {
    roundsDraft: string;
    timerDraft: string;
  } = $props();
  let editing = $state<'rounds' | 'timer' | null>(null);
  const roundPreset = $derived(
    editing !== 'rounds' && ROUND_PRESETS.includes(settings.rounds) ? settings.rounds : 'custom'
  );
  const timerPreset = $derived(
    editing !== 'timer' && TIMER_PRESETS.includes(settings.timer) ? settings.timer : 'custom'
  );
  const timerSeconds = (minutes: number) => String(Math.max(1, Math.round(minutes * 60)));

  function editCustom(field: 'rounds' | 'timer') {
    editing = field;
    updateSettings(field === 'rounds'
      ? { rounds: roundsDraft }
      : { timer: timerSeconds(Number(timerDraft)) });
  }

  function commitRounds(input: HTMLInputElement) {
    editing = null;
    const value = Number(input.value);
    if (Number.isInteger(value) && value > 0) {
      roundsDraft = String(value);
      updateSettings({ rounds: roundsDraft });
    } else {
      input.value = roundsDraft;
    }
  }

  function commitTimer(input: HTMLInputElement) {
    editing = null;
    const minutes = Number(input.value);
    if (Number.isFinite(minutes) && minutes > 0) {
      timerDraft = String(minutes);
      updateSettings({ timer: timerSeconds(minutes) });
    } else {
      input.value = timerDraft;
    }
  }
</script>

<SettingsPage label="Game settings">
  <div class="setting">
    <span>Rounds per game</span>
    <SegmentedControl>
      {#each ROUND_PRESETS as value}
        <button
          type="button"
          class:active={roundPreset === value}
          onclick={() => updateSettings({ rounds: value })}
        >
          {value === 'unlimited' ? 'Unlimited' : value}
        </button>
      {/each}
      {#if roundPreset === 'custom'}
        <CustomNumberInput
          value={roundsDraft}
          focus={editing === 'rounds'}
          label="Custom round count"
          min={1}
          step={1}
          oncommit={commitRounds}
        />
      {:else}
        <button type="button" onclick={() => editCustom('rounds')}>Custom</button>
      {/if}
    </SegmentedControl>
  </div>

  <div class="setting">
    <span>Timer <small class="setting-sub">per location</small></span>
    <SegmentedControl>
      <button
        type="button"
        class:active={timerPreset === 'unlimited'}
        onclick={() => updateSettings({ timer: 'unlimited' })}>Unlimited</button
      >
      <button
        type="button"
        class:active={timerPreset === '120'}
        onclick={() => updateSettings({ timer: '120' })}>2 min</button
      >
      {#if timerPreset === 'custom'}
        <CustomNumberInput
          value={timerDraft}
          focus={editing === 'timer'}
          label="Custom time limit in minutes"
          min={0.5}
          step={0.5}
          oncommit={commitTimer}
        />
      {:else}
        <button type="button" onclick={() => editCustom('timer')}>Custom</button>
      {/if}
      <button
        type="button"
        class:active={timerPreset === 'countup'}
        onclick={() => updateSettings({ timer: 'countup' })}>Count up</button
      >
    </SegmentedControl>
  </div>

  <div class="setting">
    <span>Scoring</span>
    <SegmentedControl
      value={settings.scoring}
      options={[
        ['world', 'World'],
        ['country', 'Country']
      ]}
      onchange={(value) => updateSettings({ scoring: value as ScoringMode })}
    />
  </div>

  <div class="setting">
    <span>Movement</span>
    <SegmentedControl
      value={settings.movement}
      options={[
        ['moving', 'Moving'],
        ['nm', 'NM'],
        ['nmpz', 'NMPZ']
      ]}
      onchange={(value) => updateSettings({ movement: value as MovementMode })}
    />
  </div>
  <ToggleSwitch
    checked={settings.discordSharing}
    onchange={(event) => updateSettings({ discordSharing: event.currentTarget.checked })}
  >
    <span>Share activity on Discord</span>
  </ToggleSwitch>
</SettingsPage>
