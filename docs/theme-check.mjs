const {chromium}=await import(process.env.PLAYWRIGHT_MODULE||'playwright');
import {writeFile} from 'node:fs/promises';
const browser=await chromium.launch({headless:true,args:['--no-sandbox']});
const context=await browser.newContext({viewport:{width:1440,height:1080},colorScheme:'light'});
const page=await context.newPage();const errors=[];page.on('pageerror',e=>errors.push(e.message));
const checks=[];function check(label,pass){if(!pass)throw Error(label);checks.push(label)}
await page.goto('http://127.0.0.1:3000');await page.evaluate(()=>localStorage.clear());await page.reload();
check('Light system preference used on first visit',await page.getAttribute('html','data-theme')==='light');
check('Accessible label advertises next action',await page.locator('#themeToggle').getAttribute('aria-label')==='Switch to dark mode');
await page.screenshot({path:new URL('./dashboard-light.png',import.meta.url).pathname,fullPage:true});
await page.locator('#themeToggle').click();
check('Button switches to dark theme',await page.getAttribute('html','data-theme')==='dark');
check('Dark surfaces actually change',await page.evaluate(()=>getComputedStyle(document.body).backgroundColor)==='rgb(16, 24, 20)');
check('Accessible pressed state updates',await page.locator('#themeToggle').getAttribute('aria-pressed')==='true');
check('Preference persisted',await page.evaluate(()=>localStorage.getItem('reviewqueue-theme'))==='dark');
await page.reload();check('Dark choice survives reload',await page.getAttribute('html','data-theme')==='dark');
await page.emulateMedia({colorScheme:'light'});check('Explicit selection overrides system preference',await page.getAttribute('html','data-theme')==='dark');
await page.screenshot({path:new URL('./dashboard-dark.png',import.meta.url).pathname,fullPage:true});
await page.locator('tr[data-id="1"]').click();check('Dark proposal details inherit theme',await page.locator('.drawer').evaluate(e=>getComputedStyle(e).backgroundColor)==='rgb(16, 24, 20)');
await page.screenshot({path:new URL('./proposal-dark.png',import.meta.url).pathname,fullPage:true});await page.keyboard.press('Escape');
await page.locator('#new').click();check('Dark form fields use raised surface',await page.locator('.field input').evaluate(e=>getComputedStyle(e).backgroundColor)==='rgb(29, 41, 33)');await page.keyboard.press('Escape');
await page.locator('#themeToggle').focus();await page.keyboard.press('Enter');check('Keyboard toggles theme back to light',await page.getAttribute('html','data-theme')==='light');
await page.reload();check('Light choice survives reload',await page.getAttribute('html','data-theme')==='light');
const other=await context.newPage();await other.goto('http://127.0.0.1:3000');await other.locator('#themeToggle').click();await page.waitForFunction(()=>document.documentElement.dataset.theme==='dark');check('Theme preference synchronizes between tabs',true);await other.close();
for(const width of [390,360]){await page.setViewportSize({width,height:844});check(`Toggle visible at ${width}px`,await page.locator('#themeToggle').isVisible());check(`No page overflow at ${width}px`,await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));const box=await page.locator('#role').boundingBox();check(`Identity picker fits at ${width}px`,box.x+box.width<=width);if(width===390){await page.screenshot({path:new URL('./mobile-dark.png',import.meta.url).pathname,fullPage:true});await page.locator('#themeToggle').click();await page.screenshot({path:new URL('./mobile-light.png',import.meta.url).pathname,fullPage:true});await page.locator('#themeToggle').click()}}
const fresh=await browser.newContext({colorScheme:'dark'});const p=await fresh.newPage();await p.goto('http://127.0.0.1:3000');check('Dark system preference used without saved choice',await p.getAttribute('html','data-theme')==='dark');await fresh.close();
const restricted=await browser.newContext({colorScheme:'light'});await restricted.addInitScript(()=>Object.defineProperty(window,'localStorage',{get(){throw new DOMException('Denied','SecurityError')}}));const q=await restricted.newPage();q.on('pageerror',e=>errors.push(e.message));await q.goto('http://127.0.0.1:3000');await q.locator('#themeToggle').click();check('Toggle works when storage is blocked',await q.getAttribute('html','data-theme')==='dark');await restricted.close();
check('No browser runtime errors',errors.length===0);
await writeFile(new URL('./theme-results.json',import.meta.url),JSON.stringify({passed:checks.length,checks,errors},null,2));console.log(JSON.stringify({passed:checks.length,checks,errors},null,2));await browser.close();
