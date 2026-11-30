import { copyFile, cp, mkdir, readFile, writeFile } from 'node:fs/promises';

const source = new URL('./', import.meta.url);
const output = new URL('../bin/website/', source);
const app = new URL('../frontend/public/', source);
const repo = 'https://github.com/ohne-b/OhneGuessr';
// The five files in this published release also work without JavaScript or API access.
const bundledVersion = '0.2.3';
const template = await readFile(new URL('layout.html', source), 'utf8');

await mkdir(new URL('download/', output), { recursive: true });
await cp(new URL('assets/', source), new URL('assets/', output), { recursive: true });
for (const [from, to] of [
  ['images/ohneguessr-logo.svg', 'logo.svg'],
  ['icons/download.svg', 'download.svg'],
  ['icons/github.svg', 'github.svg'],
  ['vendor/manrope/Manrope-Variable.woff2', 'manrope.woff2'],
  ['vendor/manrope/LICENSE.txt', 'manrope-license.txt'],
]) {
  await copyFile(new URL(from, app), new URL('assets/' + to, output));
}
await copyFile(new URL('style.css', source), new URL('style.css', output));
await copyFile(new URL('downloads.mjs', source), new URL('download/downloads.mjs', output));

for (const page of ['home', 'download']) {
  const home = page === 'home';
  const body = await readFile(new URL(page + '.html', source), 'utf8');
  const html = template.replace('{{body}}', body)
    .replaceAll('{{root}}', home ? './' : '../')
    .replaceAll('{{repo}}', repo)
    .replaceAll('{{version}}', bundledVersion)
    .replace('{{title}}', home ? 'OhneGuessr' : 'Download OhneGuessr')
    .replace('{{description}}', home
      ? 'A free desktop geography game. Play Street View maps on Windows, macOS and Linux.'
      : 'Download the Windows installer, portable EXE, macOS disk image or Linux package for OhneGuessr.')
    .replace('{{current}}', home ? '' : ' aria-current="page"');
  await writeFile(new URL(home ? 'index.html' : 'download/index.html', output), html);
}
