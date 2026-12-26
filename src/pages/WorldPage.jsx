
import { useState } from "react";
import "./WorldPage.css";

const styles = [
  {
    id: "pixel",
    name: "Pixel",
    number: "01",
    accent: "#e9bd78",
    description: "Where imagination begins."
  },
  {
    id: "snow",
    name: "Snowy 3D",
    number: "02",
    accent: "#a8dcff",
    description: "A world shaped by geometry."
  },
  {
    id: "wireframe",
    name: "Wireframe",
    number: "03",
    accent: "#65e6ba",
    description: "Beyond what meets the eye."
  },
  {
    id: "cinematic",
    name: "Cinematic",
    number: "04",
    accent: "#e6a478",
    description: "Bringing worlds to life."
  }
];

export default function WorldPage({ openPage }) {
  const [activeStyle, setActiveStyle] = useState("pixel");

  const currentStyle = styles.find(
    (style) => style.id === activeStyle
  );

  return (
    <div
      className={`immersive-world theme-${activeStyle}`}
      style={{
        "--world-accent": currentStyle.accent
      }}
    >
      {/* Environment */}

      <div className="world-environment" />

      <div className="world-overlay" />

      {/* Navigation */}

      <header className="world-navbar">

        <button
          className="world-logo"
          onClick={() => openPage("home")}
        >
          M / TG
        </button>

        <nav>
          <button onClick={() => openPage("home")}>
            Home
          </button>

          <button onClick={() => openPage("games")}>
            Games
          </button>

          <button onClick={() => openPage("shaders")}>
            Shaders
          </button>

          <button onClick={() => openPage("3d-art")}>
            3D Art
          </button>

          <button onClick={() => openPage("toolkit")}>
            Toolkit
          </button>

          <button onClick={() => openPage("about")}>
            About
          </button>

          <button onClick={() => openPage("resume")}>
            Resume
          </button>

          <button onClick={() => openPage("contact")}>
            Contact
          </button>
        </nav>

      </header>

      {/* Main Content */}

      <main className="world-main">

        <div className="world-intro">

          <p className="world-eyebrow">
            FROM PIXELS TO WORLDS
          </p>

          <h1>
            TECHNICAL ARTIST
            <span> &amp; </span>
            <strong>GAME DESIGNER</strong>
          </h1>

          <p className="world-description">
            One world. Four visual experiences.
          </p>

          <p
            className="world-style-description"
            key={activeStyle}
          >
            {currentStyle.description}
          </p>

        </div>

      </main>

      {/* Art Style Selector */}

      <div className="world-controls">

        <p className="world-control-label">
          CHOOSE YOUR VISUAL EXPERIENCE
        </p>

        <div className="world-style-selector">

          {styles.map((style) => (
            <button
              key={style.id}
              className={
                activeStyle === style.id
                  ? "world-style-button active"
                  : "world-style-button"
              }
              aria-pressed={activeStyle === style.id}
              onClick={() => setActiveStyle(style.id)}
            >
              <span className="world-style-number">
                {style.number}
              </span>

              {style.name}

              <span className="world-style-dot" />
            </button>
          ))}

        </div>

      </div>

      {/* Footer */}

      <footer className="world-footer">

        <span>ART × CODE × PLAY</span>

        <span>
          {currentStyle.number} / 04 — {currentStyle.name}
        </span>

        <button onClick={() => openPage("home")}>
          ← Back to Home
        </button>

      </footer>

    </div>
  );
}
