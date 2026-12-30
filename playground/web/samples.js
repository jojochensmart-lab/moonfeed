// Original examples, intentionally small. No third-party feed content.
export const samples = {
  rss: `<rss version="2.0" xmlns:audio="http://www.itunes.com/dtds/podcast-1.0.dtd">
  <channel>
    <title>The MoonBit Dispatch</title>
    <link>https://example.org/</link>
    <description>Small stories from an expanding ecosystem.</description>
    <language>en</language>
    <audio:author>MoonFeed team</audio:author>
    <item>
      <description><![CDATA[<p>A body-only item is valid RSS. No invented ID or link.</p>]]></description>
      <pubDate>Wed, 30 Dec 2026 10:30:00 GMT</pubDate>
      <category>Engineering</category>
      <enclosure url="https://example.org/dispatch.mp3" type="audio/mpeg" length="4096"/>
      <audio:duration>2:03</audio:duration>
    </item>
  </channel>
</rss>`,
  atom: `<a:feed xmlns:a="http://www.w3.org/2005/Atom" xml:lang="en" xml:base="https://example.org/notes/">
  <a:id>urn:moonfeed:dispatch</a:id>
  <a:title>Notes from the Moon</a:title>
  <a:subtitle>A namespace-aware Atom Feed.</a:subtitle>
  <a:updated>2026-12-30T10:30:00Z</a:updated>
  <a:author><a:name>MoonFeed team</a:name></a:author>
  <a:entry>
    <a:id>urn:moonfeed:note:1</a:id>
    <a:title>A fresh perspective</a:title>
    <a:updated>2026-12-30T10:30:00Z</a:updated>
    <a:link href="../release"/>
    <a:category term="MoonBit"/>
    <a:content type="text">Different syntax. The same useful model.</a:content>
  </a:entry>
</a:feed>`,
  json: JSON.stringify({version:'https://jsonfeed.org/version/1.1',title:'A quieter kind of feed',description:'JSON Feed, without the ceremony.',language:'en',authors:[{name:'MoonFeed team'}],items:[{id:'note-1',title:'One parser interface',content_text:'RSS, Atom and JSON Feed can share a clear, typed model.',date_published:'2026-12-30T18:30:00+08:00',tags:['MoonBit','Open source'],attachments:[{url:'https://example.org/note.pdf',mime_type:'application/pdf',size_in_bytes:2048}]}]}, null, 2),
  invalid: `<rss version="2.0">
  <channel>
    <title>Broken feed</title>
    <link>https://example.org/</link>
    <description>This should fail.</description>
  </channel>
</rss>
INVALID TRAILING TEXT`
};
