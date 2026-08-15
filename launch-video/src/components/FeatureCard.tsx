import React from "react";
import {
  interpolate,
  spring,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";
import { colors, fonts } from "../theme";

type FeatureCardProps = {
  icon: string;
  title: string;
  subtitle?: string;
  delay?: number;
  accent?: string;
};

export const FeatureCard: React.FC<FeatureCardProps> = ({
  icon,
  title,
  subtitle,
  delay = 0,
  accent = colors.accent,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const progress = spring({
    frame: frame - delay,
    fps,
    config: { damping: 16, stiffness: 90, mass: 0.7 },
  });

  const y = interpolate(progress, [0, 1], [60, 0]);
  const opacity = interpolate(progress, [0, 1], [0, 1]);
  const scale = interpolate(progress, [0, 1], [0.92, 1]);

  return (
    <div
      style={{
        background: colors.white,
        border: `1px solid ${colors.hairline}`,
        borderRadius: 20,
        padding: "36px 40px",
        minWidth: 280,
        flex: 1,
        transform: `translateY(${y}px) scale(${scale})`,
        opacity,
        boxShadow: "0 8px 32px rgba(38, 37, 30, 0.06)",
        display: "flex",
        flexDirection: "column",
        alignItems: "flex-start",
        gap: 16,
      }}
    >
      <div
        style={{
          width: 56,
          height: 56,
          borderRadius: 14,
          background: `${accent}14`,
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          fontSize: 28,
        }}
      >
        {icon}
      </div>
      <div
        style={{
          fontFamily: fonts.sans,
          fontSize: 28,
          fontWeight: 600,
          color: colors.ink,
          letterSpacing: "-0.02em",
        }}
      >
        {title}
      </div>
      {subtitle && (
        <div
          style={{
            fontFamily: fonts.sans,
            fontSize: 18,
            color: colors.muted,
            lineHeight: 1.4,
          }}
        >
          {subtitle}
        </div>
      )}
    </div>
  );
};
