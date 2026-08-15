import React from "react";
import {
  AbsoluteFill,
  interpolate,
  spring,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";
import { colors, fonts } from "../theme";
import { CursorLogo } from "./CursorLogo";

export const OutroScene: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const logoProgress = spring({
    frame,
    fps,
    config: { damping: 16, stiffness: 90 },
  });

  const textProgress = spring({
    frame: frame - 15,
    fps,
    config: { damping: 18, stiffness: 80 },
  });

  const ctaProgress = spring({
    frame: frame - 35,
    fps,
    config: { damping: 16, stiffness: 100 },
  });

  const logoScale = interpolate(logoProgress, [0, 1], [0.9, 1]);
  const logoOpacity = interpolate(logoProgress, [0, 1], [0, 1]);

  const textY = interpolate(textProgress, [0, 1], [30, 0]);
  const textOpacity = interpolate(textProgress, [0, 1], [0, 1]);

  const ctaScale = interpolate(ctaProgress, [0, 1], [0.85, 1]);
  const ctaOpacity = interpolate(ctaProgress, [0, 1], [0, 1]);

  return (
    <AbsoluteFill
      style={{
        background: `radial-gradient(ellipse at 50% 50%, ${colors.inkDeep} 0%, ${colors.ink} 100%)`,
        justifyContent: "center",
        alignItems: "center",
      }}
    >
      <div
        style={{
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          gap: 48,
        }}
      >
        <div
          style={{
            transform: `scale(${logoScale})`,
            opacity: logoOpacity,
            filter: "brightness(10)",
          }}
        >
          <CursorLogo size="lg" />
        </div>

        <div
          style={{
            transform: `translateY(${textY}px)`,
            opacity: textOpacity,
            textAlign: "center",
            maxWidth: 900,
          }}
        >
          <div
            style={{
              fontFamily: fonts.sans,
              fontSize: 56,
              fontWeight: 500,
              color: colors.canvas,
              letterSpacing: "-0.03em",
              lineHeight: 1.2,
            }}
          >
            Build anything.
            <br />
            Ship everything.
          </div>
        </div>

        <div
          style={{
            transform: `scale(${ctaScale})`,
            opacity: ctaOpacity,
            background: colors.accent,
            color: colors.white,
            fontFamily: fonts.sans,
            fontSize: 22,
            fontWeight: 500,
            padding: "16px 40px",
            borderRadius: 100,
            letterSpacing: "-0.01em",
            boxShadow: `0 8px 32px ${colors.accent}55`,
          }}
        >
          cursor.com
        </div>
      </div>
    </AbsoluteFill>
  );
};
