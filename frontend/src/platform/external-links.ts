import { Browser, System } from '@wailsio/runtime';

export function openExternal(url: string) {
  if (!System.IsDesktop()) {
    window.open(url, '_blank', 'noopener,noreferrer');
    return;
  }
  void Browser.OpenURL(url).catch(() => console.warn('Could not open the default browser.'));
}

export function handleExternalLink(event: MouseEvent) {
  if (event.defaultPrevented || event.button > 1 || !System.IsDesktop()) return;
  // Panorama controls can put links inside a shadow root.
  const link = event.composedPath().find(node => node instanceof HTMLAnchorElement);
  if (!link || link.hasAttribute('download') || link.origin === location.origin) return;
  if (link.protocol !== 'https:' && link.protocol !== 'http:') return;

  event.preventDefault();
  openExternal(link.href);
}
