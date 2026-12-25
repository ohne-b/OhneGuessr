<script lang="ts">
  import FinalRoundButton from '../game/FinalRoundButton.svelte';
  import { partyHost } from './host.svelte.js';

  let {
    selectedRound,
    onselect
  }: {
    selectedRound: number | null;
    onselect: (round: number) => void;
  } = $props();

  const rankedPlayers = $derived([...(partyHost.state?.players || [])].sort(
    (left, right) => (left.place || Infinity) - (right.place || Infinity)
  ));
</script>

<h1>Party results</h1>
<ol class="party-leaderboard">
  {#each rankedPlayers as player}
    <li>
      <span class="party-place">{player.place}</span>
      <i style={`--player-color:${player.color}`} aria-hidden="true"></i>
      <b>{player.name}</b>
      <strong>{player.total}</strong>
    </li>
  {/each}
</ol>
<div id="finalRounds" class="final-rounds party-final-rounds" aria-label="Result map round">
  {#each partyHost.rounds as _result, index}
    <FinalRoundButton {index} {selectedRound} {onselect} title={`Show round ${index + 1}`} />
  {/each}
</div>
