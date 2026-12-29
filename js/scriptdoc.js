// Renders a finished video script card in the same layout as Deep's script doc (The Trust Engine).
// Used by the OS Scripts tab and the creator page (script.html). Plain HTML, styled with the sd- classes below.
(function () {
  const e = s => String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  const css = `.sd{display:grid;gap:14px;line-height:1.5}
.sd .sd-tag{font-size:12px;font-weight:700;letter-spacing:.03em;color:#B07A1E}
.sd h3{margin:0;font-size:20px}
.sd .sd-sub{font-size:13px;font-weight:700;color:var(--muted,#4E5E3F)}
.sd .sd-box{border:1px solid var(--line,#DDD8C8);border-radius:10px;padding:10px 12px;background:var(--soft,#F3F1EA)}
.sd .sd-tip{border:1px solid #E5C77D;border-radius:10px;padding:10px 12px;background:#FBF4E2;color:#2A2413}
.sd h4{margin:0 0 4px;font-size:12px;font-weight:700;letter-spacing:.03em;color:#B07A1E}
.sd p{margin:0}
.sd .sd-hook{font-size:17px;font-weight:700}
.sd .sd-script{font-family:ui-monospace,Menlo,Consolas,monospace;font-size:13px;display:grid;gap:6px;background:var(--soft,#F3F1EA);border-radius:10px;padding:12px}
.sd .sd-dir{color:var(--muted,#6B6B6B)}
.sd .sd-t{color:#B07A1E;font-weight:700;margin-right:6px}
.sd ul{margin:4px 0 0 18px;padding:0}
.sd .sd-caption{white-space:pre-wrap}
.sd .sd-shots{display:grid;gap:6px;margin:0;padding:0;list-style:none;counter-reset:shot}
.sd .sd-shots li{display:grid;grid-template-columns:auto 1fr;gap:2px 10px;padding:8px 10px;border-radius:10px;background:var(--soft,#F3F1EA);counter-increment:shot}
.sd .sd-shots li::before{content:counter(shot);font-weight:700;color:#B07A1E;grid-row:span 2}
.sd .sd-shots li.money{background:#FBF4E2;border:1px solid #E5C77D;color:#2A2413}
.sd .sd-shots small{color:var(--muted,#6B6B6B)}
.sd .sd-shots li.money small{color:#5A5136}
.sd .sd-two{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:12px}
.sd ol{margin:4px 0 0 18px;padding:0}
.sd .sd-rvo{display:grid;grid-template-columns:auto minmax(0,1fr) minmax(0,1fr);gap:1px;background:var(--line,#DDD8C8);border:1px solid var(--line,#DDD8C8);border-radius:10px;overflow:hidden;font-size:14px}
.sd .sd-rvo>div{background:var(--surface,#FFFDFA);padding:8px 10px}
.sd .sd-rvo .h{font-weight:700;background:var(--soft,#F3F1EA)}
.sd .sd-rvo .o{font-weight:600}
.sd .sd-prod{border:1px solid #9CC3A6;border-radius:10px;padding:10px 12px;background:#EEF6EF;color:#12261B;display:grid;gap:4px}
@media print{.sd .sd-box,.sd .sd-tip,.sd .sd-script{break-inside:avoid}}`;
  function ensureCss() {
    if (document.getElementById('sd-css')) return;
    const st = document.createElement('style'); st.id = 'sd-css'; st.textContent = css; document.head.appendChild(st);
  }
  const KIND = { reach: 'Story video (no product)', trust: 'Trust video (honest answer)', product: 'Product video' };
  const STYLE = { talking: 'Talking video: you speak the whole way', silent: 'Silent video: music and text on screen, no talking', recipe: 'Her hands + her voiceover', skit: 'Skit: she plays every role' };
  window.scriptDoc = function (x) {
    ensureCss();
    const c = x.card || {}, h = c.hook || {}, cta = c.cta || {};
    const sec = (title, body) => body ? `<div><h4>${title}</h4>${body}</div>` : '';
    const p = v => v ? `<p>${e(v)}</p>` : '';
    const series = x.series || c.series, ep = x.episode || c.episode, pillar = x.pillar || c.pillar, style = c.style || (x.opening_type === 'voiceover' ? 'recipe' : x.opening_type === 'text' ? 'silent' : '');
    const silent = style === 'silent', rvo = c.reference_vs_ours || [], pu = c.product_use;
    const formula = c.formula || (x.plan || {}).formula || x.formula, route = ({ wellness_shot: 'Wellness Shot', upgrade_drink: 'Upgrade Your Drink', lab_proof: 'Lab Test Check' })[formula], variant = c.variant || (x.plan || {}).variant || x.variant, theme = c.theme_line || (x.plan || {}).theme_line;
    const rc = c.recipe, shots = c.shot_list || [], chars = c.characters || [];
    return `<div class="sd">
      <div><div class="sd-tag">VIDEO ${e(x.slot || '')}${x.post_day ? ' · ' + e(x.post_day).toUpperCase() : ''}${x.week_start ? ' · WEEK OF ' + e(x.week_start) : ''}</div>
        <h3>${e(x.title)}</h3>
        <div class="sd-sub">BARB: ${e(c.barb || '')}${pillar ? ' | ' + e(pillar) : ''}${route ? ` | Route: ${e(route)}${variant ? ' (' + e(variant) + ')' : ''}` : series ? ` | Series: ${e(series)}${ep ? ' (Ep ' + e(ep) + ')' : ''}` : ''}</div>
        <div class="sd-sub" style="font-weight:600">${e(STYLE[style] || KIND[x.kind] || '')}${style && KIND[x.kind] ? ' · ' + e(KIND[x.kind]) : ''}${x.format ? ' · ' + e(x.format) : ''}</div></div>
      ${c.why_hook ? `<div class="sd-box"><b>Why ${e(c.barb || 'this hook')}:</b> ${e(c.why_hook)}</div>` : ''}
      ${x.reference_url ? sec('REFERENCE VIDEO', `<p><a href="${e(x.reference_url)}" target="_blank" rel="noopener">${e(x.reference_url.replace(/^https?:\/\/(www\.)?/, ''))}</a></p>${p(c.reference_note || x.reference_note)}`) : ''}
      ${rvo.length ? sec('THE REFERENCE, BEAT BY BEAT, AND WHAT YOU DO IN OURS', `<div class="sd-rvo"><div class="h">Time</div><div class="h">In the reference</div><div class="h">In ours</div>${rvo.map(r => `<div class="sd-t">${e(r.t)}</div><div>${e(r.reference)}</div><div class="o">${e(r.ours)}</div>`).join('')}</div>`) : ''}
      ${sec('HOW WE MAKE IT OURS', p(c.make_it_ours))}
      ${pu ? `<div class="sd-prod"><div><b>OUR PRODUCT IN THIS VIDEO:</b> ${e(pu.product)}${pu.when ? ' · ' + e(pu.when) : ''}</div><div><b>What you do with it:</b> ${e(pu.how)}</div>${pu.label ? `<div><b>Label to camera:</b> ${e(pu.label)}</div>` : ''}</div>` : x.kind === 'reach' && c.script ? `<div class="sd-box"><b>No product in this video.</b> It is a story video.</div>` : ''}
      ${chars.length ? sec('CHARACTERS (all played by you)', `<ul>${chars.map(k => `<li><b>${e(k.name)}</b>${k.how ? ': ' + e(k.how) : ''}</li>`).join('')}</ul>`) : ''}
      ${sec('THE HOOK (Frame 1, on-screen text wins or loses it)', `<p class="sd-hook">On-screen text (frame 1): "${e(h.on_screen)}"${h.tension ? ` <small>· tension: ${e(h.tension)}</small>` : ''}</p>${h.visual ? `<p><b>Visual:</b> ${e(h.visual)}</p>` : ''}${h.first_line ? `<p><b>Narrated (first line):</b> "${e(h.first_line)}"</p>` : ''}`)}
      ${sec('THE SETUP (Seconds 3 to 12)', p(c.setup))}
      ${sec('THE PAYOFF', p(c.payoff))}
      ${route && theme ? sec('THE THEME LINE (word for word, right before the call to action)', `<p class="sd-hook">"${e(theme)}" <small>· ${silent ? 'text on screen in its own shot' : 'spoken and on screen'}</small></p>`) : ''}
      ${sec('THE CALL TO ACTION (one only)', `${cta.ender ? `<p>${e(cta.ender)} ${silent ? '(text on screen in the last shot, and in the caption)' : '(spoken and on screen)'}</p>` : ''}${cta.follow ? `<p>${e(cta.follow)}</p>` : ''}`)}
      ${rc ? `<div class="sd-box">${sec('THE RECIPE: ' + e(rc.name || ''), `<div class="sd-two"><div><b>You'll need</b><ul>${(rc.ingredients || []).map(i => `<li>${e(i)}</li>`).join('')}</ul></div><div><b>How</b><ol>${(rc.steps || []).map(i => `<li>${e(i)}</li>`).join('')}</ol></div></div>`)}</div>` : ''}
      ${shots.length ? sec('SHOT LIST', `<ul class="sd-shots">${shots.map(k => `<li class="${k.money ? 'money' : ''}"><span>${k.money ? '<b>MONEY SHOT (film at 60fps):</b> ' : ''}${e(k.shot)}</span><small>${e(k.framing || '')}</small></li>`).join('')}</ul>`) : ''}
      ${(c.text_timeline || []).length ? sec('ON-SCREEN TEXT TIMELINE', `<p>${c.text_timeline.map(r => `${e(r.t)}: "${e(r.text)}"`).join(' | ')}</p>`) : ''}
      ${sec(silent ? 'SOUND (no talking, no voiceover)' : 'AUDIO / MUSIC', p(c.audio) + (silent && x.reference_url ? '<p><small>Tip: open the reference reel, tap the sound name at the bottom and choose Use audio if Instagram offers it.</small></p>' : ''))}
      ${sec('FILMING SETUP', p(c.filming_setup))}
      ${c.props ? sec('PROPS', p(c.props)) : ''}
      ${sec('EST. FILMING TIME', p(x.film_minutes ? `${x.film_minutes} minutes` : ''))}
      ${c.pro_tip ? `<div class="sd-tip"><b>PRO TIP:</b> ${e(c.pro_tip)}</div>` : ''}
      ${(c.script || []).length ? sec(`${silent ? 'SHOT BY SHOT' : 'FULL SCRIPT'}${x.length_sec ? ` (${x.length_sec}s)` : ''}${silent ? ': nobody talks. Do each shot as written; the words are the text on screen' : style === 'recipe' ? ': each line is one shot, the words are your voiceover' : (c.characters || []).length ? ': each line says which character you are' : ': read the lines word for word'}`, `<div class="sd-script">${c.script.map(r => `<div><div class="sd-dir"><span class="sd-t">${e(r.t)}</span>[${e(r.direction)}]</div><div>${silent ? (r.line ? 'Text on screen: "' + e(r.line) + '"' : '(no text in this shot)') : e(r.line)}</div></div>`).join('')}</div>`) : ''}
      ${(c.backup_hooks || []).length ? sec('BACKUP HOOKS (if we repost)', `<ul>${c.backup_hooks.map(b => `<li>${e(b)}</li>`).join('')}</ul>`) : ''}
      ${sec('CAPTION (paste-ready)', `<p class="sd-caption">${e(c.caption_full || x.caption || '')}</p>${x.tags ? `<p>${e(x.tags)}</p>` : ''}`)}
    </div>`;
  };
})();
