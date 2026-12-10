# AI 小站交接

第一版范围：自营商品、微信和支付宝收款、订单、卡密自动发放或服务人工交付、售后。自动充值程序尚未开发。暂不做分销分站和复杂营销。

## 源码与获取

vendor/dujiao-next 为官方源码子模块，固定在 6d59fc9db807fd7c7bb69b3224eaa58145e92432，基础测试时未修改，当前前端变更见下文。保留其许可证和官方来源。克隆本项目时使用 git clone --recurse-submodules；已克隆则运行 git submodule update --init --recursive。GitHub 下载 ZIP 不会包含子模块源码。

## 当前成果和边界

已完成官方源码本地测试：用户端 89 项、管理端 58 项测试通过且构建成功；后端订单、支付、卡密、交付、钱包核心测试及架构测试通过；接口检查 9 项、14 次请求通过。覆盖卡密去重、库存占用、防超卖、查单权限、未付款卡密保护、取消释放库存。

真实付款到交付整条链路尚未验证。支付配置触发 compliance_required 门槛，未绕过；由项目负责人按原版要求完成合法配置。测试使用 SQLite 和 miniredis 替身，不代表生产 Redis、并发负载或云部署验收。测试服务已停止。未创建公开商城、未录入真实库存，未配置真实支付密钥。

## 伙伴配置支付

进入运行中的后台：支付管理 → 支付渠道，分别创建支付宝和微信官方渠道，初始保持禁用。

支付宝：app_id、应用 private_key、alipay_public_key、gateway_url、notify_url、return_url。证书模式另外核对 app_cert_sn、alipay_root_cert_sn 以及当前适配器要求。

微信：appid、mchid、merchant_serial_no、merchant_private_key、api_v3_key；按验签方式配置 verification_mode、wechatpay_public_key_id、wechatpay_public_key。确认 Native/H5 权限及 AppID 绑定；H5另配回跳和网站信息。

通知地址：https://你的域名/api/v1/payments/callback；返回页：https://你的域名/pay。域名为占位符，替换后必须公网可访问。普通商户与服务商特约商户不要混填。

私钥、APIv3密钥只能填写在受保护的运行环境或后台；禁止写进源码、README、聊天、提交记录。支付配置可能存数据库，数据库及备份同样不能上传。管理员密码、Session JSON、真实卡密均不可上传。

## 启动与后续验收

以子模块 README 和 config.yml.example 为准。工具版本：Go1.26.5、Node24.23.0、pnpm10.34.3。Go后端；frontend/user 与 frontend/admin 为两个Vue前端。不带 fullstack 构建标签仅提供 API，不会提供完整商城界面；生产完整构建遵循官方 README。

订单依赖 Redis任务队列，不能仅关掉队列来运行完整订单流程。伙伴应配置真实 Redis 和新的数据库、管理员凭据，不能复用本机测试数据库。

后续顺序：一个测试套餐 → 下单查单取消 → 配置支付 → 小额真实支付验收 → 自动发卡/人工交付 → 退款和对账 → 云部署。检查金额和签名、重复回调不重复交付、失败不发货、重启恢复和超时释放库存。

官方资料：https://dujiao-next.com/payment/guide

本机 artifacts/ 保存原始测试记录，仅留本地，未纳入上传。以上结果是既有测试记录，不能当作改造后的上线验收。

## 当前前后端联调版（2026-12-10）

开发目录为 E:\AI小站开发，原目录保留备份。顾客端入口是 vendor/dujiao-next/frontend/user/preview.html，复用官方 Vue/Vite 和 API 客户端。后端 Go 源码及支付模块未改动。

### 已连接的功能

- 分类、商品列表、详情、SKU 和库存取自真实公开接口；支持搜索、语言切换。
- 购物车只保存商品和 SKU 选择，结算先从后端获取报价，再由顾客确认创建真实待付款订单。
- 游客下单/查单使用邮箱和查单密码；凭据复用原版 sessionStorage 机制，不写入 URL 或长期本地存储。
- 订单详情每次从后端读取，支持手动刷新、清除查单凭据；仅展示后端已交付的内容。
- 登录以及需要会员身份、复杂人工交付表单的商品跳转到原商城真实页面。新购物车若含这类商品，会提示从商品详情进入原版流程。
- 售后入口展示后台联系人；没有新增工单发送接口，不会伪造“反馈已发送”。

### 支付边界

本轮不接入支付。已移除模拟付款、模拟发卡及前端改订单状态的按钮。当前联调库未配置真实支付渠道。创建订单会占用真实库存，后台取消或超时后由后端释放；不要把本地联调商品当作正式商品销售。

### 本机启动

双击根目录“打开前端预览.cmd”，或运行 scripts/Start-Preview.ps1。脚本会先启动本地 Redis 和 Go 后端，再启动前端，均在后台运行；关闭启动窗口不会停止服务。需要停止时运行 scripts/Stop-LocalShop.ps1，数据保留。

- 顾客端：http://127.0.0.1:5173/preview.html#/products
- 原版顾客端：http://127.0.0.1:5173/
- 后端 API：http://127.0.0.1:8080
- Redis：127.0.0.1:16389（Windows 社区构建，仅本地开发；云部署使用正式 Redis 环境）

本机 .tools/ 包含 Node、pnpm、固定源码版本编译的后端程序和 Redis。后端 SQLite、随机运行密钥、启动管理员参数、Redis AOF 和日志都放在 .local/，已加入忽略规则，禁止上传。

当前数据库有两件明确标注的联调商品，自动发卡商品的库存为不可兑换的联调卡密。正式商品信息、图片、售价和库存仍需商家录入。

### 新机器准备

克隆子模块后安装 Node/pnpm 与 Go，按源码 README 构建后端，将可执行文件放在 .tools/backend/dujiao.exe。安装匹配的本地 Redis（脚本默认 .tools/redis/Redis-8.12.2-Windows-x64-msys2/redis-server.exe），或调整脚本使用独立 Redis。Windows Redis 来源为 https://github.com/redis-windows/redis-windows ，下载包已对照 GitHub 发布资产 SHA256 核验。不要复制带有密钥和客户数据的 .local/ 给协作者。

在 frontend/user 中执行 pnpm install --frozen-lockfile。启动脚本首次运行时生成独立配置和新数据库；不会自动复制联调商品。

### 验证结果

- pnpm run test：92 项通过（原有 89 项及新增 3 项 SKU/库存映射测试）。
- pnpm run build：原商城构建通过；pnpm exec vite build --config vite.preview.config.ts：联调入口构建通过。
- 浏览器完成真实报价、2 件商品合计 20 元下单、刷新后查单；未付款不显示卡密，没有调用支付接口。
- 后端验证错误密码及匿名查询被拒绝；后台取消状态在前端可见，库存恢复。
- 后端与 Redis 重启后，订单、取消状态和库存保留；Redis AOF 测试键恢复。

详细记录位于本机 artifacts/backend-live/（不上传）。这不等于真实支付、完整发货、压力测试或生产上线验收。本轮代码按下方 GitHub 功能分支说明交接。

## GitHub 功能分支

当前功能分支：feat/storefront-backend-integration（前端连接真实后端，不含支付接入）。主项目为 https://github.com/yqy140316-debug/ai-shop ，源码子模块由你的私有仓库 https://github.com/yqy140316-debug/ai-shop-source 承载。原始开源来源与许可证仍保留。

伙伴需要同时获得这两个私有仓库的访问权限，然后执行：

```bash
git clone --recurse-submodules --branch feat/storefront-backend-integration https://github.com/yqy140316-debug/ai-shop.git
```

已有副本切换分支后执行：

```bash
git submodule sync --recursive
git submodule update --init --recursive
```

源码修改在子模块仓库提交并推送，再在主项目提交新的子模块版本引用。源码仓库 upstream 指向开源原项目，仅用于读取更新；origin 指向你的私有源码仓库。
