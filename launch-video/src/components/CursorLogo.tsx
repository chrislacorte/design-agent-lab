import React from "react";
import { interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { colors, fonts } from "../theme";

type CursorLogoProps = {
  size?: "sm" | "lg";
  showWordmark?: boolean;
};

export const CursorLogo: React.FC<CursorLogoProps> = ({
  size = "lg",
  showWordmark = true,
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const scale = spring({
    frame,
    fps,
    config: { damping: 14, stiffness: 120, mass: 0.8 },
  });

  const cubeSize = size === "lg" ? 72 : 48;
  const fontSize = size === "lg" ? 64 : 42;

  return (
    <div
      style={{
        display: "flex",
        alignItems: "center",
        gap: size === "lg" ? 20 : 14,
        transform: `scale(${interpolate(scale, [0, 1], [0.85, 1])})`,
        opacity: interpolate(scale, [0, 1], [0, 1]),
      }}
    >
      <svg
        width={cubeSize}
        height={cubeSize}
        viewBox="0 0 64 64"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
      >
        <path
          d="M32 4L56 18V46L32 60L8 46V18L32 4Z"
          fill={colors.ink}
        />
        <path
          d="M32 4L56 18L32 32L8 18L32 4Z"
          fill={colors.inkDeep}
          opacity={0.85}
        />
        <path
          d="M8 18V46L32 60V32L8 18Z"
          fill="#3d3c36"
        />
        <path
          d="M56 18V46L32 60V32L56 18Z"
          fill="#4a4840"
        />
        <path
          d="M32 32L56 18L32 4L8 18L32 32Z"
          fill={colors.accent}
          opacity={0.9}
        />
      </svg>
      {showWordmark && (
        <span
          style={{
            fontFamily: fonts.sans,
            fontSize,
            fontWeight: 500,
            color: colors.ink,
            letterSpacing: "-0.03em",
          }}
        >
          Cursor
        </span>
      )}
    </div>
  );
};
