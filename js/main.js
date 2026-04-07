/* ============================================================
   S K Engineering Works — Main JavaScript
   ============================================================ */

document.addEventListener('DOMContentLoaded', () => {

  /* ---------- Navbar scroll effect ---------- */
  const navbar = document.querySelector('.navbar');
  const backTop = document.querySelector('.back-top');

  window.addEventListener('scroll', () => {
    if (window.scrollY > 50) {
      navbar?.classList.add('scrolled');
      backTop?.classList.add('visible');
    } else {
      navbar?.classList.remove('scrolled');
      backTop?.classList.remove('visible');
    }
  });

  /* ---------- Back to top ---------- */
  backTop?.addEventListener('click', () => {
    window.scrollTo({ top: 0, behavior: 'smooth' });
  });

  /* ---------- Hamburger / Mobile Nav ---------- */
  const hamburger = document.querySelector('.hamburger');
  const mobileNav = document.querySelector('.mobile-nav');

  hamburger?.addEventListener('click', () => {
    hamburger.classList.toggle('open');
    mobileNav?.classList.toggle('open');
  });

  // Close mobile nav on link click
  mobileNav?.querySelectorAll('a').forEach(link => {
    link.addEventListener('click', () => {
      hamburger?.classList.remove('open');
      mobileNav?.classList.remove('open');
    });
  });

  /* ---------- Active nav link ---------- */
  const path = window.location.pathname.replace(/\\/g, '/');
  const currentPage = path.split('/').pop() || 'index.html';
  const onWindowsCatalog = /\/windows\/page\/\d+\.html$/i.test(path);
  const onGatesCatalog = /\/gates\/page\/\d+\.html$/i.test(path)
    || /\/gates\/(boundary|garage|security|other)\/page\/\d+\.html$/i.test(path);
  document.querySelectorAll('.nav-links a, .mobile-nav a').forEach(link => {
    const href = (link.getAttribute('href') || '').replace(/\\/g, '/');
    let match = href === currentPage || (currentPage === '' && href === 'index.html');
    if (!match && onWindowsCatalog && /^\d+\.html$/.test(href)) {
      match = true;
    }
    if (!match && onGatesCatalog && (/^\d+\.html$/.test(href) || /(^|\/)page\/\d+\.html$/.test(href) || /gates\/page\/\d+\.html/.test(href))) {
      match = true;
    }
    if (match) {
      link.classList.add('active');
    }
  });

  /* ---------- Scroll Reveal ---------- */
  const revealEls = document.querySelectorAll('.reveal');
  if (revealEls.length) {
    const revealObserver = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('visible');
          revealObserver.unobserve(entry.target);
        }
      });
    }, { threshold: 0.12, rootMargin: '0px 0px -40px 0px' });

    revealEls.forEach(el => revealObserver.observe(el));
  }

  /* ---------- Broken image fallback ---------- */
  document.querySelectorAll('img[data-ph]').forEach(img => {
    img.addEventListener('error', function () {
      this.style.display = 'none';
      const ph = this.nextElementSibling;
      if (ph && ph.classList.contains('img-placeholder')) {
        ph.style.display = 'flex';
      }
    });
  });

  /* ---------- Contact Form ---------- */
  const contactForm = document.getElementById('contactForm');
  const formSuccess = document.querySelector('.form-success');

  contactForm?.addEventListener('submit', (e) => {
    e.preventDefault();
    const btn = contactForm.querySelector('.form-submit');
    btn.textContent = 'Sending…';
    btn.disabled = true;

    setTimeout(() => {
      btn.textContent = 'Send Message';
      btn.disabled = false;
      contactForm.reset();
      if (formSuccess) {
        formSuccess.style.display = 'block';
        setTimeout(() => { formSuccess.style.display = 'none'; }, 5000);
      }
    }, 1500);
  });

  /* ---------- Lightbox ---------- */
  if (document.body.classList.contains('page-windows') || document.body.classList.contains('page-gates')) {
    /* windows/page/*.html and gates (sheet + category subfolders) use dedicated catalog scripts */
  } else {
  const lightbox     = document.getElementById('lightbox');
  const lbImg        = document.getElementById('lbImg');
  const lbTitle      = document.getElementById('lbTitle');
  const lbDesc       = document.getElementById('lbDesc');
  const lbTag        = document.getElementById('lbTag');
  const lbClose      = document.querySelector('.lightbox-close');
  const lbPlaceholder = document.getElementById('lbPlaceholder');

  function openLightbox(card) {
    if (!lightbox) return;

    const img   = card.querySelector('.product-card-img img');
    const title = card.dataset.title || card.querySelector('h3')?.textContent || '';
    const desc  = card.dataset.desc  || card.querySelector('p')?.textContent  || '';
    const tag   = card.dataset.tag   || '';

    if (lbTitle) lbTitle.textContent = title;
    if (lbDesc)  lbDesc.textContent  = desc;
    if (lbTag)   lbTag.textContent   = tag;

    if (lbImg && img) {
      lbImg.src = img.src;
      lbImg.alt = img.alt;
      lbImg.style.display = 'block';
      if (lbPlaceholder) lbPlaceholder.style.display = 'none';

      lbImg.onerror = () => {
        lbImg.style.display = 'none';
        if (lbPlaceholder) lbPlaceholder.style.display = 'flex';
      };
    } else if (lbPlaceholder) {
      if (lbImg) lbImg.style.display = 'none';
      lbPlaceholder.style.display = 'flex';
    }

    lightbox.classList.add('active');
    document.body.style.overflow = 'hidden';
  }

  function closeLightbox() {
    lightbox?.classList.remove('active');
    document.body.style.overflow = '';
  }

  // Open on card click
  document.querySelectorAll('.product-card').forEach(card => {
    card.addEventListener('click', () => openLightbox(card));
  });

  // Also open when view-btn is clicked (in case click on button first)
  document.querySelectorAll('.view-btn').forEach(btn => {
    btn.addEventListener('click', (e) => {
      e.stopPropagation();
      openLightbox(btn.closest('.product-card'));
    });
  });

  lbClose?.addEventListener('click', closeLightbox);

  lightbox?.addEventListener('click', (e) => {
    if (e.target === lightbox) closeLightbox();
  });

  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') closeLightbox();
  });

  }

  /* ---------- Smooth scroll for anchor links ---------- */
  document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function (e) {
      const target = document.querySelector(this.getAttribute('href'));
      if (target) {
        e.preventDefault();
        const offset = parseInt(getComputedStyle(document.documentElement).getPropertyValue('--nav-height')) || 70;
        const top = target.getBoundingClientRect().top + window.scrollY - offset;
        window.scrollTo({ top, behavior: 'smooth' });
      }
    });
  });

  /* ---------- Counter animation (hero stats) ---------- */
  const counters = document.querySelectorAll('.hero-stat-num[data-target]');
  if (counters.length) {
    const countObserver = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (!entry.isIntersecting) return;
        const el     = entry.target;
        const target = parseInt(el.dataset.target);
        const suffix = el.dataset.suffix || '';
        let count = 0;
        const step = Math.max(1, Math.ceil(target / 60));
        const timer = setInterval(() => {
          count = Math.min(count + step, target);
          el.textContent = count + suffix;
          if (count >= target) clearInterval(timer);
        }, 20);
        countObserver.unobserve(el);
      });
    }, { threshold: 0.5 });
    counters.forEach(c => countObserver.observe(c));
  }

});
