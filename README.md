# codex_profile

一组用于 Codex 扩展的辅助脚本（复制认证文件、为扩展二进制设置代理）。项目最初是为了解决 VS Code Codex 扩展在网络受限环境下的连通性问题。全部命令在仓库根目录执行。

## 文件概览
- `copy_auth_token_from_host.sh`：从本机 `~/.codex/auth.json` 复制到当前目录。
- `copy_auth_token_to_server.sh`：将当前目录的 `auth.json` 复制到服务器的 `~/.codex/`。
- `set_codex_extension_proxy.sh`：在远程 VS Code Server 的 Codex 扩展目录下包裹二进制，注入本地代理。

## 前置要求
- 确保脚本有执行权限：`chmod +x *.sh`。
- 在仓库根目录创建 `.env`，定义：
  ```bash
  CODEX_VERSION=1.1.5                  # 与 VS Code 插件版本一致
  VSCODE_PATH=/home/xx/.vscode-server  # 若环境变量 VSCODE_GIT_ASKPASS_NODE 能自动推断则可省略
  PROXY_HOST=127.0.0.1                 # 代理 IP
  PROXY_PORT=7890                      # 代理端口
  CODEX_DIR=~/.codex                   # 存放 auth.json 的目录
  ```

## 使用说明
1) **获取认证文件到当前目录**
   ```bash
   ./copy_auth_token_from_host.sh
   ```
   若本地不存在 `~/.codex/auth.json` 会报错提示。

2) **将认证文件推送到服务器**
   ```bash
   ./copy_auth_token_to_server.sh
   ```
   需要当前目录已存在 `auth.json`，会复制到服务器 `~/.codex/`。

3) **为 Codex 扩展二进制设置代理**
   ```bash
   ./set_codex_extension_proxy.sh
   ```
   脚本会在扩展 `bin/linux-x86_64` 目录下生成包装脚本，导出 `HTTP(S)_PROXY` 与 `NO_PROXY` 后再执行 `codex.real`。目录找不到或 `.env` 配置缺失会直接退出。
