import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(__dirname, '..');
const destDir = path.join(__dirname, 'app-web');

fs.rmSync(destDir, { recursive: true, force: true });
fs.mkdirSync(destDir, { recursive: true });

const filesToCopy = [
  'index.html',
  'targets.html',
  'icon-192.png',
  'icon-512.png',
  'apple-touch-icon.png',
  'LICENSE',
  'THIRD_PARTY_NOTICES.md',
];

for (const rel of filesToCopy) {
  const src = path.join(repoRoot, rel);
  if (fs.existsSync(src)) {
    fs.copyFileSync(src, path.join(destDir, rel));
  }
}

const dirsToCopy = ['vendor', 'data', 't'];
for (const dir of dirsToCopy) {
  const src = path.join(repoRoot, dir);
  if (fs.existsSync(src)) {
    fs.cpSync(src, path.join(destDir, dir), { recursive: true });
  }
}

console.log(`Staged Chemva web assets into ${destDir}`);
