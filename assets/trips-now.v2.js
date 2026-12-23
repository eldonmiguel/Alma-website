/* "Upcoming trips" block (Home + Volunteer info, EN + ES). The markup in the HTML is the first paint;
   this script refreshes it from /api/missions.json (the Hub's missions). Change trips in the Hub, not here. */
(function(root){
var HUB='https://hub.aloveformissionsabroad.com/';
var MO={en:['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'],es:['ene','feb','mar','abr','may','jun','jul','ago','sep','oct','nov','dic']};
var NEED=[[/\bnurses\b/gi,'enfermeras y enfermeros'],[/\bsurgical techs?\b/gi,'instrumentistas'],[/\binterpreters\b/gi,'intérpretes'],[/\btranslators\b/gi,'intérpretes'],[/\bnon-medical volunteers\b/gi,'voluntarios no médicos'],[/\banesthesia providers\b/gi,'anestesiólogos y enfermeros anestesistas'],[/\bsurgeons\b/gi,'cirujanos'],[/\bfirst assistants\b/gi,'primeros ayudantes'],[/\bdentists\b/gi,'odontólogos']];
var CANON_SPEC={general_surgery:{en:'General surgery',es:'Cirugía general'},ent:{en:'ENT (otolaryngology)',es:'ORL (otorrinolaringología)'},endoscopy:{en:'Endoscopy (colonoscopies and endoscopies)',es:'Endoscopía (colonoscopías y endoscopías)'},orthopedics_arthroscopy:{en:'Arthroscopy (arthroscopic procedures)',es:'Artroscopía (procedimientos artroscópicos)'},orthopedics_total_joints:{en:'Total joints (shoulder, knee, and hip replacements)',es:'Prótesis articulares (reemplazo de hombro, rodilla y cadera)'},gynecology:{en:'Gynecology',es:'Ginecología'},plastic_surgery:{en:'Plastic surgery',es:'Cirugía plástica'},ophthalmology:{en:'Ophthalmology (cataract surgery)',es:'Oftalmología (cirugía de cataratas)'},dental_oral_surgery:{en:'Dental and oral surgery',es:'Odontología y cirugía oral'},endocrine_surgery:{en:'Endocrine surgery',es:'Cirugía endocrina'},urology:{en:'Urology',es:'Urología'},pediatric_surgery:{en:'Pediatric surgery',es:'Cirugía pediátrica'}};
var TYPE=[[/Endoscopy \(colonoscopies and endoscopies\): possible, to be announced/gi,'Endoscopía (colonoscopías y endoscopías): posible, por anunciar'],[/GI \/ endoscopy: possible, to be announced/gi,'Endoscopía (colonoscopías y endoscopías): posible, por anunciar'],[/Arthroscopy \(arthroscopic procedures\)/gi,'Artroscopía (procedimientos artroscópicos)'],[/Total joints \(shoulder, knee, and hip replacements\)/gi,'Prótesis articulares (reemplazo de hombro, rodilla y cadera)'],[/ENT \(otolaryngology\)/gi,'ORL (otorrinolaringología)'],[/\bArthroscopy\b/gi,'Artroscopía (procedimientos artroscópicos)'],[/\bGynecology\b/gi,'Ginecología'],[/\bENT\b/g,'ORL (otorrinolaringología)'],[/\bEndocrine Surgery\b/gi,'Cirugía endocrina'],[/\bGeneral Surgery\b/gi,'Cirugía general'],[/\bTotal joints?\b/gi,'Prótesis articulares (reemplazo de hombro, rodilla y cadera)'],[/\s*(?:&|\band\b)\s*/gi,' y ']];
var L={en:{head:'Upcoming mission trips',kicker:'Open to volunteers',sub:'Pick a trip, then sign up in the Volunteer Hub.',signup:'Sign up',details:'Trip details',need:'Most needed',tba:'Dates TBA',loc:'Location TBA',aria:'Sign up for the trip on',
 cost:'<b>Volunteer payment:</b> $2,000 for providers, $1,500 for everyone else, plus your own flight and food. The CHG grant is not meant to cover your volunteer payment.',costlink:'Costs & what to expect',
 next:'Next trip',see:'See upcoming trips'},
 es:{head:'Próximas jornadas',kicker:'Abiertas a voluntarios',sub:'Elige una jornada y luego inscríbete en el Portal de Voluntarios.',signup:'Inscribirme',details:'Detalles',need:'Lo que más necesitamos',tba:'Fechas por confirmar',loc:'Lugar por confirmar',aria:'Inscribirme en la jornada del',
 cost:'<b>Pago de voluntario:</b> $2,000 para médicos, odontólogos y profesionales de práctica avanzada, y $1,500 para todos los demás, más tu vuelo y tu comida. La subvención de CHG no es para cubrir tu pago de voluntario.',costlink:'Costos y qué esperar',
 next:'Próxima jornada',see:'Ver próximas jornadas'}};
var cap=function(s){return s?s.charAt(0).toUpperCase()+s.slice(1):s};
var esc=function(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})};
var ARROW='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>';
function sp(s){s=String(s||'');var i=s.indexOf('. ');return i<0?{t:s,n:''}:{t:s.slice(0,i),n:s.slice(i+2).replace(/\.\s*$/,'')}}
function tr(s,es){if(!es)return String(s);var r=String(s);TYPE.forEach(function(p){r=r.replace(p[0],p[1])});return cap(r)}
function info(m,lang){
  var es=lang==='es',t=L[lang],a=m.start_date.split('-').map(Number),b=m.end_date.split('-').map(Number),M=MO[lang];
  var tba=!!(m.dates_note&&m.start_date===m.end_date),big,small,ev;
  if(tba){big=M[a[1]-1];small=a[0];ev=cap(M[a[1]-1])+' '+a[0]}
  else if(a[1]===b[1]){big=a[2]+'–'+b[2];small=M[a[1]-1]+' '+a[0];ev=es?(a[2]+'–'+b[2]+' '+M[a[1]-1]+' '+a[0]):(M[a[1]-1]+' '+a[2]+'–'+b[2]+', '+a[0])}
  else{big=es?(a[2]+' '+M[a[1]-1]+' – '+b[2]+' '+M[b[1]-1]):(M[a[1]-1]+' '+a[2]+' – '+M[b[1]-1]+' '+b[2]);small=String(a[0]);ev=big+', '+a[0]}
  var s=sp(m.specialties||m.name),type=es?tr(s.t,true):cap(s.t),note=s.n?tr(s.n,es):'';
  var loc=String(m.location||'');if(/TBA/i.test(loc))loc=t.loc;else if(es)loc=loc.replace('Guatemala City','Ciudad de Guatemala');
  var need=m.flyer_needs||'';if(es)NEED.forEach(function(p){need=need.replace(p[0],p[1])});need=cap(need);
  return{tba:tba,big:big,small:small,ev:ev,type:type,note:note,loc:loc,need:need,code:m.code};
}
function card(m,lang){
  var t=L[lang],i=info(m,lang),hub=HUB+'?join='+encodeURIComponent(m.code)+(lang==='es'?'&amp;lang=es':'');
  return '<li class="ut-card'+(i.tba?' is-tba':'')+'" data-code="'+esc(m.code)+'">'+
   '<div class="ut-date"><small>'+esc(i.small)+'</small><b>'+esc(i.big)+'</b>'+(i.tba?'<em>'+esc(t.tba)+'</em>':'')+'</div>'+
   '<div class="ut-body"><h3>'+esc(i.type)+'</h3>'+(i.note?'<p class="ut-note">'+esc(i.note)+'</p>':'')+'<p class="ut-loc">'+esc(i.loc)+'</p>'+
   (i.need?'<p class="ut-need"><span>'+esc(t.need)+':</span> '+esc(i.need)+'</p>':'')+'</div>'+
   '<div class="ut-act"><a class="ut-btn" href="'+hub+'" aria-label="'+esc(t.aria+' '+i.ev)+'">'+esc(t.signup)+ARROW+'</a><a class="ut-more" href="volunteers.html#'+esc(m.code)+'">'+esc(t.details)+'</a></div></li>';
}
function bar(m,lang){var t=L[lang],i=info(m,lang);
  return '<span class="ut-bar-k">'+esc(t.next)+'</span><b>'+esc(i.tba?(cap(i.ev)):i.ev)+'</b><span class="ut-bar-t"> · '+esc(i.type)+'</span><span class="ut-bar-go">'+esc(t.see)+ARROW+'</span>';}
function upcoming(ms,today){return (ms||[]).filter(function(m){return m.code&&m.start_date&&m.end_date&&m.end_date>=today}).slice(0,4)}
function build(ms,lang,today){var u=upcoming(ms,today);return{cards:u.map(function(m){return card(m,lang)}).join(''),next:u.length?bar(u[0],lang):''}}
var api={build:build,L:L};
if(typeof module!=='undefined'&&module.exports){module.exports=api;return}
if(typeof document==='undefined')return;
(async function(){try{
  var lang=document.documentElement.lang==='es'?'es':'en',ul=document.querySelector('[data-ut-list]'),nb=document.querySelector('[data-ut-next]');if(!ul&&!nb)return;
  var r=await fetch('/api/missions.json');if(!r.ok)return;var d=await r.json();
  var now=new Date(),today=now.getFullYear()+'-'+String(now.getMonth()+1).padStart(2,'0')+'-'+String(now.getDate()).padStart(2,'0');
  var o=build(d.missions,lang,today);if(!o.cards)return;
  if(ul)ul.innerHTML=o.cards;if(nb)nb.innerHTML=o.next;
}catch(e){}})();
})(this);
