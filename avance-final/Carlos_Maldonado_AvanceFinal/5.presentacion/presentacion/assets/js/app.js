/* ============================================================
   Proyecto Calbuco · Avance Final — navegación + visor de zoom
   ============================================================ */
(function () {
  'use strict';

  var slides = Array.prototype.slice.call(document.querySelectorAll('.slide'));
  var counter = document.getElementById('counter');
  var bar = document.getElementById('bar');
  var index = 0;

  if (!slides.length) { return; }

  /* -------------------- Navegación de diapositivas -------------------- */
  function go(n) {
    index = Math.max(0, Math.min(slides.length - 1, n));
    slides.forEach(function (s, k) { s.classList.toggle('active', k === index); });
    counter.textContent = (index + 1) + '/' + slides.length;
    bar.style.width = ((index + 1) / slides.length * 100).toFixed(1) + '%';
    var hash = '#' + (index + 1);
    if (window.location.hash !== hash && window.history.replaceState) {
      window.history.replaceState(null, '', hash);
    }
  }

  function startIndexFromHash() {
    var m = /^#(\d+)$/.exec(window.location.hash);
    if (m) { return Math.min(slides.length - 1, Math.max(0, parseInt(m[1], 10) - 1)); }
    var id = window.location.hash.replace('#', '');
    if (id) {
      var el = document.getElementById(id);
      if (el) { var k = slides.indexOf(el); if (k !== -1) { return k; } }
    }
    return 0;
  }

  /* -------------------- Visor de diagramas con zoom -------------------- */
  var viewer = document.getElementById('viewer');
  var viewport = document.getElementById('viewport');
  var vimg = document.getElementById('viewer-img');
  var vtitle = document.getElementById('viewer-title');
  var vlevel = document.getElementById('zoom-level');

  var st = { s: 1, x: 0, y: 0, fit: 1, nw: 0, nh: 0, open: false, loaded: false };

  function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)); }

  function applyTransform() {
    vimg.style.transform = 'translate(' + st.x + 'px,' + st.y + 'px) scale(' + st.s + ')';
    vlevel.textContent = Math.round(st.s / st.fit * 100) + ' %';
  }

  function viewportSize() {
    return { w: viewport.clientWidth, h: viewport.clientHeight };
  }

  function computeFit() {
    var vp = viewportSize();
    if (!st.nw || !st.nh) { return 1; }
    return Math.min(vp.w / st.nw, vp.h / st.nh) * 0.98;
  }

  function fit() {
    var vp = viewportSize();
    st.fit = computeFit();
    st.s = st.fit;
    st.x = (vp.w - st.nw * st.s) / 2;
    st.y = (vp.h - st.nh * st.s) / 2;
    applyTransform();
  }

  function zoomAt(factor, cx, cy) {
    var minScale = st.fit * 0.5;
    var maxScale = Math.max(st.fit * 12, 2);
    var next = clamp(st.s * factor, minScale, maxScale);
    if (next === st.s) { return; }
    var k = next / st.s;
    st.x = cx - (cx - st.x) * k;
    st.y = cy - (cy - st.y) * k;
    st.s = next;
    applyTransform();
  }

  function zoomCenter(factor) {
    var vp = viewportSize();
    zoomAt(factor, vp.w / 2, vp.h / 2);
  }

  function panBy(dx, dy) {
    st.x += dx;
    st.y += dy;
    applyTransform();
  }

  function openViewer(src, title, alt) {
    if (!src) { return; }
    st.loaded = false;
    vtitle.textContent = title || '';
    vimg.alt = alt || title || 'Diagrama ampliado';
    vimg.style.transform = 'translate(0px,0px) scale(1)';
    viewer.classList.add('open');
    st.open = true;
    document.body.style.overflow = 'hidden';
    vimg.onload = function () {
      st.nw = vimg.naturalWidth;
      st.nh = vimg.naturalHeight;
      st.loaded = true;
      fit();
    };
    vimg.onerror = function () {
      vtitle.textContent = (title || 'Diagrama') + ' — no se pudo cargar la imagen';
      st.loaded = false;
    };
    vimg.src = src;
    if (vimg.complete && vimg.naturalWidth) {
      st.nw = vimg.naturalWidth;
      st.nh = vimg.naturalHeight;
      st.loaded = true;
      fit();
    }
    var closeBtn = viewer.querySelector('.vbtn-close');
    if (closeBtn) { closeBtn.focus(); }
  }

  function closeViewer() {
    viewer.classList.remove('open');
    st.open = false;
    st.loaded = false;
    vimg.removeAttribute('src');
    document.body.style.overflow = '';
  }

  /* Rueda del mouse: zoom hacia el puntero */
  viewport.addEventListener('wheel', function (e) {
    if (!st.open || !st.loaded) { return; }
    e.preventDefault();
    var rect = viewport.getBoundingClientRect();
    var cx = e.clientX - rect.left;
    var cy = e.clientY - rect.top;
    var factor = e.deltaY < 0 ? 1.18 : 1 / 1.18;
    zoomAt(factor, cx, cy);
  }, { passive: false });

  /* Doble clic: acercar / volver a ajustar */
  viewport.addEventListener('dblclick', function (e) {
    if (!st.open || !st.loaded) { return; }
    e.preventDefault();
    if (st.s > st.fit * 1.6) { fit(); return; }
    var rect = viewport.getBoundingClientRect();
    zoomAt(2.4, e.clientX - rect.left, e.clientY - rect.top);
  });

  /* Arrastre + pinch con punteros */
  var pointers = {};
  var pointerIds = [];
  var drag = null;
  var pinch = null;

  viewport.addEventListener('pointerdown', function (e) {
    if (!st.open || !st.loaded) { return; }
    pointers[e.pointerId] = { x: e.clientX, y: e.clientY };
    if (pointerIds.indexOf(e.pointerId) === -1) { pointerIds.push(e.pointerId); }
    try { viewport.setPointerCapture(e.pointerId); } catch (err) {}
    if (pointerIds.length === 1) {
      drag = { x: e.clientX, y: e.clientY };
      viewport.classList.add('grabbing');
    } else if (pointerIds.length === 2) {
      var a = pointers[pointerIds[0]];
      var b = pointers[pointerIds[1]];
      pinch = { dist: Math.hypot(a.x - b.x, a.y - b.y), cx: (a.x + b.x) / 2, cy: (a.y + b.y) / 2 };
      drag = null;
    }
  });

  viewport.addEventListener('pointermove', function (e) {
    if (!st.open || !st.loaded || !pointers[e.pointerId]) { return; }
    pointers[e.pointerId] = { x: e.clientX, y: e.clientY };

    if (pointerIds.length === 2 && pinch) {
      var a = pointers[pointerIds[0]];
      var b = pointers[pointerIds[1]];
      var dist = Math.hypot(a.x - b.x, a.y - b.y);
      var cx = (a.x + b.x) / 2;
      var cy = (a.y + b.y) / 2;
      if (pinch.dist > 0) {
        var rect = viewport.getBoundingClientRect();
        var factor = dist / pinch.dist;
        var k = Math.pow(factor, 1);
        zoomAt(k, cx - rect.left, cy - rect.top);
        panBy(cx - pinch.cx, cy - pinch.cy);
      }
      pinch = { dist: dist, cx: cx, cy: cy };
      return;
    }

    if (drag) {
      panBy(e.clientX - drag.x, e.clientY - drag.y);
      drag = { x: e.clientX, y: e.clientY };
    }
  });

  function releasePointer(e) {
    if (!pointers[e.pointerId]) { return; }
    delete pointers[e.pointerId];
    pointerIds = pointerIds.filter(function (id) { return id !== e.pointerId; });
    if (pointerIds.length < 2) { pinch = null; }
    if (pointerIds.length === 0) {
      drag = null;
      viewport.classList.remove('grabbing');
    } else {
      var id = pointerIds[0];
      drag = { x: pointers[id].x, y: pointers[id].y };
    }
  }
  viewport.addEventListener('pointerup', releasePointer);
  viewport.addEventListener('pointercancel', releasePointer);

  /* Botones del visor */
  viewer.addEventListener('click', function (e) {
    var btn = e.target.closest('[data-act]');
    if (!btn) { return; }
    var act = btn.getAttribute('data-act');
    if (act === 'zoom-in') { zoomCenter(1.35); }
    else if (act === 'zoom-out') { zoomCenter(1 / 1.35); }
    else if (act === 'fit') { fit(); }
    else if (act === 'close') { closeViewer(); }
  });

  /* Figuras con zoom: clic, Enter o Space */
  Array.prototype.forEach.call(document.querySelectorAll('.diagram'), function (fig) {
    var img = fig.querySelector('img');
    fig.setAttribute('tabindex', '0');
    fig.setAttribute('role', 'button');
    fig.setAttribute('aria-label', 'Ampliar diagrama con zoom');
    function open() {
      openViewer(fig.getAttribute('data-zoom-src'), fig.getAttribute('data-zoom-title'), img ? img.alt : '');
    }
    fig.addEventListener('click', open);
    fig.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); open(); }
    });
  });

  /* Atajo Z: abre el diagrama de la diapositiva activa */
  function openActiveDiagram() {
    var cur = slides[index];
    var fig = cur ? cur.querySelector('.diagram') : null;
    if (!fig) { return; }
    openViewer(fig.getAttribute('data-zoom-src'), fig.getAttribute('data-zoom-title'), '');
  }

  /* Reajuste al redimensionar */
  window.addEventListener('resize', function () {
    if (st.open && st.loaded) { fit(); }
  });

  /* -------------------- Teclado -------------------- */
  document.addEventListener('keydown', function (e) {
    if (st.open) {
      if (e.key === 'Escape') { e.preventDefault(); closeViewer(); }
      else if (e.key === '+' || e.key === '=') { e.preventDefault(); zoomCenter(1.35); }
      else if (e.key === '-' || e.key === '_') { e.preventDefault(); zoomCenter(1 / 1.35); }
      else if (e.key === '0') { e.preventDefault(); fit(); }
      else if (e.key === 'ArrowLeft') { e.preventDefault(); panBy(80, 0); }
      else if (e.key === 'ArrowRight') { e.preventDefault(); panBy(-80, 0); }
      else if (e.key === 'ArrowUp') { e.preventDefault(); panBy(0, 80); }
      else if (e.key === 'ArrowDown') { e.preventDefault(); panBy(0, -80); }
      return;
    }
    if (e.target && (e.target.isContentEditable || /input|textarea/i.test(e.target.tagName))) { return; }
    if (e.key === 'ArrowRight' || e.key === ' ' || e.key === 'PageDown' || e.key === 'Enter') { e.preventDefault(); go(index + 1); }
    else if (e.key === 'ArrowLeft' || e.key === 'PageUp' || e.key === 'Backspace') { e.preventDefault(); go(index - 1); }
    else if (e.key === 'Home') { e.preventDefault(); go(0); }
    else if (e.key === 'End') { e.preventDefault(); go(slides.length - 1); }
    else if (e.key === 'z' || e.key === 'Z') { e.preventDefault(); openActiveDiagram(); }
  });

  /* -------------------- Gesto táctil para cambiar de diapositiva -------------------- */
  var touchX = null;
  var touchY = null;
  document.addEventListener('touchstart', function (e) {
    if (st.open || e.touches.length !== 1) { touchX = null; touchY = null; return; }
    touchX = e.touches[0].clientX;
    touchY = e.touches[0].clientY;
  }, { passive: true });
  document.addEventListener('touchend', function (e) {
    if (st.open || touchX === null) { return; }
    var t = e.changedTouches[0];
    var dx = t.clientX - touchX;
    var dy = t.clientY - touchY;
    if (Math.abs(dx) > 50 && Math.abs(dx) > Math.abs(dy)) { go(index + (dx < 0 ? 1 : -1)); }
    touchX = null;
    touchY = null;
  }, { passive: true });

  /* -------------------- Arranque -------------------- */
  window.addEventListener('hashchange', function () { go(startIndexFromHash()); });
  go(startIndexFromHash());
})();
