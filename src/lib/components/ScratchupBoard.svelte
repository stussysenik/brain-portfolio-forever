<script lang="ts">
  import { fade, slide } from 'svelte/transition';
  import { queryBrain, isThinking, brainResponse, activeResponses, clearResponse } from '$lib/stores/brain';

  let notes = $state([
    { id: 1, x: 50, y: 50, content: "/**\n * @startup_goal Scalable Portfolio System\n * @tech_stack SvelteKit + Ruby DSL + Convex\n * @status IN_PROGRESS\n */" },
    { id: 2, x: 300, y: 150, content: "// TODO: Implement pixel-perfect renderer" }
  ]);

  let draggingNoteId = $state<number | null>(null);
  let nlp = $state("");
  let lastTouchX = 0;
  let lastTouchY = 0;

  function addNote() {
    const id = Date.now();
    notes = [...notes, { id, x: 100, y: 100, content: "/**\n * @idea New Concept\n */" }];
  }

  function handleStart(e: MouseEvent | TouchEvent, id: number) {
    draggingNoteId = id;
    if ('touches' in e) {
      lastTouchX = e.touches[0].clientX;
      lastTouchY = e.touches[0].clientY;
    }
  }

  function handleMove(e: MouseEvent | TouchEvent) {
    if (draggingNoteId !== null) {
      const index = notes.findIndex(n => n.id === draggingNoteId);
      if (index !== -1) {
        if ('movementX' in e) {
          notes[index].x += e.movementX;
          notes[index].y += e.movementY;
        } else if ('touches' in e) {
          const touch = e.touches[0];
          notes[index].x += touch.clientX - lastTouchX;
          notes[index].y += touch.clientY - lastTouchY;
          lastTouchX = touch.clientX;
          lastTouchY = touch.clientY;
        }
      }
    }
  }

  function handleEnd() {
    draggingNoteId = null;
    lastTouchX = 0;
    lastTouchY = 0;
  }

  async function handleQuery(e: KeyboardEvent) {
    if (e.key === 'Enter' && nlp.trim()) {
      await queryBrain(nlp);
      nlp = "";
    }
  }
</script>

<svelte:window 
  onmousemove={handleMove} 
  onmouseup={handleEnd}
  ontouchmove={handleMove}
  ontouchend={handleEnd}
/>

<div class="scratchup-root">
  <header class="board-header">
    <div class="title">OPCODE // SCRATCHUP // v1.0.0</div>
    <div class="actions">
      <button class="action-btn" onclick={addNote}>+ NEW_IDEA</button>
    </div>
  </header>

  <div class="canvas">
    {#each notes as note (note.id)}
      <div 
        class="note-card" 
        style="transform: translate({note.x}px, {note.y}px); z-index: {draggingNoteId === note.id ? 1000 : 1};"
      >
        <div 
          class="note-header drag-handle"
          onmousedown={(e) => handleStart(e, note.id)}
          ontouchstart={(e) => handleStart(e, note.id)}
        >
          <span>IDEA_{note.id.toString().slice(-4)}</span>
        </div>
        <textarea bind:value={note.content} spellcheck="false"></textarea>
      </div>
    {/each}

    <div class="brain-bubbles-container">
      {#if $isThinking}
        <div class="brain-bubble thinking" transition:fade>
          <div class="bubble-header">BRAIN_THINKING //</div>
          <div class="bubble-content"><span class="cursor">_</span></div>
        </div>
      {/if}

      {#each $activeResponses as res (res.id)}
        <div class="brain-bubble" transition:slide>
          <div class="bubble-header">
            <span>BRAIN_FEEDBACK // {res.timestamp}</span>
            <button class="close-btn" onclick={() => clearResponse(res.id)}>×</button>
          </div>
          <div class="bubble-content">{res.text}</div>
        </div>
      {/each}
    </div>
  </div>

  <footer class="board-footer">
    <div class="input-container">
      <span class="prefix">AI_NLP></span>
      <input 
        type="text" 
        bind:value={nlp} 
        onkeydown={handleQuery} 
        placeholder="DEVISE ARCHITECTURAL SOLUTION..." 
      />
    </div>
  </footer>
</div>

<style>
  .scratchup-root {
    width: 100%;
    height: 100%;
    display: flex;
    flex-direction: column;
    background-color: #FFFFFF;
    font-family: 'JetBrains Mono', monospace;
    overflow: hidden;
  }

  .board-header {
    padding: 12px;
    border-bottom: 1px solid #DDDDDD;
    display: flex;
    justify-content: space-between;
    align-items: center;
    background: #FFFFFF;
  }

  .title {
    font-size: 10px;
    font-weight: 700;
    letter-spacing: 0.1em;
    color: #666666;
  }

  .action-btn {
    padding: 6px 12px;
    border: 1px solid #000000;
    background: #FFFFFF;
    font-family: inherit;
    font-size: 10px;
    font-weight: 700;
    cursor: pointer;
  }

  .action-btn:hover {
    background: #F0F0F0;
  }

  .canvas {
    flex: 1;
    position: relative;
    background-image: 
      linear-gradient(#EEEEEE 1px, transparent 1px),
      linear-gradient(90deg, #EEEEEE 1px, transparent 1px);
    background-size: 20px 20px;
    overflow: hidden;
  }

  .note-card {
    position: absolute;
    width: 240px;
    background: #FFFFFF;
    border: 1px solid #000000;
    box-shadow: 4px 4px 0px rgba(0,0,0,0.05);
    display: flex;
    flex-direction: column;
    touch-action: none; /* Critical for mobile dragging */
  }

  .note-header {
    padding: 10px 10px;
    background: #000000;
    color: #FFFFFF;
    font-size: 9px;
    font-weight: 700;
    cursor: move;
    user-select: none;
    -webkit-user-select: none;
  }

  .note-header:active {
    background: #333333;
  }

  textarea {
    flex: 1;
    padding: 10px;
    border: none;
    outline: none;
    resize: none;
    font-family: inherit;
    font-size: 11px;
    line-height: 1.5;
    background: transparent;
    min-height: 100px;
  }

  .brain-bubbles-container {
    position: absolute;
    bottom: 20px;
    right: 20px;
    display: flex;
    flex-direction: column-reverse;
    gap: 15px;
    max-width: calc(100% - 40px);
    z-index: 100;
    pointer-events: none;
  }

  .brain-bubble {
    width: 320px;
    max-width: 100%;
    background: #FFFFFF;
    border: 1px solid #000000;
    box-shadow: 8px 8px 0px rgba(0,0,0,0.1);
    display: flex;
    flex-direction: column;
    pointer-events: auto;
  }

  .brain-bubble.thinking {
    border-style: dashed;
  }

  @media (max-width: 600px) {
    .note-card {
      width: 180px;
    }
    
    .brain-bubbles-container {
      bottom: 10px;
      right: 10px;
      left: 10px;
      max-width: none;
    }

    .brain-bubble {
      width: 100%;
    }

    .bubble-content {
      font-size: 11px;
      padding: 10px;
    }
  }

  .bubble-header {
    padding: 8px 12px;
    background: #F5F5F5;
    border-bottom: 1px solid #000000;
    font-size: 9px;
    font-weight: 700;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }

  .close-btn {
    background: none;
    border: none;
    color: #000000;
    cursor: pointer;
    font-size: 14px;
    line-height: 1;
    padding: 0;
  }

  .bubble-content {
    padding: 15px;
    font-size: 12px;
    line-height: 1.6;
    max-height: 300px;
    overflow-y: auto;
    white-space: pre-wrap;
  }

  .board-footer {
    padding: 15px;
    border-top: 1px solid #DDDDDD;
    background: #FFFFFF;
  }

  .input-container {
    display: flex;
    align-items: center;
    gap: 12px;
    border-bottom: 1px solid #000000;
    padding-bottom: 6px;
  }

  .prefix {
    font-weight: 700;
    font-size: 11px;
    color: #000000;
  }

  input {
    flex: 1;
    border: none;
    outline: none;
    font-family: inherit;
    font-size: 13px;
    background: transparent;
  }

  .cursor {
    display: inline-block;
    width: 8px;
    height: 14px;
    background: #000000;
    animation: blink 0.8s infinite;
    vertical-align: middle;
    margin-left: 2px;
  }

  @keyframes blink {
    0%, 100% { opacity: 1; }
    50% { opacity: 0; }
  }
</style>
