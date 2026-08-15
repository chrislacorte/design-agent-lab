import React from "react";
import { Composition } from "remotion";
import { LaunchVideo } from "./LaunchVideo";

const FPS = 30;
const INTRO = 90;
const ENGLISH = 120;
const PLUGINS = 240;
const PRODUCTS = 210;
const OUTRO = 150;
const FADE = 15;

const TOTAL =
  INTRO +
  ENGLISH +
  PLUGINS +
  PRODUCTS +
  OUTRO -
  FADE * 4;

export const RemotionRoot: React.FC = () => {
  return (
    <>
      <Composition
        id="CursorLaunch"
        component={LaunchVideo}
        durationInFrames={TOTAL}
        fps={FPS}
        width={1920}
        height={1080}
      />
    </>
  );
};
