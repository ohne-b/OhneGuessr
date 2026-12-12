import { afterEach, expect, it, vi } from 'vitest';
import { Browser, System } from '@wailsio/runtime';
import { handleExternalLink, openExternal } from '@/platform/external-links.js';

vi.mock('@wailsio/runtime', () => ({
  Browser: { OpenURL: vi.fn(async () => {}) },
  System: { IsDesktop: vi.fn(() => true) }
}));

afterEach(() => {
  vi.resetAllMocks();
  vi.unstubAllGlobals();
});

function click(href: string, button = 0, download = false) {
  class Anchor extends URL {
    hasAttribute(name: string) { return name === 'download' && download; }
  }
  vi.stubGlobal('HTMLAnchorElement', Anchor);
  vi.stubGlobal('location', new URL('http://localhost/'));
  const event = new Event(button ? 'auxclick' : 'click', { cancelable: true });
  Object.defineProperty(event, 'button', { value: button });
  Object.defineProperty(event, 'composedPath', { value: () => [{}, new Anchor(href)] });
  handleExternalLink(event as MouseEvent);
  return event;
}

it.each([0, 1])('opens an external anchor once for button %i', button => {
  const url = 'https://example.org/help#start';
  const event = click(url, button);
  expect(event.defaultPrevented).toBe(true);
  handleExternalLink(event as MouseEvent);
  expect(Browser.OpenURL).toHaveBeenCalledExactlyOnceWith(url);
});

it('leaves navigation, downloads, non-web URLs and right clicks alone', () => {
  expect(click('http://localhost/?view=game').defaultPrevented).toBe(false);
  expect(click('https://example.org/file', 0, true).defaultPrevented).toBe(false);
  expect(click('file:///example').defaultPrevented).toBe(false);
  expect(click('https://example.org/', 2).defaultPrevented).toBe(false);
  expect(Browser.OpenURL).not.toHaveBeenCalled();
});

it('keeps browser previews usable without the desktop bridge', () => {
  vi.mocked(System.IsDesktop).mockReturnValue(false);
  const open = vi.fn();
  vi.stubGlobal('window', { open });
  const url = 'https://example.org/';
  expect(click(url).defaultPrevented).toBe(false);
  openExternal(url);
  expect(open).toHaveBeenCalledWith(url, '_blank', 'noopener,noreferrer');
  expect(Browser.OpenURL).not.toHaveBeenCalled();
});
