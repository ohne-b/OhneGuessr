import { DesktopService } from '../../../bindings/github.com/ohne-b/OhneGuessr/internal/desktop/index.js';
import { desktopRuntimeAvailable } from '../../platform/desktop.js';

// Each window submits its changes in order, including a quick on/off toggle.
let pending = Promise.resolve();
function submit(update: () => Promise<void>) {
  if (desktopRuntimeAvailable()) {
    pending = pending.then(update).catch(() => {});
  }
}

export function setDiscordSharing(enabled: boolean) {
  submit(() => DesktopService.SetDiscordSharing(enabled));
}

export function setDiscordGame(mapID: string, mode: string, movement: string, streak: number) {
  submit(() => DesktopService.SetDiscordGame(mapID, mode, movement, streak));
}
