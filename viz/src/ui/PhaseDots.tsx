import React from 'react';
import { activePhaseIndex, type ChecklistCounts } from '../tasknote';
import { usePalette } from './VisibilityContext';

export const PhaseDots: React.FC<{ phases: ChecklistCounts[]; completed?: boolean }> = ({
  phases,
  completed = false,
}) => {
  const activeIdx = activePhaseIndex(phases);
  const palette = usePalette();
  // A `--micro` tasknote has no phase checklists, so there is no phase to show.
  if (phases.every((p) => p.total === 0)) return null;
  // activePhaseIndex stays on the last phase once everything is ticked. A closed
  // task reads complete whatever its boxes say: older tasknotes left phases with
  // no boxes, which activePhaseIndex would report as the active phase.
  const complete = completed || phases.every((p) => p.total > 0 && p.done === p.total);
  const label = complete ? 'All 4 phases complete' : `Phase ${activeIdx + 1} of 4 active`;
  return (
    <div
      role="img"
      className="flex items-center gap-0.5"
      title={label}
      aria-label={label}
    >
      {phases.map((_, i) => {
        const filled = complete || i < activeIdx;
        const active = i === activeIdx;
        const cls = filled
          ? palette.PHASE_DOT.filled
          : active
            ? palette.PHASE_DOT.active
            : palette.PHASE_DOT.inactive;
        return <span key={i} className={`h-2.5 w-2.5 rounded-full ${cls}`} />;
      })}
    </div>
  );
};
