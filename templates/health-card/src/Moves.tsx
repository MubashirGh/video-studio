import React from "react";
import { AbsoluteFill, Easing, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";

// Theme: every move reads its colours from here, so a new theme = a new look.
export type Theme = { bg: string; card: string; ink: string; muted: string; accent: string; ok: string };
export const THEME: Theme = { bg: "#F3F7F4", card: "#FFFFFF", ink: "#0F2A1F", muted: "#5B7268", accent: "#0E8A5F", ok: "#0E8A5F" };

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;
const OUT = Easing.bezier(0.16, 1, 0.3, 1);

// slam: a word drops in hard, then a frame draws around it
export const Slam: React.FC<{ text: string; t: Theme; size?: number; delay?: number }> = ({ text, t, size = 150, delay = 0 }) => {
  const f = useCurrentFrame() - delay;
  const { fps } = useVideoConfig();
  const s = spring({ frame: f, fps, config: { damping: 12, stiffness: 220 } });
  const scale = interpolate(s, [0, 1], [2.4, 1]);
  const draw = interpolate(f, [8, 22], [0, 1], { ...clamp, easing: OUT });
  return (
    <div style={{ position: "relative", padding: "18px 48px", transform: `scale(${scale})`, opacity: f < 0 ? 0 : 1 }}>
      <div style={{ fontSize: size, fontWeight: 800, color: t.ink, lineHeight: 1.15, whiteSpace: "nowrap" }}>{text}</div>
      <div style={{ position: "absolute", inset: 0, border: `10px solid ${t.accent}`, borderRadius: 28, clipPath: `inset(0 ${100 - draw * 100}% 0 0)` }} />
    </div>
  );
};

// maskWord: words rise from under a mask one after another
export const MaskWords: React.FC<{ text: string; t: Theme; size?: number; delay?: number; color?: string }> = ({ text, t, size = 64, delay = 0, color }) => {
  const f = useCurrentFrame() - delay;
  return (
    <div style={{ display: "flex", gap: size * 0.28, flexWrap: "wrap", justifyContent: "center" }}>
      {text.split(" ").map((w, i) => {
        const p = interpolate(f, [i * 3, i * 3 + 12], [0, 1], { ...clamp, easing: OUT });
        return (
          <span key={i} style={{ overflow: "hidden", display: "inline-block", paddingBottom: 8 }}>
            <span style={{ display: "inline-block", transform: `translateY(${(1 - p) * 110}%)`, fontSize: size, fontWeight: 700, color: color ?? t.muted }}>{w}</span>
          </span>
        );
      })}
    </div>
  );
};

// checklist: items tick one after another (pair each tick with a "tick" sound at `delay + i*gap`)
export const Checklist: React.FC<{ items: string[]; t: Theme; delay?: number; gap?: number }> = ({ items, t, delay = 0, gap = 18 }) => {
  const f = useCurrentFrame() - delay;
  const { fps } = useVideoConfig();
  return (
    <div style={{ background: t.card, borderRadius: 40, padding: "40px 56px", width: 860, boxShadow: "0 30px 80px rgba(15,42,31,.12)", display: "flex", flexDirection: "column", gap: 34 }}>
      {items.map((it, i) => {
        const appear = interpolate(f, [i * gap - 10, i * gap], [0, 1], { ...clamp, easing: OUT });
        const tick = spring({ frame: f - i * gap, fps, config: { damping: 10, stiffness: 260 } });
        return (
          <div key={i} style={{ display: "flex", alignItems: "center", gap: 28, opacity: appear, transform: `translateX(${(1 - appear) * -40}px)` }}>
            <div style={{ width: 72, height: 72, flex: "none", borderRadius: 20, border: `5px solid ${t.accent}`, background: tick > 0.5 ? t.accent : "transparent", display: "grid", placeItems: "center", color: "#fff", fontSize: 48, fontWeight: 800 }}>
              <span style={{ transform: `scale(${tick})` }}>✓</span>
            </div>
            <div style={{ fontSize: 50, fontWeight: 700, color: t.ink }}>{it}</div>
          </div>
        );
      })}
    </div>
  );
};

// click: a cursor glides to a button, presses it, the button turns into "done ✓"
export const Click: React.FC<{ label: string; done: string; t: Theme; at: number }> = ({ label, done, t, at }) => {
  const f = useCurrentFrame();
  const move = interpolate(f, [at - 22, at], [0, 1], { ...clamp, easing: Easing.bezier(0.45, 0, 0.2, 1) });
  const press = interpolate(f, [at, at + 3, at + 8], [1, 0.9, 1], clamp);
  const isDone = f >= at + 3;
  return (
    <div style={{ position: "relative", width: 700, height: 220 }}>
      <div style={{ position: "absolute", inset: 0, margin: "auto", width: 620, height: 150, borderRadius: 80, background: isDone ? t.ok : t.ink, color: "#fff", display: "grid", placeItems: "center", fontSize: 60, fontWeight: 800, transform: `scale(${press})` }}>
        {isDone ? done : label}
      </div>
      <svg width="90" height="90" viewBox="0 0 24 24" style={{ position: "absolute", left: interpolate(move, [0, 1], [-120, 480]), top: interpolate(move, [0, 1], [330, 150]) }}>
        <path d="M4 2l16 9-7 2-3 7z" fill={t.ink} stroke="#fff" strokeWidth="1.5" strokeLinejoin="round" />
      </svg>
    </div>
  );
};

// stamps: stamps hit one after another (pair each with a "stamp" sound at `delay + i*gap`)
export const Stamps: React.FC<{ words: string[]; t: Theme; delay?: number; gap?: number }> = ({ words, t, delay = 0, gap = 16 }) => {
  const f = useCurrentFrame() - delay;
  return (
    <div style={{ display: "flex", gap: 40 }}>
      {words.map((w, i) => {
        const p = interpolate(f, [i * gap, i * gap + 6], [0, 1], { ...clamp, easing: Easing.in(Easing.cubic) });
        return (
          <div key={i} style={{ opacity: p, transform: `scale(${interpolate(p, [0, 1], [2.2, 1])}) rotate(${i % 2 ? 6 : -8}deg)`, border: `8px solid ${t.accent}`, color: t.accent, borderRadius: 24, padding: "14px 40px", fontSize: 64, fontWeight: 800 }}>
            {w}
          </div>
        );
      })}
    </div>
  );
};

// whip: scene enters / leaves with a sideways blur sweep (pair with a "whoosh")
export const Whip: React.FC<{ children: React.ReactNode; dur: number; t: Theme }> = ({ children, dur, t }) => {
  const f = useCurrentFrame();
  const inP = interpolate(f, [0, 9], [1, 0], { ...clamp, easing: OUT });
  const outP = interpolate(f, [dur - 7, dur], [0, 1], { ...clamp, easing: Easing.in(Easing.cubic) });
  const x = inP * -900 + outP * 900; // RTL reading: content flows in from the left, out to the right
  return (
    <AbsoluteFill style={{ background: t.bg, transform: `translateX(${x}px) scale(${interpolate(f, [0, dur], [1, 1.06])})`, filter: `blur(${(inP + outP) * 24}px)`, alignItems: "center", justifyContent: "center" }}>
      {children}
    </AbsoluteFill>
  );
};

// step badge: the big step number
export const StepBadge: React.FC<{ n: string; t: Theme }> = ({ n, t }) => {
  const f = useCurrentFrame();
  const { fps } = useVideoConfig();
  const s = spring({ frame: f - 4, fps, config: { damping: 9, stiffness: 180 } });
  return (
    <div style={{ width: 170, height: 170, borderRadius: 999, background: t.accent, color: "#fff", display: "grid", placeItems: "center", fontSize: 110, fontWeight: 800, transform: `scale(${s})` }}>{n}</div>
  );
};
