import { repository } from './project.js';

const latestRelease = 'https://api.github.com/repos/ohne-b/OhneGuessr/releases/latest';
// These five published assets also work without JavaScript or API access.
export const bundledVersion = '0.2.3';
export const platforms = [
  {
    id: 'windows', name: 'Windows', icon: 'windows',
    requirements: 'Windows 10 or later, x64',
    files: [['windows-x64-setup.exe', 'Installer (.exe)'], ['windows-x64.exe', 'Portable (.exe)']],
  },
  {
    id: 'macos', name: 'macOS', icon: 'apple',
    requirements: 'macOS 12 or later, Apple silicon and Intel',
    files: [['macos.dmg', 'Disk image (.dmg)']],
  },
  {
    id: 'linux', name: 'Linux', icon: 'linux',
    requirements: '64-bit Linux with GTK 4 and WebKitGTK 6',
    files: [['linux-x64.deb', 'Debian / Ubuntu (.deb)'], ['linux-x64.AppImage', 'AppImage']],
  },
];

export function downloadUrl(version, suffix) {
  return repository + '/releases/download/v' + version + '/OhneGuessr-' + version + '-' + suffix;
}

export function selectFiles(release, suffixes) {
  if (release?.draft !== false || release.prerelease !== false ||
      !/^v\d+\.\d+\.\d+$/.test(release.tag_name) || !Array.isArray(release.assets)) return null;

  const version = release.tag_name.slice(1);
  const files = new Map();
  for (const suffix of suffixes) {
    const name = 'OhneGuessr-' + version + '-' + suffix;
    const url = downloadUrl(version, suffix);
    if (release.assets.some(asset => asset?.name === name &&
        asset.state === 'uploaded' && asset.browser_download_url === url)) {
      files.set(suffix, url);
    }
  }
  return files.size ? { version, files } : null;
}

export async function fetchDownloads(fetcher = fetch) {
  try {
    const response = await fetcher(latestRelease, {
      credentials: 'omit',
      signal: AbortSignal.timeout(6000),
    });
    if (!response.ok) return null;
    return selectFiles(await response.json(), platforms.flatMap(({ files }) => files.map(([suffix]) => suffix)));
  } catch {
    return null;
  }
}
