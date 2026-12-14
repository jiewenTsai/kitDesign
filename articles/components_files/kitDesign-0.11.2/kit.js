/* kitDesign：KIT Shiny app 的瀏覽器端小程式
 *
 * 合併了 kitJoin 的 kit_app_js() 與 kitsUI 的 kit_tabs_js()、kit_js()：
 *  1. 收合區塊（<details>）打開或收起時，通知 Shiny 裡面的 output 看不看得到
 *     （收起來時暫停的 output 打開後才會畫）；打開時讓圖重新量大小。
 *  2. 分組分頁列（kit_navgroups()）：按下去時切換藏起來的 tabsetPanel；
 *     分頁換了以後（包括 updateTabsetPanel()）把目前的分頁標成 active。
 *  3. 有順序的流程分頁（kit_flow_tabs(aside = )）：不是流程一步的分頁加上 .kit-tab-aside。
 *  4. kit-tab-states：伺服器算好的分頁狀態（kit_send_tab_states()），替兩種分頁列的連結
 *     加上 class 與滑過時的說明：kit-tab-done 打 ✓、kit-tab-locked 灰色、kit-tab-stale 拿掉 ✓。
 *  5. kit-open-details：打開指定 id 的收合區塊（kit_open_details()）。
 *  6. kit-scroll：把指定 id 的元素捲到畫面上方（kit_scroll_to()）；
 *     使用者設定「減少動態效果」時直接跳過去。
 *  7. 下載按鈕（kit_download_button()）：在背景拿檔案再存檔，頁面不離開。
 *  8. kit-unload-guard：有結果時，關掉或重新整理分頁前先問一次（kit_unload_guard()）。
 *  9. 「複製」按鈕（.kit-copy）：複製下一個元素（程式碼框）的文字，按了顯示「已複製」1.5 秒。
 * 10. kit_visible：分頁在前面是 TRUE、藏到後面是 FALSE（kit_tick_ms() 用它在後面時放慢計時）。
 * 11. 差異列（kit_diff_ui()）標題上的按鈕：按了不會打開或收起那一列。
 * 12. 對話側欄（kit_chat_panel()）：開關、加寬（瀏覽器記住）、送出（input$<id>_submit）、
 *     kit-chat 訊息（kit_chat_clear()、kit_chat_open()）、摘要卡的選項按鈕、新內容出來時捲到最下面。
 * 13. 輸出裡的公式（kit_safe_markdown() 的 .kit-math）：app 有載 MathJax 時，畫好就排版。
 */
(function() {
  var $ = window.jQuery;

  // 1. 收合區塊（所有的 <details>：kit_detail()、kit_advanced()、用 R 怎麼做…）
  //    toggle 不會往上傳，所以在 document 用 capture 接。打開時：
  //    a. 'shown'：Shiny 重新算裡面 output 看不看得到，收起來時暫停的 output 這時才畫；
  //    b. 裡面有圖或表（htmlwidgets：plotly、DT、visNetwork）時，下一個畫面（版面排好以後）發一次
  //       window resize，讓它們照新的大小重畫：收起來時已經畫過的圖（量到 0 寬）不會一直是細細一條。
  //       裡面沒有圖或表就不發：window resize 會讓整頁每一張圖、每一個表都重新排版，圖多的頁面會頓一下。
  //       300ms 後只在多了新的圖或表時再發一次（打開以後才從伺服器回來的 output）。
  var WIDGETS = '.html-widget, .js-plotly-plot, .shiny-plot-output';
  function resizeWidgets() { window.dispatchEvent(new Event('resize')); }
  function countWidgets(el) { return el && el.querySelectorAll ? el.querySelectorAll(WIDGETS).length : 0; }
  var raf = window.requestAnimationFrame || function(f) { return setTimeout(f, 16); };
  document.addEventListener('toggle', function(e) {
    var d = e.target;
    if (!d || d.tagName !== 'DETAILS' || !$) return;
    $(d).trigger(d.open ? 'shown' : 'hidden');
    if (!d.open) return;
    var n = countWidgets(d);
    if (n > 0) raf(resizeWidgets);
    setTimeout(function() { if (d.open && countWidgets(d) > n) resizeWidgets(); }, 300);
  }, true);

  function cssEscape(s) {
    return String(s).replace(/["\\]/g, '\\$&');
  }
  // 分組分頁列的連結（tabset = tabsetPanel 的 id）
  function groupLinks(tabset, value) {
    var sel = '.kit-navgroups[data-tabset="' + cssEscape(tabset) + '"] a[data-kit-tab' +
      (value ? '="' + cssEscape(value) + '"' : '') + ']';
    return Array.prototype.slice.call(document.querySelectorAll(sel));
  }
  // 流程分頁列（看得到的 tabsetPanel）的連結
  function flowLinks(tabset, value) {
    var ul = document.getElementById(tabset);
    if (!ul || ul.classList.contains('nav-hidden')) return [];
    var sel = 'a[data-value="' + cssEscape(value) + '"]';
    return Array.prototype.slice.call(ul.querySelectorAll(sel));
  }

  // 3. 流程分頁：不是流程一步的分頁
  function markAside() {
    document.querySelectorAll('.kit-flow-tabs[data-kit-aside]').forEach(function(box) {
      var values = (box.getAttribute('data-kit-aside') || '').split('|').filter(Boolean);
      var first = true;
      values.forEach(function(v) {
        box.querySelectorAll('ul.nav a[data-value="' + cssEscape(v) + '"]').forEach(function(a) {
          if (a.closest('.kit-flow-tabs') !== box) return;
          a.classList.add('kit-tab-aside');
          var li = a.closest('li');
          if (li && first) li.classList.add('kit-tab-aside-first');
          first = false;
        });
      });
    });
  }
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', markAside);
  } else {
    markAside();
  }

  if ($) {
    // 2. 分組分頁列
    $(document).on('click', '.kit-navgroups a[data-kit-tab]', function(e) {
      e.preventDefault();
      var bar = this.closest('.kit-navgroups');
      var ul = document.getElementById(bar.getAttribute('data-tabset'));
      if (!ul) return;
      var tab = ul.querySelector('a[data-value="' + cssEscape(this.getAttribute('data-kit-tab')) + '"]');
      if (tab) $(tab).tab('show');
    });
    $(document).on('shown.bs.tab', 'ul.shiny-tab-input a[data-value]', function() {
      var ul = this.closest('ul'), value = this.getAttribute('data-value');
      if (!ul || !ul.id) return;
      groupLinks(ul.id).forEach(function(a) {
        var on = a.getAttribute('data-kit-tab') === value;
        a.classList.toggle('active', on);
        if (on) a.setAttribute('aria-current', 'page'); else a.removeAttribute('aria-current');
      });
    });

    // 9. 複製
    $(document).on('click', '.kit-copy', function() {
      var b = this, target = b.parentElement && b.parentElement.nextElementSibling;
      if (!target || !navigator.clipboard) return;
      navigator.clipboard.writeText(target.innerText).then(function() {
        b.textContent = '已複製';
        setTimeout(function() { b.textContent = '複製'; }, 1500);
      });
    });
  }

  // 7. 下載：按鈕上沒有下載網址，頁面也不離開
  // 下載按鈕（kit_download_button()）是 <button data-kit-href data-kit-download>，不是
  // <a href download>：有些瀏覽器外掛會攔截頁面上的連結，自己把頁面導到下載網址；Firefox 會先跳
  // 「離開前提醒」，按「離開」後連線斷掉，下載就是 Not Found。按鈕上沒有連結，外掛沒有東西可以攔。
  // 按下去時在背景 fetch() 拿檔案，再用一個不放進頁面的 <a download> 存檔：頁面從頭到尾不離開，
  // 聽整個頁面點擊的外掛也看不到這個點擊。伺服器回錯誤時不存檔；紅色通知由 R 那邊送。
  function saveFile(href, name) {
    var t = document.createElement('a');
    t.href = href;
    t.download = name;
    t.click();
  }
  document.addEventListener('click', function(e) {
    var b = e.target && e.target.closest ? e.target.closest('[data-kit-href]') : null;
    if (!b) return;
    e.preventDefault();
    if (b.classList.contains('kit-downloading')) return;
    var href = b.getAttribute('data-kit-href'), name = b.getAttribute('data-kit-download') || '';
    if (!window.fetch || !window.URL || !URL.createObjectURL) return saveFile(href, name);
    b.classList.add('kit-downloading');
    b.setAttribute('aria-busy', 'true');
    fetch(href, { credentials: 'same-origin' })
      .then(function(r) {
        if (!r.ok) throw new Error('HTTP ' + r.status);
        return r.blob();
      })
      .then(function(blob) {
        var url = URL.createObjectURL(blob);
        saveFile(url, name);
        setTimeout(function() { URL.revokeObjectURL(url); }, 60000);
      })
      .catch(function() { /* R 已經跳出紅色通知 */ })
      .then(function() {
        b.classList.remove('kit-downloading');
        b.removeAttribute('aria-busy');
      });
  }, true);

  // 8. 離開頁面前的提醒
  var guard = false;
  window.addEventListener('beforeunload', function(e) {
    if (!guard) return;
    e.preventDefault();
    e.returnValue = '';
  });

  // 4. 分頁狀態
  function applyTabState(s) {
    var links = groupLinks(s.tabset, s.value).concat(flowLinks(s.tabset, s.value));
    links.forEach(function(a) {
      a.classList.remove('kit-tab-done', 'kit-tab-locked', 'kit-tab-stale');
      if (s.state && s.state !== 'ready') a.classList.add('kit-tab-' + s.state);
      if (s.tip) {
        a.setAttribute('title', s.tip);
        a.setAttribute('aria-description', s.tip);
      } else {
        a.removeAttribute('title');
        a.removeAttribute('aria-description');
      }
      // 看不見的「（已完成）」：分組分頁的 ✓ 是 CSS 畫的，流程分頁的 ✓ 是 .kit-tab-mark
      var sr = a.querySelector('.kit-tab-sr');
      if (s.state === 'done' && !sr) {
        sr = document.createElement('span');
        sr.className = 'visually-hidden kit-tab-sr';
        sr.textContent = '（已完成）';
        a.appendChild(sr);
      }
      if (s.state !== 'done' && sr) sr.remove();
      if (a.closest('.kit-navgroups')) return;
      var mark = a.querySelector('.kit-tab-mark');
      if (s.state === 'done' && !mark) {
        mark = document.createElement('span');
        mark.className = 'kit-tab-mark';
        mark.setAttribute('aria-hidden', 'true');
        mark.textContent = '✓';
        a.insertBefore(mark, a.querySelector('.kit-tab-sr'));
      }
      if (s.state !== 'done' && mark) mark.remove();
    });
  }

  var registered = false;
  function register() {
    if (registered || !window.Shiny || !Shiny.addCustomMessageHandler) return;
    registered = true;
    Shiny.addCustomMessageHandler('kit-tab-states', function(states) {
      if (!Array.isArray(states)) states = [states];
      states.forEach(applyTabState);
    });
    Shiny.addCustomMessageHandler('kit-open-details', function(id) {
      var d = document.getElementById(id);
      if (d) d.open = true;
    });
    Shiny.addCustomMessageHandler('kit-scroll', function(id) {
      var el = document.getElementById(id);
      // uiOutput 的 div 是 display: contents（沒有框），要捲到裡面第一個真的元素（狀態框）
      while (el && getComputedStyle(el).display === 'contents') el = el.firstElementChild;
      if (!el || !el.scrollIntoView) return;
      var reduce = window.matchMedia &&
        window.matchMedia('(prefers-reduced-motion: reduce)').matches;
      el.scrollIntoView({block: 'start', behavior: reduce ? 'auto' : 'smooth'});
    });
    Shiny.addCustomMessageHandler('kit-unload-guard', function(on) { guard = !!on; });
    Shiny.addCustomMessageHandler('kit-chat', chatMessage);
  }
  register();

  // 10. 分頁在不在前面：連上時送一次，之後每次切換再送
  function sendVisible() {
    if (window.Shiny && Shiny.setInputValue) Shiny.setInputValue('kit_visible', !document.hidden);
  }
  document.addEventListener('visibilitychange', sendVisible);

  // 11. 差異列標題裡的按鈕：取消 <summary> 的預設動作（開合），按鈕自己的 click 照常
  document.addEventListener('click', function(e) {
    var t = e.target;
    if (t && t.closest && t.closest('.kit-diff > summary .kit-diff-action')) e.preventDefault();
  }, true);

  // 12. 對話側欄
  //     一頁一個。開著的時候 body 加 .kit-chat-open，寬螢幕時頁面讓出位置（CSS）。
  //     開關和加寬存在瀏覽器（localStorage，每個 id 各一份），重新整理後照舊。
  //     開或關時對面板發 shown／hidden：Shiny 重新算裡面的 output 看不看得到，關著時不畫。
  function chatStore(k, v) { try { localStorage.setItem(k, v); } catch (e) {} }
  function chatLoad(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
  function chatPanel(id) { return document.getElementById(id + '_panel'); }
  function chatToEnd(id) {
    var s = document.getElementById(id + '_scroll');
    if (s) s.scrollTop = s.scrollHeight;
  }
  // 側欄開關、加寬：寬螢幕時頁面讓出位置，內容變窄，圖和表要照新的寬度重畫；
  // 窄螢幕時側欄蓋在頁面上，內容寬度沒變，不必讓整頁重新排版
  function pagePad() { var cs = getComputedStyle(document.body); return cs.paddingLeft + '|' + cs.paddingRight; }
  function resizeIfMoved(before) {
    if (pagePad() !== before && countWidgets(document.body) > 0) setTimeout(resizeWidgets, 60);
  }
  function chatToggle(id, open, quiet) {
    var p = chatPanel(id);
    if (!p) return;
    var before = pagePad();
    if (open === undefined || open === null) open = !p.classList.contains('kit-chat-is-open');
    open = !!open;
    p.classList.toggle('kit-chat-is-open', open);
    document.body.classList.toggle('kit-chat-open', open);
    document.body.classList.toggle('kit-chat-open-right', open && p.getAttribute('data-side') === 'right');
    var f = document.getElementById(id + '_fab');
    if (f) f.setAttribute('aria-expanded', open ? 'true' : 'false');
    chatStore('kitChat:' + id + ':open', open ? '1' : '0');
    if (window.Shiny && Shiny.setInputValue) Shiny.setInputValue(id + '_open', open);
    if ($) $(p).trigger(open ? 'shown' : 'hidden');
    if (open) {
      setTimeout(function() {
        var t = document.getElementById(id + '_text');
        if (t && !quiet) t.focus();
        chatToEnd(id);
      }, 120);
    } else if (f && !quiet) {
      f.focus();
    }
    resizeIfMoved(before);
  }
  function chatWide(id, wide) {
    var p = chatPanel(id);
    if (!p) return;
    if (wide === undefined || wide === null) wide = !p.classList.contains('kit-chat-is-wide');
    wide = !!wide;
    var before = pagePad();
    p.classList.toggle('kit-chat-is-wide', wide);
    document.body.classList.toggle('kit-chat-wide', wide);
    chatStore('kitChat:' + id + ':wide', wide ? '1' : '0');
    resizeIfMoved(before);
  }
  // 送出：文字跟著這一下一起送，還在打的字不會掉；清空由伺服器決定（kit_chat_clear()）
  function chatSend(id) {
    var t = document.getElementById(id + '_text');
    if (!t || !t.value.trim() || !window.Shiny || !Shiny.setInputValue) return;
    Shiny.setInputValue(id + '_submit', {text: t.value, n: Math.random()}, {priority: 'event'});
  }
  function chatAttr(e, name) {
    var el = e.target && e.target.closest ? e.target.closest('[' + name + ']') : null;
    return el ? {el: el, id: el.getAttribute(name)} : null;
  }
  document.addEventListener('click', function(e) {
    var a;
    if ((a = chatAttr(e, 'data-kit-chat-toggle'))) return chatToggle(a.id, true);
    if ((a = chatAttr(e, 'data-kit-chat-close'))) return chatToggle(a.id, false);
    if ((a = chatAttr(e, 'data-kit-chat-wide'))) return chatWide(a.id);
    if ((a = chatAttr(e, 'data-kit-chat-send'))) return chatSend(a.id);
    if ((a = chatAttr(e, 'data-kit-chat-fill'))) {
      // 摘要卡的選項：文字放進輸入框；data-kit-chat-go="1" 時直接送出
      var t = document.getElementById(a.id + '_text');
      if (!t) return;
      t.value = a.el.getAttribute('data-text') || '';
      if (a.el.getAttribute('data-kit-chat-go') === '1') chatSend(a.id);
      else t.focus();
    }
  });
  document.addEventListener('keydown', function(e) {
    var t = e.target;
    if (!t || !t.getAttribute || !t.hasAttribute('data-kit-chat-text')) return;
    if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
      e.preventDefault();
      chatSend(t.getAttribute('data-kit-chat-text'));
    }
  });
  function chatRestore() {
    document.querySelectorAll('.kit-chat-panel[data-kit-chat]').forEach(function(p) {
      var id = p.getAttribute('data-kit-chat');
      chatWide(id, chatLoad('kitChat:' + id + ':wide') === '1');
      chatToggle(id, chatLoad('kitChat:' + id + ':open') === '1', true);
    });
  }
  function chatMessage(x) {
    if (!x || !x.id) return;
    if (x.clear) {
      var t = document.getElementById(x.id + '_text');
      if (t) t.value = '';
    }
    if (x.open !== undefined && x.open !== null) chatToggle(x.id, x.open, true);
  }

  // 13. 公式排版：MathJax 3（typesetPromise）或 2（Hub.Queue）都可以；沒載 MathJax 就不做
  function typeset(el) {
    if (!el || !el.querySelector || !el.querySelector('.kit-math')) return;
    var mj = window.MathJax;
    if (!mj) return;
    if (mj.typesetPromise) mj.typesetPromise([el]).catch(function() {});
    else if (mj.Hub && mj.Hub.Queue) mj.Hub.Queue(['Typeset', mj.Hub, el]);
  }

  if ($) {
    // 新內容出來時：原本就在最下面附近，就跟著捲到最下面；使用者往上捲在讀，就不動
    $(document).on('shiny:value', function(e) {
      var el = e.target;
      setTimeout(function() { typeset(el); }, 0);
      var s = el && el.closest ? el.closest('.kit-chat-scroll') : null;
      if (!s) return;
      var nearEnd = s.scrollTop + s.clientHeight > s.scrollHeight - 300;
      if (nearEnd) setTimeout(function() { s.scrollTop = s.scrollHeight; }, 50);
    });
    $(document).on('shiny:connected', chatRestore);
  }

  if ($) {
    $(document).on('shiny:connected', register);
    $(document).on('shiny:connected', sendVisible);
    $(document).on('shiny:disconnected', function() { guard = false; });
  }
})();
