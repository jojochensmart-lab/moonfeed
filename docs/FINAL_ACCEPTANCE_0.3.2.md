# MoonFeed 0.3.2 最终工程验收

日期：2026-11-30（Asia/Shanghai）。**结论：全部通过——下列九项工程验收及真实发布/独立安装均有证据。** 本文不是赛事组审批结果，不承诺获奖或补贴发放。

## 项目与不可变发布基准

| 项目 | 实际记录 |
| --- | --- |
| 名称 / module | MoonFeed / joanna/moonfeed |
| 正式版本 / license | 0.3.2 / Apache-2.0 |
| GitHub | https://github.com/jojochensmart-lab/moonfeed |
| 发布源码 main SHA | `1a54f4972c6b178c8e1b72fc21e4e18e6022618d` |
| 正式注释 Tag | [v0.3.2](https://github.com/jojochensmart-lab/moonfeed/tree/v0.3.2)，peeled SHA 与上行相同 |
| Mooncakes | https://mooncakes.io/docs/joanna/moonfeed%400.3.2 |
| registry 发布时间 | `2026-11-30T15:20:35.844351+08:00` |
| 正式发布命令 | 官方 `moon -C <精确 Git 发布快照> publish`，只执行一次，200 OK / exit 0 |
| 发布身份 | 官方 CLI 确认 joanna，权限预检 202 Accepted，随后正式发布成功 |
| 工具链 | Moon CLI 0.1.20261126 (ccd306a) / moonc v1.0.0-rc1+3c0520448 |
| GitHub Release | 未另建 Release 页面：仓库此前没有 Release 管理记录；已提供正式注释 Tag，不影响 Mooncakes 交付 |

后来主分支的确认提交只更新文档；本报告不把其 SHA 冒充发布源码 SHA。发布 Tag 永远指向上面的精确源码，已发布 ZIP 不会因文档确认而重新上传。最终 main 文档提交由本文件 Git 历史及本轮交付回执记录，公开查询：[main 最新提交](https://github.com/jojochensmart-lab/moonfeed/commits/main/)。

## 验收标准来源

已搜索仓库及其他本地项目/下载目录，找到《MoonBit 黑客松大赛章程》的保存件，而非凭记忆编造九条。本表原文来自其 **5.1 阶段三：项目验收**；文件 SHA-256：`5839D4858B8F1F79E7349F0C44DF285EE5B46965A94F01BC5D58E1FCF2371987`。路径/原始摘录仅保存在本地审计证据中，不上传整份带联系信息/报名附件的文件。

保存件的赛程仍标九月，因此这里只引用其中技术九条，不能把旧赛程伪称为十一月公告。[官方当前赛事入口](https://moonbitlang.github.io/Hackathon2026/)要求以最新通知为准；11 月 30 日 23:59 和本次 RC1 要求来自用户提供的当前验收任务。**RC1 是本次额外执行要求，未篡改下表原文第 1 条。** 报名状态、赛事群和最新截止通知仍由参赛者按组委会通知核对。

| 序号 | 章程技术验收要求（原文） | 实际完成情况 | 证据 | 结论 |
| --- | --- | --- | --- | --- |
| 1 | 项目以 MoonBit 为主要实现语言； | 72 个 MoonBit 源码/测试文件（包含测试），RC1 三目标构建与运行成功；历史最低兼容版本与本次 RC1 验收要求分开说明。 | [源码](../src)、[固定工具链](../.github/workflows/ci.yml) | PASS |
| 2 | GitHub 仓库公开可访问，提交记录清晰； | 公开仓库，发布基准为 1a54f49，正常快进和注释标签可追踪，无强推或历史改写。 | [源码提交](https://github.com/jojochensmart-lab/moonfeed/commit/1a54f4972c6b178c8e1b72fc21e4e18e6022618d)、[Tag](https://github.com/jojochensmart-lab/moonfeed/tree/v0.3.2) | PASS |
| 3 | 源代码结构清晰，能够完成声明的核心功能； | JSON Feed、RSS、Atom Feed/Entry、统一模型、自动探测、日期和错误路径均有源码及真实调用证据。Atom text/xml 修复在独立 registry 项目通过。 | [结构/API](../README.md)、[核心回归](../acceptance032_test.mbt) | PASS |
| 4 | 提供 README，说明项目目标、安装方式、使用方法和示例，并可复现； | README 说明定位、范围、结构、工具链、精确安装、API、CLI、六示例、测试和边界；安装命令实际成功。 | [README](../README.md)、[复现脚本](../scripts/verify-registry.mjs) | PASS |
| 5 | 使用持续集成工具并且覆盖检查、构建、测试流程； | Linux/Windows 固定 RC1，默认/JS/wasm 各执行 check/test/build，含示例、CLI、包审计；没有 continue-on-error。 | [workflow](../.github/workflows/ci.yml)、[发布源码 CI](https://github.com/jojochensmart-lab/moonfeed/actions/runs/46358600660) | PASS |
| 6 | 提供至少一个可运行示例或最小使用样例； | 六个例子逐个运行成功，默认、JS、wasm 均有本地证据，CI 运行六例。 | [examples](../examples)、README 示例命令 | PASS |
| 7 | 提供完整测试，覆盖核心功能路径； | 226 个唯一源码用例分别在三个目标通过；新装 registry 另有 17 个集成用例，含正常/异常输入及实际字段断言。 | [源码验收](../scripts/verify.mjs)、[回归用例](../acceptance032_test.mbt) | PASS |
| 8 | 发布到 mooncakes.io； | 0.3.2 正式发布 200 OK，官方索引可查、页面 HTTP 200、精确安装及全部文件校验通过。 | [Mooncakes](https://mooncakes.io/docs/joanna/moonfeed%400.3.2)、下方发布证据 | PASS |
| 9 | 采用 OSI 认可的开源许可证；如参考或移植其他开源项目，应符合原项目许可证要求。 | 完整 Apache-2.0 LICENSE 与 manifest 一致，无第三方运行时包或 vendor；源码/fixture 来源说明与贡献要求已核对。 | [LICENSE](../LICENSE)、[贡献/许可要求](../CONTRIBUTING.md)、[OSI](https://opensource.org/license/apache-2.0) | PASS |

## 工程测试与实际覆盖

发布源码的 [main CI 46358600660](https://github.com/jojochensmart-lab/moonfeed/actions/runs/46358600660) 为 completed/success，head SHA 与发布提交完全相同。此前 [候选 CI 46358311426](https://github.com/jojochensmart-lab/moonfeed/actions/runs/46358311426)也验证相同 SHA。两者都在固定版本下运行，未用旧提交成功记录替代。

| 验证项 | 实际结果 | 证据/覆盖 |
| --- | --- | --- |
| 默认 wasm-gc | 226/226，失败 0，check/build PASS | 本地 RC1 发布快照与公开 main CI |
| JavaScript | 226/226，失败 0，check/build PASS | 本地 RC1 与 Linux/Windows CI |
| WebAssembly | 226/226，失败 0，check/build PASS | 显式 --target wasm；不把默认 wasm-gc 冒充 wasm |
| 编译警告 | 0 | 本地与两 OS 的实际日志；Git 换行通知不计为编译警告 |
| Linux CI | PASS | verify (ubuntu-latest)，实际 RC1、三目标、六示例、CLI、ZIP 审计 |
| Windows CI | PASS | verify (windows-latest)，实际 RC1、三目标、六示例、CLI、ZIP 审计 |
| 六示例 | 全通过 | basic、atom、jsonfeed、rss、atom_feed、errors；本地三目标逐个运行 |
| CLI | 正反向全部通过 | 参数/路径错误、stdin、非法格式/UTF-8、RSS/XML 边界、实体预算、输出与退出码，由 verify.mjs 实际启动 Node CLI 验证 |
| Atom 修复专项 | PASS | acceptance032_test.mbt 的四项：XML MIME 优先级、Feed/Entry、大小写/参数、markup、普通文本拒绝、明确限制和 MIME 等价；旧 namespace/XML Base/XHTML 回归仍在 |
| 发布包审计 | PASS | 147 文件，必要源码/README/LICENSE/六示例完整；无禁发原稿、凭据签名、本机路径、.git 或构建缓存 |
| registry 精确安装 | PASS | 官方 moon add joanna/moonfeed@0.3.2；全新项目，无 path/git/workspace 依赖 |
| 独立功能集成 | 原 17 项保留，另加入 4 个 README 示例，三目标各 21/21，失败 0 | 新项目精确 registry 安装；每目标 check/test/build 通过，编译警告 0 |
| 安装文件完整性 | PASS | 147 个安装文件与上传 ZIP 逐字节一致，缺失/不一致 0 |

**226 是同一组唯一测试在三个目标分别通过，不是 678 个独立用例；17 也不是 51 个独立用例。** 原 222 项保留；新增四项不是通过删除或减弱旧断言获得。19 份生成接口无语义差异，公开 API/model/error variants 保持兼容；历史 v0.10.14/v0.10.18/v0.10.22 的三目标 226/226 是另外的兼容证据，不代替 RC1 验收。

## 独立安装如何复现

在库仓库之外的新目录执行：

```sh
moon new moonfeed-final-check
cd moonfeed-final-check
moon add joanna/moonfeed@0.3.2
```

实际使用方 manifest 的依赖是 `joanna/moonfeed@0.3.2`，moon tree 指向该 registry 版本。日志记录 `Downloading joanna/moonfeed@0.3.2`，没有拷贝库源码或使用 GitHub/path dependency。当前 CLI 没有生成 moon.lock；来源由 manifest、下载日志、依赖树和完整文件校验共同证明，不自行设计非标准锁文件。

从 GitHub 源码执行 `node scripts/verify-registry.mjs <新的仓库外目录>` 可复现 15 项公开 API smoke 和三个目标的 check/test/build。它涵盖 JSON Feed 字段/附件、RSS enclosure/仅正文/可选 ID/多条目、Atom Feed/独立前缀 Entry、text/xml/text/*+xml 的内容、XML Base、namespace、XML 非法结构、实体预算、MIME 规则、探测、日期和不支持格式的 typed error。

本轮又只在临时使用方加入两项负例（无需变更发布包）：在测试导入中加入 `joanna/moonfeed/src/jsonfeed` 和 `moonbitlang/core/test` 后，断言 `{` 返回 `InvalidJson`，以及合法 JSON 缺少 title 返回 `MissingField("$.title")`。与原 15 项一起三个目标各 17/17。临时项目代码/完整日志保存在本地审计目录，不混入正式源码。


### 发布后重复任务复核：README 示例

再次 fetch 后，确认正式发布已存在，未执行 publish、未重新创建或移动标签。重新从 v0.3.2 提取源码：RC1 三目标仍各 226/226，六示例/CLI 通过；官方 package 再次得到 147 文件、211008 bytes 与同一个 BF1E3060… checksum。最新 main 的额外改动继续仅为文档。

新建的仓库外使用方仍精确安装 registry 0.3.2。这次安装日志为 `Using cached joanna/moonfeed@0.3.2`；明确不是无缓存网络下载测试。缓存中的全部 147 文件与官方索引所指 archive 逐字节对应，不使用库源码副本或 path/workspace 依赖。

复核发现此前临时 JSON 负例直接把多行字符串传给函数，会产生 RC1 弃用警告；README 四个相同写法的例子也受影响。只将这些使用方示例改为 `let input = ...` 后调用函数，原输入和断言均不变，没有隐藏警告或修改库逻辑。原始日志保留。当前 GitHub README 已修正；不可变 0.3.2 包中的准备快照未替换。

从修正后的 README 提取四个完整 test 代码块，放入同一个新 registry 项目，和原 17 项集成用例共同运行：wasm-gc、JS、wasm 各 **21/21，失败 0，编译警告 0**。这是 17 个集成用例加 4 个文档示例的 21 个唯一测试，不能与 226 个库用例混算或按目标重复计数。Windows 初始化 README 符号链接权限提示与编译警告分别记录，未为此修改系统策略。修正提交 `523b8f5` 的 [Linux/Windows CI](https://github.com/jojochensmart-lab/moonfeed/actions/runs/46376503882) 均通过；官方 `moon search moonfeed` 也已重新返回 `joanna/moonfeed@0.3.2`。

## 正式发布与包一致性

| 记录 | 值 |
| --- | --- |
| ZIP 文件数 / 大小 | 147 / 211008 bytes |
| 正式 ZIP / registry SHA-256 | `BF1E306039FA46C70BF5E971496924F54D5FDABA4A1F9960367FC9E2A52EFD2B` |
| Windows 发布 main CI 审计 | 同一 SHA-256，147 文件，Failures=[] |
| GitHub 发布源码 | [1a54f49](https://github.com/jojochensmart-lab/moonfeed/commit/1a54f4972c6b178c8e1b72fc21e4e18e6022618d) |
| 远端 Tag object | `eafcc2a554a98c90f428e122dea4d0ddf2745431` |
| 远端 Tag peeled commit | `1a54f4972c6b178c8e1b72fc21e4e18e6022618d` |
| 官方页面验证 | HTTP 200，title 为 joanna/moonfeed%400.3.2 - mooncakes.io |
| metadata | version=0.3.2、Apache-2.0、repository 正确、无第三方依赖、未 yanked |

包中所有文件均来自精确 Git 快照；与 Git blob 比较时，19 份自动生成 .mbti 只有 LF/CRLF 差异，没有声明/函数/模型改变。不同平台 ZIP 摘要可能因换行而不同，不声称跨平台逐字节相同；正式上传 ZIP、registry checksum、Windows CI 审计和全部安装文件已经相互对应。

发布包 README/发布说明为发布前的准备快照，明确写有 preparation 状态；发布后本 GitHub 文档更新为真实 released 状态。该时间差如实说明，不覆盖已发布 0.3.2 或额外发布 0.3.3。源码功能和版本均一致，后续确认提交只有文档变化。

权限阻塞通过复用原有 joanna 官方 CLI 会话解决。RC1 支持分开设置 MOON_HOME（账号/缓存）和 MOON_TOOLCHAIN_ROOT（SDK）；没有查看、输出或复制认证秘密，没有修改命名空间或伪造身份。预检 202 与正式 200 都来自 registry 服务端。

## 已知限制与范围

- 支持 JSON Feed 1.1、RSS 2.0、Atom 1.0；不含 AtomPub、HTTP downloader、HTML autodiscovery、Media RSS 完整支持或独立 native CLI。既有 Apple Podcasts/iTunes 核心字段不等于完整 Podcast 规范。
- RFC 4287 的狭义矩阵为 **25 PASS / 2 PARTIAL / 0 FAIL**：A05 XML 覆盖仍缺完整内部标记实体、参数实体与任意编码转换；A20 未覆盖任意注册 MIME 类型参数的全部特殊等价语义。合法但超出 reader 子集的输入会明确报错，不宣称完整 RFC 4287/XML 处理器。
- 外部实体/网络资源不读取；实体展开受深度、引用次数、工作量、输出及输入/元素深度限制。超限会拒绝，不静默截断，不为矩阵数字引入 XXE。
- 通用 Feed 规范化与严格 Atom document API 的边界不同；独立 Entry 使用 document API。日期 raw 值保留，POSIX 秒不表达所有时间身份；闰秒公告表需维护。
- CLI 依赖 Node.js；本轮实际验证 Windows/Linux 的 wasm-gc/JS/wasm，不把未测平台或 native 后端宣传为已验收。

## 许可证、材料保护与未完成事项

完整 Apache-2.0 LICENSE 与模块声明一致；[OSI 将其列为认可许可证](https://opensource.org/license/apache-2.0)。无外部运行时包、无第三方 XML vendor；规范示例/自编向量的出处说明已检查，贡献规范要求保留必要来源和许可。没有新增或发现须更换许可证的第三方代码。

申报原件及用户主动重命名完整保留，原哈希记录未修改，均未入提交或发布包。最终工作区允许继续保留用户原来的 `D docs/HACKATHON_RESUBMISSION_FINAL.md` 与 `?? docs/申报书final.md`；它们不是本轮删除或未提交技术改动。

0.3.0、0.3.1 的 registry checksum 和非 yanked 状态保持原样；本轮不补造此前不存在的 0.3.1 tag、不删除旧版。临时构建/下载/本机身份记录留在 Git 忽略的目录，不进入发布包。最终报告同样在 .moonignore 中排除。

本次九项工程交付无剩余阻塞；完整 XML/MIME 扩展属于已披露范围，不纳入本次新增功能。没有自动提交赛事问卷、上传个人申报材料或声称已获赛事组通过。最新赛程/报名/验收提交由参赛者按官方通知确认。

## 交付清单

| 交付物 | 结果 |
| --- | --- |
| GitHub main | 公开，发布源码提交与后续文档确认提交可追溯 |
| Mooncakes 0.3.2 | 已发布并实际安装验证 |
| v0.3.2 注释 tag | 与精确发布 SHA 一致 |
| CI | Linux/Windows 固定 RC1 全通过；发布后文档提交继续运行同一完整流程 |
| 测试/六示例/CLI | 真实运行通过，有公开 CI 与复现脚本 |
| 独立 registry 项目 | 17 项集成 + 4 项 README 示例，三目标各 21/21；147 文件一致 |
| LICENSE / README / CHANGELOG | 完整，当前 GitHub 状态为 released |
| 本报告 / 发布包审计 | 完整 / PASS |

本地原始证据：release032 下的 final-validation、main-ci、main-ci-logs、joanna-preflight、publish-record、registry-032、final-install、independent-acceptance、page-check、tag 等记录；不将本地路径或认证秘密作为公开交付内容。