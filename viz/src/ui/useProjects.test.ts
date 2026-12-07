import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { renderHook, act, cleanup } from '@testing-library/react';
import { BOARD_FETCH_TIMEOUT_MS, LIVE_RECOVERY_MS } from './useProjectData';
import { useProjects } from './useProjects';

// Node's AbortSignal.timeout does not listen to Vitest's fake clock, so the spy
// arms the same deadline through setTimeout.
beforeEach(() => {
  vi.useFakeTimers();
  vi.spyOn(AbortSignal, 'timeout').mockImplementation((ms: number) => {
    const controller = new AbortController();
    setTimeout(() => {
      controller.abort(new DOMException('The operation was aborted due to timeout', 'TimeoutError'));
    }, ms);
    return controller.signal;
  });
});

afterEach(() => {
  cleanup();
  vi.useRealTimers();
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

// Stays pending until the signal aborts, then rejects with `reason`, or the
// signal's own. Without a signal it never settles, which is the hang itself.
const hangUntilAbort = (signal?: AbortSignal | null, reason?: Error) =>
  new Promise<never>((_resolve, reject) => {
    signal?.addEventListener('abort', () => reject(reason ?? (signal.reason as Error)), {
      once: true,
    });
  });

describe('useProjects — a project list that never arrives', () => {
  it.each([
    ['the request hangs', (_url: string, init?: RequestInit) => hangUntilAbort(init?.signal)],
    [
      'the response body stalls and rejects as an AbortError',
      (_url: string, init?: RequestInit) =>
        Promise.resolve({
          ok: true,
          status: 200,
          json: () => hangUntilAbort(init?.signal, new DOMException('aborted', 'AbortError')),
        }),
    ],
  ])('ends the initial load with a timeout error when %s', async (_name, fetchImpl) => {
    vi.stubGlobal('fetch', vi.fn(fetchImpl));
    const { result } = renderHook(() => useProjects());

    // Still owed one millisecond short of the deadline.
    await act(async () => {
      await vi.advanceTimersByTimeAsync(BOARD_FETCH_TIMEOUT_MS - 1);
    });
    expect(result.current.initialLoading).toBe(true);
    expect(result.current.error).toBeNull();

    await act(async () => {
      await vi.advanceTimersByTimeAsync(1);
    });
    expect(result.current.initialLoading).toBe(false);
    expect(result.current.error).toBe('Project list failed: timed out');
    expect(result.current.activeProject).toBeNull();
    expect(result.current.retrying).toBe(true);

    // A timed-out load retries too.
    await act(async () => {
      await vi.advanceTimersByTimeAsync(LIVE_RECOVERY_MS);
    });
    expect(fetch).toHaveBeenCalledTimes(2);
  });
});

const failed = (status: number) => Promise.resolve({ ok: false, status, json: () => Promise.reject() });
const listed = (names: string[]) =>
  Promise.resolve({
    ok: true,
    status: 200,
    json: () =>
      Promise.resolve({
        latestRelease: null,
        projects: names.map((name) => ({ name, flaitronVersion: null })),
      }),
  });

describe('useProjects — retrying a failed project list', () => {
  it('refetches every LIVE_RECOVERY_MS until a load lands, then clears the error', async () => {
    const fetchMock = vi
      .fn()
      .mockImplementationOnce(() => failed(503))
      .mockImplementationOnce(() => failed(502))
      .mockImplementationOnce(() => listed(['acme', 'globex']));
    vi.stubGlobal('fetch', fetchMock);
    const { result } = renderHook(() => useProjects());

    await act(async () => {
      await vi.advanceTimersByTimeAsync(0);
    });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(result.current.initialLoading).toBe(false);
    expect(result.current.error).toBe('Project list failed: HTTP 503');

    await act(async () => {
      await vi.advanceTimersByTimeAsync(LIVE_RECOVERY_MS - 1);
    });
    expect(fetchMock).toHaveBeenCalledTimes(1);

    await act(async () => {
      await vi.advanceTimersByTimeAsync(1);
    });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(result.current.error).toBe('Project list failed: HTTP 502');

    await act(async () => {
      await vi.advanceTimersByTimeAsync(LIVE_RECOVERY_MS);
    });
    expect(fetchMock).toHaveBeenCalledTimes(3);
    expect(result.current.error).toBeNull();
    expect(result.current.retrying).toBe(false);
    expect(result.current.projects).toEqual(['acme', 'globex']);
    expect(result.current.activeProject).toBe('acme');

    // A landed load stops the retries.
    await act(async () => {
      await vi.advanceTimersByTimeAsync(LIVE_RECOVERY_MS * 3);
    });
    expect(fetchMock).toHaveBeenCalledTimes(3);
  });

  it('does not retry a 4xx, which will not clear on its own', async () => {
    const fetchMock = vi.fn(() => failed(404));
    vi.stubGlobal('fetch', fetchMock);
    const { result } = renderHook(() => useProjects());

    await act(async () => {
      await vi.advanceTimersByTimeAsync(LIVE_RECOVERY_MS * 3);
    });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(result.current.error).toBe('Project list failed: HTTP 404');
    expect(result.current.retrying).toBe(false);
  });

  it('stops retrying once unmounted', async () => {
    const fetchMock = vi.fn(() => failed(503));
    vi.stubGlobal('fetch', fetchMock);
    const { unmount } = renderHook(() => useProjects());

    await act(async () => {
      await vi.advanceTimersByTimeAsync(0);
    });
    expect(fetchMock).toHaveBeenCalledTimes(1);

    unmount();
    await vi.advanceTimersByTimeAsync(LIVE_RECOVERY_MS * 3);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });
});
