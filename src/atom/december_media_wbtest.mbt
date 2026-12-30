///|
test "RFC8259 JSON registration defines no effective charset parameter" {
  assert_true(
    same_media_type(
      Some("application/json"),
      Some("APPLICATION/JSON; charset=anything"),
      "link.type",
    ),
  )
  assert_true(
    same_media_type(
      Some("application/json; profile=One; charset=UTF-8"),
      Some("application/json; CHARSET=ascii; profile=One"),
      "link.type",
    ),
  )
}

///|
test "JSON registration exception does not normalize private parameters or types" {
  assert_true(
    !same_media_type(
      Some("application/json; profile=One"),
      Some("application/json; profile=one"),
      "link.type",
    ),
  )
  assert_true(
    !same_media_type(
      Some("application/x-json; charset=UTF-8"),
      Some("application/x-json; charset=utf-8"),
      "link.type",
    ),
  )
  assert_true(
    !same_media_type(
      Some("application/json; profile=One"),
      Some("application/json"),
      "link.type",
    ),
  )
}
