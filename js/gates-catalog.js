/* Gates paginated catalog — full-bleed lightbox (gates/page/*.html) */
(function () {
  const designStart = typeof window.GATES_DESIGN_START === 'number' ? window.GATES_DESIGN_START : 1;
  let allCards = [];

  const lightbox = document.getElementById('lightbox');
  const lbTrack = document.getElementById('lbTrack');
  const lbCounter = document.getElementById('lbCounter');
  const lbDotsEl = document.getElementById('lbDots');
  const lbPrevBtn = document.getElementById('lbPrev');
  const lbNextBtn = document.getElementById('lbNext');
  const lbCloseBtn = document.getElementById('lbClose');
  const lbDownloadEl = document.getElementById('lbDownloadBtn');
  const lbShareBtn = document.getElementById('lbShareBtn');

  let currentSlide = 0;
  let slideUrls = [];
  let slideTimer = null;
  let totalSlides = 3;

  function buildDots() {
    if (!lbDotsEl) return;
    lbDotsEl.innerHTML = '';
    for (let i = 0; i < totalSlides; i++) {
      const btn = document.createElement('button');
      btn.className = 'lb-dot' + (i === 0 ? ' active' : '');
      btn.dataset.slide = i;
      btn.addEventListener('click', () => { goToSlide(i); startTimer(); });
      lbDotsEl.appendChild(btn);
    }
  }

  function goToSlide(n) {
    if (!lbTrack || !lbDotsEl) return;
    currentSlide = ((n % totalSlides) + totalSlides) % totalSlides;
    const sliderW = lbTrack.parentElement.offsetWidth;
    lbTrack.querySelectorAll('.lb-slide').forEach(slide => { slide.style.width = sliderW + 'px'; });
    lbTrack.style.transform = `translateX(-${currentSlide * sliderW}px)`;
    if (lbCounter) lbCounter.textContent = `${currentSlide + 1} / ${totalSlides}`;
    lbDotsEl.querySelectorAll('.lb-dot').forEach((d, i) => d.classList.toggle('active', i === currentSlide));
    if (lbDownloadEl) {
      const u = slideUrls[currentSlide] || '';
      lbDownloadEl.href = u || '#';
      lbDownloadEl.download = u ? u.split('/').pop() : 'gate-photo.jpg';
    }
  }

  function startTimer() {
    clearInterval(slideTimer);
    slideTimer = setInterval(() => goToSlide(currentSlide + 1), 10000);
  }
  function stopTimer() { clearInterval(slideTimer); }

  window.addEventListener('resize', () => {
    if (lightbox?.classList.contains('active')) goToSlide(currentSlide);
  });

  function slideUrlToAlt(url) {
    if (!url) return '';
    const file = (url.split('/').pop() || '').replace(/\.(jpg|jpeg|png|webp|gif)$/i, '');
    return file || 'Gate photo';
  }

  function openGateLightbox(card) {
    if (!lightbox) return;
    const imgEl = card.querySelector('.product-card-img img');
    const baseSrc = imgEl ? imgEl.src : '';

    slideUrls = [baseSrc];
    if (card.dataset.img2) slideUrls.push(card.dataset.img2);
    if (card.dataset.img3) slideUrls.push(card.dataset.img3);
    totalSlides = slideUrls.length;

    for (let i = 0; i < 3; i++) {
      const imgNode = document.getElementById(`lbImg${i + 1}`);
      const phNode = document.getElementById(`lbPh${i + 1}`);
      if (!imgNode) continue;
      if (i < totalSlides) {
        imgNode.style.display = '';
        if (phNode) phNode.style.display = 'none';
        imgNode.src = slideUrls[i];
        imgNode.alt = slideUrlToAlt(slideUrls[i]);
      } else {
        imgNode.src = '';
        imgNode.alt = '';
      }
    }

    const idx = allCards.indexOf(card);
    const num = String(designStart + (idx >= 0 ? idx : 0)).padStart(2, '0');
    const numEl = document.getElementById('lbDesignNum');
    if (numEl) numEl.textContent = `Design #${num}`;

    buildDots();
    goToSlide(0);
    lightbox.classList.add('active');
    document.body.style.overflow = 'hidden';
    startTimer();
  }

  function closeGateLightbox() {
    lightbox.classList.remove('active');
    document.body.style.overflow = '';
    stopTimer();
  }

  lbPrevBtn?.addEventListener('click', () => { goToSlide(currentSlide - 1); startTimer(); });
  lbNextBtn?.addEventListener('click', () => { goToSlide(currentSlide + 1); startTimer(); });
  lbCloseBtn?.addEventListener('click', closeGateLightbox);
  lightbox?.addEventListener('click', (e) => { if (e.target === lightbox) closeGateLightbox(); });
  document.addEventListener('keydown', (e) => {
    if (!lightbox?.classList.contains('active')) return;
    if (e.key === 'Escape') closeGateLightbox();
    if (e.key === 'ArrowRight') { goToSlide(currentSlide + 1); startTimer(); }
    if (e.key === 'ArrowLeft') { goToSlide(currentSlide - 1); startTimer(); }
  });

  const shareBtnSvg = '<svg fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><circle cx="18" cy="5" r="3"/><circle cx="6" cy="12" r="3"/><circle cx="18" cy="19" r="3"/><line x1="8.59" y1="13.51" x2="15.42" y2="17.49"/><line x1="15.41" y1="6.51" x2="8.59" y2="10.49"/></svg>';

  lbShareBtn?.addEventListener('click', async () => {
    const serial = document.getElementById('lbDesignNum')?.textContent || 'Gate Design';
    const shareData = {
      title: `${serial} — S K Engineering Works`,
      text: 'Check out this gate design from S K Engineering Works, Bankura!',
      url: window.location.href
    };
    try {
      if (navigator.share) {
        await navigator.share(shareData);
      } else {
        await navigator.clipboard.writeText(window.location.href);
        lbShareBtn.innerHTML = '✓ Copied!';
        setTimeout(() => { lbShareBtn.innerHTML = shareBtnSvg + ' Share'; }, 2000);
      }
    } catch (_) {}
  });

  function init() {
    allCards = Array.from(document.querySelectorAll('#productsGrid .product-card'));
    allCards.forEach((card, i) => {
      const body = card.querySelector('.product-card-body');
      if (!body) return;
      const tag = body.querySelector('.product-tag');
      if (!tag) return;
      const row = document.createElement('div');
      row.className = 'card-footer-row';
      const numSpan = document.createElement('span');
      numSpan.className = 'card-design-num';
      numSpan.textContent = '#' + String(designStart + i).padStart(2, '0');
      tag.parentNode.insertBefore(row, tag);
      row.appendChild(tag);
      row.appendChild(numSpan);
    });

    allCards.forEach(card => {
      card.addEventListener('click', () => openGateLightbox(card));
    });
    document.querySelectorAll('.view-btn').forEach(btn => {
      btn.addEventListener('click', (e) => {
        e.stopPropagation();
        openGateLightbox(btn.closest('.product-card'));
      });
    });
  }

  document.addEventListener('DOMContentLoaded', init);
})();
