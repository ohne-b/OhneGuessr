<script lang="ts">
  import FinalRoundButton from '../game/FinalRoundButton.svelte';
  import { CONFIG } from '../game/config.js';
  import { formatDistance } from '../game/scoring.js';
  import { challengeGame } from './state.svelte.js';

  let {
    selectedRound,
    onselect
  }: {
    selectedRound: number | null;
    onselect: (round: number) => void;
  } = $props();

  const playerTotal = $derived(challengeGame.results.reduce(
    (total, result) => total + result.player.points, 0
  ));
  const opponentTotal = $derived(challengeGame.results.reduce(
    (total, result) => total + result.opponent.points, 0
  ));
  const outcome = $derived(
    playerTotal === opponentTotal ? 'Tie' : playerTotal > opponentTotal ? 'You win' : 'Challenger wins'
  );
</script>

<h1>{outcome}</h1>
<p id="finalScore" class="final-score">
  {playerTotal} / {challengeGame.results.length * CONFIG.SCORE_MAX}
  <small aria-label={`Challenger score ${opponentTotal}`}>{opponentTotal}</small>
</p>
<div id="finalRounds" class="final-rounds">
  {#each challengeGame.results as result, index}
    <FinalRoundButton {index} {selectedRound} {onselect}>
      <span class="fr-dist">{result.player.distKm == null ? '—' : formatDistance(result.player.distKm)}</span>
      <span class="fr-pts">{result.player.points}</span>
      <span class="fr-challenger" aria-label={`Challenger score ${result.opponent.points}`}>
        {result.opponent.points}
      </span>
    </FinalRoundButton>
  {/each}
</div>
