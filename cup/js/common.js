/* Shared navigation, localization, annual links and display state. */
(() => {
  'use strict';
  const ROOT='/cup/';
  // Replace with the existing Flutter preference key/encoding once verified.
  const LANGUAGE_KEY='hanzishu.cup.language';
  let lang='en', strings={}, config={}, initialized=false;
  let schoolData=null, schoolLoading=null, schoolSource=null;
  const openCountries=new Set();
  try {const saved=localStorage.getItem(LANGUAGE_KEY);lang=['en','zh'].includes(saved)?saved:(navigator.language.startsWith('zh')?'zh':'en');} catch (_) {}
  const get=async(path,json=false)=>{const res=await fetch(ROOT+path,{cache:'no-store'});if(!res.ok)throw Error(path+' '+res.status);return json?res.json():res.text();};
  const text=k=>strings[k]||k;
  function safeLink(value){if(typeof value!=='string'||!value.trim())return null;try{const u=new URL(value,location.href);return ['https:','http:'].includes(u.protocol)?u.href:null;}catch(_){return null;}}
  function translate(){document.documentElement.lang=lang==='zh'?'zh-Hans':'en';document.querySelectorAll('[data-i18n]').forEach(el=>{if(strings[el.dataset.i18n])el.textContent=text(el.dataset.i18n);});document.querySelectorAll('[data-lang]').forEach(el=>el.setAttribute('aria-pressed',String(el.dataset.lang===lang)));const key=document.body.dataset.title;document.title=(strings[key]||document.title.split(' | ')[0])+' | '+text('brand');document.querySelectorAll('[data-cup-label]').forEach(el=>{const y=document.body.dataset.year||config.currentYear;el.textContent=y?(lang==='zh'?`${y}年 · 汉字树杯`:`${y} HANZISHU CUP`):text('brand');});}
  function updateCards(){document.querySelectorAll('.card, .direct-entry').forEach(card=>{const a=card.querySelector('.card-action, .direct-action'),s=card.querySelector('.card-status, .direct-status');if(!a||!s)return;let value=card.dataset.href, fallback=false, status=card.dataset.status||'soon';const stage=card.dataset.stage;if(card.dataset.link){const entry=config.links?.[card.dataset.link]||{};value=entry[lang];if(!value){value=entry[lang==='en'?'zh':'en'];fallback=!!value;}}if(stage){if(config[stage+'Completed']){value=null;status='ended';}else if(!config[stage+'Open']){value=null;status='closed';}else if(!value){status='unavailable';}}const url=safeLink(value);a.hidden=!url;s.hidden=!!url;if(url){a.href=url;a.textContent=text(a.dataset.actionI18n||'view')+(fallback?' · '+text('original'):'');}else{a.removeAttribute('href');s.textContent=(s.dataset.statusPrefix?text(s.dataset.statusPrefix)+' · ':'')+text(status);}});}
  function archives(){const list=document.getElementById('archive-list');if(!list)return;list.replaceChildren();for(const year of (config.pastYears||[])){if(!Number.isInteger(year)||year===config.currentYear)continue;const card=document.createElement('article');card.className='card';const icon=document.createElement('div');icon.className='card-icon';icon.setAttribute('aria-hidden','true');icon.innerHTML='<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2M3 4v5h5"/></svg>';const h=document.createElement('h2');h.textContent=lang==='zh'?`${year}年汉字树杯`:`${year} Hanzishu Cup`;const p=document.createElement('p');p.textContent=lang==='zh'?'年度资料及赛事报道。':'Annual materials and competition reports.';const a=document.createElement('a');a.className='card-action';a.href=ROOT+year+'/';a.textContent=text('view');card.append(icon,h,p,a);list.append(card);}}
  function render(){translate();document.querySelectorAll('[data-edition-label]').forEach(el=>{const y=config.currentYear,n=config.edition;if(!y||!n)return;const suffix=n%100>=11&&n%100<=13?'th':({1:'st',2:'nd',3:'rd'}[n%10]||'th');const cn=['','一','二','三','四','五','六','七','八','九','十'][n]||n;el.textContent=lang==='zh'?`${y}年 · 第${cn}届`:`${y} · ${n}${suffix} Edition`;});updateCards();archives();renderSchools();}
  const continentLabels={'North America':'北美洲','South America':'南美洲','Asia':'亚洲','Europe':'欧洲','Africa':'非洲','Oceania':'大洋洲','Antarctica':'南极洲'};
  const continentOrder=['North America','Asia','Europe','Oceania','South America','Africa','Antarctica'];
  function element(tag,content,cls){const el=document.createElement(tag);if(content!==undefined)el.textContent=content;if(cls)el.className=cls;return el;}
  function renderSchools(){
    const host=document.getElementById('school-directory-content');if(!host||!config.currentYear)return;
    const preview=config.schoolListPreview===true;
    const heading=document.querySelector('#schools h2 span');heading.dataset.i18n=preview?'schools.previewHeading':'schools.heading';heading.textContent=text(heading.dataset.i18n);
    const path=config.currentYear+'/data/'+(preview?'schools-preview.json':'schools.json');
    if(schoolSource!==path){schoolSource=path;schoolData=null;schoolLoading=null;}
    if(!schoolData){if(schoolLoading)return;host.replaceChildren(element('p',text('schools.loading')));schoolLoading=Promise.all([get(config.currentYear+'/data/countries.json',true),get(path+'?v=4.4',true)]).then(([countries,schools])=>{if(schoolSource!==path)return;const map=new Map();for(const c of countries)for(const key of [c.code,c.name,c.nameCN])map.set(key.trim().toLowerCase(),c);const ids=new Set();const groups=new Map();for(const s of schools){const c=map.get(s.country.trim().toLowerCase());if(!c||!s.id||ids.has(s.id)||!s.name||!s.coordinator)throw Error('Invalid school record');ids.add(s.id);if(!groups.has(c.continent))groups.set(c.continent,new Map());const region=groups.get(c.continent);if(!region.has(c.code))region.set(c.code,{c,schools:[]});region.get(c.code).schools.push(s);}schoolData={groups,total:schools.length};renderSchools();}).catch(()=>{if(schoolSource===path)host.replaceChildren(element('p',text('schools.error'),'school-error'));}).finally(()=>{if(schoolSource===path)schoolLoading=null;});return;}
    host.replaceChildren();if(preview)host.append(element('p',text('schools.preview'),'school-preview'));
    const {groups,total}=schoolData;if(!total){host.append(element('p',text('schools.empty'),'school-empty'));return;}
    const nCountries=[...groups.values()].reduce((n,g)=>n+g.size,0);host.append(element('p',`${groups.size} ${text('schools.summary').replace('{countries}',nCountries).replace('{schools}',total)}`,'school-summary'));
    const nameOf=c=>lang==='zh'?c.nameCN:c.name;
    for(const region of continentOrder){if(!groups.has(region))continue;const group=element('div',undefined,'school-region');group.append(element('h3',lang==='zh'?continentLabels[region]:region));const countries=[...groups.get(region).values()].sort((a,b)=>b.schools.length-a.schools.length||nameOf(a.c).localeCompare(nameOf(b.c),lang==='zh'?'zh':'en'));
      for(const {c,schools} of countries){const details=element('details',undefined,'school-country');details.open=openCountries.has(c.code);details.addEventListener('toggle',()=>{if(!details.isConnected)return;if(details.open)openCountries.add(c.code);else openCountries.delete(c.code);});const summary=element('summary');const flag=String.fromCodePoint(...[...c.code].map(x=>127397+x.charCodeAt(0)));summary.append(element('span',flag+' '+nameOf(c)),element('span',lang==='zh'?`${schools.length} 所`:`${schools.length} ${schools.length===1?'school':'schools'}`,'school-count'));details.append(summary);const table=element('table',undefined,'school-table');const head=table.createTHead().insertRow();for(const k of ['schools.school','schools.coordinator']){const th=element('th',text(k));th.scope='col';head.append(th);}const body=table.createTBody();for(const s of schools){const tr=body.insertRow();tr.insertCell().textContent=s.name;tr.insertCell().textContent=s.coordinator;}details.append(table);group.append(details);}host.append(group);}
  }
  async function setLanguage(next){if(!['en','zh'].includes(next))return;try{const data=await get('l10n/'+next+'.json?v=4.4',true);lang=next;strings=data;try{localStorage.setItem(LANGUAGE_KEY,lang);}catch(_){}render();}catch(e){showError();}}
  function showError(){if(document.querySelector('.error'))return;const el=document.createElement('p');el.className='error';el.setAttribute('role','status');el.textContent=strings.error||'Some site information could not be loaded. Please refresh.';document.querySelector('main')?.prepend(el);}
  async function refresh(){try{config=await get('config/cup_config.json',true);render();}catch(e){config={};render();showError();}}
  async function init(){try{const [header,footer,dict]=await Promise.all([get('includes/header.html?v=4.4'),get('includes/footer.html?v=4.4'),get('l10n/'+lang+'.json?v=4.4',true)]);strings=dict;document.getElementById('header').innerHTML=header;document.getElementById('footer').innerHTML=footer;document.querySelector(`[data-menu="${document.body.dataset.page}"]`)?.setAttribute('aria-current','page');document.querySelectorAll('[data-lang]').forEach(b=>b.addEventListener('click',()=>setLanguage(b.dataset.lang)));const toggle=document.querySelector('.nav-toggle'),nav=document.querySelector('#main-nav');toggle.addEventListener('click',()=>{const open=nav.classList.toggle('open');toggle.setAttribute('aria-expanded',String(open));});initialized=true;await refresh();}catch(e){showError();}}
  window.addEventListener('focus',()=>{if(initialized)refresh();});window.addEventListener('pageshow',e=>{if(e.persisted&&initialized)refresh();});document.addEventListener('visibilitychange',()=>{if(!document.hidden&&initialized)refresh();});if(document.body.dataset.page==='compete'||document.body.dataset.page==='practice')setInterval(()=>{if(initialized&&!document.hidden)refresh();},30000);
  init();
})();

// Profile images: local files take priority; candidate URLs are review-only.
document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('[data-image]').forEach(box => {
    const img = new Image(); img.alt = '';
    let candidate = box.dataset.candidate;
    img.onload = () => { box.querySelector('span').hidden = true; box.append(img); };
    img.onerror = () => { if (candidate) { const url = candidate; candidate = null; img.src = url; } };
    img.src = box.dataset.image;
  });
});
