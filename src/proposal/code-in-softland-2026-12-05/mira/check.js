// The picture's behaviour, checked in a headless browser.
//
//     node mira/check.js              (from the experiment's folder, after the build)
//     node mira/check.js <folder>     also writes a few pictures into <folder>
//
// It opens mira/index.html at a desktop and at a phone size and does what a
// reader would: hovers, clicks, uses the keyboard, drags, taps, changes the
// width. Each line it prints is one thing that held or failed. It needs
// Playwright with a Chromium, as this container has; it checks no other
// browser, no real phone and no screen reader.
const { chromium } = require('playwright');
const path = require('path');
const file = path.join(__dirname, 'index.html');
const out = process.argv[2] ? path.resolve(process.argv[2]) : null;
const shot = (page, o) => (out ? page.screenshot(o) : null);   // pictures only when a folder is given
const ok = (name, cond, extra) => console.log((cond ? 'ok   ' : 'FAIL ') + name + (extra ? '  ' + extra : ''));
(async () => {
  const browser = await chromium.launch();
  const errs = [];
  // ---------- desktop, mouse
  let ctx = await browser.newContext({ viewport: { width: 1280, height: 900 } });
  let page = await ctx.newPage();
  page.on('console', m => { if (m.type() === 'error' && !/ERR_|fonts\.g/.test(m.text())) errs.push(m.text()); });
  page.on('pageerror', e => errs.push('pageerror: ' + e.message));
  await page.goto('file://' + file, { waitUntil: 'load' });
  await page.waitForTimeout(1700);
  const st = () => page.evaluate(() => ({
    picked: document.getElementById('frame').classList.contains('picked'),
    on: document.querySelectorAll('.m.on').length, sel: document.querySelectorAll('.m.sel').length,
    rowsOn: document.querySelectorAll('.row.on').length, over: document.querySelectorAll('.over path').length,
    h2: (document.querySelector('#card h2') || {}).textContent || '', head: (document.querySelector('#card .chead span:nth-child(2)') || {}).textContent || '',
    refs: document.querySelectorAll('#card .ref').length, linksOn: document.querySelectorAll('.links line.on').length,
    lens: document.querySelector('.seg [aria-pressed="true"]').dataset.lens, tip: !document.getElementById('tip').hidden ? document.getElementById('tip').textContent : null,
  }));
  // hover a row, then a mark
  const row = page.locator('rect.row[data-id="#g14"]');
  await row.hover({ position: { x: 100, y: 6 } }); await page.waitForTimeout(150);
  let s = await st(); ok('hover on a row shows its claim', s.tip && /Claim · guessed before the runs/.test(s.tip) && /15%/.test(s.tip), s.tip);
  await shot(page, { path: `${out}/t-hover.png`, clip: { x: 20, y: 140, width: 900, height: 420 } });
  await page.locator('g.m.bear[data-key="#e-share>#g14"]').hover(); await page.waitForTimeout(150);
  s = await st(); ok('hover on a mark shows its observation and role', s.tip && /Evidence · opposes/.test(s.tip) && /37\.5%/.test(s.tip), s.tip);
  // click the mark
  await page.locator('g.m.bear[data-key="#e-share>#g14"]').click(); await page.waitForTimeout(300);
  s = await st(); ok('click on a mark opens its card', s.picked && /37\.5%/.test(s.h2) && s.sel === 2 && s.over === 2, JSON.stringify(s));
  const href = await page.evaluate(() => document.querySelector('#card a.file').href);
  ok('the card links the file at its line', /runs\/change-rate\/RESULT\.md\?plain=1#L343$/.test(href), href);
  // follow a reference in the card: the study
  await page.locator('#card .ref[data-go="#s-changes"]').click(); await page.waitForTimeout(300);
  s = await st(); ok('a reference in the card picks that record', /Where the changes go/.test(s.h2) && s.refs >= 16, JSON.stringify({ h2: s.h2, refs: s.refs, over: s.over }));
  // Escape
  await page.keyboard.press('Escape'); await page.waitForTimeout(200);
  s = await st(); ok('Escape clears', !s.picked && s.on === 0 && s.over === 0);
  // click a row; click empty stage
  await row.click({ position: { x: 100, y: 6 } }); await page.waitForTimeout(250);
  s = await st(); ok('click on a row picks the claim', s.picked && /15%/.test(s.h2) && /guessed before/.test(s.head), s.head);
  await page.mouse.click(60, 560); await page.waitForTimeout(250);
  s = await st(); ok('click on empty stage clears', !s.picked, JSON.stringify(s));
  // line header
  await page.locator('.ql[data-id="#q5"]').click(); await page.waitForTimeout(250);
  s = await st(); ok('click on a line of the sheet lists its claims', /optimise/.test(s.h2) && s.refs === 22, 'refs ' + s.refs);
  // the key: a kind
  await page.keyboard.press('Escape');
  await page.locator('.krow[data-kind="Evidence"]').click(); await page.waitForTimeout(250);
  s = await st(); ok('a kind in the key lights its marks', s.on === 154 && /Evidence/.test(s.h2), 'on ' + s.on);
  await shot(page, { path: `${out}/t-kind.png`, fullPage: false });
  await page.keyboard.press('Escape');
  // keyboard: focus a row, Enter
  await page.locator('rect.row[data-id="#t1.2"]').focus(); await page.keyboard.press('Enter'); await page.waitForTimeout(250);
  s = await st(); ok('Enter on a focused row picks it', /file in pieces/.test(s.h2), s.h2);
  const bare = await page.evaluate(() => document.querySelector('#card').textContent.includes('No observation stands under it'));
  ok('a bare claim says that nothing stands under it', bare);
  await page.keyboard.press('Escape');
  // open question, request
  await page.locator('g.m.oq[data-id="#o3"]').click(); await page.waitForTimeout(250);
  s = await st(); ok('an open question lights the claims that address it', s.over === 6 && s.refs === 6, JSON.stringify({ over: s.over, refs: s.refs }));
  await page.locator('g.m.req[data-id="#r1"]').click(); await page.waitForTimeout(250);
  s = await st(); ok('a request shows its claim and its study', s.over === 2 && /store alone/.test(s.h2), JSON.stringify({ over: s.over }));
  await shot(page, { path: `${out}/t-request.png`, fullPage: false });
  await page.keyboard.press('Escape');
  // pulled, with a pick carried over, a drag, and back
  await page.locator('.krow[data-kind="Study"]').click();
  await page.click('[data-lens="pulled"]'); await page.waitForTimeout(6800);
  s = await st(); ok('pulled lens settles and keeps the pick', s.lens === 'pulled' && s.on === 29, 'on ' + s.on);
  await page.keyboard.press('Escape');
  const before = await page.evaluate(() => { const n = window.__map.sim.byId.get('#s-changes'); return { x: n.x, y: n.y }; });
  const box = await page.locator('g.m.study[data-id="#s-changes"]').boundingBox();
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2); await page.mouse.down();
  await page.mouse.move(box.x + 120, box.y - 90, { steps: 8 }); await page.waitForTimeout(200);
  const held = await page.evaluate(() => { const n = window.__map.sim.byId.get('#s-changes'); return { x: n.x, y: n.y }; });
  await page.mouse.up(); await page.waitForTimeout(1500);
  s = await st(); ok('a drag moves a mark and does not pick it', Math.hypot(held.x - before.x, held.y - before.y) > 60 && !s.picked, JSON.stringify({ before, held }));
  await page.locator('g.m.claim[data-id="#g14"]').click(); await page.waitForTimeout(300);
  s = await st(); ok('a click in the pulled lens picks, and lights its lines', s.picked && /15%/.test(s.h2) && s.linksOn >= 2, 'links on ' + s.linksOn);
  await shot(page, { path: `${out}/t-pulled-pick.png`, fullPage: false });
  await page.locator('.lines button[data-go="#q3"]').click(); await page.waitForTimeout(300);
  s = await st(); ok('the list of lines under the pulled lens picks a line', /extraction/.test(s.h2));
  await page.click('[data-lens="sorted"]'); await page.waitForTimeout(1200);
  const back = await page.evaluate(() => { const m = document.querySelector('g.m.claim[data-id="#g14"]'); const r = m.getBoundingClientRect(), row = document.querySelector('rect.row[data-id="#g14"]').getBoundingClientRect(); return Math.abs(r.top + r.height / 2 - (row.top + row.height / 2)); });
  ok('back in the sorted lens every mark is in its row again', back < 3, 'off by ' + back.toFixed(1));
  // resize while pulled, then sorted
  await page.setViewportSize({ width: 1000, height: 800 }); await page.waitForTimeout(600);
  const w1 = await page.evaluate(() => ({ sw: document.documentElement.scrollWidth, cw: document.documentElement.clientWidth }));
  ok('no sideways scroll at 1000 wide', w1.sw <= w1.cw, JSON.stringify(w1));
  await shot(page, { path: `${out}/t-1000.png`, fullPage: true });
  await ctx.close();
  // ---------- phone, touch
  ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, hasTouch: true, isMobile: true });
  page = await ctx.newPage();
  page.on('console', m => { if (m.type() === 'error' && !/ERR_|fonts\.g/.test(m.text())) errs.push('phone: ' + m.text()); });
  page.on('pageerror', e => errs.push('phone pageerror: ' + e.message));
  await page.goto('file://' + file, { waitUntil: 'load' });
  await page.waitForTimeout(1700);
  await page.locator('rect.row[data-id="#g28"]').scrollIntoViewIfNeeded();
  await page.locator('g.m.bear[data-key$=">#g28"]').nth(3).tap(); await page.waitForTimeout(600);
  ok('phone: a tap on a mark inside a row picks the row\'s claim', await page.evaluate(() => /slow proof as it stood/.test(document.querySelector('#card h2').textContent)));
  const ph = await page.evaluate(() => { const c = document.getElementById('card').getBoundingClientRect(); const m = document.querySelector('rect.row[data-id="#g28"]').getBoundingClientRect();
    return { cardTop: c.top, cardH: c.height, rowBottom: m.bottom, vh: innerHeight, long: !!document.querySelector('#card h2.long'), sw: document.documentElement.scrollWidth, cw: document.documentElement.clientWidth }; });
  ok('phone: a tap opens the card as a sheet, and the picked row stays in view', ph.cardTop > 300 && ph.rowBottom < ph.cardTop && ph.long && ph.sw <= ph.cw, JSON.stringify(ph));
  await shot(page, { path: `${out}/t-phone-sheet.png` });
  await page.locator('#card [data-close]').tap(); await page.waitForTimeout(300);
  ok('phone: Close puts the sheet away', await page.evaluate(() => !document.getElementById('frame').classList.contains('picked')));
  await page.locator('[data-lens="pulled"]').tap(); await page.waitForTimeout(6800);
  const pp = await page.evaluate(() => ({ sw: document.documentElement.scrollWidth, cw: document.documentElement.clientWidth, a: window.__map.sim.alpha }));
  ok('phone: pulled lens fits the width', pp.sw <= pp.cw, JSON.stringify(pp));
  await ctx.close();
  console.log(errs.length ? 'FAIL script errors\n' + [...new Set(errs)].join('\n') : 'ok   no script errors');
  await browser.close();
})();
