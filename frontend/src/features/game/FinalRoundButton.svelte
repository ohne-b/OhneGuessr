<script lang="ts">
  import type { Snippet } from 'svelte';

  let { index, selectedRound, onselect, class: className, title, children }: {
    index: number;
    selectedRound: number | null;
    onselect: (round: number) => void;
    class?: string;
    title?: string;
    children?: Snippet;
  } = $props();

  const selected = $derived(selectedRound === index);
</script>

<button
  type="button"
  class={['final-round', className]}
  class:selected
  aria-pressed={selected}
  title={title ?? (selected ? 'Show all rounds' : `Show round ${index + 1}`)}
  onkeydown={(event) => event.stopPropagation()}
  onclick={(event) => {
    if (event.detail) event.currentTarget.blur();
    onselect(index);
  }}
>
  <span class="fr-no">{index + 1}</span>
  {@render children?.()}
</button>
