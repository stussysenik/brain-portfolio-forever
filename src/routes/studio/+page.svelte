<script lang="ts">
  import { onMount, tick } from 'svelte';
  import type { PageData } from './$types';
  import type { Decision } from './+page.server';

  let { data }: { data: PageData } = $props();

  type Turn =
    | { kind: 'decision'; decision: Decision }
    | { kind: 'question'; role: Role; prompt: string; ts: string }
    | { kind: 'answer';   role: Role; text: string; ts: string; latencyMs: number; questionIdx: number }
    | { kind: 'system';   text: string; ts: string };

  type Role = 'ix' | 'pd' | 'ind' | 'edx';

  const ROLES: { id: Role; label: string; craft: string }[] = [
    { id: 'ix',  label: 'interaction', craft: 'flows & affordances' },
    { id: 'pd',  label: 'production',  craft: 'form & editorial' },
    { id: 'ind', label: 'industrial',  craft: 'material & weight' },
    { id: 'edx', label: 'edx',         craft: 'sees all, ships all' },
  ];

  let role      = $state<Role>('edx');
  let prompt    = $state('');
  let feed      = $state<Turn[]>(data.decisions.map((d: Decision) => ({ kind: 'decision' as const, decision: d })));
  let isAsking  = $state(false);
  let scrollEl  = $state<HTMLElement | null>(null);
  let inputEl   = $state<HTMLTextAreaElement | null>(null);
  let activeRitual = $state<string | null>(null);

  const nowIso = () => new Date().toISOString();
  const fmtTime = (iso: string) => {
    try { return new Date(iso).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }); }
    catch { return iso; }
  };

  async function scrollToBottom() {
    await tick();
    if (scrollEl) scrollEl.scrollTop = scrollEl.scrollHeight;
  }

  async function ask(q: string, r: Role = role) {
    if (!q.trim() || isAsking) return;
    const trimmed = q.trim();
    const questionTurn: Turn = { kind: 'question', role: r, prompt: trimmed, ts: nowIso() };
    feed = [...feed, questionTurn];
    const questionIdx = feed.length - 1;
    isAsking = true;
    prompt = '';
    await scrollToBottom();

    try {
      const res = await fetch('/studio/api', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ action: 'ask', role: r, prompt: trimmed }),
      });
      const json = await res.json();
      if (json.error) {
        feed = [...feed, { kind: 'system', text: `error: ${json.error}`, ts: nowIso() }];
      } else {
        feed = [...feed, {
          kind: 'answer',
          role: r,
          text: json.text,
          ts: json.ts,
          latencyMs: json.latencyMs,
          questionIdx,
        }];
      }
    } catch (err) {
      feed = [...feed, { kind: 'system', text: `network: ${(err as Error).message}`, ts: nowIso() }];
    } finally {
      isAsking = false;
      await scrollToBottom();
    }
  }

  async function teach(text: string, r: Role, cites: string[] = []) {
    const clean = text.trim();
    if (!clean) return;
    try {
      const res = await fetch('/studio/api', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ action: 'teach', role: r, text: clean, cites }),
      });
      const json = await res.json();
      if (json.taught) {
        const decision: Decision = { ts: nowIso(), role: r, text: clean, cites };
        feed = [...feed, { kind: 'decision', decision }];
        feed = [...feed, { kind: 'system', text: `taught → corpus (${json.totalDecisions} total)`, ts: nowIso() }];
        await scrollToBottom();
      }
    } catch (err) {
      feed = [...feed, { kind: 'system', text: `teach failed: ${(err as Error).message}`, ts: nowIso() }];
    }
  }

  function handleKey(e: KeyboardEvent) {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      ask(prompt);
    }
  }

  function runRitual(id: string) {
    activeRitual = id;
    const prompts: Record<string, { role: Role; text: string }> = {
      daily:    { role: 'edx', text: 'MORNING BRIEF — synthesize in six lines or fewer: what the studio touched yesterday (corpus tail), open decisions (max 3), and the single highest-leverage move before 09:30 today.' },
      review:   { role: 'edx', text: 'DESIGN REVIEW — pick the :layout facet. Walk design/layout.rb, design/typography.rb, design/atomic-hierarchy.rb. Surface three tensions. For each, ask me one question that would resolve it as a teach-back. Do not propose solutions.' },
      handoff:  { role: 'edx', text: 'HANDOFF — three columns: SAFE (can act on), OPEN (still undecided), NEEDS_ME (requires a human decision). Use the corpus tail as source.' },
      retro:    { role: 'edx', text: 'RETRO — last week. One paragraph on what the corpus learned, one sentence on which decision pattern repeated, one sentence on which ritual was skipped and why.' },
    };
    const p = prompts[id];
    if (p) ask(p.text, p.role);
    setTimeout(() => activeRitual = null, 400);
  }

  onMount(() => {
    scrollToBottom();
    inputEl?.focus();
  });

  function roleOfTurn(t: Turn): Role | null {
    if (t.kind === 'question' || t.kind === 'answer') return t.role;
    if (t.kind === 'decision') return t.decision.role;
    return null;
  }
</script>

<svelte:head>
  <title>studio · portfolio-forever</title>
  <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover" />
  <meta name="theme-color" content="#faf9f5" />
</svelte:head>

<div class="studio">

  <header class="masthead">
    <div class="masthead-row">
      <span class="wordmark">studio</span>
      <span class="path">{data.corpusPath}</span>
    </div>
    <div class="masthead-row muted">
      <span>{data.decisions.length} decisions</span>
      <span>{ROLES.find(r => r.id === role)?.craft}</span>
    </div>
  </header>

  <main class="feed" bind:this={scrollEl}>
    {#each feed as turn, i (i)}
      {@const turnRole = roleOfTurn(turn)}
      <article class="turn turn-{turn.kind}" data-role={turnRole ?? ''}>
        {#if turn.kind === 'decision'}
          <div class="turn-meta">
            <span class="role-tag">{turn.decision.role}</span>
            <span class="ts">{fmtTime(turn.decision.ts)}</span>
            <span class="kind">decision</span>
          </div>
          <p class="body body-decision">{turn.decision.text}</p>
          {#if turn.decision.cites && turn.decision.cites.length > 0}
            <div class="cites">{turn.decision.cites.join(' · ')}</div>
          {/if}

        {:else if turn.kind === 'question'}
          <div class="turn-meta">
            <span class="role-tag">{turn.role}</span>
            <span class="ts">{fmtTime(turn.ts)}</span>
            <span class="kind">asked</span>
          </div>
          <p class="body body-question">{turn.prompt}</p>

        {:else if turn.kind === 'answer'}
          <div class="turn-meta">
            <span class="role-tag">{turn.role}</span>
            <span class="ts">{fmtTime(turn.ts)}</span>
            <span class="kind">answered · {turn.latencyMs}ms</span>
          </div>
          <p class="body body-answer">{turn.text}</p>
          <div class="turn-actions">
            <button class="btn-teach" onclick={() => teach(turn.text.split('\n')[0].slice(0, 240), turn.role)}>
              teach this
            </button>
          </div>

        {:else if turn.kind === 'system'}
          <p class="body body-system">{turn.text}</p>
        {/if}
      </article>
    {/each}

    {#if isAsking}
      <article class="turn turn-thinking">
        <div class="turn-meta">
          <span class="role-tag">{role}</span>
          <span class="kind">thinking</span>
        </div>
        <p class="body body-thinking">
          <span class="dot"></span><span class="dot"></span><span class="dot"></span>
        </p>
      </article>
    {/if}
  </main>

  <section class="rituals">
    <button class="ritual-btn" class:active={activeRitual === 'daily'} onclick={() => runRitual('daily')}>daily</button>
    <button class="ritual-btn" class:active={activeRitual === 'review'} onclick={() => runRitual('review')}>review</button>
    <button class="ritual-btn" class:active={activeRitual === 'handoff'} onclick={() => runRitual('handoff')}>handoff</button>
    <button class="ritual-btn" class:active={activeRitual === 'retro'} onclick={() => runRitual('retro')}>retro</button>
  </section>

  <nav class="role-bar">
    {#each ROLES as r}
      <button
        class="role-pill"
        class:active={role === r.id}
        onclick={() => role = r.id}
      >
        {r.label}
      </button>
    {/each}
  </nav>

  <footer class="composer">
    <textarea
      bind:value={prompt}
      bind:this={inputEl}
      onkeydown={handleKey}
      placeholder="ask the brain as {ROLES.find(r => r.id === role)?.label}…"
      rows="1"
      spellcheck="false"
      autocapitalize="sentences"
    ></textarea>
    <button class="btn-send" onclick={() => ask(prompt)} disabled={!prompt.trim() || isAsking}>
      {isAsking ? '…' : '↵'}
    </button>
  </footer>

</div>

<style>
  :global(html, body) {
    margin: 0;
    padding: 0;
    background: #faf9f5;
    color: #1a1c22;
    font-family: 'iA Writer Duo', 'Source Serif Pro', 'Newsreader', ui-serif, Georgia, serif;
    -webkit-font-smoothing: antialiased;
    -moz-osx-font-smoothing: grayscale;
    text-rendering: optimizeLegibility;
  }

  .studio {
    display: grid;
    grid-template-rows: auto 1fr auto auto auto;
    min-height: 100svh;
    max-width: 760px;
    margin: 0 auto;
    padding: env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left);
  }

  /* ── Masthead ─────────────────────────────────────────────────── */
  .masthead {
    padding: 20px 22px 12px;
    border-bottom: 1px solid #e8e5dc;
  }

  .masthead-row {
    display: flex;
    justify-content: space-between;
    align-items: baseline;
    font-family: 'iA Writer Mono', 'SF Mono', ui-monospace, 'JetBrains Mono', monospace;
    font-size: 11px;
    letter-spacing: 0.02em;
    color: #1a1c22;
  }

  .masthead-row.muted {
    color: #8a8776;
    margin-top: 4px;
  }

  .wordmark {
    font-family: 'iA Writer Duo', 'Source Serif Pro', 'Newsreader', ui-serif, Georgia, serif;
    font-size: 18px;
    font-weight: 500;
    font-style: italic;
    letter-spacing: -0.01em;
    color: #1a1c22;
  }

  .path {
    color: #8a8776;
  }

  /* ── Feed ─────────────────────────────────────────────────────── */
  .feed {
    overflow-y: auto;
    padding: 24px 22px 12px;
    scroll-behavior: smooth;
    -webkit-overflow-scrolling: touch;
  }

  .turn {
    margin-bottom: 28px;
    animation: turn-in 0.28s cubic-bezier(0.2, 0.6, 0.25, 1);
  }

  @keyframes turn-in {
    from { opacity: 0; transform: translateY(6px); }
    to   { opacity: 1; transform: translateY(0); }
  }

  .turn-meta {
    display: flex;
    gap: 12px;
    font-family: 'iA Writer Mono', 'SF Mono', ui-monospace, monospace;
    font-size: 10px;
    letter-spacing: 0.04em;
    color: #8a8776;
    margin-bottom: 6px;
    text-transform: lowercase;
  }

  .role-tag {
    color: #1a1c22;
    font-weight: 700;
  }

  .body {
    font-size: 17px;
    line-height: 1.58;
    letter-spacing: -0.003em;
    color: #1a1c22;
    white-space: pre-wrap;
    margin: 0;
    max-width: 65ch;
  }

  .body-decision {
    font-style: italic;
    color: #2c2f38;
  }

  .body-decision::before {
    content: '— ';
    color: #c96f3b;
    font-style: normal;
  }

  .body-question {
    color: #8a8776;
    font-family: 'iA Writer Mono', 'SF Mono', ui-monospace, monospace;
    font-size: 14px;
    font-style: normal;
  }

  .body-answer {
    color: #1a1c22;
  }

  .body-system {
    font-family: 'iA Writer Mono', 'SF Mono', ui-monospace, monospace;
    font-size: 11px;
    color: #8a8776;
    font-style: normal;
  }

  .cites {
    margin-top: 6px;
    font-family: 'iA Writer Mono', 'SF Mono', ui-monospace, monospace;
    font-size: 10px;
    color: #8a8776;
    letter-spacing: 0.02em;
  }

  .turn-actions {
    margin-top: 8px;
  }

  .btn-teach {
    background: transparent;
    border: none;
    border-bottom: 1px solid #c96f3b;
    color: #c96f3b;
    padding: 2px 0;
    font-family: 'iA Writer Mono', 'SF Mono', ui-monospace, monospace;
    font-size: 11px;
    letter-spacing: 0.02em;
    cursor: pointer;
    text-transform: lowercase;
  }

  .btn-teach:active {
    color: #1a1c22;
    border-color: #1a1c22;
  }

  /* ── Thinking ─────────────────────────────────────────────────── */
  .turn-thinking .body-thinking {
    display: flex;
    gap: 6px;
  }

  .dot {
    width: 6px;
    height: 6px;
    border-radius: 50%;
    background: #c96f3b;
    animation: dot 1.2s infinite ease-in-out;
  }

  .dot:nth-child(2) { animation-delay: 0.15s; }
  .dot:nth-child(3) { animation-delay: 0.3s; }

  @keyframes dot {
    0%, 60%, 100% { opacity: 0.3; transform: translateY(0); }
    30% { opacity: 1; transform: translateY(-3px); }
  }

  /* ── Rituals ──────────────────────────────────────────────────── */
  .rituals {
    display: flex;
    gap: 0;
    padding: 8px 22px 0;
    overflow-x: auto;
    -webkit-overflow-scrolling: touch;
    scrollbar-width: none;
  }

  .rituals::-webkit-scrollbar { display: none; }

  .ritual-btn {
    background: transparent;
    border: none;
    border-right: 1px solid #e8e5dc;
    padding: 10px 18px;
    font-family: 'iA Writer Mono', 'SF Mono', ui-monospace, monospace;
    font-size: 11px;
    color: #8a8776;
    letter-spacing: 0.04em;
    cursor: pointer;
    text-transform: lowercase;
    flex-shrink: 0;
  }

  .ritual-btn:first-child { padding-left: 0; }
  .ritual-btn:last-child  { border-right: none; }

  .ritual-btn.active,
  .ritual-btn:active {
    color: #c96f3b;
  }

  /* ── Role bar ─────────────────────────────────────────────────── */
  .role-bar {
    display: flex;
    gap: 0;
    padding: 12px 22px 8px;
    border-top: 1px solid #e8e5dc;
    margin-top: 4px;
  }

  .role-pill {
    flex: 1;
    background: transparent;
    border: none;
    padding: 10px 0;
    font-family: 'iA Writer Mono', 'SF Mono', ui-monospace, monospace;
    font-size: 11px;
    color: #8a8776;
    letter-spacing: 0.02em;
    cursor: pointer;
    text-transform: lowercase;
    border-bottom: 2px solid transparent;
    transition: color 0.15s, border-color 0.15s;
  }

  .role-pill.active {
    color: #1a1c22;
    border-bottom-color: #c96f3b;
  }

  /* ── Composer ─────────────────────────────────────────────────── */
  .composer {
    display: flex;
    gap: 10px;
    padding: 10px 22px 18px;
    border-top: 1px solid #e8e5dc;
    background: #faf9f5;
    align-items: flex-end;
  }

  .composer textarea {
    flex: 1;
    border: none;
    outline: none;
    background: transparent;
    resize: none;
    font-family: 'iA Writer Duo', 'Source Serif Pro', 'Newsreader', ui-serif, Georgia, serif;
    font-size: 17px;
    line-height: 1.48;
    color: #1a1c22;
    padding: 8px 0;
    max-height: 40vh;
  }

  .composer textarea::placeholder {
    color: #c4bfad;
    font-style: italic;
  }

  .btn-send {
    flex-shrink: 0;
    width: 44px;
    height: 44px;
    border-radius: 50%;
    background: #1a1c22;
    color: #faf9f5;
    border: none;
    font-size: 18px;
    cursor: pointer;
    display: grid;
    place-items: center;
    transition: transform 0.1s, opacity 0.15s;
  }

  .btn-send:disabled {
    opacity: 0.25;
    cursor: not-allowed;
  }

  .btn-send:not(:disabled):active {
    transform: scale(0.95);
  }

  /* ── Mobile ───────────────────────────────────────────────────── */
  @media (max-width: 640px) {
    .masthead { padding: 16px 18px 10px; }
    .feed     { padding: 18px 18px 10px; }
    .rituals  { padding: 6px 18px 0; }
    .role-bar { padding: 10px 18px 6px; }
    .composer { padding: 8px 18px 14px; }

    .body { font-size: 16px; }
    .ritual-btn { padding: 10px 14px; font-size: 10px; }
    .role-pill  { font-size: 10px; }
    .composer textarea { font-size: 16px; }
  }
</style>
