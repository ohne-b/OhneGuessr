import { describe, expect, it } from 'vitest';
import { parseRoute } from '@/app/route.js';

describe('parseRoute', () => {
  it('opens maps and file challenges, but rejects empty game links', () => {
    expect(parseRoute('?view=game&map=abc')).toEqual({ view: 'game', map: 'abc' });
    expect(parseRoute('?view=game&challenge=rounds')).toEqual({
      view: 'game', map: '', mode: 'challenge', challenge: 'rounds'
    });
    expect(parseRoute('?view=game&challenge=%20')).toEqual({ view: 'launcher' });
    expect(parseRoute('?view=game')).toEqual({ view: 'launcher' });
    expect(parseRoute('')).toEqual({ view: 'launcher' });
  });

  it('distinguishes hosted games from country streaks on the same map', () => {
    expect(parseRoute('?view=game&map=map+one&party=room')).toEqual({
      view: 'game', map: 'map one', mode: 'local-party', party: 'room'
    });
    expect(parseRoute('?view=game&map=map+one&mode=country-streak')).toEqual({
      view: 'game', map: 'map one', mode: 'country-streak'
    });
  });

  it('opens a party guest link only with its secret', () => {
    expect(parseRoute('?view=party&join=secret')).toEqual({ view: 'party', join: 'secret' });
    expect(parseRoute('?view=party')).toEqual({ view: 'launcher' });
  });
});
