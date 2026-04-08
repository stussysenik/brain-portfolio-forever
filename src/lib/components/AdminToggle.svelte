<script lang="ts">
  export let checked: boolean = false;
  export let label: string = "";
  export let disabled: boolean = false;
  export let onchange: (e: Event) => void = () => {};
</script>

<label class="toggle-wrapper" class:disabled>
  <div class="checkbox">
    <input type="checkbox" {checked} {disabled} on:change={onchange} />
    <span class="checkmark"></span>
  </div>
  <span class="label-text">{label}</span>
</label>

<style>
  .toggle-wrapper {
    display: flex;
    align-items: flex-start;
    gap: 12px;
    padding: 10px 12px;
    cursor: pointer;
    user-select: none;
    border-bottom: 1px solid var(--border);
    transition: background 0.2s ease;
  }

  .toggle-wrapper:hover:not(.disabled) {
    background: var(--surface);
  }

  .toggle-wrapper.disabled {
    cursor: not-allowed;
    opacity: 0.7;
  }

  .checkbox {
    position: relative;
    width: 14px;
    height: 14px;
    margin-top: 2px;
    flex-shrink: 0;
  }

  input {
    position: absolute;
    opacity: 0;
    cursor: pointer;
    height: 0;
    width: 0;
  }

  .checkmark {
    position: absolute;
    top: 0;
    left: 0;
    height: 14px;
    width: 14px;
    border: 1px solid var(--text-secondary);
    background-color: transparent;
  }

  input:checked ~ .checkmark {
    background-color: var(--text-primary);
    border-color: var(--text-primary);
  }

  .checkmark:after {
    content: "";
    position: absolute;
    display: none;
    left: 4px;
    top: 1px;
    width: 3px;
    height: 7px;
    border: solid white;
    border-width: 0 1px 1px 0;
    transform: rotate(45deg);
  }

  input:checked ~ .checkmark:after {
    display: block;
  }

  .label-text {
    font-size: 11px;
    line-height: 1.4;
    color: var(--text-primary);
    font-weight: 400;
  }
</style>
