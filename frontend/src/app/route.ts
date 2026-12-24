export type AppRoute =
  | { view: 'launcher' }
  | { view: 'game'; map: string; mode?: 'country-streak' }
  | { view: 'game'; map: string; mode: 'local-party'; party: string }
  | { view: 'game'; map: ''; mode: 'challenge'; challenge: string }
  | { view: 'party'; join: string };

export function parseRoute(search: string): AppRoute {
  const params = new URLSearchParams(search);
  const view = params.get('view');
  const join = params.get('join')?.trim();
  if (view === 'party' && join) return { view, join };
  if (view !== 'game') return { view: 'launcher' };

  const map = params.get('map')?.trim();
  const party = params.get('party')?.trim();
  const challenge = params.get('challenge')?.trim();
  if (map && party) return { view, map, mode: 'local-party', party };
  if (challenge) return { view, map: '', mode: 'challenge', challenge };
  if (!map) return { view: 'launcher' };
  if (params.get('mode')?.trim() === 'country-streak') return { view, map, mode: 'country-streak' };
  return { view, map };
}
