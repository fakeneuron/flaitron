import { useCallback, useEffect, useState } from 'react';
import { readStoredProject, writeStoredProject } from '../projectStorage';
import { BOARD_FETCH_TIMEOUT_MS, LIVE_RECOVERY_MS } from './useProjectData';

interface ProjectInfo {
  name: string;
  flaitronVersion: string | null;
}

interface ProjectsResponse {
  latestRelease: string | null;
  projects: ProjectInfo[];
}

export function useProjects(): {
  projects: string[];
  projectVersions: Record<string, string | null>;
  latestRelease: string | null;
  activeProject: string | null;
  setActiveProject: (name: string | null) => void;
  initialLoading: boolean;
  error: string | null;
  retrying: boolean;
} {
  const [projects, setProjects] = useState<string[]>([]);
  const [projectVersions, setProjectVersions] = useState<Record<string, string | null>>({});
  const [latestRelease, setLatestRelease] = useState<string | null>(null);
  const [activeProject, setActiveProjectState] = useState<string | null>(null);
  const [initialLoading, setInitialLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [retrying, setRetrying] = useState(false);

  useEffect(() => {
    let cancelled = false;
    let retry: ReturnType<typeof setTimeout> | null = null;
    // A failed load retries on the board's recovery interval until one lands.
    // Chained, not an interval: an attempt can outlast LIVE_RECOVERY_MS.
    const attempt = async () => {
      // Covers the body read below as well as the request.
      const signal = AbortSignal.timeout(BOARD_FETCH_TIMEOUT_MS);
      let clientError = false;
      try {
        const res = await fetch('/api/projects', { signal });
        if (!res.ok) {
          // A 4xx will not clear on its own; anything else may (a restarting
          // server, a 5xx, a hang), so only those retry.
          clientError = res.status >= 400 && res.status < 500;
          throw new Error(`Project list failed: HTTP ${res.status}`);
        }
        const payload = (await res.json()) as ProjectsResponse;
        if (cancelled) return;
        const list = payload.projects;
        const names = list.map((p) => p.name);
        const versions: Record<string, string | null> = {};
        for (const p of list) versions[p.name] = p.flaitronVersion ?? null;
        setProjects(names);
        setProjectVersions(versions);
        setLatestRelease(payload.latestRelease ?? null);
        const stored = readStoredProject();
        const initial = stored && names.includes(stored) ? stored : (names[0] ?? null);
        setActiveProjectState(initial);
        setError(null);
        setRetrying(false);
      } catch (e) {
        // Ask the signal, not the error: a cut-off body read may reject with
        // an AbortError rather than the signal's TimeoutError.
        if (!cancelled) {
          setError(signal.aborted ? 'Project list failed: timed out' : (e as Error).message);
          setRetrying(!clientError);
          if (!clientError) retry = setTimeout(() => void attempt(), LIVE_RECOVERY_MS);
        }
      } finally {
        if (!cancelled) setInitialLoading(false);
      }
    };
    void attempt();
    return () => {
      cancelled = true;
      if (retry !== null) clearTimeout(retry);
    };
  }, []);

  const setActiveProject = useCallback((name: string | null) => {
    setActiveProjectState(name);
    if (name) writeStoredProject(name);
  }, []);

  return {
    projects,
    projectVersions,
    latestRelease,
    activeProject,
    setActiveProject,
    initialLoading,
    error,
    retrying,
  };
}
