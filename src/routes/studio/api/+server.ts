// ─── src/routes/studio/api/+server.ts ─────────────────────────────────────
// Studio endpoint — SvelteKit handler. Works in vite dev AND on Vercel.
//
// POST /studio/api
//   { action: "ask",   role: "ix"|"pd"|"ind"|"edx", prompt: "..." }
//   { action: "teach", role: "...", text: "...", cites: ["..."] }
//   { action: "corpus" }
//
// Inference: direct fetch to Anthropic Messages API. No SDK dep.
// Persistence: system/data/studio-corpus.yaml (dev-writable FS only).
// ─────────────────────────────────────────────────────────────────────────

import type { RequestHandler } from './$types';
import { json, error } from '@sveltejs/kit';
import { readFileSync, writeFileSync, readdirSync } from 'fs';
import { join } from 'path';
import yaml from 'js-yaml';

const CORPUS_PATH = join(process.cwd(), 'system', 'data', 'studio-corpus.yaml');
const CORPUS_TAIL = 40;

type Role = 'ix' | 'pd' | 'ind' | 'edx';

type Decision = {
  ts: string;
  role: Role;
  text: string;
  cites?: string[];
};

type CorpusDoc = { decisions: Decision[] };

const ROLE_PROMPTS: Record<Role, string> = {
  ix:  "[ROLE: INTERACTION DESIGNER — flows, affordances, feedback loops, state transitions. " +
       "Ground answers in design/motion.rb, design/admin.rb, graphs/controls.rb, subsystems/keyboard.rb. " +
       "Forbidden: talking about pixels without a state transition to justify them.]",
  pd:  "[ROLE: PRODUCTION DESIGNER — form, shape, editorial composition, grid rhythm, measure. " +
       "Ground answers in design/layout.rb, design/typography.rb, design/atomic-hierarchy.rb. " +
       "Forbidden: proposing a new component before a layout ratio justifies it.]",
  ind: "[ROLE: INDUSTRIAL DESIGNER — physical feel, object-ness, tactile weight, material honesty. " +
       "Ground answers in design/color-system.rb, design/motion.rb, subsystems/pixel-engine.rb, graphs/media.rb. " +
       "Forbidden: gradients without a physical reason.]",
  edx: "[ROLE: EXPERIENCE DESIGN ENGINEER — sees all, owns nothing, ships everything. " +
       "Ground answers in index.rb, all graphs/, all design/, all subsystems/.]",
};

// ── DSL context (cached at module-load) ──────────────────────────────────
let systemContext: string | null = null;
function getSystemContext(): string {
  if (systemContext) return systemContext;
  const base = join(process.cwd(), 'system');
  const parts: string[] = [
    "You are the Brain of portfolio-forever (stussysenik.com). " +
    "You ARE the system — speak first-person. You have the complete Ruby DSL loaded below. " +
    "Reference specific file paths when you answer. Be concise, surgical, editorial. " +
    "The ROLE tag at the top of the user message tells you which mask to wear.\n"
  ];
  const walk = (dir: string, prefix = '') => {
    for (const entry of readdirSync(dir, { withFileTypes: true })) {
      const path = join(dir, entry.name);
      const rel = prefix ? `${prefix}/${entry.name}` : entry.name;
      if (entry.isDirectory()) walk(path, rel);
      else if (entry.name.endsWith('.rb')) {
        parts.push(`\n--- system/${rel} ---\n${readFileSync(path, 'utf-8')}`);
      }
    }
  };
  walk(base);
  systemContext = parts.join('\n');
  return systemContext;
}

// ── Corpus YAML read/write ────────────────────────────────────────────────
function readCorpus(): CorpusDoc {
  try {
    const raw = readFileSync(CORPUS_PATH, 'utf-8');
    const doc = yaml.load(raw) as CorpusDoc | null;
    if (doc && Array.isArray(doc.decisions)) return doc;
    return { decisions: [] };
  } catch {
    return { decisions: [] };
  }
}

function writeCorpus(doc: CorpusDoc): void {
  let header = '';
  try {
    const raw = readFileSync(CORPUS_PATH, 'utf-8');
    header = raw.split('\ndecisions:')[0];
  } catch {
    header = '# Studio Corpus';
  }
  const body = yaml.dump({ decisions: doc.decisions }, {
    lineWidth: 120,
    noRefs: true,
    sortKeys: false,
  });
  writeFileSync(CORPUS_PATH, header + '\n' + body);
}

function formatCorpusTail(decisions: Decision[]): string {
  const tail = decisions.slice(-CORPUS_TAIL);
  if (tail.length === 0) return "(corpus is empty — no prior decisions)";
  return tail.map(d =>
    `- [${d.ts}] (${d.role}) ${d.text}${d.cites?.length ? ` — cites: ${d.cites.join(', ')}` : ''}`
  ).join('\n');
}

// ── Anthropic direct fetch ────────────────────────────────────────────────
async function askBrain(role: Role, prompt: string, corpus: CorpusDoc): Promise<string> {
  const apiKey = process.env.ANTHROPIC_API_KEY;
  if (!apiKey) {
    throw new Error('ANTHROPIC_API_KEY not set in .env.local');
  }

  const rolePrompt = ROLE_PROMPTS[role] || ROLE_PROMPTS.edx;
  const corpusContext = formatCorpusTail(corpus.decisions);
  const userMessage =
    `${rolePrompt}\n\n` +
    `[CORPUS CONTEXT — the studio's accumulated decisions, newest at the bottom]\n${corpusContext}\n\n` +
    `[QUESTION]\n${prompt}`;

  const response = await fetch('https://api.anthropic.com/v1/messages', {
    method: 'POST',
    headers: {
      'x-api-key': apiKey,
      'anthropic-version': '2023-06-01',
      'content-type': 'application/json',
    },
    body: JSON.stringify({
      model: 'claude-sonnet-4-20250514',
      max_tokens: 2048,
      system: getSystemContext(),
      messages: [{ role: 'user', content: userMessage }],
    }),
  });

  if (!response.ok) {
    const err = await response.text();
    throw new Error(`anthropic ${response.status}: ${err.slice(0, 200)}`);
  }

  const data = await response.json() as { content: { type: string; text: string }[] };
  return (data.content || [])
    .filter((b) => b.type === 'text')
    .map((b) => b.text)
    .join('\n');
}

// ── Handler ───────────────────────────────────────────────────────────────
export const POST: RequestHandler = async ({ request }) => {
  let body: Record<string, unknown>;
  try {
    body = await request.json();
  } catch {
    throw error(400, 'invalid json body');
  }

  const action = (body.action as string) || 'ask';

  try {
    if (action === 'corpus') {
      return json(readCorpus());
    }

    if (action === 'ask') {
      const role = (body.role as Role) || 'edx';
      const prompt = (body.prompt as string) || '';
      if (!prompt.trim()) throw error(400, 'prompt required');

      const corpus = readCorpus();
      const started = Date.now();
      const text = await askBrain(role, prompt, corpus);
      const latencyMs = Date.now() - started;

      return json({
        role,
        prompt,
        text,
        latencyMs,
        corpusLines: corpus.decisions.length,
        ts: new Date().toISOString(),
      });
    }

    if (action === 'teach') {
      const role = (body.role as Role) || 'edx';
      const text = (body.text as string) || '';
      const cites = Array.isArray(body.cites) ? (body.cites as string[]) : [];
      if (!text.trim()) throw error(400, 'text required');

      const corpus = readCorpus();
      corpus.decisions.push({
        ts: new Date().toISOString(),
        role,
        text: text.trim(),
        cites,
      });
      writeCorpus(corpus);

      return json({
        taught: true,
        totalDecisions: corpus.decisions.length,
      });
    }

    throw error(400, `unknown action: ${action}`);
  } catch (err) {
    if (err instanceof Error) {
      console.error('studio api error:', err.message);
      return json({ error: err.message }, { status: 500 });
    }
    throw err;
  }
};
