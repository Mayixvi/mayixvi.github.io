
import { useEffect, useRef } from "react";

export default function CursorHighlight() {
  const cursorRef = useRef(null);

  useEffect(() => {
    const cursor = cursorRef.current;

    const reducedMotion = window.matchMedia(
      "(prefers-reduced-motion: reduce)"
    ).matches;

    if (reducedMotion) return;

    let mouseX = 0;
    let mouseY = 0;
    let currentX = 0;
    let currentY = 0;
    let visible = false;
    let animationId;

    function move(e) {
      if (e.pointerType === "touch") {
        hide();
        return;
      }

      mouseX = e.clientX;
      mouseY = e.clientY;

      if (!visible) {
        currentX = mouseX;
        currentY = mouseY;
      }

      visible = true;
      cursor.style.opacity = "1";
    }

    function hide() {
      visible = false;
      cursor.style.opacity = "0";
    }

    function animate() {
      currentX += (mouseX - currentX) * 0.18;
      currentY += (mouseY - currentY) * 0.18;

      const world = document.querySelector(
        ".immersive-world"
      );

      const accent = world
        ? getComputedStyle(world)
            .getPropertyValue("--world-accent")
            .trim() || "#e0c38c"
        : "#e0c38c";

      cursor.style.color = accent;

      cursor.style.transform =
        `translate3d(${currentX}px, ${currentY}px, 0)`;

      animationId = requestAnimationFrame(animate);
    }

    window.addEventListener("pointermove", move);
    document.documentElement.addEventListener(
      "pointerleave",
      hide
    );
    window.addEventListener("blur", hide);

    animationId = requestAnimationFrame(animate);

    return () => {
      cancelAnimationFrame(animationId);

      window.removeEventListener("pointermove", move);

      document.documentElement.removeEventListener(
        "pointerleave",
        hide
      );

      window.removeEventListener("blur", hide);
    };
  }, []);

  return (
    <div
      ref={cursorRef}
      aria-hidden="true"
      style={{
        position: "fixed",
        top: 0,
        left: 0,
        width: 0,
        height: 0,
        zIndex: 99999,
        pointerEvents: "none",
        opacity: 0,
        color: "#e0c38c",
        transition: "opacity 0.2s ease, color 0.4s ease",
      }}
    >
      {/* Surrounding glow */}

      <div
        style={{
          position: "absolute",
          width: "130px",
          height: "130px",
          borderRadius: "50%",
          transform: "translate(-50%, -50%)",
          background:
            "radial-gradient(circle, currentColor 0%, transparent 70%)",
          opacity: 0.09,
        }}
      />

      {/* Outer ring */}

      <div
        style={{
          position: "absolute",
          width: "34px",
          height: "34px",
          border: "1px solid currentColor",
          borderRadius: "50%",
          transform: "translate(-50%, -50%)",
          boxShadow:
            "0 0 12px currentColor, inset 0 0 8px rgba(255,255,255,0.03)",
        }}
      />

      {/* Inner glowing point */}

      <div
        style={{
          position: "absolute",
          width: "5px",
          height: "5px",
          borderRadius: "50%",
          background: "#fff8e7",
          transform: "translate(-50%, -50%)",
          boxShadow: "0 0 10px currentColor",
        }}
      />
    </div>
  );
}
