// Nature Sounds TY (Web) v1.00
// - Home -> Player
// - Hidden long-press area on the Home screen opens a resource hub
// - Soundscapes are synthesized (no external audio files needed)

(() => {
  const VERSION = "v1.00";

  // ---------- DOM ----------
  const content = document.getElementById("content");
  const screenTitle = document.getElementById("screenTitle");
  const screenSubtitle = document.getElementById("screenSubtitle");
  const backBtn = document.getElementById("backBtn");
  const infoBtn = document.getElementById("infoBtn");
  const bottomNav = document.getElementById("bottomNav");
  const hubHomeBtn = document.getElementById("hubHomeBtn");
  const hubHeartBtn = document.getElementById("hubHeartBtn");

  const modal = document.getElementById("modal");
  const modalTitle = document.getElementById("modalTitle");
  const modalDesc = document.getElementById("modalDesc");
  const openLinkBtn = document.getElementById("openLinkBtn");
  const copyLinkBtn = document.getElementById("copyLinkBtn");
  const closeModalBtn = document.getElementById("closeModalBtn");

  const toast = document.getElementById("toast");

  // ---------- Routing ----------
  const ROUTES = {
    HOME: "home",
    PLAYER: "player",
    HUB: "hub",
    RESOURCES: "resources",
    LEARN: "learn"
  };

  const SOUNDS = [
    { id: "rain", label: "Rain", synth: "rain" },
    { id: "ocean", label: "Ocean", synth: "ocean" },
    { id: "forest", label: "Forest", synth: "forest" },
    { id: "waterfall", label: "Waterfall", synth: "waterfall" },
    { id: "whitenoise", label: "White Noise", synth: "white" }
  ];

  // Links you can customize
  const RESOURCES = [
    { label: "Gender Spectrum", color: "pink",
      url: "https://genderspectrum.org/",
      desc: "Education, training, and resources to support gender-diverse kids and teens." },
    { label: "Refuge Restrooms", color: "pink",
      url: "https://www.refugerestrooms.org/",
      desc: "Find safer restrooms for transgender, intersex, and gender nonconforming people." },
    { label: "PFLAG", color: "blue",
      url: "https://pflag.org/",
      desc: "Support for LGBTQ+ people, parents, families, and allies. Local chapters + resources." },
    { label: "Human Rights Campaign", color: "blue",
      url: "https://www.hrc.org/resources/transgender-children-and-youth-understanding-the-basics",
      desc: "A practical overview for families and educators supporting transgender and gender-expansive youth." },
    { label: "LGBTQ+ Centers", color: "pink",
      url: "https://www.lgbtcenters.org/LGBTCenters",
      desc: "Find LGBTQ+ community centers and services by location." },
    { label: "Transgender Law Center", color: "pink",
      url: "https://transgenderlawcenter.org/",
      desc: "Legal resources and advocacy for transgender and gender nonconforming people." }
  ];

  const LEARN = [
    { label: "Gender Identity", color: "blue",
      url: "https://www.genderspectrum.org/articles/understanding-gender",
      desc: "A starting point for understanding gender identity and expression." },
    { label: "Pronouns", color: "blue",
      url: "https://www.genderspectrum.org/articles/pronouns",
      desc: "Why pronouns matter + how to use them respectfully." },
    { label: "The Basics", color: "pink",
      url: "https://www.hrc.org/resources/transgender-children-and-youth-understanding-the-basics",
      desc: "A family-friendly primer on supporting trans kids and teens." },
    { label: "LGBTQ+ History", color: "pink",
      url: "https://www.glsen.org/lgbtq-history",
      desc: "Entry points into LGBTQ+ history + learning resources." },
    { label: "Gender Chart", color: "blue",
      url: "https://www.genderspectrum.org/articles/gender-spectrum",
      desc: "A simple way to visualize sex, gender identity, expression, and attraction as spectra." },
    { label: "GLSEN", color: "blue",
      url: "https://www.glsen.org/",
      desc: "Research and programs for safer, more inclusive schools." }
  ];

  // ---------- Utilities ----------
  function setTitle(title, subtitle = "") {
    screenTitle.textContent = title;
    screenSubtitle.textContent = subtitle;
  }

  let toastTimer = null;
  function showToast(msg) {
    toast.textContent = msg;
    toast.classList.remove("hidden");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toast.classList.add("hidden"), 1800);
  }

  function openLinkModal(item) {
    modalTitle.textContent = item.label;
    modalDesc.textContent = item.desc || "";
    openLinkBtn.href = item.url;
    openLinkBtn.dataset.url = item.url;
    copyLinkBtn.dataset.url = item.url;
    modal.classList.remove("hidden");
  }

  function closeModal() {
    modal.classList.add("hidden");
  }

  // ---------- Web Audio ----------
  let audioCtx = null;
  let masterGain = null;
  let currentGraph = null;
  let isPlaying = false;

  function ensureAudio() {
    if (audioCtx) return;
    audioCtx = new (window.AudioContext || window.webkitAudioContext)();
    masterGain = audioCtx.createGain();
    masterGain.gain.value = 0.7;
    masterGain.connect(audioCtx.destination);
  }

  async function unlockAudio() {
    ensureAudio();
    if (audioCtx.state === "suspended") {
      try { await audioCtx.resume(); } catch {}
    }
  }

  function stopSound() {
    if (currentGraph && typeof currentGraph.stop === "function") currentGraph.stop();
    currentGraph = null;
    isPlaying = false;
  }

  function setVolume(v) {
    ensureAudio();
    masterGain.gain.setTargetAtTime(v, audioCtx.currentTime, 0.03);
  }

  function makeNoiseNode(type = "white") {
    const bufferSize = 2 * (audioCtx.sampleRate || 44100);
    const buffer = audioCtx.createBuffer(1, bufferSize, audioCtx.sampleRate);
    const data = buffer.getChannelData(0);

    if (type === "white") {
      for (let i = 0; i < bufferSize; i++) data[i] = Math.random() * 2 - 1;
    } else if (type === "pink") {
      let b0=0,b1=0,b2=0,b3=0,b4=0,b5=0,b6=0;
      for (let i=0; i<bufferSize; i++) {
        const white = Math.random() * 2 - 1;
        b0 = 0.99886 * b0 + white * 0.0555179;
        b1 = 0.99332 * b1 + white * 0.0750759;
        b2 = 0.96900 * b2 + white * 0.1538520;
        b3 = 0.86650 * b3 + white * 0.3104856;
        b4 = 0.55000 * b4 + white * 0.5329522;
        b5 = -0.7616 * b5 - white * 0.0168980;
        data[i] = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362) * 0.11;
        b6 = white * 0.115926;
      }
    } else {
      for (let i = 0; i < bufferSize; i++) data[i] = Math.random() * 2 - 1;
    }

    const src = audioCtx.createBufferSource();
    src.buffer = buffer;
    src.loop = true;
    return src;
  }

  function startSound(kind) {
    ensureAudio();
    stopSound();

    const out = audioCtx.createGain();
    out.gain.value = 1.0;
    out.connect(masterGain);

    const stoppers = [];
    const stopAll = () => {
      out.gain.setTargetAtTime(0.0001, audioCtx.currentTime, 0.05);
      setTimeout(() => {
        stoppers.forEach(fn => { try { fn(); } catch {} });
        try { out.disconnect(); } catch {}
      }, 250);
    };

    const addStopper = (fn) => stoppers.push(fn);

    if (kind === "rain") {
      const noise = makeNoiseNode("pink");
      const bp = audioCtx.createBiquadFilter();
      bp.type = "bandpass"; bp.frequency.value = 1200; bp.Q.value = 0.6;

      const hp = audioCtx.createBiquadFilter();
      hp.type = "highpass"; hp.frequency.value = 500;

      const g = audioCtx.createGain();
      g.gain.value = 0.65;

      const lfo = audioCtx.createOscillator();
      lfo.type = "sine"; lfo.frequency.value = 0.15;
      const lfoGain = audioCtx.createGain();
      lfoGain.gain.value = 0.18;
      lfo.connect(lfoGain).connect(g.gain);

      noise.connect(bp).connect(hp).connect(g).connect(out);
      noise.start(); lfo.start();

      addStopper(() => noise.stop());
      addStopper(() => lfo.stop());
    }

    if (kind === "ocean") {
      const noise = makeNoiseNode("white");
      const lp = audioCtx.createBiquadFilter();
      lp.type = "lowpass"; lp.frequency.value = 650;

      const g = audioCtx.createGain();
      g.gain.value = 0.35;

      const lfo = audioCtx.createOscillator();
      lfo.type = "sine"; lfo.frequency.value = 0.08;
      const lfoGain = audioCtx.createGain();
      lfoGain.gain.value = 0.22;
      lfo.connect(lfoGain).connect(g.gain);

      noise.connect(lp).connect(g).connect(out);

      const foam = makeNoiseNode("white");
      const hp = audioCtx.createBiquadFilter();
      hp.type = "highpass"; hp.frequency.value = 2500;
      const fg = audioCtx.createGain();
      fg.gain.value = 0.12;
      foam.connect(hp).connect(fg).connect(out);

      noise.start(); foam.start(); lfo.start();

      addStopper(() => noise.stop());
      addStopper(() => foam.stop());
      addStopper(() => lfo.stop());
    }

    if (kind === "forest") {
      const breeze = makeNoiseNode("pink");
      const lp = audioCtx.createBiquadFilter();
      lp.type = "lowpass"; lp.frequency.value = 900;
      const g = audioCtx.createGain();
      g.gain.value = 0.30;
      breeze.connect(lp).connect(g).connect(out);
      breeze.start();
      addStopper(() => breeze.stop());

      let chirpTimer = null;
      const scheduleChirp = () => {
        const t = audioCtx.currentTime + (0.15 + Math.random() * 0.6);
        const o = audioCtx.createOscillator();
        const og = audioCtx.createGain();
        o.type = "sine";
        const f1 = 1800 + Math.random() * 900;
        const f2 = f1 + 600 + Math.random() * 900;
        o.frequency.setValueAtTime(f1, t);
        o.frequency.exponentialRampToValueAtTime(f2, t + 0.09);
        og.gain.setValueAtTime(0.0001, t);
        og.gain.exponentialRampToValueAtTime(0.06 + Math.random() * 0.04, t + 0.015);
        og.gain.exponentialRampToValueAtTime(0.0001, t + 0.12);
        o.connect(og).connect(out);
        o.start(t);
        o.stop(t + 0.14);

        chirpTimer = setTimeout(scheduleChirp, 4000 + Math.random() * 5000);
      };
      chirpTimer = setTimeout(scheduleChirp, 1200 + Math.random()*1200);
      addStopper(() => clearTimeout(chirpTimer));
    }

    if (kind === "waterfall") {
      const rush = makeNoiseNode("white");
      const bp = audioCtx.createBiquadFilter();
      bp.type = "bandpass"; bp.frequency.value = 1200; bp.Q.value = 0.5;
      const g = audioCtx.createGain();
      g.gain.value = 0.52;
      rush.connect(bp).connect(g).connect(out);
      rush.start();
      addStopper(() => rush.stop());

      const rumble = makeNoiseNode("pink");
      const lp = audioCtx.createBiquadFilter();
      lp.type = "lowpass"; lp.frequency.value = 220;
      const rg = audioCtx.createGain();
      rg.gain.value = 0.18;
      rumble.connect(lp).connect(rg).connect(out);
      rumble.start();
      addStopper(() => rumble.stop());
    }

    if (kind === "white") {
      const noise = makeNoiseNode("white");
      const g = audioCtx.createGain();
      g.gain.value = 0.35;
      noise.connect(g).connect(out);
      noise.start();
      addStopper(() => noise.stop());
    }

    currentGraph = { stop: stopAll };
    isPlaying = true;
  }

  // ---------- Screens ----------
  function screenWrap(bgClass, innerHTML) {
    return `<section class="screen ${bgClass}">${innerHTML}</section>`;
  }

  function renderHome() {
    setTitle("Nature Sounds", `Nature Sounds TY (Web) ${VERSION}`);
    backBtn.classList.add("hidden");
    infoBtn.classList.remove("hidden");
    bottomNav.classList.add("hidden");

    const buttons = SOUNDS.map(s => `
      <button class="pillBtn" data-sound="${s.id}">${s.label}</button>
    `).join("");

    content.innerHTML = screenWrap("bgHome", `
      <div class="homeList" aria-label="Sound list">${buttons}</div>
      <div class="homeHint">
        Tip: tap a sound to open the player.
        <br/>Hidden feature: press-and-hold near the bottom of this screen.
      </div>
      <div id="secretZone" style="
        position:absolute; left:0; right:0; bottom:0;
        height:22%;
        background:transparent;
      " aria-hidden="true"></div>
    `);

    content.querySelectorAll("[data-sound]").forEach(btn => {
      btn.addEventListener("click", async () => {
        await unlockAudio();
        goTo(ROUTES.PLAYER, { soundId: btn.dataset.sound });
      });
    });

    attachLongPress(document.getElementById("secretZone"), 900, () => goTo(ROUTES.HUB));
  }

  function renderPlayer(state) {
    const soundId = state?.soundId || "ocean";
    const sound = SOUNDS.find(s => s.id === soundId) || SOUNDS[1];

    setTitle(sound.label, "");
    backBtn.classList.remove("hidden");
    infoBtn.classList.add("hidden");
    bottomNav.classList.add("hidden");

    let bg = "bgOcean";
    if (soundId === "forest") bg = "bgForest";
    if (soundId === "waterfall") bg = "bgWaterfall";
    if (soundId === "rain") bg = "bgHome";
    if (soundId === "whitenoise") bg = "bgWhiteNoise";

    content.innerHTML = screenWrap(bg, `
      <div class="playerStack">
        <h2 class="playerTitle">${sound.label}</h2>

        <button class="playBtn" id="playBtn" aria-label="Play or pause">
          <span class="playIcon" id="playIcon">▶</span>
        </button>

        <div class="sliderWrap" aria-label="Volume">
          <div class="sliderRow">
            <div class="sliderIcon">🔈</div>
            <input id="volSlider" type="range" min="0" max="1" value="0.7" step="0.01" />
            <div class="sliderIcon">🔊</div>
          </div>
        </div>

        <div class="muted" style="text-align:center; max-width:320px;">
          Sounds are generated on-device. Keep this tab open for continuous playback.
        </div>
      </div>

      <div class="playerFooter">
        <button class="cornerBtn cornerLeft" id="backCornerBtn" aria-label="Back">
          <span class="cornerIcon">↩</span>
        </button>
        <button class="cornerBtn cornerRight" id="stopBtn" aria-label="Stop">
          <span class="cornerIcon">⏸</span>
        </button>
      </div>
    `);

    const playBtn = document.getElementById("playBtn");
    const playIcon = document.getElementById("playIcon");
    const stopBtn = document.getElementById("stopBtn");
    const backCornerBtn = document.getElementById("backCornerBtn");
    const volSlider = document.getElementById("volSlider");

    setVolume(parseFloat(volSlider.value));

    const refreshPlayIcon = () => { playIcon.textContent = isPlaying ? "⏸" : "▶"; };

    const togglePlay = async () => {
      await unlockAudio();
      if (!isPlaying) startSound(sound.synth);
      else stopSound();
      refreshPlayIcon();
    };

    (async () => {
      await unlockAudio();
      startSound(sound.synth);
      refreshPlayIcon();
    })();

    playBtn.addEventListener("click", togglePlay);
    stopBtn.addEventListener("click", () => { stopSound(); refreshPlayIcon(); });
    backCornerBtn.addEventListener("click", () => goBack());
    volSlider.addEventListener("input", () => setVolume(parseFloat(volSlider.value)));
  }

  function renderHub() {
    setTitle("You are loved.", "");
    backBtn.classList.add("hidden");
    infoBtn.classList.add("hidden");
    bottomNav.classList.remove("hidden");

    content.innerHTML = screenWrap("bgHub", `
      <div class="hubStack">
        <button class="hubBtn pink" data-hub="talk">Talk to<br/>Someone</button>
        <button class="hubBtn blue" data-hub="resources">Find<br/>Resources</button>
        <button class="hubBtn pink" data-hub="learn">Learn<br/>More</button>
      </div>
    `);

    content.querySelectorAll("[data-hub]").forEach(btn => {
      btn.addEventListener("click", () => {
        const action = btn.dataset.hub;
        if (action === "resources") goTo(ROUTES.RESOURCES);
        if (action === "learn") goTo(ROUTES.LEARN);
        if (action === "talk") {
          openLinkModal({
            label: "Talk to someone",
            url: "https://www.thetrevorproject.org/get-help/",
            desc: "If you or someone you love needs support, The Trevor Project has 24/7 options (chat, text, phone)."
          });
        }
      });
    });
  }

  function renderGrid(title, items) {
    setTitle(title, "");
    backBtn.classList.remove("hidden");
    infoBtn.classList.add("hidden");
    bottomNav.classList.remove("hidden");

    const buttons = items.map(it => `
      <button class="gridBtn ${it.color === "blue" ? "blue" : "pink"}" data-url="${it.url}">
        ${it.label}
      </button>
    `).join("");

    content.innerHTML = screenWrap("bgHub", `
      <div class="grid2" role="list">${buttons}</div>
      <div class="homeHint" style="margin-top:18px;">Tap a tile to view the link.</div>
    `);

    content.querySelectorAll("[data-url]").forEach(btn => {
      btn.addEventListener("click", () => {
        const url = btn.dataset.url;
        const item = items.find(x => x.url === url) || { label: "Link", url, desc: "" };
        openLinkModal(item);
      });
    });
  }

  // ---------- Long press helper ----------
  function attachLongPress(el, ms, onTrigger) {
    let timer = null;

    const start = (ev) => {
      ev.preventDefault?.();
      timer = setTimeout(() => {
        timer = null;
        onTrigger();
        if (navigator.vibrate) navigator.vibrate(18);
        showToast("Hidden menu opened");
      }, ms);
    };
    const cancel = () => {
      if (timer) clearTimeout(timer);
      timer = null;
    };

    el.addEventListener("pointerdown", start);
    el.addEventListener("pointerup", cancel);
    el.addEventListener("pointercancel", cancel);
    el.addEventListener("pointerleave", cancel);

    el.addEventListener("touchstart", start, { passive: false });
    el.addEventListener("touchend", cancel);
    el.addEventListener("touchcancel", cancel);
  }

  // ---------- Navigation ----------
  const historyStack = [];
  let route = ROUTES.HOME;
  let routeState = {};

  function goTo(nextRoute, state = {}) {
    historyStack.push({ route, state: routeState });
    route = nextRoute;
    routeState = state;
    renderRoute();
  }

  function goBack() {
    const prev = historyStack.pop();
    if (!prev) { route = ROUTES.HOME; routeState = {}; }
    else { route = prev.route; routeState = prev.state; }
    renderRoute();
  }

  function renderRoute() {
    if (route !== ROUTES.PLAYER) stopSound();

    if (route === ROUTES.HOME) renderHome();
    if (route === ROUTES.PLAYER) renderPlayer(routeState);
    if (route === ROUTES.HUB) renderHub();
    if (route === ROUTES.RESOURCES) renderGrid("Find Resources", RESOURCES);
    if (route === ROUTES.LEARN) renderGrid("Learn More", LEARN);
  }

  // ---------- Top bar / modal / nav ----------
  backBtn.addEventListener("click", () => goBack());
  infoBtn.addEventListener("click", () => {
    openLinkModal({
      label: "About this remake",
      url: "https://apps.apple.com/us/app/nature-sounds-ty/id1544708974",
      desc: "This is a browser-based remake inspired by the 'Nature Sounds TY' app UI."
    });
  });

  hubHomeBtn.addEventListener("click", () => {
    route = ROUTES.HOME;
    routeState = {};
    historyStack.length = 0;
    renderRoute();
  });

  hubHeartBtn.addEventListener("click", () => {
    route = ROUTES.HUB;
    routeState = {};
    renderRoute();
  });

  closeModalBtn.addEventListener("click", closeModal);
  modal.addEventListener("click", (e) => { if (e.target === modal) closeModal(); });

  copyLinkBtn.addEventListener("click", async () => {
    const url = copyLinkBtn.dataset.url;
    if (!url) return;
    try {
      await navigator.clipboard.writeText(url);
      showToast("Link copied");
    } catch {
      const ta = document.createElement("textarea");
      ta.value = url;
      document.body.appendChild(ta);
      ta.select();
      document.execCommand("copy");
      ta.remove();
      showToast("Link copied");
    }
  });

  // Unlock audio on first interaction
  window.addEventListener("pointerdown", unlockAudio, { once: true });
  window.addEventListener("touchstart", unlockAudio, { once: true });

  renderRoute();
})();
