import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {parse_feed} from '../_build/playground-site/moonfeed.mjs';
const {samples} = await import('data:text/javascript;base64,' + Buffer.from(readFileSync(new URL('../playground/web/samples.js',import.meta.url))).toString('base64'));
const parse = (source,format='auto') => JSON.parse(parse_feed(source,format));
for(const [kind,title] of [['rss','The MoonBit Dispatch'],['atom','Notes from the Moon'],['json','A quieter kind of feed']]) {
  for(const selected of ['auto',kind]) {
    const result=parse(samples[kind],selected);
    assert.equal(result.ok,true,result.error);
    const feed=JSON.parse(result.feed_json);
    assert.equal(feed.title,title); assert.equal(feed.items.length,1);
    assert.equal(feed.items[0].categories.length,kind==='json'?2:1);
    if(kind==='rss') {assert.equal(feed.items[0].id,'');assert.equal(feed.items[0].attachments[0].duration_in_seconds,123);}
  }
}
const bad=parse(samples.invalid); assert.equal(bad.ok,false);assert.match(bad.error,/line 8, column/);
assert.equal(parse(samples.rss,'json').ok,false);
const huge='{"version":"https://jsonfeed.org/version/1.1","title":"Exact","items":[{"id":"x","content_text":"<script>alert(1)</script>","attachments":[{"url":"u","mime_type":"a/b","size_in_bytes":18446744073709551615}]}]}';
assert.match(parse(huge).feed_json,/18446744073709551615/);
assert.equal(JSON.parse(parse(huge).feed_json).items[0].content_text,'<script>alert(1)</script>');
assert.equal(parse(samples.rss+'<other/>').ok,false);
console.log('Playground real MoonBit bridge PASS: auto/manual formats, errors, Podcast namespace, exact UInt64, inert HTML');
