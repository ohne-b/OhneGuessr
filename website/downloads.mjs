const latestRelease = 'https://api.github.com/repos/ohne-b/OhneGuessr/releases/latest';
const downloadRoot = 'https://github.com/ohne-b/OhneGuessr/releases/download/';

export function selectFiles(release, suffixes) {
  if (release?.draft !== false || release.prerelease !== false ||
      !/^v\d+\.\d+\.\d+$/.test(release.tag_name) || !Array.isArray(release.assets)) return null;

  const version = release.tag_name.slice(1);
  const files = new Map();
  for (const suffix of suffixes) {
    const name = 'OhneGuessr-' + version + '-' + suffix;
    const url = downloadRoot + release.tag_name + '/' + name;
    if (release.assets.some(asset => asset?.name === name &&
        asset.state === 'uploaded' && asset.browser_download_url === url)) {
      files.set(suffix, url);
    }
  }
  return files.size ? { version, files } : null;
}

export async function refreshDownloads(page, fetcher = fetch) {
  const links = Array.from(page.querySelectorAll('a[data-file]'));
  try {
    const response = await fetcher(latestRelease, {
      credentials: 'omit',
      signal: AbortSignal.timeout(6000),
    });
    if (!response.ok) return;
    const release = selectFiles(await response.json(), links.map(link => link.dataset.file));
    if (!release) return;
    for (const link of links) {
      const url = release.files.get(link.dataset.file);
      if (url) {
        link.href = url;
      } else {
        const label = page.createElement('span');
        label.className = 'unavailable';
        label.textContent = link.textContent + ' (unavailable)';
        link.replaceWith(label);
      }
    }
    page.getElementById('version').textContent = 'Version ' + release.version;
  } catch {
    // Keep the version and direct links rendered into the page.
  }
}

if (typeof document !== 'undefined') {
  // Keep a visitor's choice on back navigation. Phones can use any of the three tabs.
  const agent = navigator.userAgent;
  if (!/Android|iPhone|iPad|CrOS/i.test(agent) && navigator.maxTouchPoints < 2) {
    const platform = /Macintosh/i.test(agent) ? 'macos' : /Linux/i.test(agent) ? 'linux' : 'windows';
    if (performance.getEntriesByType('navigation')[0]?.type === 'navigate') {
      document.getElementById(platform).checked = true;
    }
  }
  void refreshDownloads(document);
}
