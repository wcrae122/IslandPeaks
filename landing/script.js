/* 島峰誌 Island Peaks — landing page interactions (no dependencies) */
(function () {
  "use strict";

  const doc = document;
  const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* ---------- Mobile navigation ---------- */
  const navToggle = doc.getElementById("navToggle");
  const navLinks = doc.getElementById("navLinks");

  function setNav(open) {
    if (!navToggle || !navLinks) return;
    navToggle.setAttribute("aria-expanded", String(open));
    navToggle.setAttribute("aria-label", open ? "關閉選單" : "開啟選單");
    navLinks.classList.toggle("is-open", open);
  }

  if (navToggle && navLinks) {
    navToggle.addEventListener("click", function () {
      setNav(navToggle.getAttribute("aria-expanded") !== "true");
    });
    navLinks.querySelectorAll("a").forEach(function (link) {
      link.addEventListener("click", function () { setNav(false); });
    });
    doc.addEventListener("keydown", function (event) {
      if (event.key === "Escape") setNav(false);
    });
    doc.addEventListener("click", function (event) {
      if (!navLinks.classList.contains("is-open")) return;
      if (navLinks.contains(event.target) || navToggle.contains(event.target)) return;
      setNav(false);
    });
  }

  /* ---------- Top scroll progress bar ---------- */
  const scrollBar = doc.getElementById("scrollBar");
  let ticking = false;

  function updateProgress() {
    ticking = false;
    if (!scrollBar) return;
    const root = doc.documentElement;
    const max = root.scrollHeight - window.innerHeight;
    const ratio = max > 0 ? Math.min(Math.max(window.scrollY / max, 0), 1) : 0;
    scrollBar.style.width = (ratio * 100).toFixed(2) + "%";
  }

  window.addEventListener("scroll", function () {
    if (!ticking) {
      ticking = true;
      window.requestAnimationFrame(updateProgress);
    }
  }, { passive: true });
  updateProgress();

  /* ---------- Reveal on scroll (staggered) ---------- */
  const revealItems = Array.from(doc.querySelectorAll(".reveal"));
  if (reduceMotion || !("IntersectionObserver" in window)) {
    revealItems.forEach(function (el) { el.classList.add("is-visible"); });
  } else {
    revealItems.forEach(function (el) {
      const siblings = el.parentElement ? Array.from(el.parentElement.children).filter(function (child) {
        return child.classList.contains("reveal");
      }) : [];
      const index = Math.max(siblings.indexOf(el), 0);
      el.style.transitionDelay = Math.min(index % 6, 5) * 65 + "ms";
    });

    const observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        entry.target.classList.add("is-visible");
        observer.unobserve(entry.target);
      });
    }, { rootMargin: "0px 0px -8% 0px", threshold: 0.08 });

    revealItems.forEach(function (el) { observer.observe(el); });
  }

  /* ---------- Screenshot lightbox ---------- */
  const lightbox = doc.getElementById("lightbox");
  const lightboxImage = doc.getElementById("lightboxImage");
  const lightboxCaption = doc.getElementById("lightboxCaption");
  const lightboxClose = doc.getElementById("lightboxClose");
  let lastFocused = null;

  function openLightbox(button) {
    if (!lightbox || !lightboxImage || !lightboxCaption) return;
    lastFocused = button;
    const full = button.getAttribute("data-full") || "";
    const caption = button.getAttribute("data-caption") || "";
    const thumb = button.querySelector("img");
    lightboxImage.src = full;
    lightboxImage.alt = thumb ? thumb.alt : caption;
    lightboxCaption.textContent = caption;
    lightbox.hidden = false;
    doc.body.style.overflow = "hidden";
    if (lightboxClose) lightboxClose.focus();
  }

  function closeLightbox() {
    if (!lightbox || lightbox.hidden) return;
    lightbox.hidden = true;
    doc.body.style.overflow = "";
    if (lightboxImage) lightboxImage.src = "";
    if (lastFocused && typeof lastFocused.focus === "function") lastFocused.focus();
  }

  doc.querySelectorAll(".shot-card").forEach(function (button) {
    button.addEventListener("click", function () { openLightbox(button); });
  });

  if (lightboxClose) lightboxClose.addEventListener("click", closeLightbox);
  if (lightbox) {
    lightbox.addEventListener("click", function (event) {
      if (event.target === lightbox) closeLightbox();
    });
  }
  doc.addEventListener("keydown", function (event) {
    if (event.key === "Escape") closeLightbox();
  });

  /* ---------- Gently close the mobile nav when resizing to desktop ---------- */
  window.addEventListener("resize", function () {
    if (window.innerWidth > 960) setNav(false);
  });
})();
