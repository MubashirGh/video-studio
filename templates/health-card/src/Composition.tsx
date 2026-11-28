import React from "react";
import { AbsoluteFill, Composition, Sequence, staticFile, useVideoConfig } from "remotion";
import { Audio } from "@remotion/media";
import { Checklist, Click, MaskWords, Slam, Stamps, StepBadge, THEME, Whip } from "./Moves";

const fontCss = `
@font-face { font-family: Cairo; font-weight: 400; src: url(${staticFile("cairo-arabic-400-normal.woff2")}); }
@font-face { font-family: Cairo; font-weight: 700; src: url(${staticFile("cairo-arabic-700-normal.woff2")}); }
@font-face { font-family: Cairo; font-weight: 800; src: url(${staticFile("cairo-arabic-800-normal.woff2")}); }`;

const t = THEME;
// Scene timing in seconds: [start, length]. Everything (sounds included) is read from here.
const S = { hook: [0, 3.2], s1: [3.2, 4.4], s2: [7.6, 4.2], s3: [11.8, 4.2], end: [16, 3.5] } as const;
const TOTAL = 19.5;

const Sfx: React.FC<{ src: string; at: number; vol?: number }> = ({ src, at, vol = 1 }) => {
  const { fps } = useVideoConfig();
  return (
    <Sequence from={Math.round(at * fps)} durationInFrames={2 * fps} layout="none">
      <Audio src={staticFile(src)} volume={vol} />
    </Sequence>
  );
};

const Scene: React.FC<{ at: readonly [number, number]; children: React.ReactNode; name: string }> = ({ at, children, name }) => {
  const { fps } = useVideoConfig();
  const dur = Math.round(at[1] * fps);
  return (
    <Sequence name={name} from={Math.round(at[0] * fps)} durationInFrames={dur}>
      <Whip dur={dur} t={t}>{children}</Whip>
    </Sequence>
  );
};

const col: React.CSSProperties = { display: "flex", flexDirection: "column", alignItems: "center", gap: 60, padding: "0 80px", textAlign: "center" };

export const HealthCard: React.FC = () => {
  const { fps } = useVideoConfig();
  return (
    <AbsoluteFill style={{ background: t.bg, fontFamily: "Cairo", direction: "rtl" }}>
      <style>{fontCss}</style>

      <Scene name="hook" at={S.hook}>
        <div style={col}>
          <MaskWords text="للعمّال والمنشآت" t={t} size={60} />
          <Slam text="تجديد الكرت الصحي" t={t} size={104} delay={6} />
          <MaskWords text="في 3 خطوات" t={t} size={84} delay={22} color={t.accent} />
        </div>
      </Scene>

      <Scene name="step1" at={S.s1}>
        <div style={col}>
          <StepBadge n="1" t={t} />
          <MaskWords text="الفحص الطبي والتثقيف الصحي" t={t} size={64} color={t.ink} delay={6} />
          <Checklist t={t} delay={30} gap={18} items={["فحص طبي في مركز معتمد", "اجتياز دورة التثقيف الصحي", "تجهيز الهوية أو الإقامة"]} />
        </div>
      </Scene>

      <Scene name="step2" at={S.s2}>
        <div style={col}>
          <StepBadge n="2" t={t} />
          <MaskWords text="قدّم الطلب عبر منصة بلدي" t={t} size={64} color={t.ink} delay={6} />
          <MaskWords text="الشهادات الصحية ← تجديد" t={t} size={52} delay={14} />
          <Click t={t} label="تجديد الشهادة" done="تم الإرسال ✓" at={Math.round(2 * fps)} />
        </div>
      </Scene>

      <Scene name="step3" at={S.s3}>
        <div style={col}>
          <StepBadge n="3" t={t} />
          <MaskWords text="ادفع الرسوم واطبع الشهادة" t={t} size={64} color={t.ink} delay={6} />
          <Stamps t={t} words={["مدفوع", "معتمد"]} delay={36} gap={16} />
        </div>
      </Scene>

      <Scene name="end" at={S.end}>
        <div style={col}>
          <Slam text="كرتك جاهز ✓" t={t} size={130} delay={4} />
          <MaskWords text="تأكد من الشروط المحدّثة في منصة بلدي" t={t} size={44} delay={24} />
        </div>
      </Scene>

      {/* sound on every visible action; whooshes sit on the cuts */}
      <Sfx src="impact.wav" at={S.hook[0] + 6 / 30} />
      {[S.s1, S.s2, S.s3, S.end].map((s, i) => <Sfx key={i} src="whoosh.wav" at={s[0] - 0.08} vol={0.8} />)}
      {[0, 1, 2].map((i) => <Sfx key={i} src="tick.wav" at={S.s1[0] + (30 + i * 18) / 30} />)}
      <Sfx src="click.wav" at={S.s2[0] + 2} />
      {[0, 1].map((i) => <Sfx key={i} src="stamp.wav" at={S.s3[0] + (36 + 6 + i * 16) / 30} />)}
      <Sfx src="chime.wav" at={S.end[0] + 0.2} vol={0.8} />
    </AbsoluteFill>
  );
};

export const MyComposition = () => (
  <Composition id="HealthCard" component={HealthCard} durationInFrames={Math.round(TOTAL * 30)} fps={30} width={1080} height={1920} />
);
