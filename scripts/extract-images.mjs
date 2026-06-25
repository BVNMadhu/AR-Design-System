// One-time extractor: pulls brand assets out of the portal's App.jsx into real files.
// Run from the ar-design-system repo root:  node scripts/extract-images.mjs
import { readFileSync, writeFileSync, copyFileSync, mkdirSync } from 'node:fs';
import { resolve } from 'node:path';

const PORTAL = 'C:/Users/BVNMadhu/Documents/AR AI Projects/ar-sc-portal - Copy';
const OUT = resolve('plugins/ar-theme/skills/ar-theme/assets/images');
mkdirSync(OUT, { recursive: true });
const app = readFileSync(resolve(PORTAL, 'src/App.jsx'), 'utf8');

function grabTemplate(name) {
  const m = app.match(new RegExp('const ' + name + ' = `([\\s\\S]*?)`;'));
  if (!m) throw new Error('Not found: ' + name);
  return m[1];
}
function grabDataUrl(name) {
  const m = app.match(new RegExp('const ' + name + ' = "(data:image\\/jpeg;base64,[^"]+)"'));
  if (!m) throw new Error('Not found: ' + name);
  return Buffer.from(m[1].split(',')[1], 'base64');
}

// SVG logos (currentColor — theme-adaptive)
writeFileSync(resolve(OUT, 'logo-mark.svg'), grabTemplate('LOGO_MARK'));
writeFileSync(resolve(OUT, 'logo-full.svg'), grabTemplate('LOGO_FULL'));

// base64 JPEGs
writeFileSync(resolve(OUT, 'bg-copper.jpg'), grabDataUrl('IMG_COPPER'));
writeFileSync(resolve(OUT, 'motor-light.jpg'), grabDataUrl('IMG_MOTOR'));
writeFileSync(resolve(OUT, 'motor-dark.jpg'), grabDataUrl('IMG_MOTOR_D'));

// file-based images
copyFileSync(resolve(PORTAL, 'src/assets/cover.png'), resolve(OUT, 'cover.png'));
copyFileSync(resolve(PORTAL, 'public/favicon.svg'), resolve(OUT, 'favicon.svg'));
copyFileSync(resolve(PORTAL, 'public/icons.svg'), resolve(OUT, 'icons.svg'));

console.log('Extracted 8 brand assets to', OUT);
