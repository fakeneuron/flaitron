import React, { useEffect, useState } from 'react';
import { HEADER_ICON_BUTTON_CLASS } from './constants';
import { applyResolved, readPreference, writePreference, type ThemePreference } from './theme';

const NEXT: Record<ThemePreference, ThemePreference> = {
  light: 'dark',
  dark: 'light',
};

const LABEL: Record<ThemePreference, string> = {
  light: '☀️',
  dark: '🌙',
};

export const ThemeToggle: React.FC = () => {
  const [pref, setPref] = useState<ThemePreference>(() => readPreference());

  useEffect(() => {
    applyResolved(pref);
  }, [pref]);

  const cycle = () => {
    const next = NEXT[pref];
    writePreference(next);
    setPref(next);
  };

  return (
    <button
      type="button"
      onClick={cycle}
      className={HEADER_ICON_BUTTON_CLASS}
      aria-label={`Theme: ${pref}. Click to switch.`}
      title={`Theme: ${pref} — click to switch`}
    >
      {LABEL[pref]}
    </button>
  );
};
