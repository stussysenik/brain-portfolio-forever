<script lang="ts">
  export let label: string = "";
  export let value: number = 0;
  export let min: number = 0;
  export let max: number = 100;
  export let step: number = 1;
  export let onchange: (e: Event) => void = () => {};
</script>

<div class="slider-wrapper">
  <div class="header">
    <span class="label">{label} //</span>
    <span class="value">{value}</span>
  </div>
  <input 
    type="range" 
    {min} 
    {max} 
    {step} 
    bind:value 
    on:input={onchange}
  />
</div>

<style>
  .slider-wrapper {
    padding: 12px;
    border-bottom: 1px solid var(--border);
  }

  .header {
    display: flex;
    justify-content: space-between;
    margin-bottom: 8px;
    font-size: 9px;
    font-weight: 700;
  }

  .label {
    color: var(--text-secondary);
    letter-spacing: 0.1em;
  }

  .value {
    color: var(--text-primary);
  }

  input[type=range] {
    -webkit-appearance: none;
    width: 100%;
    background: transparent;
  }

  input[type=range]:focus {
    outline: none;
  }

  /* Track */
  input[type=range]::-webkit-slider-runnable-track {
    width: 100%;
    height: 1px;
    cursor: pointer;
    background: var(--text-primary);
  }

  /* Thumb */
  input[type=range]::-webkit-slider-thumb {
    height: 18px;
    width: 18px;
    background: #000000;
    cursor: pointer;
    -webkit-appearance: none;
    margin-top: -8.5px;
    border-radius: 0;
  }

  @media (max-width: 768px) {
    input[type=range]::-webkit-slider-thumb {
      height: 24px;
      width: 24px;
      margin-top: -11.5px;
    }
    .slider-wrapper {
      padding: 16px 12px;
    }
  }

  input[type=range]:focus::-webkit-slider-runnable-track {
    background: var(--text-primary);
  }
</style>
