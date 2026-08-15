import React from "react";
import {
  AbsoluteFill,
  interpolate,
  spring,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";
import { colors, fonts } from "../theme";
import { AnimatedText } from "./AnimatedText";
import { FeatureCard } from "./FeatureCard";

export const PluginsScene: React.FC = () => {
  return (
    <AbsoluteFill
      style={{
        background: `linear-gradient(180deg, ${colors.canvas} 0%, ${colors.canvasSoft} 100%)`,
        justifyContent: "center",
        alignItems: "center",
        padding: "0 100px",
      }}
    >
      <div
        style={{
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          gap: 56,
          width: "100%",
        }}
      >
        <AnimatedText fontSize={52} delay={0}>
          Build plugins for{" "}
          <span style={{ color: colors.accent }}>anything</span>
        </AnimatedText>

        <div
          style={{
            display: "flex",
            gap: 28,
            width: "100%",
            maxWidth: 1200,
          }}
        >
          <FeatureCard
            icon="🎬"
            title="Adobe Premiere"
            subtitle="Extend your video editing workflow"
            delay={12}
            accent="#9999FF"
          />
          <FeatureCard
            icon="🧩"
            title="Chrome Extensions"
            subtitle="Ship browser tools in minutes"
            delay={22}
            accent="#4285F4"
          />
          <FeatureCard
            icon="✨"
            title="Framer Plugins"
            subtitle="Supercharge your design system"
            delay={32}
            accent="#0099FF"
          />
        </div>
      </div>
    </AbsoluteFill>
  );
};

export const ProductsScene: React.FC = () => {
  const products = [
    { icon: "📱", title: "Mobile Apps", delay: 8 },
    { icon: "🌐", title: "Web Apps", delay: 18 },
    { icon: "🧩", title: "Chrome Extensions", delay: 28 },
  ];

  return (
    <AbsoluteFill
      style={{
        background: colors.canvas,
        justifyContent: "center",
        alignItems: "center",
        padding: "0 120px",
      }}
    >
      <div
        style={{
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          gap: 64,
          width: "100%",
        }}
      >
        <AnimatedText fontSize={52} delay={0}>
          And so much more
        </AnimatedText>

        <div
          style={{
            display: "flex",
            gap: 32,
            width: "100%",
            justifyContent: "center",
          }}
        >
          {products.map((product) => (
            <ProductPill
              key={product.title}
              icon={product.icon}
              title={product.title}
              delay={product.delay}
            />
          ))}
        </div>

        <AnimatedText
          fontSize={22}
          delay={45}
          color={colors.muted}
          fontWeight={400}
        >
          From idea to production — all in one editor
        </AnimatedText>
      </div>
    </AbsoluteFill>
  );
};

type ProductPillProps = {
  icon: string;
  title: string;
  delay: number;
};

const ProductPill: React.FC<ProductPillProps> = ({ icon, title, delay }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const progress = spring({
    frame: frame - delay,
    fps,
    config: { damping: 14, stiffness: 100 },
  });

  const scale = interpolate(progress, [0, 1], [0.8, 1]);
  const opacity = interpolate(progress, [0, 1], [0, 1]);

  return (
    <div
      style={{
        background: colors.white,
        border: `1px solid ${colors.hairline}`,
        borderRadius: 100,
        padding: "28px 48px",
        display: "flex",
        alignItems: "center",
        gap: 16,
        transform: `scale(${scale})`,
        opacity,
        boxShadow: "0 4px 24px rgba(38, 37, 30, 0.05)",
      }}
    >
      <span style={{ fontSize: 36 }}>{icon}</span>
      <span
        style={{
          fontFamily: fonts.sans,
          fontSize: 32,
          fontWeight: 600,
          color: colors.ink,
          letterSpacing: "-0.02em",
        }}
      >
        {title}
      </span>
    </div>
  );
};
