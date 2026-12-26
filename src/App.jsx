
import { lazy, Suspense, useState } from "react";

import {
  Gamepad2,
  Layers3,
  Box,
  FileText,
  ArrowUpRight,
  ArrowRight,
  Code,
  Briefcase,
  Mail,
  Sparkles,
  X,
} from "lucide-react";

import ParticleBackground from "./components/ParticleBackground";
import WorldPage from "./pages/WorldPage";

import "./App.css";

// Loaded only when someone opens it, because Three.js is a big download.
const ShadersPage = lazy(() => import("./pages/ShadersPage"));

const categories = [
  {
    id: "games",
    title: "Games",
    description: "Play. Explore. Experience.",
    icon: Gamepad2,
  },
  {
    id: "shaders",
    title: "Shaders",
    description: "Beyond the surface.",
    icon: Layers3,
  },
  {
    id: "3d-art",
    title: "3D Art",
    description: "Bringing imagination to form.",
    icon: Box,
  },
  {
    id: "vfx",
    title: "Visual Effects",
    description: "Making magic in real time.",
    icon: Sparkles,
  },
];

function App() {
  const [activePage, setActivePage] = useState("home");

  const openPage = (page) => {
    setActivePage(page);

    window.scrollTo({
      top: 0,
      behavior: "instant",
    });
  };

  const selectedCategory = categories.find(
    (category) => category.id === activePage
  );

  // SCREEN 2 — IMMERSIVE WORLD

  if (activePage === "world") {
    return <WorldPage openPage={openPage} />;
  }

  // SCREEN 1 — MAIN PORTFOLIO

  return (
    <div className="portfolio">

      {/* Background */}

      <div className="portfolio-background" />

      <ParticleBackground />

      {/* Navigation */}

      <header className="navbar">

        <button
          className="logo"
          onClick={() => openPage("home")}
        >
          M <span>/</span> TG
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

          <button onClick={() => openPage("contact")}>
            Contact
          </button>

        </nav>

      </header>

      {activePage === "home" ? (

        <main className="home-page">

          {/* Hero Section */}

          <section className="hero">

            <div className="hero-content">

              <div className="eyebrow">
                HEY, I'M
              </div>

              <h1 className="portfolio-name">
                Meghana <span>TG.</span>
              </h1>

              <div className="professional-title">

                TECHNICAL ARTIST

                <span> / </span>

                GAME DESIGNER

              </div>

              <p className="hero-description">

                Creating games, exploring technology,
                and turning imagination into playable
                worlds.

              </p>

              {/* Main Buttons */}

              <div className="hero-actions">

                <button
                  className="btn primary"
                  onClick={() => openPage("world")}
                >
                  Dive In
                  <ArrowRight size={18} />
                </button>

                <button
                  className="btn secondary"
                  onClick={() => openPage("games")}
                >
                  <Gamepad2 size={18} />
                  Games
                </button>

                <button
                  className="btn secondary"
                  onClick={() => openPage("shaders")}
                >
                  <Layers3 size={18} />
                  Shaders
                </button>

                <button
                  className="btn secondary"
                  onClick={() => openPage("3d-art")}
                >
                  <Box size={18} />
                  3D Art
                </button>

                <button
                  className="btn secondary"
                  onClick={() => openPage("resume")}
                >
                  <FileText size={18} />
                  Resume / CV
                </button>

              </div>

              {/* Social Links */}

              <div className="social-links">

                <a
                  href="https://github.com/mayixvi"
                  target="_blank"
                  rel="noopener noreferrer"
                >
                  <Code size={16} />
                  GitHub
                  <ArrowUpRight size={12} />
                </a>

                <button
                  onClick={() => openPage("contact")}
                >
                  <Briefcase size={16} />
                  LinkedIn
                </button>

                <button
                  onClick={() => openPage("contact")}
                >
                  <Mail size={16} />
                  Email
                </button>

              </div>

            </div>

          </section>

          {/* Featured Work */}

          <section className="featured">

            <div className="section-heading">

              <h2>Featured Work</h2>

              <div className="heading-line" />

              <span>04 / HIGHLIGHTS</span>

            </div>

            <div className="featured-grid">

              {categories.map((category, index) => {

                const Icon = category.icon;

                return (

                  <button
                    key={category.id}
                    className={`featured-card ${category.id}`}
                    onClick={() => openPage(category.id)}
                  >

                    <div className="card-preview">

                      <span className="card-number">
                        0{index + 1}
                      </span>

                      <Icon
                        size={64}
                        strokeWidth={1}
                      />

                    </div>

                    <div className="card-content">

                      <h3>{category.title}</h3>

                      <p>{category.description}</p>

                      <div className="card-footer">

                        <span>Explore Work</span>

                        <ArrowUpRight size={18} />

                      </div>

                    </div>

                  </button>

                );

              })}

            </div>

          </section>

          {/* Footer */}

          <footer className="home-footer">

            <span>FROM PIXELS TO WORLDS</span>

            <span>ART × CODE × PLAY</span>

          </footer>

        </main>

      ) : activePage === "shaders" ? (

        <Suspense fallback={null}>
          <ShadersPage openPage={openPage} />
        </Suspense>

      ) : (

        /* Internal Pages */

        <main className="category-page">

          <button
            className="close-page"
            onClick={() => openPage("home")}
            aria-label="Return to homepage"
          >
            <X size={24} />
          </button>

          {selectedCategory ? (

            <section>

              <h1>{selectedCategory.title}</h1>

              <p>{selectedCategory.description}</p>

            </section>

          ) : activePage === "toolkit" ? (

            <section>

              <Code size={48} />

              <h1>Toolkit</h1>

              <p>
                Interactive experiments and creative tools.
              </p>

            </section>

          ) : activePage === "resume" ? (

            <section>

              <FileText size={48} />

              <h1>Resume / CV</h1>

              <p>
                Resume viewer will be added here.
              </p>

            </section>

          ) : activePage === "about" ? (

            <section>

              <h1>About Me</h1>

              <p>
                Technical Artist & Game Designer
              </p>

            </section>

          ) : (

            <section>

              <h1>Contact</h1>

              <p>
                Let's create something together.
              </p>

            </section>

          )}

          <button
            className="btn secondary"
            onClick={() => openPage("home")}
          >
            Back to Home
          </button>

        </main>

      )}

    </div>
  );
}

export default App;
