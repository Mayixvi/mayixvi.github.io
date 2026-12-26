
import { useEffect, useRef } from "react";

export default function ParticleBackground() {
  const canvasRef = useRef(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    const ctx = canvas.getContext("2d");

    if (!ctx) return;

    let width;
    let height;
    let particles = [];
    let animationId;
    let mouseActive = false;

    const reducedMotion = window.matchMedia(
      "(prefers-reduced-motion: reduce)"
    ).matches;

    const mouse = {
      x: 0,
      y: 0,
    };

    function resize() {
      width = window.innerWidth;
      height = window.innerHeight;

      const dpr = Math.min(
        window.devicePixelRatio || 1,
        2
      );

      canvas.width = width * dpr;
      canvas.height = height * dpr;

      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const count = Math.min(
        150,
        Math.max(45, Math.floor(width / 10))
      );

      particles = Array.from(
        { length: count },
        () => ({
          x: Math.random() * width,
          y: Math.random() * height,
          size: Math.random() * 2 + 0.5,
          speed: Math.random() * 0.35 + 0.1,
          opacity: Math.random() * 0.45 + 0.15,
          depth: Math.random(),
          phase: Math.random() * Math.PI * 2,
          pixel: Math.random() > 0.8,
        })
      );

      if (reducedMotion) draw(0);
    }

    function handleMouse(e) {
      if (e.pointerType === "touch") {
        mouseActive = false;
        return;
      }

      mouse.x = e.clientX;
      mouse.y = e.clientY;
      mouseActive = true;
    }

    function hideMouse() {
      mouseActive = false;
    }

    function draw(time) {
      ctx.clearRect(0, 0, width, height);

      particles.forEach((p) => {
        if (!reducedMotion) {
          p.y -= p.speed;

          p.x += Math.sin(
            time * 0.0004 + p.phase
          ) * 0.15;
        }

        if (p.y < -10) {
          p.y = height + 10;
          p.x = Math.random() * width;
        }

        if (p.x > width + 10) p.x = -10;
        if (p.x < -10) p.x = width + 10;

        let x = p.x;
        let y = p.y;

        // Mouse-responsive depth

        if (mouseActive && !reducedMotion) {
          x +=
            (mouse.x - width / 2) *
            p.depth *
            0.025;

          y +=
            (mouse.y - height / 2) *
            p.depth *
            0.025;
        }

        const pulse =
          0.75 +
          Math.sin(time * 0.001 + p.phase) * 0.25;

        const alpha = p.opacity * pulse;

        ctx.fillStyle =
          `rgba(224, 195, 140, ${alpha})`;

        ctx.shadowColor = "#d9bc86";
        ctx.shadowBlur = p.size * 2;

        if (p.pixel) {
          ctx.fillRect(
            x,
            y,
            p.size * 1.4,
            p.size * 1.4
          );
        } else {
          ctx.beginPath();

          ctx.arc(
            x,
            y,
            p.size,
            0,
            Math.PI * 2
          );

          ctx.fill();
        }
      });

      ctx.shadowBlur = 0;
    }

    function animate(time) {
      draw(time);

      animationId =
        requestAnimationFrame(animate);
    }

    resize();

    window.addEventListener("resize", resize);

    if (!reducedMotion) {
      window.addEventListener(
        "pointermove",
        handleMouse
      );

      document.documentElement.addEventListener(
        "pointerleave",
        hideMouse
      );

      window.addEventListener("blur", hideMouse);

      animationId =
        requestAnimationFrame(animate);
    }

    return () => {
      cancelAnimationFrame(animationId);

      window.removeEventListener("resize", resize);

      window.removeEventListener(
        "pointermove",
        handleMouse
      );

      document.documentElement.removeEventListener(
        "pointerleave",
        hideMouse
      );

      window.removeEventListener("blur", hideMouse);
    };
  }, []);

  return (
    <canvas
      ref={canvasRef}
      aria-hidden="true"
      className="particle-background"
      style={{
        position: "fixed",
        top: 0,
        left: 0,
        width: "100vw",
        height: "100vh",
        pointerEvents: "none",
        zIndex: 50,
        background: "transparent",
      }}
    />
  );
}
