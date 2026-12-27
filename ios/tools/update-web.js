/* Makes the iPhone app's copy of the web page from the main index.html, which it only reads.
   Run it after the web page changes:   node ios/tools/update-web.js                         */
const fs = require('fs'), path = require('path');
const from = path.join(__dirname, '..', '..', 'index.html');
const to = path.join(__dirname, '..', 'FidgetToys', 'Web', 'index.html');
let page = fs.readFileSync(from, 'utf8');

/* every change must match exactly one place, so a surprise in the web page stops here instead of in the app */
function swap(what, find, put) {
  const hits = page.match(new RegExp(find.source, find.flags + 'g')) || [];
  if (hits.length !== 1) { console.error(`Stopped: "${what}" was found ${hits.length} times instead of once. Nothing was written.`); process.exit(1); }
  page = page.replace(find, () => put);
}

swap('page size line', /<meta name="viewport"[^>]*>/, '<meta name="viewport" content="width=device-width,initial-scale=1,minimum-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover">');
swap('home screen files', /<link rel="manifest"[^>]*>\s*<link rel="icon"[^>]*>\s*<link rel="apple-touch-icon"[^>]*>\s*<meta name="apple-mobile-web-app-title"[^>]*>\s*<meta name="claude:search"[^>]*>/, '<script src="native.js"></script>');
swap('font', /<link rel="stylesheet" href="https:\/\/fonts\.googleapis\.com[^>]*>\s*<style>/, "<style>\n@font-face{font-family:Fredoka;src:url(fredoka.woff2) format('woff2');font-weight:500 600;font-display:block}");
swap('3D engine', /<script src="https:\/\/cdn\.jsdelivr\.net\/npm\/three@[^"]*"><\/script>/, '<script src="three.min.js"></script>');
swap('home screen instructions', /<dialog id="d-home"[\s\S]*?<\/dialog>\s*/, '');
swap('visitor counter', /<script>\s*\/\* Visitor counter[\s\S]*?<\/script>\s*/, '');

/* The iPhone app uses plain names where the web page has brand names or school names. [what the web page says, what the app says] */
const NAMES = [
  ['<h1 id="name">Pop it</h1>', '<h1 id="name">Bubble popper</h1>'],
  ["pop:'Pop it'", "pop:'Bubble popper'"],
  ['= pop-it shapes =', '= popper shapes ='],
  ['other than the pop-it (', 'other than the popper ('],
  ['= pop-it =', '= popper ='],
  ["V('Cherry MX switches',id,'MX '+n,", "V('Keyboard switches',id,n+' switch',"],
  ["l.map(id=>row(id,VOICE[id].n,", "l.map(id=>row(id,g==='Keyboard switches'?VOICE[id].n.replace(' switch',''):VOICE[id].n,"],
  ['is the Cherry MX family', 'is the switches'],
  ["'Speed Silver'", "'Silver'"],
  ["'Silent Red'", "'Silent red'"],
  ["'Silent Black'", "'Silent black'"],
  ["'Nature White'", "'Ivory'"],
  ["'Topre'", "'Soft dome'"],
  ["'Alps'", "'Vintage click'"],
  ["'Bubble wrap'", "'Packing bubbles'"],
  ["'Kinetic sand'", "'Soft sand'"],
  ["'Velcro'", "'Sticky strap'"],
  ["'Candy land'", "'Candy world'"],
  ["sahs:{n:'SAHS'", "high:{n:'High school'"],
  ["on:'SAHS'", "on:'HIGH SCHOOL'"],
  ["signboard(['SAHS']", "signboard(['HIGH','SCHOOL']"],
  ["ridge:{n:'Timber Ridge'", "middle:{n:'Middle school'"],
  ["on:'TIMBER RIDGE'", "on:'MIDDLE SCHOOL'"],
  ["signboard(['TIMBER','RIDGE']", "signboard(['MIDDLE','SCHOOL']"],
  ["'floam','Floam slime'", "'floam','Foam bead slime'"],
  ["n:'Styrofoam beads'", "n:'Foam beads'"],
];
const plain = s => new RegExp(s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'));
for (const [web, app] of NAMES) swap(web, plain(web), app);
page = page.replace(/\[data-g=ridge\]/g, '[data-g=middle]');
swap('room for "Middle school"', /@media\(max-width:360px\)\{#sounds button/, '#globes [data-g=middle]{font-size:10.5px;letter-spacing:-.3px}\n@media(max-width:360px){#sounds button');

/* the menu's little pictures of the two school globes show their signs, so the app has its own */
for (const [web, app] of [['sahs', 'high'], ['ridge', 'middle']])
  swap(`picture of the ${app} school globe`, new RegExp(`\\b${web}:'UklGR[^']*'`), `${app}:'${fs.readFileSync(path.join(__dirname, 'globes', app + '.webp')).toString('base64')}'`);

// cherry is also a wood in the wood shop: only that one label is allowed
const names = page.replace("cherry:{n:'Cherry',a:", '').match(/Cherry|\bMX\b|'Topre'|'Alps'|[Pp]op[- ]it\b|SAHS|sahs:|Timber|TIMBER|'Velcro'|Kinetic|Bubble wrap|Candy land|Floam|Styrofoam/g);
if (names) { console.error('Stopped: the page still has these names:', [...new Set(names)].join(', ')); process.exit(1); }

const left = page.match(/(?:src|href)="https?:[^"]*"|url\(['"]?https?:[^)]*\)|goatcounter|gc\.zgo/g);
if (left) { console.error('Stopped: the page would still load something from the internet:', left.join(', ')); process.exit(1); }
fs.writeFileSync(to, page);
console.log(`Updated the app's copy (${Math.round(page.length / 1024)} KB).`);
