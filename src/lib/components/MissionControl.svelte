<script lang="ts">
  import { onMount } from 'svelte';
  import { metadata, goals, queryBrain, isThinking, brainResponse, definitions, activeResponses, clearResponse } from '$lib/stores/brain';
  import { fade, slide } from 'svelte/transition';
  import AdminChipGroup from './AdminChipGroup.svelte';
  import AdminToggle from './AdminToggle.svelte';
  import ScratchupBoard from './ScratchupBoard.svelte';

  let nlp = $state("");
  let history = $state([]);
  let container: HTMLDivElement;
  let workspace: HTMLDivElement;
  
  // Drag and Drop state
  let activeNodes = $state([]);
  let viewMode = $state('builder'); // 'builder', 'preview', or 'scratchup'
  let orientation = $state('desktop'); // 'desktop' or 'mobile'
  let showSidebar = $state(false);
  let showTelemetry = $state(false);

  let selectedPaletteId = $state<string | null>(null);
  let draggingNodeIndex = $state<number | null>(null);
  let lastTouchX = 0;
  let lastTouchY = 0;

  const tokens = {
    canvas: "#FFFFFF",
    surface: "#F9F9F9",
    accent: "#000000",
    text_primary: "#111111",
    text_secondary: "#666666",
    border: "#DDDDDD",
    radius: "0px"
  };

  onMount(async () => {
    try {
      const res = await fetch('/api/history');
      if (res.ok) history = await res.json();
    } catch (e) {
      console.error("Failed to fetch history", e);
    }

    const unsubscribe = brainResponse.subscribe(() => {
      if (container) container.scrollTop = container.scrollHeight;
    });
    return unsubscribe;
  });

  const handleQuery = async (e: KeyboardEvent) => {
    if (e.key === 'Enter' && nlp.trim()) {
      const query = nlp;
      nlp = "";
      await queryBrain(query);
      try {
        const res = await fetch('/api/history');
        if (res.ok) history = await res.json();
      } catch (e) {}
    }
  };

  // Node Dragging Logic (In Workspace)
  const handleNodeStart = (e: MouseEvent | TouchEvent, index: number) => {
    draggingNodeIndex = index;
    if ('touches' in e) {
      lastTouchX = e.touches[0].clientX;
      lastTouchY = e.touches[0].clientY;
    }
  };

  const handleGlobalMove = (e: MouseEvent | TouchEvent) => {
    if (draggingNodeIndex !== null) {
      const node = activeNodes[draggingNodeIndex];
      if ('movementX' in e) {
        node.x += e.movementX;
        node.y += e.movementY;
      } else if ('touches' in e) {
        const touch = e.touches[0];
        node.x += touch.clientX - lastTouchX;
        node.y += touch.clientY - lastTouchY;
        lastTouchX = touch.clientX;
        lastTouchY = touch.clientY;
      }
    }
  };

  const handleGlobalEnd = () => {
    draggingNodeIndex = null;
  };

  // Palette Interaction Logic
  const handlePaletteItemClick = (id: string) => {
    if (window.innerWidth <= 768) {
      selectedPaletteId = selectedPaletteId === id ? null : id;
      showSidebar = false;
    }
  };

  const handleWorkspaceClick = (e: MouseEvent | TouchEvent) => {
    if (selectedPaletteId && workspace) {
      const rect = workspace.getBoundingClientRect();
      const clientX = 'touches' in e ? e.touches[0].clientX : e.clientX;
      const clientY = 'touches' in e ? e.touches[0].clientY : e.clientY;
      
      const x = clientX - rect.left;
      const y = clientY - rect.top;
      
      const section = $metadata[selectedPaletteId];
      if (section) {
        activeNodes = [...activeNodes, { ...section, x, y, id: `${selectedPaletteId}_${Date.now()}` }];
      }
      selectedPaletteId = null;
    }
  };

  // Legacy Drag and Drop (Desktop)
  const handleDragStart = (e: DragEvent, sectionId: string) => {
    e.dataTransfer?.setData('text/plain', sectionId);
  };

  const handleDrop = (e: DragEvent) => {
    e.preventDefault();
    const sectionId = e.dataTransfer?.getData('text/plain');
    if (sectionId) {
      const section = $metadata[sectionId];
      if (section) {
        activeNodes = [...activeNodes, { ...section, x: e.offsetX, y: e.offsetY, id: `${sectionId}_${Date.now()}` }];
      }
    }
  };

  const handleDragOver = (e: DragEvent) => {
    e.preventDefault();
  };

  const removeNode = (id: string) => {
    activeNodes = activeNodes.filter(n => n.id !== id);
  };
</script>

<svelte:window 
  onmousemove={handleGlobalMove}
  onmouseup={handleGlobalEnd}
  ontouchmove={handleGlobalMove}
  ontouchend={handleGlobalEnd}
/>

<main class="surgical-root" style="
  --canvas: {tokens.canvas};
  --surface: {tokens.surface};
  --accent: {tokens.accent};
  --text-primary: {tokens.text_primary};
  --text-secondary: {tokens.text_secondary};
  --border: {tokens.border};
  --radius: {tokens.radius};
">
  <!-- ── Mobile Selection Indicator ── -->
  {#if selectedPaletteId}
    <div class="selection-indicator" transition:fade>
      <span>SELECTING: {selectedPaletteId.toUpperCase()} // TAP_WORKSPACE_TO_PLACE</span>
      <button class="cancel-btn" onclick={() => selectedPaletteId = null}>CANCEL</button>
    </div>
  {/if}

  <!-- ── Left Pane: SIDEBAR ────────────────────────────────────────── -->
  <aside class="pane sidebar" class:mobile-visible={showSidebar}>
    <div class="pane-header">
      <span>SESSION_LOG // {history.length}</span>
      <button class="mobile-close" onclick={() => showSidebar = false}>×</button>
    </div>
    <div class="scroller history-list">
      {#each history as item}
        <button class="history-item" onclick={() => brainResponse.set(item.response)}>
          <div class="item-meta">
            <span class="timestamp">{item.timestamp.split(' ')[1]}</span>
            <span class="status">OK</span>
          </div>
          <div class="query-preview">{item.query}</div>
        </button>
      {/each}
    </div>

    <div class="pane-header divider">NODE_PALETTE //</div>
    <div class="scroller palette-list">
      {#each Object.keys($metadata) as id}
        <div 
          class="palette-item" 
          class:selected={selectedPaletteId === id}
          draggable="true" 
          ondragstart={(e) => handleDragStart(e, id)}
          onclick={() => handlePaletteItemClick(id)}
        >
          <div class="id">{id.toUpperCase()}</div>
          <div class="type">{$metadata[id].type}</div>
        </div>
      {/each}
    </div>
  </aside>

  <!-- ── Center Pane: BUILDER ──────────────────────────────────────── -->
  <section class="pane builder">
    <header class="builder-header">
      <button class="mobile-toggle" onclick={() => showSidebar = !showSidebar}>MENU</button>
      <div class="identity">GLYPH // OPCODE // v1.0.5</div>
      <div class="view-controls">
        <button class="mode-btn" class:active={viewMode === 'builder'} onclick={() => viewMode = 'builder'}>BUILDER</button>
        <button class="mode-btn" class:active={viewMode === 'scratchup'} onclick={() => viewMode = 'scratchup'}>SCRATCHUP</button>
        <button class="mode-btn" class:active={viewMode === 'preview'} onclick={() => viewMode = 'preview'}>PREVIEW</button>
      </div>
      <button class="mobile-toggle" onclick={() => showTelemetry = !showTelemetry}>SYS</button>
    </header>

    <div 
      class="workspace" 
      bind:this={workspace}
      onreset={() => activeNodes = []}
      ondrop={handleDrop}
      ondragover={handleDragOver}
      onclick={handleWorkspaceClick}
    >
      {#if viewMode === 'scratchup'}
        <ScratchupBoard />
      {:else if viewMode === 'preview'}
        <div class="preview-container" class:mobile={orientation === 'mobile'}>
          <iframe src="/" title="Live Preview"></iframe>
        </div>
      {:else}
        {#if activeNodes.length === 0}
          <div class="workspace-empty">
            <div class="instructions">DRAG_OR_TAP_MODULES_TO_ASSEMBLE</div>
          </div>
        {/if}

        {#each activeNodes as node, index}
          <div class="node-module" style="left: {node.x}px; top: {node.y}px; z-index: {draggingNodeIndex === index ? 1000 : 1};">
            <div 
              class="node-header"
              onmousedown={(e) => handleNodeStart(e, index)}
              ontouchstart={(e) => handleNodeStart(e, index)}
            >
              <span>{node.id.toUpperCase()}</span>
              <button class="close-btn" onclick={(e) => { e.stopPropagation(); removeNode(node.id); }}>×</button>
            </div>
            <div class="node-body">
              <div class="meta-row"><span class="label">TYPE:</span> {node.type}</div>
              <div class="meta-row"><span class="label">CLUSTER:</span> {node.cluster}</div>
              <div class="meta-row"><span class="label">ROUTE:</span> {node.route || 'N/A'}</div>
            </div>
          </div>
        {/each}
      {/if}

      <div class="brain-responses-container">
        {#if $isThinking}
          <div class="brain-card thinking" transition:fade>
            <div class="card-header">BRAIN_THINKING //</div>
            <div class="card-content"><span class="cursor">_</span></div>
          </div>
        {/if}
        {#each $activeResponses as res (res.id)}
          <div class="brain-card" transition:slide>
            <div class="card-header">
              <span>BRAIN_RESPONSE // {res.timestamp}</span>
              <button class="close-btn" onclick={() => clearResponse(res.id)}>×</button>
            </div>
            <div class="card-content">{res.text}</div>
          </div>
        {/each}
      </div>
    </div>

    <footer class="command-bar">
      <div class="input-wrapper">
        <span class="prefix">CMD></span>
        <input 
          type="text" 
          bind:value={nlp} 
          onkeydown={handleQuery}
          placeholder="DEVISE ARCHITECTURAL SOLUTION..."
          spellcheck="false"
        />
      </div>
    </footer>
  </section>

  <!-- ── Right Pane: TELEMETRY ─────────────────────────────────────── -->
  <aside class="pane telemetry" class:mobile-visible={showTelemetry}>
    <div class="pane-header">
      <span>SYSTEM_METADATA //</span>
      <button class="mobile-close" onclick={() => showTelemetry = false}>×</button>
    </div>
    <AdminChipGroup 
      label="ACTIVE_SECTIONS" 
      items={Object.keys($metadata)} 
      active={Object.keys($metadata)}
    />

    <div class="pane-header divider">ORIENTATION_LOGIC //</div>
    <div class="controls-group">
      <button class="action-btn" class:active={orientation === 'desktop'} onclick={() => orientation = 'desktop'}>DESKTOP_1440</button>
      <button class="action-btn" class:active={orientation === 'mobile'} onclick={() => orientation = 'mobile'}>MOBILE_390</button>
    </div>

    <div class="pane-header divider">FOUNDER_GOALS //</div>
    <div class="scroller goals-list">
      {#each $goals as goal}
        <AdminToggle 
          label={goal.description} 
          checked={goal.status === 'done'} 
          disabled={true}
        />
      {/each}
    </div>
  </aside>
</main>

<style>
  :global(body) {
    margin: 0;
    padding: 0;
    overflow: hidden;
  }

  .surgical-root {
    display: flex;
    width: 100vw;
    height: 100vh;
    background: var(--canvas);
    color: var(--text-primary);
    font-family: 'JetBrains Mono', monospace;
    font-size: 11px;
    letter-spacing: -0.01em;
  }

  .pane {
    display: flex;
    flex-direction: column;
    border-right: 1px solid var(--border);
    height: 100%;
    background: #FFFFFF;
  }

  .sidebar {
    width: 240px;
    flex-shrink: 0;
  }

  .builder {
    flex: 1;
    min-width: 0;
    background: var(--surface);
    border-right: 1px solid var(--border);
  }

  .telemetry {
    width: 300px;
    flex-shrink: 0;
    border-right: none;
  }

  .pane-header {
    padding: 10px 12px;
    font-size: 9px;
    font-weight: 700;
    color: var(--text-secondary);
    border-bottom: 1px solid var(--border);
    background: #FFFFFF;
    letter-spacing: 0.1em;
  }

  .pane-header.divider {
    border-top: 1px solid var(--border);
  }

  .scroller {
    flex: 1;
    overflow-y: auto;
  }

  /* ── Sidebar Items ── */
  .history-item {
    width: 100%;
    padding: 12px;
    border: none;
    border-bottom: 1px solid var(--border);
    background: transparent;
    text-align: left;
    cursor: pointer;
    font-family: inherit;
    transition: background 0.1s;
  }

  .history-item:hover {
    background: var(--surface);
  }

  .item-meta {
    display: flex;
    justify-content: space-between;
    margin-bottom: 4px;
    font-size: 8px;
  }

  .timestamp { color: var(--text-secondary); }
  .status { color: #00CC00; font-weight: 700; }

  .query-preview {
    font-size: 10px;
    color: var(--text-primary);
    line-height: 1.4;
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
  }

  .palette-item {
    padding: 10px 12px;
    border-bottom: 1px solid var(--border);
    cursor: grab;
    background: #FFFFFF;
  }

  .palette-item:hover {
    background: var(--surface);
  }

  .palette-item .id {
    font-weight: 700;
    font-size: 10px;
    margin-bottom: 2px;
  }

  .palette-item .type {
    font-size: 8px;
    color: var(--text-secondary);
  }

  /* ── Builder ── */
  .builder-header {
    padding: 12px;
    border-bottom: 1px solid var(--border);
    background: #FFFFFF;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }

  .identity { font-weight: 700; letter-spacing: 0.05em; }
  .status-indicator { font-size: 9px; color: #00CC00; font-weight: 700; }

  .view-controls {
    display: flex;
    gap: 1px;
    background: var(--border);
    padding: 1px;
  }

  .mode-btn {
    padding: 4px 8px;
    border: none;
    background: #FFFFFF;
    font-family: inherit;
    font-size: 9px;
    font-weight: 700;
    cursor: pointer;
  }

  .mode-btn.active {
    background: #000000;
    color: #FFFFFF;
  }

  .preview-container {
    width: 100%;
    height: 100%;
    display: flex;
    justify-content: center;
    align-items: center;
    background: #EEEEEE;
    padding: 40px;
    transition: all 0.3s ease;
  }

  .preview-container iframe {
    width: 100%;
    height: 100%;
    background: #FFFFFF;
    border: 1px solid var(--border);
    box-shadow: 0 10px 30px rgba(0,0,0,0.1);
  }

  .preview-container.mobile iframe {
    width: 390px;
    height: 844px;
  }

  .controls-group {
    padding: 12px;
    display: flex;
    flex-direction: column;
    gap: 4px;
  }

  .action-btn {
    width: 100%;
    padding: 8px;
    text-align: left;
    border: 1px solid var(--border);
    background: #FFFFFF;
    font-family: inherit;
    font-size: 10px;
    font-weight: 700;
    cursor: pointer;
  }

  .action-btn.active {
    background: var(--surface);
    border-color: #000000;
  }

  .workspace {
    flex: 1;
    position: relative;
    overflow: hidden;
    background-image: 
      linear-gradient(var(--border) 1px, transparent 1px),
      linear-gradient(90deg, var(--border) 1px, transparent 1px);
    background-size: 20px 20px;
  }

  .workspace-empty {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    color: var(--text-secondary);
    pointer-events: none;
  }

  .node-module {
    position: absolute;
    width: 180px;
    background: #FFFFFF;
    border: 1px solid #000000;
    box-shadow: 4px 4px 0px rgba(0,0,0,0.1);
  }

  .node-header {
    padding: 6px 8px;
    background: #000000;
    color: #FFFFFF;
    font-weight: 700;
    font-size: 9px;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }

  .close-btn {
    background: none;
    border: none;
    color: #FFFFFF;
    cursor: pointer;
    font-size: 14px;
    line-height: 1;
    padding: 0;
  }

  .node-body {
    padding: 10px;
  }

  .meta-row {
    margin-bottom: 4px;
    font-size: 9px;
  }

  .meta-row .label {
    color: var(--text-secondary);
    font-weight: 700;
    margin-right: 4px;
  }

  .brain-responses-container {
    position: absolute;
    bottom: 20px;
    right: 20px;
    width: 360px;
    display: flex;
    flex-direction: column-reverse;
    gap: 15px;
    max-height: calc(100% - 40px);
    overflow-y: auto;
    pointer-events: none;
    z-index: 1000;
  }

  .brain-card {
    background: #FFFFFF;
    border: 1px solid #000000;
    display: flex;
    flex-direction: column;
    box-shadow: 8px 8px 0px rgba(0,0,0,0.1);
    pointer-events: auto;
  }

  .brain-card.thinking {
    border-style: dashed;
    background: #F9F9F9;
  }

  .card-header {
    padding: 8px 12px;
    background: #F0F0F0;
    border-bottom: 1px solid #000000;
    font-weight: 700;
    font-size: 9px;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }

  .card-content {
    padding: 15px;
    font-size: 11px;
    line-height: 1.6;
    white-space: pre-wrap;
    max-height: 200px;
    overflow-y: auto;
  }

  .command-bar {
    padding: 15px;
    background: #FFFFFF;
    border-top: 1px solid var(--border);
  }

  .input-wrapper {
    display: flex;
    align-items: center;
    gap: 10px;
    border-bottom: 1px solid #000000;
    padding-bottom: 5px;
  }

  .prefix { font-weight: 700; color: #000000; }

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

  /* ── Responsive ── */
  @media (max-width: 1024px) {
    .telemetry { 
      display: none; 
      position: absolute;
      right: 0;
      top: 0;
      z-index: 1001;
      box-shadow: -5px 0 15px rgba(0,0,0,0.1);
    }
    .telemetry.mobile-visible { display: flex; }
  }

  @media (max-width: 768px) {
    .sidebar { 
      display: none; 
      position: absolute;
      left: 0;
      top: 0;
      z-index: 1001;
      box-shadow: 5px 0 15px rgba(0,0,0,0.1);
    }
    .sidebar.mobile-visible { display: flex; }
    
    .surgical-root { font-size: 14px; }
    input { font-size: 16px; }

    .brain-responses-container {
      left: 10px;
      right: 10px;
      width: auto;
      bottom: 10px;
    }

    .mobile-toggle {
      display: block;
      background: #000;
      color: #fff;
      border: none;
      padding: 4px 8px;
      font-size: 9px;
      font-family: inherit;
      font-weight: 700;
      cursor: pointer;
    }

    .mobile-close {
      display: block;
      background: none;
      border: none;
      font-size: 18px;
      cursor: pointer;
      padding: 0;
      line-height: 1;
    }

    .builder-header {
      padding: 8px;
    }

    .identity { font-size: 10px; }
    
    .view-controls {
      gap: 0;
    }
    
    .mode-btn {
      padding: 4px 6px;
      font-size: 8px;
    }
  }

  .selection-indicator {
    position: fixed;
    bottom: 0;
    left: 0;
    right: 0;
    background: #000;
    color: #fff;
    padding: 15px;
    font-size: 10px;
    font-weight: 700;
    z-index: 2000;
    display: flex;
    justify-content: space-between;
    align-items: center;
    letter-spacing: 0.05em;
  }

  .cancel-btn {
    background: #fff;
    color: #000;
    border: none;
    padding: 6px 10px;
    font-family: inherit;
    font-size: 9px;
    font-weight: 700;
    cursor: pointer;
  }

  .palette-item.selected {
    background: #000 !important;
    color: #fff !important;
  }

  .palette-item.selected .type {
    color: #aaa;
  }

  .node-module {
    position: absolute;
    width: 180px;
    background: #FFFFFF;
    border: 1px solid #000000;
    box-shadow: 4px 4px 0px rgba(0,0,0,0.1);
    touch-action: none;
  }

  .node-header {
    padding: 10px 8px;
    background: #000000;
    color: #FFFFFF;
    font-weight: 700;
    font-size: 9px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    cursor: move;
    user-select: none;
  }

  .pane-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
</style>
