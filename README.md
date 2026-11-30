# MoonFeed

> **0.3.2 released** — 已于 2026-11-30 正式发布至 [Mooncakes](https://mooncakes.io/docs/joanna/moonfeed%400.3.2)，并通过全新 registry 项目的三目标公共 API 验证。本次比赛验收及 CI 固定使用 **moonc 1.0.0-rc1+3c0520448**。详见 [最终验收报告](https://github.com/jojochensmart-lab/moonfeed/blob/main/docs/FINAL_ACCEPTANCE_0.3.2.md)。

面向 MoonBit 生态的多格式 Feed 解析与规范化基础库，把 RSS、Atom 和 JSON Feed 转换为统一的 `Feed` / `FeedItem` 模型。

0.3.1 的 XML 解析采用累计资源预算：实体深度 32、引用 65,536 次、工作量 16,777,216 单位、UTF-8 输出 8 MiB；输入最多 16 MiB、元素深度最多 256，另保留单值 1,048,576 字符限制。超限返回现有 XML typed error。内部小实体仍支持，外部资源始终不读取；完整实体与所有 MIME 注册语义仍有边界。具体计费、声明修复及 `multipart/related` 规则见 [0.3.1 安全整改](docs/SECURITY_0.3.1_FIX.md)。这些修复属于 0.3.1，旧 registry 0.3.0 不包含。

## 支持状态

| 格式 / 能力 | 当前状态 |
| --- | --- |
| JSON Feed 1.1 | supported / initial stable |
| RSS 2.0 | supported / initial stable |
| RSS Podcast extensions | Apple Podcasts/iTunes core metadata supported |
| Atom 1.0 | Feed/Entry 文档入口与统一模型入口；完整兼容状态见下方矩阵 |
| Auto detection | supported |
| Date normalization | supported；保留原始字符串并提供 UTC Unix 秒 |
| CLI | supported |
| Mooncakes 模块版本 | [joanna/moonfeed@0.3.2 — released](https://mooncakes.io/docs/joanna/moonfeed%400.3.2) |

## Requirements

- **比赛验收及 CI：moonc >= 1.0.0-rc1。** 当前固定工具链为 `1.0.0-rc1+3c0520448`（Moon CLI `0.1.20261126`）；CI 的 `version` 与 `core-version` 均使用此精确值，并校验 `moonc -v`。这不是浮动 `latest`。
- **历史最低兼容版本：MoonBit v0.10.14。** v0.10.14、v0.10.18、v0.10.22 的兼容证据与比赛验收版本分开记录；低版本通过不替代 RC1 验收。无需为使用本项目主动降级工具链。
- CLI、JS 目标和验收脚本需要 Node.js。格式化保留 v0.10.14 的格式器，以避免改变旧版不支持的类型拼写；编译与 CI 使用上述 RC1。
- RSS 与 Atom 使用内部 `src/xmlmini`，无第三方包依赖。Atom 依 namespace URI 与 local name 匹配，不宣称完整 RFC 4287；矩阵为 25 PASS / 2 PARTIAL，见 [兼容矩阵](docs/ATOM_RFC4287_COMPLIANCE.md)。

实现依据：[JSON Feed 1.1](https://www.jsonfeed.org/version/1.1/)、[RSS 2.0](https://www.rssboard.org/rss-specification)、[RFC 4287](https://www.rfc-editor.org/rfc/rfc4287.html)。

## 安装与运行

0.3.2 已正式发布。在独立使用方项目中执行精确安装命令：

```sh
moon add joanna/moonfeed@0.3.2
```

随后在 `moon.pkg` 中添加 `import { "joanna/moonfeed" }`。不带版本的 `moon add joanna/moonfeed` 会选择 registry 的最新正式版本，必须检查使用方 `moon.mod`；不能用旧 0.3.1 复验本次 XML content 修复。独立复现脚本 `node scripts/verify-registry.mjs <全新目录>` 精确安装 0.3.2，验证三目标及四种文档入口，现已从 registry 实际安装通过。

0.3.2 保留 0.3.1 的实体预算、声明/MIME 安全修复和公开 API，修正 `text/xml` / `text/*+xml` 的标准处理顺序。原始 0.3.1 的独立审计是 24 PASS / 2 PARTIAL / 1 FAIL（A22）；0.3.2 恢复 25 / 2 / 0。见 [0.3.2 发布说明](docs/RELEASE_0.3.2.md)；[候选发现记录](docs/POST_RELEASE_0.3.2_CANDIDATE.md)是发布前历史记录，不代表当前 registry 状态。

也可以从 GitHub 源码运行和开发：

```sh
git clone https://github.com/jojochensmart-lab/moonfeed.git
cd moonfeed
moon --version
moonc -v
moon check
moon test
moon build
moon run examples/basic
```

模块名称为 `joanna/moonfeed`，对应 Mooncakes 账号 `joanna`；GitHub 项目属于 `jojochensmart-lab`。发布版本可在 [Mooncakes](https://mooncakes.io/docs/joanna/moonfeed) 查看。

## 项目结构与可运行示例

| 路径 | 职责 |
| --- | --- |
| 根包 | 统一 `parse`、公开类型及格式入口 |
| `src/jsonfeed` / `src/rss` / `src/atom` | 各格式解析与字段映射，Atom Feed/Entry 文档语义 |
| `src/xmlmini` | namespace、实体与资源预算的内部 XML reader |
| `src/model` / `src/datetime` / `src/detect` | 统一模型、日期、格式探测 |
| `cli` / `examples` / `scripts` | CLI、六个示例与源码/registry 验收脚本 |

```sh
moon run examples/basic
moon run examples/jsonfeed
moon run examples/rss
moon run examples/atom_feed
moon run examples/atom
moon run examples/errors
```

六个示例分别展示统一入口、JSON Feed、RSS、Atom Feed、独立 Entry/namespace 等价和错误处理。可追加 `--target js` 或 `--target wasm` 验证其他目标。

## CLI

从仓库源码运行 CLI（需要 Node.js；当前提供 MoonBit/Node.js 运行入口，不提供独立 native executable）：

```sh
moon run cli --target js -- detect fixtures/rss/full.xml
moon run cli --target js -- inspect fixtures/atom/full.xml
moon run cli --target js -- normalize fixtures/jsonfeed/full.json
```

`inspect` 最多显示前 5 条；`normalize` 输出统一 Feed JSON：Feed 包含 `title`、`description`、链接、语言、作者、分类和条目；条目包含 id、标题、URL、summary/content、发布日期与更新日期、作者、分类和 attachments。可选值为 `null`，集合为空时为 `[]`；日期保留原始字符串并附带 UTC Unix 秒。路径使用 `-` 可从 stdin 读取。命令错误写入 stderr 并以状态码 2 退出；成功返回 0。

示例概要：

```text
Format: RSS 2.0
Title: Example Feed
Items: 2
```
## 当前限制

0.3.1 已补上 email quoted CR/LF；内部标记实体、参数实体和任意注册 MIME 参数语义仍有边界。应使用同一版本的源码、CI 与 registry 安装证据进行复验。

MoonFeed 只解析传入的 JSON/XML 文本或文件，不抓取远程 URL，也不做 HTML autodiscovery。RSS 的 Apple Podcasts/iTunes 扩展支持常用节目与单集元数据；Media RSS 等其他扩展尚未纳入统一模型。Atom 不支持 AtomPub。Atom 内部 XML reader 支持内部 DTD 的文本实体和默认属性，但不支持参数实体、外部 DTD/实体或实体替换标记；alternate 链接的部分媒体类型注册参数比较仍未覆盖所有注册类型的特殊语义。因此项目仍不宣称完整 RFC 4287 兼容。详见 [XML parsing scope](docs/XML_PARSING_SCOPE.md)、[leap-second procedure](docs/LEAP_SECONDS.md) 和 [RFC 4287 兼容矩阵](docs/ATOM_RFC4287_COMPLIANCE.md)。

## API 示例

在使用方的 `moon.pkg` 中加入：

```moonbit
import { "joanna/moonfeed" }
```

统一入口会按内容识别 JSON Feed 1.1、RSS 2.0 或 Atom 1.0：

```moonbit
let feed = @moonfeed.parse(input)
```

也可以显式调用 `parse_json_feed`、`parse_rss` 或 `parse_atom`。统一 `parse` 的错误保留检测错误或对应格式 parser 的 typed error。

解析 JSON Feed：

```moonbit
test {
  let input =
    #|{"version":"https://jsonfeed.org/version/1.1","title":"News","items":[]}
  let feed = @moonfeed.parse_json_feed(input)
  assert_eq(feed.title, "News")
}
```

解析 RSS 2.0：

```moonbit
test {
  let input =
    #|<rss version="2.0"><channel><title>News</title><link>https://example.org/</link><description>Updates</description></channel></rss>
  let feed = @moonfeed.parse_rss(input)
  assert_eq(feed.title, "News")
  assert_eq(feed.home_page_url, Some("https://example.org/"))
}
```

显式入口和统一入口都返回统一的 `Feed` 模型，并保留 typed errors。完整错误匹配见 [可运行示例](examples/basic/main.mbt)。

### 模型、入口和错误处理

源码根包现在重导出 `Feed`、`FeedItem`、`Author`、`Attachment`、`FeedLink`、Podcast 类型和 `FeedFormat`，可直接标注 `let feed : @moonfeed.Feed = @moonfeed.parse(input)`，无需导入内部包。

| 入口 | 结果与用途 |
| --- | --- |
| `parse` / `detect_format` | 自动规范化到 Feed / 只探测格式候选 |
| `parse_json_feed` / `parse_rss` / `parse_atom` | 显式格式；Atom 此入口只接受 Feed |
| `parse_atom_document` / `parse_atom_document_with_base` | 区分 Feed 与独立 Entry，保留标准元数据和原始/解析后 IRI |
| `parse_podcast_rss` | Feed 与分离的 show/episodes metadata |
| `parse_datetime` / `parse_rfc3339` / `parse_rss_datetime` | 原始日期与 UTC Unix 秒 |

`detect_format` 是轻量探测，不验证完整文档；JSON 对象仍可能被 JSON Feed parser 拒绝。独立 Atom Entry 会被识别为 Atom，但应交给 `parse_atom_document`，不能交给返回 Feed 的 `parse` 或 CLI normalize。

| 统一字段 | JSON Feed | RSS | Atom Feed 规范化 |
| --- | --- | --- | --- |
| 标题与正文 | title、summary、content_text/html | title、description | title、summary、content（常见文本类型） |
| 作者与语言 | feed/item 继承与覆盖 | managingEditor / author；channel language 传给 item | feed author 继承；xml:lang 继承、覆盖与清空 |
| 分类 | tags | 重复 category | category term |
| 链接与附件 | url、external_url、attachments | link、enclosure | alternate/self、enclosure |
| 日期 | date_published / date_modified | pubDate / lastBuildDate | published / updated |

集合缺失时为 `[]`，可选值为 `None`。JSON 的显式 null 不等于字段缺失，受支持字段会做类型校验。统一模型没有 feed ID、全部 Atom links、source 等槽位；这些值通过 Atom 文档 API 或 RSS raw API 保留。JSON Feed 的 icon、分页、hubs 等字段目前不保留。

统一入口的 `ParseError` 区分 `Detect`、`JsonFeed`、`Rss`、`Atom`；格式入口直接返回各自 typed error。JSON/语义错误提供字段路径，XML 错误保留底层原因；目前不提供行列号。可运行 `moon run examples/errors` 查看错误处理。CLI 失败写 stderr，退出码为 2。

## JSON Feed 1.1

支持 `version`、`title`、`description`、`home_page_url`、`feed_url`、`authors`、`language`、`items`，以及条目的 `id`、`title`、`url`、`external_url`、`summary`、`content_text`、`content_html`、`date_published`、`date_modified`、`authors`、`tags` 和 `language`。

`tags` 映射到 `categories`；日期映射到 `published` / `updated`，保留原字符串。条目作者和语言支持继承。当前对支持字段采用严格类型检查，重复 ID、缺少必填字段和无内容条目会拒绝整个 Feed。

源码还支持有序的 `attachments`：必需 `url`、`mime_type`，可选 `title`、整数字节数 `size_in_bytes` 和非负有限秒数 `duration_in_seconds`。字节数按 UInt64 范围校验，保留 JSON core 提供的大整数表示，CLI 不把 UInt64 再舍入成 Double 文本。显式 JSON 入口与自动入口均接受单个开头 BOM。

## RSS 2.0

支持 RSS 2.0 的 channel 核心字段：`title`、`link`、`description`、`language`、`pubDate`、`lastBuildDate`、`managingEditor`、`webMaster`、重复 `category`、`generator`、`docs`、`ttl`、基础 `image` 和 `item`。

支持 item 字段：`title`、`link`、`description`、`author`、重复 `category`、`comments`、`enclosure`、`guid`、`pubDate` 和 `source`。解析由 MoonFeed 内部 `src/xmlmini` reader 完成，支持 XML 声明、注释、CDATA、五种基础实体、十进制和十六进制数字实体、原样保留的带前缀名称、空白、自闭合元素和 enclosure 属性。

- channel `link` → `Feed.home_page_url`；channel `category` → `Feed.categories`。
- channel `lastBuildDate` 优先、否则 `pubDate` → `Feed.updated`；选中的原始字符串保留，成功解析时另提供 Feed.updated_at。item pubDate 映射到 published / published_at。
- item 必须至少包含 `title` 或 `description`，不要求 `guid` 或 `link`。`guid` → `FeedItem.id`；缺失 guid 时使用非空 `link`；两者都缺失时 `id = ""` 表示来源标识缺失，`url = None`（缺少 link），不生成随机 ID、假 URL 或内容哈希。不要将空 ID 用作唯一去重键；raw RSS API 保留 `guid/link` 的 `None`。
- item `description` → `summary` 和 `content_html`；RSS 不声明内容是否为 HTML，因此保留同一原始值。
- item `author` → 单个 `Author.name`；item `category` → `FeedItem.categories`。
- `enclosure` 的 `url`、`type`、`length` → `Attachment.url`、`mime_type`、`size_in_bytes`。

RSS 错误包括 `InvalidXml`、`UnsupportedRssVersion`、`MissingChannel`、channel 必填字段错误、`InvalidEnclosure` 和带字段路径的 `InvalidRequiredField`。

例如 `<item><description>这是一条新闻正文</description></item>` 或仅有 `<title>` 的条目都能解析。共享 XML Reader 要求完整文档只有一个根元素，根外只允许 XML 空白、合法注释和处理指令；普通文本、CDATA、字符引用或第二个根元素会返回 XML 错误。`detect_format` 仍然只检查前缀，不能代替完整解析。专项测试见 [正式验收整改报告](https://github.com/jojochensmart-lab/moonfeed/blob/main/docs/RSS20_FORMAL_ACCEPTANCE_FIX.md)；这些修复纳入 0.3.0，旧 0.2.0 不包含。

## RSS Podcast extensions

`parse(...)` 和 `parse_rss(...)` 会把 RSS 单集的 `itunes:duration` 映射到对应 enclosure 的 `Attachment.duration_in_seconds`。需要读取更多 Podcast 专用字段时，使用 `parse_podcast_rss(...)`，它返回 `{ feed, show, episodes }`，不会改变格式通用的 `Feed` / `FeedItem` 类型。

```moonbit
let podcast = @moonfeed.parse_podcast_rss(input)
let show_author = podcast.show.author
let categories = podcast.show.categories
let first_episode = podcast.episodes[0]
let duration = first_episode.duration_in_seconds
```

当前按元素作用域识别标准 `itunes:` 前缀的官方 URI；支持根、channel、item 或字段自身声明及子节点重绑定，并保留兄弟作用域。节目元数据包括 author、owner、subtitle、summary、explicit、image、category/subcategory、type、complete 和 new-feed-url；单集元数据包括 subtitle、summary、image、duration、episode/season number、episode type、explicit 和 block。显式标记接受 `yes` / `true`、`no` / `false` 与 `clean`，并规范化为 Bool。

时长接受 `SS`、`MM:SS` 和 `HH:MM:SS`，其中多段格式的秒字段以及三段格式的分钟字段须在 0–59 范围内。无效时长、布尔值或分类属性会返回带字段路径的 RSS typed error。Podcast API 目前只认标准 `itunes:` 前缀和其官方 namespace URI，不解析任意前缀绑定；未声明/错误绑定的扩展按历史策略忽略，嵌套分类支持一层子分类。RSS 核心字段只匹配无 namespace 的元素，`xmlns=""` 表示清空默认 namespace。

`itunes:duration` 示例：`01:02:03` 会规范化为 3723 秒，并同时出现在 `podcast.episodes[0].duration_in_seconds` 与 `podcast.feed.items[0].attachments[0].duration_in_seconds` 中。

## Atom 1.0

### Atom 文档与标准校验入口（0.3.2）

使用 `parse_atom_document(input)` 解析 Feed Document 或独立 Entry Document。结果是 `AtomDocument::FeedDocument` 或 `AtomDocument::EntryDocument`，两种根节点保持各自语义。需要提供检索地址时使用 `parse_atom_document_with_base(input, document_uri)`。相关类型已从根模块导出，只需 import `joanna/moonfeed`。

```moonbit
test {
  let input =
    #|<entry xmlns="http://www.w3.org/2005/Atom" xml:base="https://example.org/news/"><id>urn:entry:demo</id><title>MoonFeed</title><updated>2026-10-20T12:00:00Z</updated><author><name>MoonBit</name></author><link href="../article"/><content>Hello</content></entry>
  let document = @moonfeed.parse_atom_document(input)
  match document {
    @moonfeed.AtomDocument::EntryDocument(entry) => {
      assert_eq(entry.metadata.id, Some("urn:entry:demo"))
      assert_eq(entry.metadata.links[0].href.raw, "../article")
      assert_eq(entry.metadata.links[0].href.resolved, "https://example.org/article")
      assert_eq(entry.content.unwrap().value, "Hello")
    }
    _ => fail("expected Entry Document")
  }
}
```

文档 API 校验已实现的 RFC 4287 必需字段、单值数量、作者存在与继承、结构、链接和正文约束。它保留 ID、全部 link/category 属性、source、author/contributor、email、rights、generator、icon/logo；text/html/xhtml/XML/其他 MIME 内容、外部 `src` 和 Base64 解码均有专用结构。`metadata.raw` 等展开名称树保留扩展元素、属性和顺序，不承诺原始前缀或字节级 XML 往返。

`IriReference` 区分 `raw`、`resolved` 和 `is_absolute`。基地址按 XML Base 作用域和 RFC 3986 算法计算，支持查询、片段、空值与 LEIRI；未提供绝对基地址时，相对结果会明确标为非绝对。ID 保留原始字符身份，不参与基地址解析。未提供类型的外部 content 保留 `media_type = None`。

`AtomDate` 保留原始字符串、完整小数位、`-00:00` 与闰秒标记，并提供 POSIX Unix 秒；已公告正闰秒和年 0000 有测试。闰秒在 POSIX 秒上与随后一秒重合，精确身份需同时查看标记与原始值。闰秒表需随未来 IERS 公告维护。

严格文档入口已校验 RFC 3066 语言标签语法、`hreflang` 和 alternate 链接组合；`xml:lang` 支持继承、覆盖、空值清除，保留原大小写，不查询语言注册表。XML reader 处理行尾与属性字面空白规范化，字符引用保留原字符；对内部 DTD 的文本实体和 `ATTLIST` 默认值做受限处理，普通处理指令被跳过。IRI 增加 IPv6/IPvFuture 与 Unicode/private-use 范围校验；MIME 支持 RFC 2045/2046 范围内的注释、折行、quoted 参数和参数比较规则。

运行 `moon run examples/atom` 可验证默认 namespace 与任意前缀的独立 Entry 得到等价结果。迁移与版本策略见 [API_COMPATIBILITY](docs/API_COMPATIBILITY.md)，独立测试见 [conformance fixtures](fixtures/atom/conformance/README.md)。完整支持边界、已知缺口见 [兼容矩阵](docs/ATOM_RFC4287_COMPLIANCE.md)。

### 现有统一模型入口与迁移

`parse_atom` 和统一 `parse` 保持原来的 `Feed` 返回类型与历史常用字段规范化行为，只接受 Feed 根节点，不能用来返回独立 Entry。它们保留原有宽松输入行为，不是完整 RFC 校验器；要求本阶段校验或完整 Atom 元数据的调用方应迁移到上述文档入口。新入口会拒绝旧入口可能接受的相对 ID、缺少作者/内容链接、无效可选日期等输入，错误仍为带字段路径的 Atom typed error。

通过 `parse_atom` 解析 Atom 1.0 并规范化到统一模型。支持 feed 的 id/title/subtitle/updated、作者、category 和 self/alternate link，以及 entry 的 id/title/updated/published、作者继承、category、summary、content 和 enclosure link。category 的 term 映射到 categories；日期保留原始字符串，成功解析后另提供 updated_at / published_at。Atom 的 required updated 必须可解析。

- feed rel=self 映射到 Feed.feed_url；rel=alternate 或未指定 rel 映射到 Feed.home_page_url。
- entry rel=alternate 或未指定 rel 映射到 FeedItem.url；rel=enclosure 映射到 Attachment 的 href、type、title、length。
- entry 没有 author 时继承 feed authors；entry 自己声明 author 时使用 entry authors。Atom contributors 不并入 authors。
- text（含缺省 type）写入 content_text；html 写入 content_html；xhtml 提取可读文本后写入 content_html。
- Feed id、rights、generator、icon/logo、作者 email、contributors、entry rights/source，以及未知 rel 链接目前没有统一模型字段，因此解析后不保留。扩展节点被忽略。
- Atom 标准元素必须属于 `http://www.w3.org/2005/Atom`，并按展开名称（namespace URI + local name）匹配。默认命名空间和任意合法前缀等价；同 local name 的其他 namespace 扩展节点不会被当作 Atom 字段。
- 内部 XML reader 支持默认/显式前缀绑定、作用域继承与重绑定、默认 namespace 清空、XML 保留前缀规则、无前缀属性不继承默认 namespace，以及重复展开属性检测。它仍是 Feed 专用子集 reader，不是完整 XML 处理器。
- 上述统一模型映射会丢弃模型中没有对应槽位的信息；需要 source、完整链接/分类或扩展数据时使用新的文档 API。它已经补齐独立 Entry、XML Base 和元数据访问，但仍不能宣称完整 RFC 4287 兼容。

最小调用：@moonfeed.parse_atom("<feed xmlns=\"http://www.w3.org/2005/Atom\"><id>urn:news</id><title>News</title><updated>2026-10-01T12:00:00Z</updated><entry><id>post-1</id><title>First post</title><updated>2026-10-01T12:00:00Z</updated><summary>Hello</summary></entry></feed>")，返回统一 Feed，条目 id 为 post-1。

```moonbit
test {
  let input =
    #|<feed xmlns="http://www.w3.org/2005/Atom"><id>urn:news</id><title>News</title><updated>2026-10-01T12:00:00Z</updated><entry><id>post-1</id><title>First post</title><updated>2026-10-01T12:00:00Z</updated><summary>Hello</summary></entry></feed>
  let feed = @moonfeed.parse_atom(input)
  assert_eq(feed.items[0].id, "post-1")
}
```
## Date normalization

本节描述现有统一模型和通用日期 API 的行为。新的 Atom 文档 API 使用上文的 `AtomDate`，提供更严格的 Atom 日期检查和额外信息。

The existing published / updated fields retain the source date values produced by each format parser. When valid, adjacent published_at / updated_at fields contain a DateTime with the original raw string and normalized unix_seconds (Int64). Compare instants with DateTime::compare; serialize the integer value as needed.

This instant is 2002-10-02T13:00:00Z, represented as UTC Unix seconds. The public parse_datetime, parse_rfc3339, and parse_rss_datetime functions are available. For example:

~~~moonbit
let date = @moonfeed.parse_rss_datetime("Wed, 02 Oct 2002 13:00:00 GMT")
assert_eq(date.raw, "Wed, 02 Oct 2002 13:00:00 GMT")
assert_eq(date.unix_seconds, 1033563600L)
~~~

RFC 3339 accepts a required Z or numeric ±HH:MM offset. RSS dates accept an optional abbreviated English weekday, GMT / UTC, and numeric ±HHMM or ±HH:MM offsets. Other timezone abbreviations are rejected rather than guessed. Fractional seconds are validated and truncated to whole seconds. Leap seconds and years outside 0001–9999 are unsupported.

Malformed optional JSON Feed and RSS dates, and Atom published, do not reject the feed: their raw value remains available and the parsed field is None. Atom feed/entry updated is required and invalid values return a path-bearing typed Atom error.

## 开发与测试

```sh
moon version --all
moon check
moon test
moon build
moon check --target js
moon test --target js
moon build --target js
moon check --target wasm
moon test --target wasm
moon build --target wasm
moon tree
node scripts/verify.mjs
moon package
```

源码验收脚本执行默认和 JS 目标、六个示例及 CLI 正反例；CI 另显式执行 wasm，并对官方生成的 ZIP 运行 `scripts/audit-release-package.ps1`。全新 registry 使用方由 `node scripts/verify-registry.mjs <全新目录>` 验证，不使用 path/GitHub 依赖或 workspace。

0.3.2 保留原 222 项，新增四项公共 API 回归，共 226 项；固定 RC1 的三目标均为 226/226、0 编译警告；Linux/Windows CI 全部通过。全新 registry 项目先通过脚本 15 项，再追加两项 JSON 错误用例，三目标各 17/17；这是同一组测试的跨目标运行，不是 678 或 51 个独立用例。发布 SHA 和 CI 链接见最终报告。旧 v0.10.14 / v0.10.18 / v0.10.22 的三目标 226/226 是历史兼容证据，不替代此次 RC1 复验。使用 v0.10.14 `moon fmt` / `moon fmt --check`，避免新版格式器自动迁移 `Int`；`moon info` 后检查 `.mbti` 变化。

RFC 4287 保留 25 PASS / 2 PARTIAL / 0 FAIL（A05 XML 输入覆盖、A20 任意注册 MIME 参数语义），不宣称完整符合。历史报告保留其日期与旧计数，不冒充当前正式版结果。

贡献流程、测试命令和开源合规说明见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## Roadmap

- 0.3.0 包含：统一模型、JSON Feed 1.1 与附件、RSS 2.0 正式验收整改、Atom Feed/Entry、RSS Podcast 核心扩展、日期、CLI、六个示例及 180 项跨目标测试。
- 当前优先：以申报承诺和实际用户输入驱动修复，维护回归/示例/安装证据；剩余 XML、MIME、email 规范边界见矩阵。DTD validity 验证不是当前 Feed 消费器的必需功能，不为矩阵全绿扩展成通用 XML 工具链；闰秒表继续人工维护。

当前支持 JSON Feed 1.1、RSS 2.0 与 Atom 1.0。设计取舍见 [ARCHITECTURE](https://github.com/jojochensmart-lab/moonfeed/blob/main/docs/ARCHITECTURE.md)。

## License

[Apache-2.0](LICENSE).
