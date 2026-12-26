import { useEffect, useImperativeHandle, useRef, useState } from "react";
import * as THREE from "three";

// Draws one shader on a flat rectangle that fills the canvas.
//
// fragmentShader  the shader code (a .glsl file from src/shaders)
// uniforms        settings sent to the shader, such as { uRain: 1 }
// startTime       which moment of the animation to start from, in seconds
// playing         false freezes the picture
// poster          picture shown if the visitor's browser can't run shaders

const vertexShader = `
  attribute vec3 position;
  void main() {
    gl_Position = vec4(position.xy, 0.0, 1.0);
  }
`;

export default function ShaderCanvas({
  ref,
  fragmentShader,
  uniforms,
  startTime,
  playing,
  poster,
  label,
}) {
  const canvasRef = useRef(null);
  const sceneRef = useRef(null);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    const canvas = canvasRef.current;
    let renderer;

    try {
      renderer = new THREE.WebGLRenderer({ canvas });
    } catch {
      // Only runs when the browser has no WebGL, so there is nothing to draw.
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setFailed(true);
      return;
    }

    const material = new THREE.RawShaderMaterial({
      vertexShader,
      fragmentShader,
      uniforms: {
        uResolution: { value: new THREE.Vector2() },
        uTime: { value: startTime },
        uPointer: { value: new THREE.Vector2() },
      },
    });

    // One big triangle that covers the whole canvas
    const geometry = new THREE.BufferGeometry();
    geometry.setAttribute(
      "position",
      new THREE.Float32BufferAttribute([-1, -1, 0, 3, -1, 0, -1, 3, 0], 3)
    );

    const mesh = new THREE.Mesh(geometry, material);
    mesh.frustumCulled = false;

    const scene = new THREE.Scene();
    scene.add(mesh);

    const camera = new THREE.Camera();
    const pointerTarget = new THREE.Vector2();

    let quality = Math.min(window.devicePixelRatio || 1, 1.5);
    let animationId = 0;
    let lastFrame = 0;
    let slowFrames = 0;
    let isPlaying = false;
    let isVisible = false;

    function render() {
      renderer.render(scene, camera);
    }

    function resize() {
      const width = Math.max(1, Math.round(canvas.clientWidth * quality));
      const height = Math.max(1, Math.round(canvas.clientHeight * quality));

      renderer.setSize(width, height, false);
      material.uniforms.uResolution.value.set(width, height);
      render();
    }

    function animate(now) {
      const seconds = (now - lastFrame) / 1000;
      lastFrame = now;

      material.uniforms.uTime.value += Math.min(seconds, 0.1);
      material.uniforms.uPointer.value.lerp(pointerTarget, 0.06);

      // On slower computers, draw fewer pixels to keep it smooth.
      slowFrames = seconds > 0.03 ? slowFrames + 1 : Math.max(0, slowFrames - 1);

      if (slowFrames > 25 && quality > 0.45) {
        quality *= 0.75;
        slowFrames = 0;
        resize();
      } else {
        render();
      }

      animationId = requestAnimationFrame(animate);
    }

    // Only animate while playing and on screen.
    function update() {
      cancelAnimationFrame(animationId);

      if (isPlaying && isVisible) {
        lastFrame = performance.now();
        animationId = requestAnimationFrame(animate);
      }
    }

    function movePointer(e) {
      const box = canvas.getBoundingClientRect();

      pointerTarget.set(
        ((e.clientX - box.left) / box.width) * 2 - 1,
        1 - ((e.clientY - box.top) / box.height) * 2
      );
    }

    function centrePointer() {
      pointerTarget.set(0, 0);
    }

    const resizeObserver = new ResizeObserver(resize);
    resizeObserver.observe(canvas);

    const visibilityObserver = new IntersectionObserver(([entry]) => {
      isVisible = entry.isIntersecting;
      update();
    });
    visibilityObserver.observe(canvas);

    canvas.addEventListener("pointermove", movePointer);
    canvas.addEventListener("pointerleave", centrePointer);

    sceneRef.current = {
      setPlaying(value) {
        isPlaying = value;
        update();
      },

      setUniforms(values) {
        for (const [name, value] of Object.entries(values)) {
          material.uniforms[name] = { value };
        }

        material.uniformsNeedUpdate = true;
        render();
      },

      // Draws the current moment at full size and downloads it as a PNG.
      savePicture(fileName, width, height) {
        renderer.setSize(width, height, false);
        material.uniforms.uResolution.value.set(width, height);
        render();

        canvas.toBlob((blob) => {
          if (!blob) return;

          const link = document.createElement("a");
          link.href = URL.createObjectURL(blob);
          link.download = fileName;
          link.click();
          setTimeout(() => URL.revokeObjectURL(link.href), 1000);
        }, "image/png");

        resize();
      },
    };

    return () => {
      cancelAnimationFrame(animationId);
      resizeObserver.disconnect();
      visibilityObserver.disconnect();
      canvas.removeEventListener("pointermove", movePointer);
      canvas.removeEventListener("pointerleave", centrePointer);
      sceneRef.current = null;
      geometry.dispose();
      material.dispose();
      renderer.dispose();
    };
  }, [fragmentShader, startTime]);

  useEffect(() => {
    sceneRef.current?.setUniforms(uniforms);
  }, [uniforms]);

  useEffect(() => {
    sceneRef.current?.setPlaying(playing);
  }, [playing]);

  useImperativeHandle(ref, () => ({
    savePicture: (...args) => sceneRef.current?.savePicture(...args),
  }));

  if (failed) {
    return <img className="shader-canvas" src={poster} alt={label} />;
  }

  return (
    <canvas
      ref={canvasRef}
      className="shader-canvas"
      role="img"
      aria-label={label}
    />
  );
}
