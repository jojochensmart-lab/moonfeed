///|
test "XML diagnostic reports normalized line column and bounded context" {
  let result = @xmlmini.diagnose("<rss>\r\n  <item></wrong>\r\n</rss>")
  guard result is Some(message) else { fail("expected diagnostic") }
  assert_true(message.has_prefix("line 2, column "))
  assert_true(message.contains("mismatched end tag"))
  assert_true(message.contains("<item></wrong>"))
  assert_eq(@xmlmini.diagnose("<!--ok--><rss/><?audit ok?>"), None)
}

///|
test "XML diagnostics include namespace failures and reject trailing text" {
  guard @xmlmini.diagnose("<rss/>\nINVALID") is Some(message) else {
    fail("expected diagnostic")
  }
  assert_true(message.has_prefix("line 2, column "))
  assert_true(message.contains("outside document element"))
  guard @xmlmini.diagnose("<rss><p:item/></rss>") is Some(detail) else {
    fail("expected namespace diagnostic")
  }
  assert_true(detail.contains("namespace:"))
}
