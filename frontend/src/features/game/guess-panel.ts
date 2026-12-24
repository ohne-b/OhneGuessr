// The in-game guess map panel owns its expanded, pinned, and fullscreen states.
import { $ } from '../../shared/dom.js';
import { normalizeGuessMapSize } from './view-options.js';
import { ui } from './ui.svelte.js';

interface ResizableMap {
  resize: () => void;
}

export function createGuessPanel(gmap: ResizableMap) {
  const isFullscreen = () => ui.guessMapFullscreen;
  const isPinned = () => ui.guessMapPinned;
  let resizePending = false;

  function scheduleResize() {
    if (resizePending) return;
    resizePending = true;
    requestAnimationFrame(() => {
      resizePending = false;
      gmap.resize();
    });
  }

  function setFullscreen(on: boolean) {
    if (isFullscreen() === on) return;
    ui.guessMapFullscreen = on;
    scheduleResize();
  }

  function setPinned(on: boolean) {
    if (isPinned() === on) return;
    ui.guessMapPinned = on;
    scheduleResize();
  }

  function setSize(value: unknown) {
    const size = normalizeGuessMapSize(value);
    if (ui.guessMapSize !== size) {
      ui.guessMapSize = size;
      scheduleResize();
    }
    return size;
  }

  function setup() {
    $('guessPanel').addEventListener('mouseenter', scheduleResize);
    $('guessPanel').addEventListener('mouseleave', scheduleResize);
    $('map').addEventListener('dblclick', (event) => {
      event.preventDefault();
      event.stopImmediatePropagation();
      setFullscreen(!isFullscreen());
    }, true);
  }

  return { setFullscreen, setPinned, setSize, isFullscreen, isPinned, setup };
}
