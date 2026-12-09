# AI 小站交接

第一版范围：自营商品、微信和支付宝收款、订单、卡密自动发放或服务人工交付、售后。自动充值程序尚未开发。暂不做分销分站和复杂营销。

## 源码与获取

vendor/dujiao-next 为官方源码子模块，固定在 6d59fc9db807fd7c7bb69b3224eaa58145e92432，尚未修改。保留其许可证和官方来源。克隆本项目时使用 git clone --recurse-submodules；已克隆则运行 git submodule update --init --recursive。GitHub 下载 ZIP 不会包含子模块源码。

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
