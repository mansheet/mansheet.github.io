import fs from 'node:fs';
import path from 'node:path';
import { buildAll } from '../assets/js/render.js';

const root = process.cwd();
const demo = process.argv.includes('--demo');
const outDir = demo ? path.join(root, '_demo') : root;
const srcFile = demo ? '/downloads/mansheet-demo/articles.json' : path.join(root, 'data/articles.json');

const site = JSON.parse(fs.readFileSync(path.join(root, 'site.json'), 'utf8'));
const articles = JSON.parse(fs.readFileSync(srcFile, 'utf8'));
const files = buildAll(site, articles);

if (demo) {
  for (const d of ['assets', 'img']) fs.cpSync(path.join(root, d), path.join(outDir, d), { recursive: true });
  fs.copyFileSync(path.join(root, 'favicon.svg'), path.join(outDir, 'favicon.svg'));
}

for (const f of files) {
  const dest = path.join(outDir, f.path);
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  fs.writeFileSync(dest, f.content, 'utf8');
}
console.log((demo ? 'DEMO build -> _demo/ : ' : 'LIVE build: ') + files.length + ' files, ' + articles.length + ' articles');
