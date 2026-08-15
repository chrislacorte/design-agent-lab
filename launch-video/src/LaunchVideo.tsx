import React from "react";
import {
  AbsoluteFill,
  Sequence,
  interpolate,
  useCurrentFrame,
} from "remotion";
import { EnglishScene, IntroScene } from "./components/Scenes";
import { OutroScene } from "./components/OutroScene";
import { PluginsScene, ProductsScene } from "./components/ProductsScene";

const FADE_FRAMES = 15;

type FadeWrapperProps = {
  children: React.ReactNode;
  durationInFrames: number;
};

const FadeWrapper: React.FC<FadeWrapperProps> = ({
  children,
  durationInFrames,
}) => {
  const frame = useCurrentFrame();

  const fadeIn = interpolate(frame, [0, FADE_FRAMES], [0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  const fadeOut = interpolate(
    frame,
    [durationInFrames - FADE_FRAMES, durationInFrames],
    [1, 0],
    { extrapolateLeft: "clamp", extrapolateRight: "clamp" },
  );

  const opacity = Math.min(fadeIn, fadeOut);

  return (
    <AbsoluteFill style={{ opacity }}>
      {children}
    </AbsoluteFill>
  );
};

export const LaunchVideo: React.FC = () => {
  const INTRO = 90;
  const ENGLISH = 120;
  const PLUGINS = 240;
  const PRODUCTS = 210;
  const OUTRO = 150;

  let offset = 0;

  const scenes = [
    { component: <IntroScene />, duration: INTRO },
    { component: <EnglishScene />, duration: ENGLISH },
    { component: <PluginsScene />, duration: PLUGINS },
    { component: <ProductsScene />, duration: PRODUCTS },
    { component: <OutroScene />, duration: OUTRO },
  ];

  return (
    <AbsoluteFill style={{ backgroundColor: "#f7f7f4" }}>
      {scenes.map((scene, i) => {
        const from = offset;
        offset += scene.duration - (i < scenes.length - 1 ? FADE_FRAMES : 0);

        return (
          <Sequence
            key={i}
            from={from}
            durationInFrames={scene.duration}
            layout="none"
          >
            <FadeWrapper durationInFrames={scene.duration}>
              {scene.component}
            </FadeWrapper>
          </Sequence>
        );
      })}
    </AbsoluteFill>
  );
};
