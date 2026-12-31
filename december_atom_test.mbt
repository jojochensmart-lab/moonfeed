///|
test "December standalone Atom Entry retains scoped base language source and author" {
  let xml = "<a:entry xmlns:a='http://www.w3.org/2005/Atom' xml:base='https://example.org/a/' xml:lang='en'><a:id>urn:december:e</a:id><a:title>Entry</a:title><a:updated>2026-12-30T10:30:00Z</a:updated><a:source><a:title>Original</a:title><a:author><a:name>Source Author</a:name></a:author></a:source><a:link xml:base='../b/' href='./article?x=1#section'/><a:summary xml:lang='zh'>摘要</a:summary><a:content>Body</a:content><x:title xmlns:x='urn:foreign'>Ignored</x:title></a:entry>"
  match @moonfeed.parse_atom_document(xml) {
    EntryDocument(entry) => {
      assert_eq(entry.metadata.title.unwrap().value, "Entry")
      assert_eq(
        entry.metadata.links[0].href.resolved,
        "https://example.org/b/article?x=1#section",
      )
      assert_eq(entry.effective_authors[0].name, "Source Author")
      assert_eq(entry.summary.unwrap().language, Some("zh"))
      assert_eq(entry.content.unwrap().value, "Body")
    }
    _ => fail("expected independent Entry")
  }
}

///|
test "December Atom XML content and Base64 keep their distinct representations" {
  let head = "<entry xmlns='http://www.w3.org/2005/Atom'><id>urn:e</id><title>E</title><updated>2026-12-30T10:30:00Z</updated><author><name>A</name></author><summary>S</summary>"
  match
    @moonfeed.parse_atom_document(
      head +
      "<content type='application/octet-stream'>AAEC/w==</content></entry>",
    ) {
    EntryDocument(entry) =>
      assert_eq(entry.content.unwrap().decoded_bytes.unwrap(), [
        0x00, 0x01, 0x02, 0xff,
      ])
    _ => fail("expected Entry")
  }
  match
    @moonfeed.parse_atom_document(
      head +
      "<content type='text/example+xml'>before<x:v xmlns:x='urn:data'>XML &amp; data</x:v>after</content></entry>",
    ) {
    EntryDocument(entry) => {
      assert_eq(entry.content.unwrap().value, "beforeXML & dataafter")
      assert_eq(entry.content.unwrap().markup.length(), 3)
    }
    _ => fail("expected Entry")
  }
}

///|
test "December Atom strict required date singleton and extension isolation" {
  let base = "<entry xmlns='http://www.w3.org/2005/Atom'><id>urn:e</id><title>E</title><author><name>A</name></author><content>B</content>"
  let missing = @test.expect_error(() => {
    @moonfeed.parse_atom_document(
      base +
      "<x:updated xmlns:x='urn:foreign'>2026-12-30T10:30:00Z</x:updated></entry>",
    )
  })
  assert_true(missing is @atom.InvalidRequiredField("entry.updated", _))
  let duplicate = @test.expect_error(() => {
    @moonfeed.parse_atom_document(
      base +
      "<updated>2026-12-30T10:30:00Z</updated><updated>2026-12-30T10:30:00Z</updated></entry>",
    )
  })
  assert_true(duplicate is @atom.InvalidRequiredField("entry.updated", _))
}

///|
test "Atom normalizes inline MIME text and HTML content" {
  let entries =
    #|<entry><id>urn:plain</id><title>Plain</title><updated>2026-12-30T10:30:00Z</updated><content type='TEXT/PLAIN; charset=UTF-8'>a &amp; b</content></entry>
    #|<entry><id>urn:html</id><title>HTML</title><updated>2026-12-30T10:30:00Z</updated><content type='text/html'>&lt;b&gt;body&lt;/b&gt;</content></entry>
    #|<entry><id>urn:remote</id><title>Remote</title><updated>2026-12-30T10:30:00Z</updated><summary>Remote text</summary><content type='text/plain' src='https://example.org/body'/></entry>
    #|<entry><id>urn:xml</id><title>XML</title><updated>2026-12-30T10:30:00Z</updated><content type='text/xml'><data xmlns='urn:data'>42</data></content></entry>
    #|<entry><id>urn:markdown</id><title>Markdown</title><updated>2026-12-30T10:30:00Z</updated><content type='text/markdown'>**body**</content></entry>
  let source = strict_feed_xml(entries)
  ignore(@moonfeed.parse_atom_document(source))
  let items = @moonfeed.parse(source).items
  assert_eq(items[0].content_text, Some("a & b"))
  assert_eq(items[0].content_html, None)
  assert_eq(items[1].content_text, None)
  assert_eq(items[1].content_html, Some("<b>body</b>"))
  assert_eq(items[2].content_text, None)
  assert_eq(items[3].content_text, None)
  assert_eq(items[4].content_text, Some("**body**"))
}
