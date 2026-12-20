(() => {
const KEY='site-cookie-consent-v1';
const read=()=>{try{return JSON.parse(localStorage.getItem(KEY)||'null')}catch(_){return null}};
const save=v=>{const x={essential:true,analytics:!!v.analytics,marketing:!!v.marketing,decided:true,updatedAt:new Date().toISOString(),version:1};localStorage.setItem(KEY,JSON.stringify(x));window.dispatchEvent(new CustomEvent('cookieconsent:updated',{detail:x}))};
const css=document.createElement('style');css.textContent=`
#cc-root{position:fixed;z-index:99999;left:16px;right:16px;bottom:16px;display:flex;justify-content:center;font:14px/1.5 system-ui,-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif;color:#172033}
#cc-root[hidden],#cc-manage[hidden]{display:none}#cc-panel{width:min(100%,820px);background:#fff;border:1px solid #dce3ec;border-radius:18px;box-shadow:0 18px 60px rgba(15,23,42,.22);padding:20px}
#cc-panel *{box-sizing:border-box}#cc-panel h2{margin:0 0 7px;font-size:18px;line-height:1.25;color:#111827}#cc-panel p{margin:0;color:#5b6473;font-size:13px}#cc-panel a{color:#3157c8;text-decoration:underline;text-underline-offset:2px}
#cc-actions{display:flex;flex-wrap:wrap;gap:9px;margin-top:16px}#cc-actions button,#cc-save{appearance:none;border:1px solid #cbd5e1;border-radius:10px;padding:10px 14px;font:600 13px system-ui;cursor:pointer;background:#fff;color:#1f2937;min-height:42px}
#cc-actions .cc-primary,#cc-save{background:#2457d6;border-color:#2457d6;color:#fff}#cc-settings{display:none;margin-top:15px;padding-top:14px;border-top:1px solid #e5e7eb}#cc-settings[aria-hidden="false"]{display:block}
.cc-choice{display:flex;align-items:flex-start;gap:10px;padding:10px 0;border-bottom:1px solid #eef1f5}.cc-choice input{width:18px;height:18px;margin:2px 0 0;accent-color:#2457d6;flex:none}.cc-choice strong{display:block;font-size:13px;color:#202938}.cc-choice small{display:block;color:#667085;font-size:12px;margin-top:2px}
#cc-manage{position:fixed;z-index:99998;bottom:12px;right:12px;border:1px solid #d1d5db;border-radius:999px;background:#fff;color:#344054;padding:8px 12px;font:600 12px system-ui;box-shadow:0 3px 14px rgba(15,23,42,.12);cursor:pointer}
#cc-actions button:focus-visible,#cc-save:focus-visible,#cc-manage:focus-visible{outline:3px solid #93c5fd;outline-offset:2px}
@media(max-width:560px){#cc-root{left:8px;right:8px;bottom:8px}#cc-panel{padding:16px;border-radius:15px;max-height:calc(100dvh - 16px);overflow:auto}#cc-panel h2{font-size:17px}#cc-actions{display:grid;grid-template-columns:1fr 1fr}#cc-actions button{width:100%;padding:10px 8px;font-size:12px}#cc-actions .cc-primary{grid-column:1/-1;grid-row:1}}
`;document.head.appendChild(css);
const root=document.createElement('div');root.id='cc-root';root.hidden=true;root.innerHTML=`<section id="cc-panel" role="dialog" aria-modal="false" aria-labelledby="cc-title" aria-describedby="cc-copy"><h2 id="cc-title">Your privacy choices</h2><p id="cc-copy">We use essential storage to make this site work. With your permission, optional analytics and advertising technologies may help us improve this free service. You can change your choice at any time. Read our <a href="/privacy-policy/" id="cc-privacy">Privacy Policy</a>.</p><div id="cc-settings" aria-hidden="true"><label class="cc-choice"><input type="checkbox" checked disabled><span><strong>Essential</strong><small>Required for core features and saving your privacy choice.</small></span></label><label class="cc-choice"><input id="cc-analytics" type="checkbox"><span><strong>Analytics</strong><small>Helps us understand aggregate site usage and improve the experience.</small></span></label><label class="cc-choice"><input id="cc-marketing" type="checkbox"><span><strong>Advertising</strong><small>Allows advertising technologies and related measurement, where available.</small></span></label><button id="cc-save" type="button">Save my choices</button></div><div id="cc-actions"><button class="cc-primary" id="cc-accept" type="button">Accept all</button><button id="cc-reject" type="button">Reject optional</button><button id="cc-customize" type="button">Customise</button></div></section>`;
const manage=document.createElement('button');manage.id='cc-manage';manage.type='button';manage.textContent='Privacy settings';manage.hidden=true;document.body.append(root,manage);
const $=id=>root.querySelector('#'+id),settings=$('cc-settings'),analytics=$('cc-analytics'),marketing=$('cc-marketing');
const show=edit=>{root.hidden=false;manage.hidden=true;settings.setAttribute('aria-hidden',String(!edit));$('cc-actions').style.display=edit?'none':'flex';analytics.checked=!!read()?.analytics;marketing.checked=!!read()?.marketing;$('cc-title').textContent=edit?'Manage privacy preferences':'Your privacy choices'};
const close=()=>{root.hidden=true;manage.hidden=false};
const apply=v=>{save(v);close()};
$('cc-accept').onclick=()=>apply({analytics:true,marketing:true});$('cc-reject').onclick=()=>apply({analytics:false,marketing:false});$('cc-customize').onclick=()=>show(true);$('cc-save').onclick=()=>apply({analytics:analytics.checked,marketing:marketing.checked});manage.onclick=()=>show(true);
const a=document.createElement('a');a.href='#cookie-settings';a.textContent='Cookie settings';a.style.cssText='font:inherit;color:inherit;text-decoration:underline;cursor:pointer';a.onclick=e=>{e.preventDefault();show(true)};
const footer=document.querySelector('footer');if(footer){const h=document.createElement('div');h.style.cssText='padding:10px 16px;text-align:center;font-size:12px;opacity:.85';h.append(a);footer.append(h)}
if(!read()?.decided)show(false);else manage.hidden=false;
window.SiteCookieConsent={getPreferences:read,openSettings:()=>show(true),hasConsent:c=>c==='essential'||!!read()?.[c],loadOptional:(c,fn)=>{if(!window.SiteCookieConsent.hasConsent(c))return false;fn();return true}};

  const ADSTERRA_SRC = "https://abscloud.org/1/866d604b517fb1d42e40bf22b0a1fc2c";
  const loadAdvertising = () => {
    if (!read()?.marketing || document.querySelector('script[data-consented-popunder]')) return;
    const script = document.createElement('script');
    script.setAttribute('data-cfasync', 'false');
    script.setAttribute('data-consented-popunder', 'true');
    script.src = ADSTERRA_SRC;
    document.head.appendChild(script);
  };
  window.addEventListener('cookieconsent:updated', (event) => {
    if (event.detail?.marketing) loadAdvertising();
    else if (document.querySelector('script[data-consented-popunder]')) window.location.reload();
  });
  if (read()?.marketing) loadAdvertising();
})();