import React from 'react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { cleanup, render, screen } from '@testing-library/react';
import { DEFAULT_PREFS } from '../visibilityPrefs';
import type { Task } from '../parser';
import { RowInteractionProvider } from './RowInteractionContext';
import { SearchProvider } from './SearchContext';
import { VisibilityProvider } from './VisibilityContext';
import { TaskRow } from './TaskRow';
import { makeTasknote } from '../test/fixtures';
import { PALETTES } from './constants';

afterEach(() => {
  cleanup();
  vi.restoreAllMocks();
});

const rowInteraction = {
  tasknotesById: new Map(),
  expandedId: null,
  setExpandedId: () => {},
  expandedEpicIds: new Set<string>(),
  toggleEpic: () => {},
  highlightId: null,
  selectedId: null,
  navigateToTask: () => {},
};

const task: Task = {
  id: 'CORE-1',
  description: 'x',
  priority: 'Medium',
  critical: false,
  unattended: false,
  handoff: false,
  completed: false,
  relatedTasks: [],
  blockedBy: [],
};

function Providers({ children }: { children: React.ReactNode }) {
  return (
    <VisibilityProvider value={DEFAULT_PREFS}>
      <SearchProvider value="">
        <RowInteractionProvider value={rowInteraction}>{children}</RowInteractionProvider>
      </SearchProvider>
    </VisibilityProvider>
  );
}

// React.memo's `.type` (the wrapped render function) isn't part of the
// `NamedExoticComponent` type TS infers for a plain function argument, and
// even where it is (`MemoExoticComponent`) it's `readonly` — vi.spyOn's
// generic constraint rejects both, though it's a plain mutable property at
// runtime. Cast directly to the shape spyOn needs.
function spyOnRender<P>(component: React.NamedExoticComponent<P>) {
  return vi.spyOn(component as unknown as { type: (props: P) => React.ReactNode }, 'type');
}

// React.memo(TaskRow) only pays off if a parent re-render (e.g. an
// unrelated search-query keystroke) doesn't force every mounted row through
// its own render function body. `TaskRow.type` is the memo wrapper's inner
// render function — spying on it counts actual invocations directly, unlike
// Profiler's onRender (which still fires on a commit even when every child
// bails via memo, so it can't distinguish a bail from a real re-render).
describe('TaskRow', () => {
  it('does not re-render when its task prop reference is unchanged', () => {
    const spy = spyOnRender(TaskRow);
    function Harness({ n }: { n: number }) {
      return (
        <Providers>
          <TaskRow task={task} />
          <span>{n}</span>
        </Providers>
      );
    }
    const { rerender } = render(<Harness n={0} />);
    expect(spy).toHaveBeenCalledTimes(1);

    rerender(<Harness n={1} />);
    expect(spy).toHaveBeenCalledTimes(1);
  });

  it('re-renders when the task prop reference changes', () => {
    const spy = spyOnRender(TaskRow);
    function Harness({ t }: { t: Task }) {
      return (
        <Providers>
          <TaskRow task={t} />
        </Providers>
      );
    }
    const { rerender } = render(<Harness t={task} />);
    expect(spy).toHaveBeenCalledTimes(1);

    rerender(<Harness t={{ ...task }} />);
    expect(spy).toHaveBeenCalledTimes(2);
  });
});

// `Task.unattended` surfaces as a chip in the
// right-hand cluster so rows an operator-less runner may dispatch are visible.
describe('TaskRow — [unattended] chip', () => {
  const label = /^Unattended/;

  it('renders the chip when the task carries the marker', () => {
    render(
      <Providers>
        <TaskRow task={{ ...task, unattended: true }} />
      </Providers>
    );
    expect(screen.getByRole('img', { name: label })).toHaveTextContent('🤖');
    expect(screen.getByRole('img', { name: label })).toHaveAttribute('title', expect.stringMatching(label));
  });

  it('renders nothing when the task does not', () => {
    render(
      <Providers>
        <TaskRow task={task} />
      </Providers>
    );
    expect(screen.queryByLabelText(label)).toBeNull();
  });
});

// `Task.handoff` surfaces as a chip so a
// row that stops mid-run for a human act is visible; it wins over the
// `[unattended]` chip when both markers are present (SPEC §"Task-line
// format": `[handoff]` wins).
describe('TaskRow — [handoff] chip', () => {
  const handoffLabel = /^Handoff/;
  const unattendedLabel = /^Unattended/;

  it('renders the chip when the task carries the marker', () => {
    render(
      <Providers>
        <TaskRow task={{ ...task, handoff: true }} />
      </Providers>
    );
    expect(screen.getByRole('img', { name: handoffLabel })).toHaveTextContent('✋');
    expect(screen.getByRole('img', { name: handoffLabel })).toHaveAttribute('title', expect.stringMatching(handoffLabel));
  });

  it('renders nothing when the task does not', () => {
    render(
      <Providers>
        <TaskRow task={task} />
      </Providers>
    );
    expect(screen.queryByLabelText(handoffLabel)).toBeNull();
  });

  it('suppresses the unattended chip when both markers are present', () => {
    render(
      <Providers>
        <TaskRow task={{ ...task, unattended: true, handoff: true }} />
      </Providers>
    );
    expect(screen.getByRole('img', { name: handoffLabel })).toHaveTextContent('✋');
    expect(screen.getByRole('img', { name: handoffLabel })).toHaveAttribute('title', expect.stringMatching(handoffLabel));
    expect(screen.queryByLabelText(unattendedLabel)).toBeNull();
  });
});

// Glyphs alone are not announced usefully; each chip carries its own name.
describe('TaskRow — chip accessible names', () => {
  const tasknote = makeTasknote({
    id: 'CORE-1',
    frontmatter: {
      title: 'x',
      status: 'in-progress',
      tags: [],
      created: '2026-05-07',
      relatedTasks: [],
    },
    closureDrift: { unticked: 1, total: 2 },
    subtasksProgress: { total: 5, done: 2 },
    phases: Array.from({ length: 4 }, () => ({ total: 2, done: 0 })),
  });

  const prefs = {
    ...DEFAULT_PREFS,
    rowChips: { ...DEFAULT_PREFS.rowChips, related: true, blocked: true },
  };

  const { PHASE_DOT } = PALETTES[prefs.palette];

  function renderRow(row: Task, note = tasknote) {
    render(
      <VisibilityProvider value={prefs}>
        <SearchProvider value="">
          <RowInteractionProvider
            value={{ ...rowInteraction, tasknotesById: new Map([[row.id, note]]) }}
          >
            <TaskRow task={row} />
          </RowInteractionProvider>
        </SearchProvider>
      </VisibilityProvider>
    );
  }

  it.each([
    /^Status: /,
    /^Closure drift: 1 of 2 /,
    /^Phase [1-4] of 4 active$/,
    /^Subtasks 2 of 5 done$/,
  ])(
    'exposes a titled image named %s',
    (name) => {
      renderRow(task);
      const chip = screen.getByRole('img', { name });
      expect(chip).toHaveAttribute('title', chip.getAttribute('aria-label'));
    },
  );

  it('names the phase dots complete once every phase is ticked', () => {
    const phases = Array.from({ length: 4 }, () => ({ total: 2, done: 2 }));
    renderRow(task, { ...tasknote, phases });
    const dots = screen.getByRole('img', { name: 'All 4 phases complete' });
    expect(dots).toHaveAttribute('title', 'All 4 phases complete');
    expect(dots.children).toHaveLength(4);
    for (const dot of dots.children) expect(dot).toHaveClass(PHASE_DOT.filled);
  });

  it('keeps one active dot while the last phase is partly ticked', () => {
    const phases = [2, 2, 2, 1].map((done) => ({ total: 2, done }));
    renderRow(task, { ...tasknote, phases });
    const dots = screen.getByRole('img', { name: 'Phase 4 of 4 active' });
    const [first, second, third, last] = [...dots.children];
    for (const dot of [first, second, third]) expect(dot).toHaveClass(PHASE_DOT.filled);
    expect(last).toHaveClass(PHASE_DOT.active);
  });

  it('names a completed task complete even when a phase has no boxes', () => {
    const phases = [6, 0, 0, 5].map((n) => ({ total: n, done: n }));
    const frontmatter = { ...tasknote.frontmatter!, status: 'completed' as const };
    renderRow(task, { ...tasknote, frontmatter, phases });
    const dots = screen.getByRole('img', { name: 'All 4 phases complete' });
    for (const dot of dots.children) expect(dot).toHaveClass(PHASE_DOT.filled);
  });

  it('names a task checked in PLAN.md complete even before its tasknote is closed', () => {
    const phases = [6, 0, 0, 5].map((n) => ({ total: n, done: n }));
    renderRow({ ...task, completed: true }, { ...tasknote, phases });
    expect(screen.getByRole('img', { name: 'All 4 phases complete' })).toBeInTheDocument();
  });

  it('keeps an empty phase active on an open task', () => {
    const phases = [6, 0, 0, 5].map((n) => ({ total: n, done: n }));
    renderRow(task, { ...tasknote, phases });
    expect(screen.getByRole('img', { name: 'Phase 2 of 4 active' })).toBeInTheDocument();
  });

  it('draws no phase dots for a tasknote without phase checklists', () => {
    const phases = Array.from({ length: 4 }, () => ({ total: 0, done: 0 }));
    renderRow(task, { ...tasknote, phases });
    expect(screen.queryByRole('img', { name: /phase/i })).not.toBeInTheDocument();
    expect(screen.getByRole('img', { name: /^Status: / })).toBeInTheDocument();
  });

  it('prefixes related and blocking IDs for screen readers only', () => {
    renderRow({ ...task, relatedTasks: ['CORE-2'], blockedBy: ['CORE-3'] });
    for (const [prefix, id] of [
      ['Related', 'CORE-2'],
      ['Blocked by', 'CORE-3'],
    ] as const) {
      const label = screen.getByText(prefix);
      expect(label).toHaveClass('sr-only');
      expect(label.parentElement).toHaveTextContent(id);
    }
  });
});
