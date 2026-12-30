///|
// The cursor is measured in Unicode scalar values after XML line-ending
// normalization. It identifies the reader's failure point, not a byte offset.
fn Reader::context(self : Reader, message : String) -> String {
  let end = if self.pos < self.chars.length() {
    self.pos
  } else {
    self.chars.length()
  }
  let mut line = 1
  let mut column = 1
  let mut start = 0
  for i = 0; i < end; i = i + 1 {
    if self.chars[i] == '\n' {
      line += 1
      column = 1
      start = i + 1
    } else {
      column += 1
    }
  }
  let mut finish = end
  while finish < self.chars.length() &&
        self.chars[finish] != '\n' &&
        finish - start < 120 {
    finish += 1
  }
  let begin = if end - start > 60 { end - 60 } else { start }
  let snippet = StringBuilder()
  for i = begin; i < finish; i = i + 1 {
    snippet.write_char(self.chars[i])
  }
  "line \{line}, column \{column}: " + message + "\n" + snippet.to_string()
}

///|
/// Diagnose XML with the same namespace reader and resource limits as parsers.
/// Returns the failure cursor and a bounded plain-text excerpt. No I/O occurs.
/// Existing typed errors and their message payloads are deliberately unchanged.
pub fn diagnose(input : String) -> String? {
  let reader = NamespaceReader::from_string(input)
  try {
    while true {
      if reader.read_event() is NamespaceEof {
        break
      }
    }
    None
  } catch {
    Malformed(message) => Some(reader.inner.context(message))
  }
}
