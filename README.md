# CatRex（从零重写）

iOS 15 最低，Rex 风格界面，支持猫源/md5 源（JS 源）、CMS JSON 源。
全部代码原创，未使用 CatFlix 源码。

## 打包
推到 GitHub 后 Actions 自动打包（xcodegen 生成工程 + flutter build ios --no-codesign），
产物 CatRex.ipa（巨魔安装），手动触发 workflow 还会建 release。

## 源支持说明
- CMS（苹果 CMS v10 JSON）：完整支持首页/搜索/详情/播放
- JS 源（.js / .js.md5，CatVod 约定）：QuickJS 运行，注入 req/fetch/print/md5/base64
- Node 服务端源（如唐三）：需要 Node 运行时，当前不支持，添加/打开时会明确提示
