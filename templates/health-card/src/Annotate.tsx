import React from "react";
import { Easing, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import rough from "roughjs";
import type { Theme } from "./Moves";

// Explainer gestures (hand-drawn circles, underlines, arrows, highlights, sparkles, count-ups, checks, pins).
// Drawn with Rough.js and a fixed seed, so every frame renders the same strokes.
// Each gesture takes `at` = the frame its word is spoken (from voice/words.json) and draws in over `dur` frames.

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;
const OUT = Easing.bezier(0.16, 1, 0.3, 1);
const gen = rough.generator();

type Stroke = { d: string; stroke: string; strokeWidth: number; fill?: string };
const toStrokes = (drawable: ReturnType<typeof gen.line>): Stroke[] =>
  gen.toPaths(drawable).map((p) => ({ d: p.d, stroke: p.stroke, strokeWidth: p.strokeWidth, fill: p.fill }));

// draws every path progressively with pathLength=1 dashes
const DrawPaths: React.FC<{ strokes: Stroke[]; progress: number; opacity?: number }> = ({ strokes, progress, opacity = 1 }) => (
  <>
    {strokes.map((s, i) => (
      <path
        key={i}
        d={s.d}
        pathLength={1}
        fill="none"
        stroke={s.stroke}
        strokeWidth={s.strokeWidth}
        strokeLinecap="round"
        strokeLinejoin="round"
        strokeDasharray="1 1"
        strokeDashoffset={1 - progress}
        opacity={opacity}
      />
    ))}
  </>
);

const useDraw = (at: number, dur: number) => {
  const f = useCurrentFrame();
  return interpolate(f, [at, at + dur], [0, 1], { ...clamp, easing: OUT });
};

type Box = { w: number; h: number };
type Common = { t: Theme; at: number; dur?: number; seed?: number; width?: number; color?: string };

// a loose hand-drawn ellipse around its children (the key number in the scene)
export const CircleAround: React.FC<Common & Box & { children: React.ReactNode; pad?: number }> = ({ t, at, dur = 16, seed = 7, width = 7, color, w, h, pad = 36, children }) => {
  const p = useDraw(at, dur);
  const W = w + pad * 2, H = h + pad * 2;
  const strokes = toStrokes(gen.ellipse(W / 2, H / 2, W - 12, H - 12, { seed, stroke: color ?? t.accent, strokeWidth: width, roughness: 1.6, bowing: 2, disableMultiStroke: false }));
  return (
    <div style={{ position: "relative", width: w, height: h }}>
      {children}
      <svg width={W} height={H} style={{ position: "absolute", left: -pad, top: -pad, overflow: "visible", pointerEvents: "none" }}>
        <DrawPaths strokes={strokes} progress={p} />
      </svg>
    </div>
  );
};

// a hand-drawn line under a word; RTL: drawn from right to left
export const Underline: React.FC<Common & Box & { children: React.ReactNode; offset?: number }> = ({ t, at, dur = 12, seed = 3, width = 8, color, w, h, offset = 10, children }) => {
  const p = useDraw(at, dur);
  const strokes = toStrokes(gen.line(w, 8, 0, 14, { seed, stroke: color ?? t.accent, strokeWidth: width, roughness: 1.4, bowing: 3 }));
  return (
    <div style={{ position: "relative", width: w, height: h }}>
      {children}
      <svg width={w} height={28} style={{ position: "absolute", left: 0, top: h + offset, overflow: "visible" }}>
        <DrawPaths strokes={strokes} progress={p} />
      </svg>
    </div>
  );
};

// a highlighter swipe behind text
export const Highlight: React.FC<Common & Box & { children: React.ReactNode }> = ({ t, at, dur = 12, seed = 5, color, w, h, children }) => {
  const p = useDraw(at, dur);
  const strokes = toStrokes(gen.line(w + 10, h * 0.62, -10, h * 0.66, { seed, stroke: color ?? t.accent, strokeWidth: h * 0.55, roughness: 0.8 }));
  return (
    <div style={{ position: "relative", width: w, height: h }}>
      <svg width={w} height={h} style={{ position: "absolute", inset: 0, overflow: "visible" }}>
        <DrawPaths strokes={strokes} progress={p} opacity={0.28} />
      </svg>
      <div style={{ position: "relative" }}>{children}</div>
    </div>
  );
};

// a hand-drawn arrow from (x1,y1) to (x2,y2), absolutely placed in its parent
export const Arrow: React.FC<Common & { x1: number; y1: number; x2: number; y2: number; curve?: number; head?: number }> = ({ t, at, dur = 16, seed = 11, width = 7, color, x1, y1, x2, y2, curve = 0.25, head = 34 }) => {
  const p = useDraw(at, dur);
  const c = color ?? t.accent;
  const mx = (x1 + x2) / 2 - (y2 - y1) * curve, my = (y1 + y2) / 2 + (x2 - x1) * curve;
  const body = toStrokes(gen.curve([[x1, y1], [mx, my], [x2, y2]], { seed, stroke: c, strokeWidth: width, roughness: 1.2 }));
  const a = Math.atan2(y2 - my, x2 - mx);
  const hp = (s: number) => [x2 - head * Math.cos(a + s), y2 - head * Math.sin(a + s)] as [number, number];
  const heads = toStrokes(gen.linearPath([hp(0.5), [x2, y2], hp(-0.5)], { seed: seed + 1, stroke: c, strokeWidth: width, roughness: 1 }));
  const headP = interpolate(p, [0.75, 1], [0, 1], clamp);
  return (
    <svg style={{ position: "absolute", inset: 0, width: "100%", height: "100%", overflow: "visible", pointerEvents: "none" }}>
      <DrawPaths strokes={body} progress={Math.min(1, p / 0.8)} />
      <DrawPaths strokes={heads} progress={headP} />
    </svg>
  );
};

// a hand-drawn check mark
export const CheckMark: React.FC<Common & { size?: number }> = ({ t, at, dur = 12, seed = 13, width = 9, color, size = 90 }) => {
  const p = useDraw(at, dur);
  const strokes = toStrokes(gen.linearPath([[size * 0.08, size * 0.55], [size * 0.4, size * 0.85], [size * 0.95, size * 0.12]], { seed, stroke: color ?? t.ok, strokeWidth: width, roughness: 1.1 }));
  return (
    <svg width={size} height={size} style={{ overflow: "visible" }}>
      <DrawPaths strokes={strokes} progress={p} />
    </svg>
  );
};

// sparkles burst around a point (the top tier, the achievement)
export const Sparkle: React.FC<Common & { size?: number; count?: number }> = ({ t, at, color, size = 260, count = 6 }) => {
  const f = useCurrentFrame() - at;
  const { fps } = useVideoConfig();
  const c = color ?? t.accent;
  return (
    <svg width={size} height={size} viewBox="-100 -100 200 200" style={{ position: "absolute", left: `calc(50% - ${size / 2}px)`, top: `calc(50% - ${size / 2}px)`, overflow: "visible", pointerEvents: "none" }}>
      {Array.from({ length: count }, (_, i) => {
        const delay = i * 2;
        const s = spring({ frame: f - delay, fps, config: { damping: 11, stiffness: 200 } });
        const fade = interpolate(f - delay, [14, 26], [1, 0], clamp);
        const ang = (i / count) * Math.PI * 2 + 0.4;
        const r = 62 + (i % 2) * 18;
        const k = (i % 2 ? 9 : 14) * s;
        return (
          <path
            key={i}
            transform={`translate(${Math.cos(ang) * r} ${Math.sin(ang) * r})`}
            d={`M0 ${-k} Q0 0 ${k} 0 Q0 0 0 ${k} Q0 0 ${-k} 0 Q0 0 0 ${-k}Z`}
            fill={c}
            opacity={f < delay ? 0 : fade}
          />
        );
      })}
    </svg>
  );
};

// a number that counts up to its value (every amount or percentage the first time it appears)
export const CountUp: React.FC<{ to: number; at: number; dur?: number; t: Theme; size?: number; prefix?: string; suffix?: string; locale?: string; color?: string }> = ({ to, at, dur = 24, t, size = 120, prefix = "", suffix = "", locale = "en-US", color }) => {
  const f = useCurrentFrame();
  const v = interpolate(f, [at, at + dur], [0, to], { ...clamp, easing: Easing.out(Easing.cubic) });
  return (
    <span style={{ fontSize: size, fontWeight: 800, color: color ?? t.ink, fontVariantNumeric: "tabular-nums", direction: "ltr", display: "inline-block", whiteSpace: "nowrap" }}>
      {prefix}
      {Math.round(v).toLocaleString(locale)}
      {suffix}
    </span>
  );
};

// a location pin that drops in (branches, places)
export const Pin: React.FC<{ t: Theme; at: number; size?: number; color?: string }> = ({ t, at, size = 110, color }) => {
  const f = useCurrentFrame() - at;
  const { fps } = useVideoConfig();
  const s = spring({ frame: f, fps, config: { damping: 9, stiffness: 220 } });
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" style={{ transform: `translateY(${(1 - s) * -60}px) scale(${s})`, opacity: f < 0 ? 0 : 1 }}>
      <path d="M12 2C8 2 5 5 5 9c0 5 7 13 7 13s7-8 7-13c0-4-3-7-7-7z" fill={color ?? t.accent} />
      <circle cx="12" cy="9" r="2.6" fill="#fff" />
    </svg>
  );
};

// a like / heart pop (for the closing call to action)
export const Emoji: React.FC<{ kind: "like" | "heart"; t: Theme; at: number; size?: number; color?: string }> = ({ kind, t, at, size = 140, color }) => {
  const f = useCurrentFrame() - at;
  const { fps } = useVideoConfig();
  const s = spring({ frame: f, fps, config: { damping: 7, stiffness: 240 } });
  const c = color ?? t.accent;
  const d =
    kind === "heart"
      ? "M12 21s-8-5.2-8-11a4.5 4.5 0 0 1 8-2.8A4.5 4.5 0 0 1 20 10c0 5.8-8 11-8 11z"
      : "M7 10v11H3V10h4zm2 11h8.3a2 2 0 0 0 2-1.6l1.4-7A2 2 0 0 0 18.7 10H14l.8-4.2A1.6 1.6 0 0 0 13.2 4L9 10v11z";
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" style={{ transform: `scale(${s}) rotate(${(1 - s) * -20}deg)`, opacity: f < 0 ? 0 : 1 }}>
      <path d={d} fill={c} />
    </svg>
  );
};

// licence credit: small text, bottom-left, only between 40% and 60% of the video (see the skill's attribution rule)
export const Credit: React.FC<{ text: string; t: Theme; total: number }> = ({ text, t, total }) => {
  const f = useCurrentFrame();
  const a = interpolate(f, [total * 0.4, total * 0.4 + 10, total * 0.6 - 10, total * 0.6], [0, 0.6, 0.6, 0], clamp);
  return <div style={{ position: "absolute", left: 120, bottom: 150, fontSize: 22, color: t.muted, opacity: a, direction: "ltr" }}>{text}</div>;
};
