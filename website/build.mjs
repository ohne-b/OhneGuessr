import { fileURLToPath } from 'node:url';
import { createBuilder } from 'vite';

process.chdir(fileURLToPath(new URL('.', import.meta.url)));
const builder = await createBuilder();
await builder.buildApp();
