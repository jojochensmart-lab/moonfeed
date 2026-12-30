import { samples } from './samples.js';
const $ = id => document.getElementById(id);
const limit = 2 * 1024 * 1024;
let json = '', worker, timer;
const node = (tag, text, className) => {
  const element = document.createElement(tag);
  element.textContent = text;
  if (className) element.className = className;
  return element;
};
function clear() {
  json = '';
  $('summary').replaceChildren(); $('summary').hidden = true;
  $('items').replaceChildren(); $('error').hidden = true;
  $('empty').hidden = true; $('json').textContent = '// No normalized result.';
  $('copy').disabled = $('download').disabled = true;
}
function error(message) {
  clear(); $('error').textContent = message; $('error').hidden = false;
  $('status').textContent = 'Parse failed'; $('status').className = 'status bad';
}
function render(result) {
  clear();
  if (!result.ok) { error(result.error); return; }
  const feed = JSON.parse(result.feed_json);
  $('status').textContent = `${result.format} · ${feed.items.length} items`;
  $('status').className = 'status';
  $('summary').hidden = false;
  $('summary').append(node('h3', feed.title || '(Untitled feed)'));
  if (feed.description) $('summary').append(node('p', feed.description));
  if (feed.home_page_url) $('summary').append(node('p', feed.home_page_url));
  const chips = node('div', '', 'chips');
  for (const label of [feed.language, ...feed.authors.map(a => a.name || a.url), ...feed.categories].filter(Boolean)) chips.append(node('span', label, 'chip'));
  $('summary').append(chips);
  for (const [index, item] of feed.items.slice(0, 100).entries()) {
    const card = node('article', '', 'item');
    card.append(node('h4', `${index + 1}. ${item.title || '(Body-only item)'}`));
    for (const [label, value] of [ ['Published', item.published], ['Updated', item.updated], ['Authors', item.authors.map(a => a.name || a.url).filter(Boolean).join(', ')], ['Tags', item.categories.join(', ')], ['ID', item.id], ['URL', item.url] ]) if (value) card.append(node('p', `${label}: ${value}`));
    const content = item.content_text ?? item.content_html ?? item.summary;
    if (content != null) card.append(node('p', content, 'content'));
    for (const attachment of item.attachments) card.append(node('p', `Attachment · ${attachment.mime_type} · ${attachment.url}${attachment.duration_in_seconds == null ? '' : ` · ${attachment.duration_in_seconds}s`}`));
    $('items').append(card);
  }
  if (feed.items.length > 100) $('items').append(node('p', 'Showing the first 100 items. The JSON contains all items.', 'hint'));
  // Preserve exact numeric lexemes in the generated JSON instead of parsing and
  // reserializing UInt64 values through JavaScript's floating-point Number.
  json = result.feed_json;
  $('json').textContent = json;
  $('copy').disabled = $('download').disabled = false;
}
function parse() {
  if (worker) worker.terminate(); clearTimeout(timer);
  const source = $('source').value;
  if (!source.trim()) { error('Paste a feed or load an example first.'); return; }
  if (new TextEncoder().encode(source).length > limit) { error('Playground input limit: 2 MiB. Use the library or CLI for larger feeds.'); return; }
  clear(); $('status').textContent = 'Parsing…'; $('status').className = 'status';
  worker = new Worker(new URL('./worker.js', import.meta.url), {type:'module'});
  timer = setTimeout(() => { worker.terminate(); error('Browser processing limit reached (5 seconds). The parser ran in an isolated worker.'); }, 5000);
  worker.onmessage = ({data}) => {
    clearTimeout(timer); worker.terminate();
    if (data.failure) { error(data.failure); return; }
    try { render(JSON.parse(data.result)); } catch (failure) { error(`Cannot read parser result: ${failure}`); }
  };
  worker.onerror = event => { clearTimeout(timer); worker.terminate(); error(`Parser module failed to load: ${event.message}`); };
  worker.postMessage({source,format:$('format').value});
}
for (const button of document.querySelectorAll('[data-sample]')) button.addEventListener('click', () => { $('source').value = samples[button.dataset.sample]; $('format').value = 'auto'; parse(); });
$('parse').addEventListener('click', parse);
$('source').addEventListener('keydown', event => { if ((event.ctrlKey || event.metaKey) && event.key === 'Enter') parse(); });
$('file').addEventListener('change', async () => {
  const file = $('file').files[0]; if (!file) return;
  if (file.size > limit) { error('File exceeds the Playground 2 MiB limit.'); return; }
  try { $('source').value = new TextDecoder('utf-8', {fatal:true,ignoreBOM:true}).decode(await file.arrayBuffer()); parse(); }
  catch { error('The selected file is not valid UTF-8.'); }
});
$('copy').addEventListener('click', async () => { try { await navigator.clipboard.writeText(json); $('copy').textContent = 'Copied'; setTimeout(() => $('copy').textContent = 'Copy JSON', 1500); } catch { $('status').textContent = 'Select the JSON to copy manually.'; } });
$('download').addEventListener('click', () => { const url = URL.createObjectURL(new Blob([json],{type:'application/json'})); const a = document.createElement('a'); a.href=url; a.download='moonfeed.json'; a.click(); setTimeout(() => URL.revokeObjectURL(url),1000); });
fetch('./build.json').then(r => r.json()).then(info => $('version').textContent = info.version).catch(() => {});
$('source').value = samples.rss;
parse();
