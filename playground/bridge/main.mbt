///|
// Only the UI is JavaScript. Detection, validation and normalization below are
// the same real MoonBit code used by library clients and the command-line tool.
#export_name("parse_feed")
pub fn parse_feed(input : String, format : String) -> String {
  try {
    let feed = match format {
      "rss" => @moonfeed.parse_rss(input)
      "atom" => @moonfeed.parse_atom(input)
      "json" => @moonfeed.parse_json_feed(input)
      _ => @moonfeed.parse(input)
    }
    let kind = @debug.to_string(@moonfeed.detect_format(input))
    let result : Map[String, Json] = Map([
      ("ok", Json::boolean(true)),
      ("format", Json::string(kind)),
      ("feed_json", Json::string(@output.feed_json(feed).stringify(indent=2))),
    ])
    Json::object(result).stringify(indent=2)
  } catch {
    error => {
      let context = if input.trim_start(chars=" \t\r\n\u{FEFF}").has_prefix("<") {
        @xmlmini.diagnose(input).map(value => "\n" + value).unwrap_or("")
      } else {
        ""
      }
      let result : Map[String, Json] = Map([
        ("ok", Json::boolean(false)),
        ("error", Json::string(@debug.to_string(error) + context)),
      ])
      Json::object(result).stringify()
    }
  }
}
