///|
test "acceptance XML media rule precedes text slash media in Atom content" {
  for
    kind in [
      "text/xml", "TEXT/XML;charset=UTF-8", "text/example+xml", "application/xml",
    ] {
    let entry = entry_document(
      strict_entry_xml(
        "<content type='" +
        kind +
        "'>before<p xmlns='urn:payload'>XML &amp; body</p>after</content>",
      ),
    )
    let content = entry.content.unwrap()
    assert_eq(content.value, "beforeXML & bodyafter")
    assert_eq(content.media_type, Some(kind))
    assert_eq(content.markup.length(), 3)
    match content.markup[1] {
      @atom.Element(child) => {
        assert_eq(child.namespace_uri, Some("urn:payload"))
        assert_eq(child.local_name, "p")
      }
      _ => fail("expected XML element between text nodes")
    }
  }
}

///|
test "acceptance XML content works in Feed Document without relaxing plain text" {
  let xml = strict_feed_xml(
    "<entry><id>urn:xml-entry</id><title>E</title><updated>2026-11-30T00:00:00Z</updated><content type='text/xml'><value xmlns='urn:data'>42</value></content></entry>",
  )
  let feed = feed_document(xml)
  assert_eq(feed.entries[0].content.unwrap().value, "42")
  for kind in ["text/plain", "text/html", "html", "text"] {
    assert_true(
      strict_error(
        strict_entry_xml("<content type='" + kind + "'><b>child</b></content>"),
      )
      is @atom.InvalidRequiredField("entry.content", _),
    )
  }
  let remote = entry_document(
    strict_entry_xml(
      "<summary>S</summary><content type='text/xml' src='https://example.org/data.xml'/>",
    ),
  )
  assert_eq(
    remote.content.unwrap().src.unwrap().resolved,
    "https://example.org/data.xml",
  )
}

///|
test "acceptance XML restrictions stay explicit typed limitations" {
  assert_true(
    strict_error(
      "<!DOCTYPE entry [<!ENTITY m '<p/>'>]>" +
      strict_entry_xml("<content>&m;</content>"),
    )
    is @atom.InvalidXml("markup in a general entity is unsupported"),
  )
  assert_true(
    strict_error(
      "<!DOCTYPE entry [<!ENTITY % p 'unused'>%p;]>" +
      strict_entry_xml("<content/>"),
    )
    is @atom.InvalidXml("parameter entity references are unsupported"),
  )
}

///|
test "acceptance MIME alternate equivalence preserves registered and opaque values" {
  assert_true(
    strict_error(
      strict_entry_xml(
        "<link href='a' type='application/atom+xml;type=ENTRY'/><link href='b' type='APPLICATION/ATOM+XML;TYPE=entry'/><content/>",
      ),
    )
    is @atom.InvalidRequiredField("entry.link[1]", _),
  )
  let entry = entry_document(
    strict_entry_xml(
      "<link href='a' type='application/x-a;profile=AbC'/><link href='b' type='application/x-a;PROFILE=abc'/><content/>",
    ),
  )
  assert_eq(entry.metadata.links.length(), 2)
}
