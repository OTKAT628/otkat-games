'use strict';
const fs = require('node:fs');
const path = require('node:path');
const read = p => fs.readFileSync(path.join(process.cwd(), p), 'utf8');
const fail = message => { console.error('FAIL:', message); process.exitCode = 1; };
const pass = message => console.log('PASS:', message);
const appPage = 'web/apps/index.html';
if (!fs.existsSync(appPage)) fail('applications catalog page is missing');
else {
  const html = read(appPage);
  for (const name of ['OTKAT Photoshop Studio','OTKAT Figma Studio','OTKAT Pro Camera','OTKAT VPN','OTKAT Engine']) {
    if (!html.includes(name)) fail('applications catalog is missing '+name);
  }
  for (const marker of ['mobile-100','individual-games','browser-source.zip','105 игровых записей','мини-игр']) {
    if (html.toLowerCase().includes(marker.toLowerCase())) fail('applications catalog still contains game content: '+marker);
  }
  if (!html.includes('Только приложения')) fail('applications page must clearly identify itself as applications-only');
  pass('applications catalog contains standalone software only');
}
const expectedFiles = [
  'web/apps/otkat-vpn.html',
  'web/apps/vpn-check.html',
  'web/apps/otkat-library/index.html',
  'web/apps/otkat-stream/index.html'
];
for (const file of expectedFiles) if (!fs.existsSync(file)) fail('missing application page: '+file);
const forbiddenDirs = [
  'action-rush','arcade-mix','cargo-zero','clockwork-courier','cozy-worlds','deep-current',
  'frostline','hex-frontier','individual-games','inkbound','kitchen-sprint','lumen-garden',
  'marble-foundry','mine-signal','mobile-100','mobile-100-02','mobile-100-03','mobile-100-04',
  'orbit-weaver','party-duo','pulse-runner','puzzle-lab','rift-cartographer','signal-siege','skyhook'
];
for (const dir of forbiddenDirs) {
  if (fs.existsSync(path.join('web/apps',dir))) fail('browser game directory is still publicly served: '+dir);
}
if (fs.existsSync('web/apps/app-games.js')) fail('browser mini-game engine is still publicly served');
if (!fs.existsSync('archive/browser-app-game-prototypes/individual-games')) fail('archived individual game source is missing');
pass('browser mini-game sources are archived outside the public web root');
const sw = read('web/sw.js');
if (!sw.includes("otkat-games-site-v6")) fail('service worker cache version was not incremented');
for (const marker of ['mobile-100','individual-games','action-rush','arcade-mix']) {
  if (sw.includes(marker)) fail('service worker still caches browser games: '+marker);
}
pass('service worker no longer caches mini-games');
