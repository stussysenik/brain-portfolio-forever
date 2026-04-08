<script lang="ts">
  import MissionControl from '$lib/components/MissionControl.svelte';
</script>

<div class="mission-control-wrapper">
  <MissionControl />
</div>

<style>
  :global(body) {
    margin: 0;
    padding: 0;
    background: #000;
    color: #fff;
    font-family: 'JetBrains Mono', monospace;
  }

  .mission-control-wrapper {
    width: 100vw;
    height: 100vh;
    display: flex;
    justify-content: center;
    align-items: center;
  }
</style>
