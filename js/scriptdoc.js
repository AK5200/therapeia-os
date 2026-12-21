// Renders a finished video script card in the same layout as Deep's script doc (The Trust Engine).
// Used by the OS Scripts tab and the creator page (script.html). Plain HTML, styled with the sd- classes below.
(function () {
  const e = s => String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  const css = `.sd{display:grid;gap:14px;line-height:1.5}
.sd .sd-tag{font-size:12px;font-weight:700;letter-spacing:.03em;color:#B07A1E}
.sd h3{margin:0;font-size:20px}
.sd .sd-sub{font-size:13px;font-weight:700;color:#4E5E3F}
.sd .sd-box{border:1px solid var(--line,#DDD8C8);border-radius:10px;padding:10px 12px;background:var(--soft,#F3F1EA)}
.sd .sd-tip{border:1px solid #E5C77D;border-radius:10px;padding:10px 12px;background:#FBF4E2}
.sd h4{margin:0 0 4px;font-size:12px;font-weight:700;letter-spacing:.03em;color:#B07A1E}
.sd p{margin:0}
.sd .sd-hook{font-size:17px;font-weight:700}
.sd .sd-script{font-family:ui-monospace,Menlo,Consolas,monospace;font-size:13px;display:grid;gap:6px;background:var(--soft,#F3F1EA);border-radius:10px;padding:12px}
.sd .sd-dir{color:#6B6B6B}
.sd .sd-t{color:#B07A1E;font-weight:700;margin-right:6px}
.sd ul{margin:4px 0 0 18px;padding:0}
.sd .sd-caption{white-space:pre-wrap}
@media print{.sd .sd-box,.sd .sd-tip,.sd .sd-script{break-inside:avoid}}`;
  function ensureCss() {
    if (document.getElementById('sd-css')) return;
    const st = document.createElement('style'); st.id = 'sd-css'; st.textContent = css; document.head.appendChild(st);
  }
  const KIND = { reach: 'Story video (no product)', trust: 'Trust video (honest answer)', product: 'Product video' };
  window.scriptDoc = function (x) {
    ensureCss();
    const c = x.card || {}, h = c.hook || {}, cta = c.cta || {};
    const sec = (title, body) => body ? `<div><h4>${title}</h4>${body}</div>` : '';
    const p = v => v ? `<p>${e(v)}</p>` : '';
    return `<div class="sd">
      <div><div class="sd-tag">VIDEO ${e(x.slot || '')}${x.post_day ? ' · ' + e(x.post_day).toUpperCase() : ''}${x.week_start ? ' · WEEK OF ' + e(x.week_start) : ''}</div>
        <h3>${e(x.title)}</h3>
        <div class="sd-sub">BARB: ${e(c.barb || '')} | ${e(KIND[x.kind] || '')}${x.format ? ' | ' + e(x.format) : ''}</div></div>
      ${c.why_hook ? `<div class="sd-box"><b>Why ${e(c.barb || 'this hook')}:</b> ${e(c.why_hook)}</div>` : ''}
      ${x.reference_url ? sec('REFERENCE VIDEO', `<p><a href="${e(x.reference_url)}" target="_blank" rel="noopener">${e(x.reference_url.replace(/^https?:\/\/(www\.)?/, ''))}</a></p>${p(c.reference_note || x.reference_note)}`) : ''}
      ${sec('HOW WE MAKE IT OURS', p(c.make_it_ours))}
      ${sec('THE HOOK (Frame 1, on-screen text wins or loses it)', `<p class="sd-hook">On-screen text (frame 1): "${e(h.on_screen)}"${h.tension ? ` <small>· tension: ${e(h.tension)}</small>` : ''}</p>${h.visual ? `<p><b>Visual:</b> ${e(h.visual)}</p>` : ''}${h.first_line ? `<p><b>Narrated (first line):</b> "${e(h.first_line)}"</p>` : ''}`)}
      ${sec('THE SETUP (Seconds 3 to 12)', p(c.setup))}
      ${sec('THE PAYOFF', p(c.payoff))}
      ${sec('THE CTA', `${cta.ender ? `<p>Engagement ender: ${e(cta.ender)} (spoken and on screen)</p>` : ''}${cta.follow ? `<p>${e(cta.follow)}</p>` : ''}`)}
      ${(c.text_timeline || []).length ? sec('ON-SCREEN TEXT TIMELINE', `<p>${c.text_timeline.map(r => `${e(r.t)}: "${e(r.text)}"`).join(' | ')}</p>`) : ''}
      ${sec('AUDIO / MUSIC', p(c.audio))}
      ${sec('FILMING SETUP', p(c.filming_setup))}
      ${c.props ? sec('PROPS', p(c.props)) : ''}
      ${sec('EST. FILMING TIME', p(x.film_minutes ? `${x.film_minutes} minutes` : ''))}
      ${c.pro_tip ? `<div class="sd-tip"><b>PRO TIP:</b> ${e(c.pro_tip)}</div>` : ''}
      ${(c.script || []).length ? sec(`FULL SCRIPT${x.length_sec ? ` (${x.length_sec}s)` : ''}`, `<div class="sd-script">${c.script.map(r => `<div><div class="sd-dir"><span class="sd-t">${e(r.t)}</span>[${e(r.direction)}]</div><div>${e(r.line)}</div></div>`).join('')}</div>`) : ''}
      ${(c.backup_hooks || []).length ? sec('BACKUP HOOKS (if we repost)', `<ul>${c.backup_hooks.map(b => `<li>${e(b)}</li>`).join('')}</ul>`) : ''}
      ${sec('CAPTION (paste-ready)', `<p class="sd-caption">${e(c.caption_full || x.caption || '')}</p>${x.tags ? `<p>${e(x.tags)}</p>` : ''}`)}
    </div>`;
  };
})();
