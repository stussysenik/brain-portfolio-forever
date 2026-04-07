import Anthropic from '@anthropic-ai/sdk';
import { readFileSync, readdirSync } from 'fs';
import { join } from 'path';

// Load all .rb files at cold start
function loadSystemFiles() {
  const base = join(process.cwd(), 'system');
  const files = {};

  function walk(dir, prefix = '') {
    for (const entry of readdirSync(dir, { withFileTypes: true })) {
      const path = join(dir, entry.name);
      const rel = prefix ? `${prefix}/${entry.name}` : entry.name;
      if (entry.isDirectory()) {
        walk(path, rel);
      } else if (entry.name.endsWith('.rb')) {
        files[rel] = readFileSync(path, 'utf-8');
      }
    }
  }

  walk(base);
  return files;
}

let systemContext = null;

function getSystemContext() {
  if (systemContext) return systemContext;

  const files = loadSystemFiles();
  const parts = [`You are the brain of portfolio-forever (stussysenik.com).
You have the complete system specification loaded as a multi-file Ruby DSL.
Answer questions about the system architecture, data flow, components, stores, and design.
Be concise and precise. Reference specific files and data structures.
When asked about dependencies, trace the full chain.
When asked "what uses X", search across all files.

Here are all ${Object.keys(files).length} system specification files:\n`];

  // Load index first
  if (files['index.rb']) {
    parts.push(`\n--- system/index.rb ---\n${files['index.rb']}`);
    delete files['index.rb'];
  }

  // Then all other files
  for (const [path, content] of Object.entries(files)) {
    parts.push(`\n--- system/${path} ---\n${content}`);
  }

  systemContext = parts.join('\n');
  return systemContext;
}

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).send('Method not allowed');
  }

  const apiKey = process.env.ANTHROPIC_API_KEY;
  if (!apiKey) {
    return res.status(500).json({ error: 'ANTHROPIC_API_KEY not configured' });
  }

  try {
    const { messages } = req.body;
    if (!messages || !Array.isArray(messages)) {
      return res.status(400).json({ error: 'messages array required' });
    }

    const client = new Anthropic({ apiKey });

    const response = await client.messages.create({
      model: 'claude-sonnet-4-20250514',
      max_tokens: 4096,
      system: getSystemContext(),
      messages: messages.map(m => ({
        role: m.role,
        content: m.content
      }))
    });

    const text = response.content
      .filter(b => b.type === 'text')
      .map(b => b.text)
      .join('\n');

    return res.status(200).json({ content: text });
  } catch (err) {
    console.error('Chat error:', err);
    return res.status(500).json({ error: err.message || 'Internal error' });
  }
}
