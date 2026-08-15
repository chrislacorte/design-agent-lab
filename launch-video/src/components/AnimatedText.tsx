import React from "react";
import {
  interpolate,
  spring,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";
import { colors, fonts } from "../theme";

type AnimatedTextProps = {
  children: React.ReactNode;
  delay?: number;
  fontSize?: number;
  color?: string;
  fontWeight?: number;
  letterSpacing?: string;
  style?: React.CSSProperties;
};

export const AnimatedText: React.FC<AnimatedTextProps> = ({
  children,
  delay = 0,
  fontSize = 56,
  color = colors.ink,
  fontWeight = 500,
  letterSpacing = "-0.03em",
  style,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const progress = spring({
    frame: frame - delay,
    fps,
    config: { damping: 18, stiffness: 100 },
  });

  const y = interpolate(progress, [0, 1], [40, 0]);
  const opacity = interpolate(progress, [0, 1], [0, 1]);

  return (
    <div
      style={{
        fontFamily: fonts.sans,
        fontSize,
        fontWeight,
        color,
        letterSpacing,
        lineHeight: 1.15,
        transform: `translateY(${y}px)`,
        opacity,
        textAlign: "center",
        ...style,
      }}
    >
      {children}
    </div>
  );
};
