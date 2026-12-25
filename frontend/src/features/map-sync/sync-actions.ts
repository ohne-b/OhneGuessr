import { onDestroy } from 'svelte';

export interface SyncActions {
  busy: boolean;
  message: { text: string; error: boolean } | null;
}

export function createStatusRefresh<T>(
  getStatus: () => Promise<T>,
  accept: (status: T) => Promise<void>,
  unavailable: () => void
) {
  let disposed = false;
  onDestroy(() => { disposed = true; });

  return async () => {
    try {
      const status = await getStatus();
      if (!disposed) await accept(status);
    } catch {
      if (!disposed) unavailable();
    }
  };
}

export async function runSyncAction(
  state: SyncActions,
  action: () => Promise<void>,
  progress: string,
  fallback: string
) {
  state.busy = true;
  state.message = { text: progress, error: false };
  try {
    await action();
    state.message = null;
    return true;
  } catch (error) {
    state.message = {
      text: error instanceof Error && error.message ? error.message : fallback,
      error: true
    };
    return false;
  } finally {
    state.busy = false;
  }
}
