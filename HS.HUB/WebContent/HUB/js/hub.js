/* ═══════════════════════════════════════════════════════════
   화승 HUB — 프레임 셸 스크립트
   탭은 화면마다 iframe 하나를 유지하고 전환 시 show/hide만 한다.
   (기존 ExtJS 프레임의 myTab 동작과 동일 — 탭을 오가도 입력값이 살아있다)
   ═══════════════════════════════════════════════════════════ */
(function (global) {
  'use strict';

  var tabs = [];          // [{id, key, title, url}]
  var activeTabId = null; // null이면 홈 pane
  var seq = 0;

  var el = {
    tabBar: null,
    main: null,
    nav: null,
    homePane: null
  };

  /* ── 유틸 ── */
  function esc(s) {
    return String(s == null ? '' : s)
      .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;').replace(/'/g, '&#39;');
  }

  function toast(msg) {
    var t = document.getElementById('toast');
    if (!t) return;
    t.textContent = msg;
    t.classList.add('show');
    clearTimeout(t._timer);
    t._timer = setTimeout(function () { t.classList.remove('show'); }, 2600);
  }

  /* ── 탭 ──────────────────────────────────────────────── */

  /**
   * 탭 열기. 같은 key의 탭이 이미 있으면 그 탭을 활성화한다.
   * @param {string} key   중복 판별 키 (보통 메뉴 ID나 URL)
   * @param {string} title 탭에 표시할 이름
   * @param {string} url   iframe으로 띄울 화면 주소. 비우면 준비중 안내가 나온다.
   */
  function openTab(key, title, url) {
    var existing = null;
    for (var i = 0; i < tabs.length; i++) {
      if (tabs[i].key === key) { existing = tabs[i]; break; }
    }
    if (existing) { activateTab(existing.id); return existing.id; }

    var id = 'hubtab' + (++seq);
    tabs.push({ id: id, key: key, title: title, url: url || '' });

    var pane = document.createElement('div');
    pane.className = 'pane';
    pane.id = 'pane_' + id;

    if (url) {
      var f = document.createElement('iframe');
      f.name = id;
      f.id = 'frame_' + id;
      f.src = url;
      f.setAttribute('frameborder', '0');
      pane.appendChild(f);
    } else {
      pane.classList.add('scroll');
      pane.innerHTML =
        '<div class="page-title">' + esc(title) + '</div>' +
        '<div class="panel" style="padding:40px;text-align:center;color:var(--muted)">' +
        '화면이 아직 연결되지 않았습니다.' +
        '</div>';
    }
    el.main.appendChild(pane);

    activateTab(id);
    return id;
  }

  function activateTab(id) {
    activeTabId = id;
    syncPanes();
    renderTabBar();
    syncNav();
  }

  function closeTab(id, e) {
    if (e) { e.stopPropagation(); }
    var idx = -1;
    for (var i = 0; i < tabs.length; i++) {
      if (tabs[i].id === id) { idx = i; break; }
    }
    if (idx < 0) return;

    tabs.splice(idx, 1);
    var pane = document.getElementById('pane_' + id);
    if (pane && pane.parentNode) { pane.parentNode.removeChild(pane); }

    if (activeTabId === id) {
      // 왼쪽 탭으로, 없으면 홈으로
      activeTabId = tabs.length ? tabs[Math.max(0, idx - 1)].id : null;
    }
    syncPanes();
    renderTabBar();
    syncNav();
  }

  function closeAllTabs() {
    tabs.slice().forEach(function (t) { closeTab(t.id); });
  }

  /** 홈 pane 표시. 열려 있는 탭은 그대로 둔다. */
  function goHome() {
    activeTabId = null;
    syncPanes();
    renderTabBar();
    syncNav();
  }

  function syncPanes() {
    var panes = el.main.querySelectorAll('.pane');
    for (var i = 0; i < panes.length; i++) {
      panes[i].classList.remove('active');
    }
    var target = activeTabId
      ? document.getElementById('pane_' + activeTabId)
      : el.homePane;
    if (target) { target.classList.add('active'); }
  }

  function renderTabBar() {
    var h = '<div class="tab-home" onclick="HUB.goHome()" title="홈">&#127968;</div>';
    tabs.forEach(function (t) {
      h += '<div class="tab-item' + (t.id === activeTabId ? ' active' : '') + '"' +
           ' onclick="HUB.activateTab(\'' + t.id + '\')" title="' + esc(t.title) + '">' +
           '<span class="tab-label">' + esc(t.title) + '</span>' +
           '<span class="tab-x" onclick="HUB.closeTab(\'' + t.id + '\',event)" title="닫기">&#10005;</span>' +
           '</div>';
    });
    el.tabBar.innerHTML = h;
  }

  /* ── 사이드바 ────────────────────────────────────────── */

  /** 현재 활성 탭에 대응하는 nav 항목에 active 표시 */
  function syncNav() {
    var activeKey = null;
    if (activeTabId) {
      for (var i = 0; i < tabs.length; i++) {
        if (tabs[i].id === activeTabId) { activeKey = tabs[i].key; break; }
      }
    }
    var items = el.nav.querySelectorAll('.nav-item');
    for (var j = 0; j < items.length; j++) {
      items[j].classList.toggle('active', items[j].dataset.page === activeKey);
    }
  }

  function bindNav() {
    el.nav.addEventListener('click', function (e) {
      var item = e.target.closest ? e.target.closest('.nav-item') : null;
      if (!item || !el.nav.contains(item)) return;
      var page = item.dataset.page;
      var url = item.dataset.url || '';
      var title = (item.dataset.title || item.textContent || page).trim();
      openTab(page, title, url);
    });
  }

  /* ── 헤더 알림 ───────────────────────────────────────── */
  function toggleNotif(e) {
    if (e) { e.stopPropagation(); }
    var p = document.getElementById('notifPanel');
    if (p) { p.classList.toggle('open'); }
  }

  function bindGlobal() {
    document.addEventListener('click', function () {
      var p = document.getElementById('notifPanel');
      if (p) { p.classList.remove('open'); }
    });
    var ov = document.getElementById('ov');
    if (ov) {
      ov.addEventListener('click', function (e) {
        if (e.target.id === 'ov') { ov.classList.remove('show'); ov.innerHTML = ''; }
      });
    }
  }

  /* ── 로그아웃 ── 기존 프레임(Navigation.js)과 동일한 절차 ── */
  function logout() {
    var ctx = global.HUB_CTX || '';
    var xhr = new XMLHttpRequest();
    xhr.open('POST', ctx + '/HSPF01/common/Logout.jsp', true);
    xhr.onloadend = function () {
      try {
        localStorage.removeItem('comp_id');
        localStorage.removeItem('user_id');
      } catch (ignore) {}
      location.href = ctx + '/index.jsp';
    };
    xhr.send();
  }

  /* ── 초기화 ─────────────────────────────────────────── */
  function init() {
    el.tabBar = document.getElementById('tabBar');
    el.main = document.getElementById('main');
    el.nav = document.getElementById('nav');
    el.homePane = document.getElementById('paneHome');

    bindNav();
    bindGlobal();
    renderTabBar();
    syncPanes();
  }

  global.HUB = {
    init: init,
    openTab: openTab,
    activateTab: activateTab,
    closeTab: closeTab,
    closeAllTabs: closeAllTabs,
    goHome: goHome,
    logout: logout,
    toggleNotif: toggleNotif,
    toast: toast,
    getTabs: function () { return tabs.slice(); }
  };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})(window);
