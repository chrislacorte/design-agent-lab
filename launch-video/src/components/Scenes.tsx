import React from "react";
import {
  AbsoluteFill,
  interpolate,
  useCurrentFrame,
} from "remotion";
import { colors } from "../theme";
import { CursorLogo } from "./CursorLogo";
import { AnimatedText } from "./AnimatedText";

export const IntroScene: React.FC = () => {
  const frame = useCurrentFrame();

  const bgPulse = interpolate(
    Math.sin(frame / 30),
    [-1, 1],
    [0.98, 1],
  );

  const taglineOpacity = interpolate(frame, [40, 65], [0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  const taglineY = interpolate(frame, [40, 65], [20, 0], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  return (
    <AbsoluteFill
      style={{
        background: `radial-gradient(ellipse at 50% 40%, ${colors.surface} 0%, ${colors.canvas} 70%)`,
        justifyContent: "center",
        alignItems: "center",
        transform: `scale(${bgPulse})`,
      }}
    >
      <div
        style={{
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          gap: 32,
        }}
      >
        <CursorLogo size="lg" />
        <div
          style={{
            opacity: taglineOpacity,
            transform: `translateY(${taglineY}px)`,
            fontFamily: "Inter, system-ui, sans-serif",
            fontSize: 28,
            color: colors.muted,
            letterSpacing: "0.02em",
            textTransform: "uppercase",
            fontWeight: 500,
          }}
        >
          The AI Code Editor
        </div>
      </div>
    </AbsoluteFill>
  );
};

export const EnglishScene: React.FC = () => {
  const frame = useCurrentFrame();

  const globeRotate = interpolate(frame, [0, 120], [0, 15]);

  return (
    <AbsoluteFill
      style={{
        background: colors.canvas,
        justifyContent: "center",
        alignItems: "center",
        padding: 80,
      }}
    >
      <div
        style={{
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          gap: 40,
        }}
      >
        <div
          style={{
            fontSize: 80,
            transform: `rotate(${globeRotate}deg)`,
            filter: "drop-shadow(0 4px 12px rgba(38,37,30,0.1))",
          }}
        >
          🌐
        </div>
        <AnimatedText fontSize={64} delay={8}>
          Work best in{" "}
          <span style={{ color: colors.accent }}>English</span>
        </AnimatedText>
        <AnimatedText
          fontSize={26}
          delay={22}
          color={colors.muted}
          fontWeight={400}
          style={{ maxWidth: 700 }}
        >
          Cursor understands natural language prompts most precisely in English
        </AnimatedText>
      </div>
    </AbsoluteFill>
  );
};
