<script lang="ts">
  import { metadata } from '$lib/stores/brain';
  
  export let label: string = "";
  export let items: string[] = [];
  export let active: string[] = [];
</script>

<div class="chip-group">
  {#if label}
    <div class="label">{label} //</div>
  {/if}
  <div class="grid">
    {#each items as id}
      <div class="chip" class:active={active.includes(id)}>
        {id}
      </div>
    {/each}
  </div>
</div>

<style>
  .chip-group {
    padding: 12px;
    border-bottom: 1px solid var(--border);
  }

  .label {
    font-size: 9px;
    font-weight: 700;
    color: var(--text-secondary);
    margin-bottom: 8px;
    letter-spacing: 0.1em;
  }

  .grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 4px;
  }

  .chip {
    padding: 6px 8px;
    background: #FFFFFF;
    border: 1px solid var(--border);
    font-size: 10px;
    text-align: center;
    color: var(--text-primary);
    cursor: default;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .chip.active {
    background: var(--surface);
    border-color: var(--text-primary);
  }
</style>
