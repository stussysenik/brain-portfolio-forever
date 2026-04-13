// @ts-nocheck
// ─── src/routes/studio/+page.server.ts ────────────────────────────────────
// Loads the YAML corpus server-side on page hit so the first render is warm.
// Zero client-side YAML parsing.
// ─────────────────────────────────────────────────────────────────────────

import type { PageServerLoad } from './$types';
import { readFileSync } from 'fs';
import { join } from 'path';
import yaml from 'js-yaml';

export const load = async () => {
  const corpusPath = join(process.cwd(), 'system', 'data', 'studio-corpus.yaml');
  try {
    const raw = readFileSync(corpusPath, 'utf-8');
    const doc = yaml.load(raw) as { decisions?: Decision[] };
    return {
      decisions: doc?.decisions ?? [],
      corpusPath: 'system/data/studio-corpus.yaml',
    };
  } catch (err) {
    return {
      decisions: [] as Decision[],
      corpusPath: 'system/data/studio-corpus.yaml',
      error: (err as Error).message,
    };
  }
};

export type Decision = {
  ts: string;
  role: 'ix' | 'pd' | 'ind' | 'edx';
  text: string;
  cites?: string[];
};
;null as any as PageServerLoad;