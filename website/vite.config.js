import { copyFileSync } from 'node:fs';
import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';
import { defineConfig } from 'vite';

// The desktop app owns the logo and font. Serve them at the website's public URLs.
for (const [source, name] of [
  ['images/ohneguessr-logo.svg', 'logo.svg'],
  ['vendor/manrope/Manrope-Variable.woff2', 'manrope.woff2'],
  ['vendor/manrope/LICENSE.txt', 'manrope-license.txt'],
]) {
  copyFileSync('../frontend/public/' + source, 'static/assets/' + name);
}

export default defineConfig({
  plugins: [sveltekit({ adapter: adapter({ pages: '../bin/website' }) })],
});
