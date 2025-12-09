# Codex Remote Extension Kit

一组用于 VS Code Codex 扩展的辅助脚本，解决远程 VS Code Server 在受限网络环境下无法联网/认证的问题：复制 `auth.json`，并为扩展二进制注入代理。所有命令在仓库根目录执行。
本仓库基于 [Codex 官方 repo](https://github.com/openai/codex) 登录与联网问题讨论：[#2414](https://github.com/openai/codex/issues/2414) 与 [#2939](https://github.com/openai/codex/issues/2939)。

## 适用场景
- 远程 VS Code Server 无法直接访问外网，需要通过本地/堡垒机代理。
- Codex 扩展已安装，但请求被拦截或认证文件缺失。
- 需要在不同机器之间同步 `~/.codex/auth.json`。

## 前置条件
- 目标机器可运行 Bash，且具备基本命令（`cp`、`mv` 等）。
- VS Code Codex 扩展已安装，版本与 `.env` 中的 `CODEX_VERSION` 一致。
- 代理可用（HTTP/HTTPS），并确认允许流量透传。
- 确保脚本具备可执行权限：`chmod +x *.sh`。

### 配置 `.env`
在仓库根目录创建 `.env`，示例：
```bash
CODEX_VERSION=1.1.5                  # VS Code Codex 扩展版本
VSCODE_PATH=/home/xx/.vscode-server  # 若 VSCODE_GIT_ASKPASS_NODE 可推断 .vscode-server 则可省略
PROXY_HOST=127.0.0.1                 # 代理主机
PROXY_PORT=7890                      # 代理端口
CODEX_DIR=~/.codex                   # 存放 auth.json 的目录
```
说明：
- `VSCODE_GIT_ASKPASS_NODE` 存在且包含 `.vscode-server` 时，脚本会自动解析根目录；否则使用 `VSCODE_PATH`。
- `CODEX_DIR` 需与主机/服务器上实际的 Codex 认证目录一致。

## 快速开始
1) 准备 `.env` 并赋予脚本执行权限。
2) 如需从本机获取认证文件：运行 `./copy_auth_token_from_host.sh`，在当前目录生成 `auth.json`。
3) 将 `auth.json` 放到目标服务器：运行 `./copy_auth_token_to_server.sh`，复制到 `CODEX_DIR`。
4) 设置代理包装：在服务器上运行 `./set_codex_extension_proxy.sh`，为 Codex 二进制写入代理入口。

## 脚本说明
- `copy_auth_token_from_host.sh`
  - 读取 `.env` 中的 `CODEX_DIR`，将 `CODEX_DIR/auth.json` 复制到当前目录。
  - 若文件不存在或未配置 `CODEX_DIR` 会报错退出。
- `copy_auth_token_to_server.sh`
  - 将当前目录的 `auth.json` 复制到 `CODEX_DIR`，目录不存在会自动创建。
  - 适用于把本地导出的认证推送到服务器。
- `set_codex_extension_proxy.sh`
  - 在 VS Code Server 的 Codex 扩展 `bin/linux-x86_64` 目录中，将原始 `codex` 重命名为 `codex.real`，并生成包装脚本 `codex`，在执行前导出 `HTTP_PROXY/HTTPS_PROXY/NO_PROXY`。
  - 支持两种扩展目录结构：`openai.chatgpt-${CODEX_VERSION}-linux-x64` 与 `openai.chatgpt-${CODEX_VERSION}`。
  - 找不到目标目录、缺少必需变量会直接退出，避免误修改。

## 额外提示
- 修改代理后若需恢复，可手动将 `codex.real` 改回 `codex`（或重新安装扩展）。
- 若代理变化，重新执行 `set_codex_extension_proxy.sh` 即可覆盖包装脚本。
- 如需排查，可先 `echo $VSCODE_GIT_ASKPASS_NODE` 或检查 `.env` 中的路径与版本是否匹配当前扩展。
