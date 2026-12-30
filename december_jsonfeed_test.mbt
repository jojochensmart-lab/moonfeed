///|
test "December JSON Feed deprecated singular author remains valid in 1.1" {
  let feed = @moonfeed.parse_json_feed(
    "{\"version\":\"https://jsonfeed.org/version/1.1\",\"title\":\"Legacy\",\"author\":{\"name\":\"Feed author\"},\"items\":[{\"id\":\"a\",\"content_text\":\"A\"},{\"id\":\"b\",\"author\":{\"name\":\"Item author\"},\"content_text\":\"B\"}]}",
  )
  assert_eq(feed.authors.length(), 1)
  assert_eq(feed.authors[0].name, Some("Feed author"))
  assert_eq(feed.items[0].authors[0].name, Some("Feed author"))
  assert_eq(feed.items[1].authors[0].name, Some("Item author"))
}

///|
test "December JSON Feed authors array overrides deprecated author including empty array" {
  let feed = @moonfeed.parse_json_feed(
    "{\"version\":\"https://jsonfeed.org/version/1.1\",\"title\":\"Modern\",\"author\":false,\"authors\":[{\"name\":\"Modern\"}],\"items\":[{\"id\":\"a\",\"content_text\":\"A\",\"authors\":[],\"author\":{\"name\":\"Ignored\"}}]}",
  )
  assert_eq(feed.authors[0].name, Some("Modern"))
  assert_eq(feed.items[0].authors.length(), 0)
}

///|
test "December JSON Feed singular author reports invalid type at actual field path" {
  let error = @test.expect_error(() => {
    @moonfeed.parse_json_feed(
      "{\"version\":\"https://jsonfeed.org/version/1.1\",\"title\":\"Bad\",\"author\":false,\"items\":[]}",
    )
  })
  assert_true(error is @jsonfeed.InvalidType("$.author", "object"))
}

///|
test "December JSON Feed null remains a type error and custom extensions are ignored" {
  let error = @test.expect_error(() => {
    @moonfeed.parse_json_feed(
      "{\"version\":\"https://jsonfeed.org/version/1.1\",\"title\":\"Bad\",\"language\":null,\"items\":[]}",
    )
  })
  assert_true(error is @jsonfeed.InvalidType("$.language", "string"))
  let feed = @moonfeed.parse_json_feed(
    "{\"version\":\"https://jsonfeed.org/version/1.1\",\"title\":\"OK\",\"_vendor\":{\"title\":false},\"items\":[{\"id\":\"one\",\"content_text\":\"B\",\"_custom\":[null,false]}]}",
  )
  assert_eq(feed.items[0].content_text, Some("B"))
}

///|
test "December JSON Feed rejects duplicate identities and attachment overflow" {
  let duplicate = @test.expect_error(() => {
    @moonfeed.parse_json_feed(
      "{\"version\":\"https://jsonfeed.org/version/1.1\",\"title\":\"Bad\",\"items\":[{\"id\":\"x\",\"content_text\":\"A\"},{\"id\":\"x\",\"content_text\":\"B\"}]}",
    )
  })
  assert_true(duplicate is @jsonfeed.InvalidValue("$.items[1].id", _))
  let overflow = @test.expect_error(() => {
    @moonfeed.parse_json_feed(
      "{\"version\":\"https://jsonfeed.org/version/1.1\",\"title\":\"Bad\",\"items\":[{\"id\":\"x\",\"content_text\":\"A\",\"attachments\":[{\"url\":\"u\",\"mime_type\":\"audio/mpeg\",\"size_in_bytes\":18446744073709551616}]}]}",
    )
  })
  assert_true(
    overflow
    is @jsonfeed.InvalidValue("$.items[0].attachments[0].size_in_bytes", _),
  )
}
