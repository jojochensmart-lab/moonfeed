///|
pub fn feed_json(feed : @model.Feed) -> Json {
  object([
    ("title", Json::string(feed.title)),
    ("description", optional_json(feed.description)),
    ("home_page_url", optional_json(feed.home_page_url)),
    ("feed_url", optional_json(feed.feed_url)),
    ("language", optional_json(feed.language)),
    ("updated", optional_json(feed.updated)),
    (
      "updated_unix",
      optional_i64(feed.updated_at.map(value => value.unix_seconds)),
    ),
    ("authors", Json::array(feed.authors.map(author => author_json(author)))),
    (
      "categories",
      Json::array(feed.categories.map(value => Json::string(value))),
    ),
    ("items", Json::array(feed.items.map(item => item_json(item)))),
  ])
}

///|
fn item_json(item : @model.FeedItem) -> Json {
  object([
    ("id", Json::string(item.id)),
    ("title", optional_json(item.title)),
    ("url", optional_json(item.url)),
    ("external_url", optional_json(item.external_url)),
    ("language", optional_json(item.language)),
    ("summary", optional_json(item.summary)),
    ("content_text", optional_json(item.content_text)),
    ("content_html", optional_json(item.content_html)),
    ("published", optional_json(item.published)),
    (
      "published_unix",
      optional_i64(item.published_at.map(value => value.unix_seconds)),
    ),
    ("updated", optional_json(item.updated)),
    (
      "updated_unix",
      optional_i64(item.updated_at.map(value => value.unix_seconds)),
    ),
    ("authors", Json::array(item.authors.map(author => author_json(author)))),
    (
      "categories",
      Json::array(item.categories.map(value => Json::string(value))),
    ),
    (
      "attachments",
      Json::array(item.attachments.map(value => attachment_json(value))),
    ),
  ])
}

///|
fn author_json(author : @model.Author) -> Json {
  object([
    ("name", optional_json(author.name)),
    ("url", optional_json(author.url)),
    ("avatar", optional_json(author.avatar)),
  ])
}

///|
fn attachment_json(value : @model.Attachment) -> Json {
  object([
    ("url", Json::string(value.url)),
    ("mime_type", Json::string(value.mime_type)),
    ("title", optional_json(value.title)),
    (
      "size_in_bytes",
      match value.size_in_bytes {
        Some(number) =>
          Json::number(number.to_double(), repr=number.to_string())
        None => Json::null()
      },
    ),
    (
      "duration_in_seconds",
      match value.duration_in_seconds {
        Some(number) => Json::number(number)
        None => Json::null()
      },
    ),
  ])
}

///|
fn object(fields : Array[(String, Json)]) -> Json {
  let result : Map[String, Json] = Map([])
  for (key, value) in fields {
    result.set(key, value)
  }
  Json::object(result)
}

///|
fn optional_json(value : String?) -> Json {
  match value {
    Some(text) => Json::string(text)
    None => Json::null()
  }
}

///|
fn optional_i64(value : Int64?) -> Json {
  match value {
    Some(number) => Json::number(number.to_double(), repr=number.to_string())
    None => Json::null()
  }
}
