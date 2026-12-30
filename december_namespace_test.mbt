///|
fn december_rss(body : String) -> String {
  "<rss version=\"2.0\"><channel><title>News</title><link>https://example.org/</link><description>Feed</description>" +
  body +
  "</channel></rss>"
}

///|
test "December Podcast URI identity survives arbitrary prefixes" {
  let a = @moonfeed.parse_podcast_rss(
    december_rss(
      "<itunes:author xmlns:itunes=\"http://www.itunes.com/dtds/podcast-1.0.dtd\">Host</itunes:author><item><description>Body</description><itunes:duration xmlns:itunes=\"http://www.itunes.com/dtds/podcast-1.0.dtd\">2:03</itunes:duration></item>",
    ),
  )
  let b = @moonfeed.parse_podcast_rss(
    december_rss(
      "<p:author xmlns:p=\"http://www.itunes.com/dtds/podcast-1.0.dtd\">Host</p:author><item xmlns:audio=\"http://www.itunes.com/dtds/podcast-1.0.dtd\"><description>Body</description><audio:duration>2:03</audio:duration></item>",
    ),
  )
  assert_eq(a.show.author, Some("Host"))
  assert_eq(b.show.author, a.show.author)
  assert_eq(b.episodes[0].duration_in_seconds, Some(123.0))
  assert_eq(b.feed.items[0].id, "")
  assert_eq(b.feed.items[0].url, None)
}

///|
test "December Podcast default namespace applies only to elements" {
  let parsed = @moonfeed.parse_podcast_rss(
    december_rss(
      "<owner xmlns=\"http://www.itunes.com/dtds/podcast-1.0.dtd\"><name xmlns=\"\">Ignored</name><name>Owner</name><email>owner@example.org</email></owner><image xmlns=\"http://www.itunes.com/dtds/podcast-1.0.dtd\" href=\"cover.png\"/><item><title>Title</title><duration xmlns=\"http://www.itunes.com/dtds/podcast-1.0.dtd\">90</duration></item>",
    ),
  )
  assert_eq(parsed.show.owner_name, Some("Owner"))
  assert_eq(parsed.show.owner_email, Some("owner@example.org"))
  assert_eq(parsed.show.image_url, Some("cover.png"))
  assert_eq(parsed.episodes[0].duration_in_seconds, Some(90.0))
}

///|
test "December Podcast scope restores parent binding and isolates foreign local names" {
  let parsed = @moonfeed.parse_podcast_rss(
    december_rss(
      "<item xmlns:p=\"http://www.itunes.com/dtds/podcast-1.0.dtd\"><title>One</title><p:summary>Real</p:summary><extension xmlns:p=\"urn:foreign\"><p:summary>Hidden</p:summary></extension><p:duration>1:05</p:duration><p:episode xmlns:p=\"urn:foreign\">999</p:episode></item><item><description>Two</description></item>",
    ),
  )
  assert_eq(parsed.episodes[0].summary, Some("Real"))
  assert_eq(parsed.episodes[0].duration_in_seconds, Some(65.0))
  assert_eq(parsed.episodes[0].episode_number, None)
  assert_eq(parsed.episodes[1].duration_in_seconds, None)
  assert_eq(parsed.feed.items.length(), 2)
}

///|
test "December RSS default namespace clearing and foreign title isolation" {
  let parsed = @moonfeed.parse_rss(
    december_rss(
      "<extension xmlns=\"urn:foreign\"><title>Foreign</title></extension><item xmlns=\"\"><description><![CDATA[<p>Real</p>]]></description><x:title xmlns:x=\"urn:foreign\">Not core</x:title></item>",
    ),
  )
  assert_eq(parsed.title, "News")
  assert_eq(parsed.items[0].title, None)
  assert_eq(parsed.items[0].content_html, Some("<p>Real</p>"))
}

///|
test "December direct RSS parser rejects undeclared namespace prefix" {
  let error = @test.expect_error(() => {
    @moonfeed.parse_rss(december_rss("<p:summary>Bad</p:summary>"))
  })
  assert_true(error is @rss.InvalidXml(_))
}

///|
test "December RSS rejects duplicate expanded attributes" {
  let error = @test.expect_error(() => {
    @moonfeed.parse_podcast_rss(
      december_rss(
        "<item xmlns:a=\"urn:x\" xmlns:b=\"urn:x\" a:flag=\"one\" b:flag=\"two\"><title>Bad</title></item>",
      ),
    )
  })
  assert_true(error is @rss.InvalidXml(_))
}

///|
test "December RSS rejects reserved namespace rebinding" {
  for
    declaration in [
      "xmlns:xml=\"urn:wrong\"", "xmlns:p=\"http://www.w3.org/2000/xmlns/\"", "xmlns:xmlns=\"urn:wrong\"",
      "xmlns:p=\"\"",
    ] {
    let error = @test.expect_error(() => {
      @moonfeed.parse_rss(
        december_rss("<item " + declaration + "><title>Bad</title></item>"),
      )
    })
    assert_true(error is @rss.InvalidXml(_))
  }
}

///|
test "December namespace-qualified attributes cannot impersonate Podcast href" {
  let parsed = @moonfeed.parse_podcast_rss(
    december_rss(
      "<p:image xmlns:p=\"http://www.itunes.com/dtds/podcast-1.0.dtd\" xmlns:x=\"urn:other\" x:href=\"wrong.png\"/>",
    ),
  )
  assert_eq(parsed.show.image_url, None)
}

///|
test "December Podcast nested categories use expanded names" {
  let parsed = @moonfeed.parse_podcast_rss(
    december_rss(
      "<p:category xmlns:p=\"http://www.itunes.com/dtds/podcast-1.0.dtd\" text=\"Science\"><x:category xmlns:x=\"http://www.itunes.com/dtds/podcast-1.0.dtd\" text=\"Physics\"/><p:category xmlns:p=\"urn:foreign\" text=\"Ignored\"/></p:category>",
    ),
  )
  assert_eq(parsed.show.categories[0].name, "Science")
  assert_eq(parsed.show.categories[0].subcategories, ["Physics"])
}
