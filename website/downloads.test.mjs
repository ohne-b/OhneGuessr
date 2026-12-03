import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import { fetchDownloads, selectFiles } from './src/lib/downloads.js';

const repo = 'https://github.com/ohne-b/OhneGuessr';
const packages = ['windows-x64-setup.exe', 'windows-x64.exe', 'macos.dmg', 'linux-x64.AppImage', 'linux-x64.deb'];
const assets = packages.map(suffix => {
  const name = 'OhneGuessr-1.2.3-' + suffix;
  return { name, state: 'uploaded', browser_download_url: repo + '/releases/download/v1.2.3/' + name };
});
const release = { tag_name: 'v1.2.3', draft: false, prerelease: false, assets };

test('the static homepage links to the download page from a project subdirectory', async () => {
  const html = await readFile(new URL('../bin/website/index.html', import.meta.url), 'utf8');
  assert.doesNotMatch(html, /<script\b/i);
  const entry = new URL('https://example.test/OhneGuessr/');
  const link = html.match(/class="button hero-download" href="([^"]+)"/)[1];
  assert.equal(new URL(link, entry).href, entry.href + 'download/');
});

test('the built page has a direct file for every package before JavaScript runs', async () => {
  const html = await readFile(new URL('../bin/website/download/index.html', import.meta.url), 'utf8');
  const version = html.match(/id="version">Version (\d+\.\d+\.\d+)</)[1];
  const links = Array.from(html.matchAll(/data-file="([^"]+)" href="([^"]+)"/g));
  assert.deepEqual(links.map(([, suffix]) => suffix).sort(), [...packages].sort());
  for (const [, suffix, href] of links) {
    assert.equal(href, repo + '/releases/download/v' + version + '/OhneGuessr-' + version + '-' + suffix);
  }
  for (const [, href] of html.matchAll(/href="([^"]*\/releases[^"]*)"/g)) {
    assert.ok(href.startsWith(repo + '/releases/download/'));
  }
});

test('a newer stable release supplies its own uploaded assets', () => {
  const selected = selectFiles(release, packages);
  assert.equal(selected.version, '1.2.3');
  assert.deepEqual([...selected.files.values()], assets.map(asset => asset.browser_download_url));
  assert.equal(selectFiles({ ...release, draft: true }, packages), null);
  assert.equal(selectFiles({ ...release, prerelease: true }, packages), null);
});

test('missing, external and unfinished assets do not produce links', () => {
  const partial = { ...release, assets: [
    assets[0], { ...assets[1], browser_download_url: 'https://example.com/portable.exe' },
    { ...assets[2], state: 'new' }, { ...assets[3], browser_download_url: assets[0].browser_download_url },
  ] };
  assert.deepEqual([...selectFiles(partial, packages).files.keys()], ['windows-x64-setup.exe']);
});

test('network errors and rate limits fall back to the bundled release', async () => {
  for (const fail of [async () => { throw new Error('offline'); }, async () => new Response(null, { status: 403 })]) {
    assert.equal(await fetchDownloads(fail), null);
  }
});
