import React from "react";
import { AbsoluteFill, Composition, staticFile } from "remotion";
import { THEME } from "./Moves";
import { Arrow, CheckMark, CircleAround, CountUp, Emoji, Highlight, Pin, Sparkle, Underline } from "./Annotate";

// A one-page sheet of every explainer gesture: open it in Remotion Studio to see how each one draws in.
const t = THEME;
const fontCss = `@font-face { font-family: Cairo; font-weight: 800; src: url(${staticFile("cairo-arabic-800-normal.woff2")}); }
@font-face { font-family: Cairo; font-weight: 700; src: url(${staticFile("cairo-arabic-700-normal.woff2")}); }`;
const row: React.CSSProperties = { display: "flex", alignItems: "center", justifyContent: "center", gap: 50, position: "relative" };
const word: React.CSSProperties = { fontSize: 72, fontWeight: 800, color: t.ink, lineHeight: "110px" };

const Gestures: React.FC = () => (
  <AbsoluteFill style={{ background: t.bg, fontFamily: "Cairo", direction: "rtl", alignItems: "center", justifyContent: "center", gap: 120 }}>
    <style>{fontCss}</style>
    <CircleAround t={t} at={10} w={600} h={130}>
      <div style={{ textAlign: "center" }}><CountUp t={t} to={1483} at={0} suffix=" ريال" size={100} /></div>
    </CircleAround>
    <Underline t={t} at={30} w={420} h={110}>
      <div style={{ ...word, textAlign: "center" }}>مكافأتك</div>
    </Underline>
    <Highlight t={t} at={45} w={560} h={110}>
      <div style={{ ...word, textAlign: "center" }}>من 85% فأعلى</div>
    </Highlight>
    <div style={{ ...row, width: 800, height: 200 }}>
      <Arrow t={t} at={60} x1={700} y1={30} x2={420} y2={150} />
      <div style={{ position: "absolute", left: 80, top: 100, ...word }}>فئتك هنا</div>
    </div>
    <div style={row}>
      <CheckMark t={t} at={80} />
      <div style={{ position: "relative", width: 160, height: 160, display: "grid", placeItems: "center" }}>
        <Sparkle t={t} at={90} />
        <div style={{ fontSize: 90 }}>★</div>
      </div>
      <Pin t={t} at={100} />
      <Emoji kind="heart" t={t} at={110} />
      <Emoji kind="like" t={t} at={116} />
    </div>
  </AbsoluteFill>
);

export const AnnotateDemo = () => <Composition id="AnnotateDemo" component={Gestures} durationInFrames={150} fps={30} width={1080} height={1920} />;
