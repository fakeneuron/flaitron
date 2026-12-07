import React from 'react';
import type { TaskModel } from '../parser';

// Tier sets that draw a chip, per SPEC/model.md §"Tier ladder vs. the
// next-move suggestion glyph". Moderate and light stay glyph-free.
// Frontier concrete tokens bucket here; no concrete token buckets to xheavy.
const FRONTIER_MODELS = new Set(['fable', 'mythos', 'frontier']);
const HEAVY_MODELS = new Set(['opus', 'heavy']);
const XHEAVY_MODELS = new Set(['xheavy']);

function modelTier(model: TaskModel): { glyph: string; tier: string } | null {
  if (XHEAVY_MODELS.has(model)) return { glyph: '🔭', tier: 'xheavy' };
  if (FRONTIER_MODELS.has(model)) return { glyph: '💎', tier: 'frontier' };
  if (HEAVY_MODELS.has(model)) return { glyph: '🧠', tier: 'heavy' };
  return null;
}

export const ModelChip: React.FC<{ model: TaskModel }> = ({ model }) => {
  const match = modelTier(model);
  if (!match) return null;
  const label = `Model tier: ${match.tier}`;
  return (
    <span role="img" className="text-xs" title={label} aria-label={label}>
      {match.glyph}
    </span>
  );
};
