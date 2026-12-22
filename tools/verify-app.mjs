#!/usr/bin/env node
/**
 * Behavioral integrity check for Chemva static web app, PWA assets,
 * built-in example datasets, pre-built target index, and desktop scripts.
 */
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(__dirname, '..');

function checkInlineScripts() {
  const html = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
  const scripts = [...html.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/gi)]
    .map((m) => m[1])
    .filter((s) => s.trim().length > 0);
  assert.ok(scripts.length >= 1, 'index.html should contain inline scripts');
  for (let i = 0; i < scripts.length; i += 1) {
    new Function(scripts[i]);
  }
  console.log(`PASS inline scripts (${scripts.length} blocks parsed)`);
}

function checkServiceWorkerAndManifest() {
  const sw = fs.readFileSync(path.join(root, 'sw.js'), 'utf8');
  const match = sw.match(/const CORE = \[([\s\S]*?)\];/);
  assert.ok(match, 'sw.js must define CORE asset array');
  const corePaths = [...match[1].matchAll(/'([^']+)'/g)].map((m) => m[1]);
  assert.ok(corePaths.length >= 5, 'sw.js CORE should list static assets');
  for (const rel of corePaths) {
    if (rel === './') continue;
    assert.ok(fs.existsSync(path.join(root, rel)), `Missing SW asset: ${rel}`);
  }

  const manifest = JSON.parse(fs.readFileSync(path.join(root, 'manifest.webmanifest'), 'utf8'));
  assert.ok(Array.isArray(manifest.icons) && manifest.icons.length > 0, 'manifest must define icons');
  for (const icon of manifest.icons) {
    assert.ok(fs.existsSync(path.join(root, icon.src)), `Missing manifest icon: ${icon.src}`);
  }
  console.log(`PASS PWA assets (${corePaths.length} SW entries, ${manifest.icons.length} icons)`);
}

function checkExampleDatasets() {
  const files = [
    ['data/example1_jak1_jak2_ki.tsv', 10],
    ['data/example2_biogen_adme.tsv', 4],
  ];
  for (const [rel, minRows] of files) {
    const raw = fs.readFileSync(path.join(root, rel), 'utf8').trim();
    const lines = raw.split(/\r?\n/);
    assert.ok(lines.length > minRows, `${rel} should have >${minRows} rows`);
    const headers = lines[0].split('\t').map((h) => h.trim().toLowerCase());
    assert.ok(headers.includes('smiles'), `${rel} must contain SMILES column`);
  }
  console.log(`PASS example datasets (${files.length} TSV files validated)`);
}

function checkTargetCachesAndDesktopScripts() {
  const targets = JSON.parse(fs.readFileSync(path.join(root, 'tools/targets.json'), 'utf8'));
  const targetCount = Array.isArray(targets) ? targets.length : Object.keys(targets).length;
  assert.ok(targetCount > 0, 'tools/targets.json must be non-empty');

  const indexPath = path.join(root, 't/index.json');
  if (fs.existsSync(indexPath)) {
    const idx = JSON.parse(fs.readFileSync(indexPath, 'utf8'));
    assert.ok(Array.isArray(idx) ? idx.length > 0 : Object.keys(idx).length > 0, 't/index.json must be non-empty');
  }

  for (const rel of ['desktop/main.js', 'desktop/stage-web.mjs', 'tools/build-pages.mjs']) {
    execFileSync(process.execPath, ['--check', path.join(root, rel)], { stdio: 'pipe' });
  }
  console.log('PASS target index and desktop/tool JS syntax checks');
}

checkInlineScripts();
checkServiceWorkerAndManifest();
checkExampleDatasets();
checkTargetCachesAndDesktopScripts();
