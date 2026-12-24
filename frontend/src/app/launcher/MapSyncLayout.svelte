<script lang="ts">
  import type { Snippet } from 'svelte';
  import LearnableMetaSettings from '../../features/learnable-meta/Settings.svelte';
  import { learnableMetaPlugin } from '../../features/learnable-meta/status.svelte.js';
  import MapMakingAppSettings from '../../features/map-making-app/Settings.svelte';
  import { mapMakingAppPlugin } from '../../features/map-making-app/status.svelte.js';

  let { children }: { children: Snippet } = $props();
  const mmaEnabled = $derived(mapMakingAppPlugin.status?.enabled);
  const learnableEnabled = $derived(learnableMetaPlugin.status?.enabled);
  const mapsOnly = $derived(!mmaEnabled && !learnableEnabled);
</script>

<div class="maps-layout" class:maps-only={mapsOnly}>
  {@render children()}
  <aside class="sync-panel" class:hidden={mapsOnly} aria-label="Map syncing">
    <div class="sync-plugin-mount" class:hidden={!mmaEnabled}><MapMakingAppSettings /></div>
    <div class="sync-plugin-mount" class:hidden={!learnableEnabled}><LearnableMetaSettings /></div>
  </aside>
</div>
