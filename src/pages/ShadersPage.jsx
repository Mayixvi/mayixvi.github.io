import { useMemo, useRef, useState } from "react";
import { ArrowLeft, Camera, Pause, Play } from "lucide-react";

import ShaderCanvas from "../components/ShaderCanvas";
import superBengaluru from "../shaders/superBengaluru.glsl?raw";
import hungryBlob from "../shaders/hungryBlob.glsl?raw";

import "./ShadersPage.css";

// "#5cdb6b" -> [0.36, 0.86, 0.42], the form shaders use for colours
function hexToRgb(hex) {
  return [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255);
}

function ShaderPiece({
  title,
  description,
  techniques,
  fileName,
  controls,
  ...canvasProps
}) {
  const canvas = useRef(null);

  const [playing, setPlaying] = useState(
    () => !window.matchMedia("(prefers-reduced-motion: reduce)").matches
  );

  return (
    <article className="shader-piece">

      <ShaderCanvas ref={canvas} playing={playing} {...canvasProps} />

      <div className="shader-toolbar">

        {controls}

        <div className="shader-buttons">

          <button
            className="btn secondary"
            onClick={() => setPlaying(!playing)}
          >
            {playing ? <Pause size={16} /> : <Play size={16} />}
            {playing ? "Pause" : "Play"}
          </button>

          <button
            className="btn secondary"
            onClick={() =>
              canvas.current.savePicture(fileName, 1920, 1080)
            }
          >
            <Camera size={16} />
            Save picture
          </button>

        </div>

      </div>

      <div className="shader-text">

        <h2>{title}</h2>

        <div>
          <p>{description}</p>
          <p className="shader-techniques">{techniques}</p>
        </div>

      </div>

    </article>
  );
}

export default function ShadersPage({ openPage }) {
  const [rain, setRain] = useState(1);
  const [color, setColor] = useState("#5cdb6b");

  const cityUniforms = useMemo(() => ({ uRain: rain }), [rain]);
  const blobUniforms = useMemo(() => ({ uColor: hexToRgb(color) }), [color]);

  return (
    <main className="shaders-page">

      <button
        className="shaders-back"
        onClick={() => openPage("home")}
      >
        <ArrowLeft size={16} />
        Back to Home
      </button>

      <h1>Shaders</h1>

      <p className="shaders-intro">
        Two live pieces, drawn entirely by code. Move your mouse over them.
      </p>

      <ShaderPiece
        title="Super Bengaluru"
        description="A monsoon evening in the city: an auto rickshaw, the metro and pink trumpet trees, all mirrored in a wet road."
        techniques="Wet road reflections, rain ripples, 2D distance shapes, layered noise"
        fileName="super-bengaluru.png"
        label="An auto rickshaw driving through a rainy Bengaluru evening"
        poster="/images/super-bengaluru.jpg"
        fragmentShader={superBengaluru}
        startTime={17}
        uniforms={cityUniforms}
        controls={
          <label className="shader-control">
            Rain
            <input
              type="range"
              min="0"
              max="1"
              step="0.01"
              value={rain}
              onChange={(e) => setRain(Number(e.target.value))}
            />
          </label>
        }
      />

      <ShaderPiece
        title="Hungry Blob"
        description="A jelly creature that watches its snacks, swallows them whole and lets them dissolve in its belly."
        techniques="Ray marching, smooth blending, light passing through jelly, procedural animation"
        fileName="hungry-blob.png"
        label="A round jelly creature eating floating snacks"
        poster="/images/hungry-blob.jpg"
        fragmentShader={hungryBlob}
        startTime={4.6}
        uniforms={blobUniforms}
        controls={
          <label className="shader-control">
            Blob colour
            <input
              type="color"
              value={color}
              onChange={(e) => setColor(e.target.value)}
            />
          </label>
        }
      />

    </main>
  );
}
