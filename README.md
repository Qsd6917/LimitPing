# CCLimitPing 的 Windows 静默启动脚本

登录 Windows 时在后台执行 `limitping.exe bg start codex`，只启动 Codex 监控。脚本从自身所在目录查找程序，支持带空格的路径。

这是独立维护的个人定制。主程序来自 [wavever/CCLimitPing](https://github.com/wavever/CCLimitPing)，命令和配置参考 [v1.3.1](https://github.com/wavever/CCLimitPing/tree/v1.3.1)。本仓库只分发启动脚本、配置示例和说明。上游版权归 wavever 所有，保留原始 [MIT 许可](LICENSE)，本仓库的定制也按 MIT 许可发布。

## 先手动验证

1. 从[官方发布页](https://github.com/wavever/CCLimitPing/releases/tag/v1.3.1)下载适合本机架构的 Windows 压缩包，解压到自己控制的固定目录。确认 Codex CLI 已登录，系统支持 Windows Script Host 和 VBScript。
2. 把 `start-hidden.vbs` 放在 `limitping.exe` 旁边。在该目录打开 PowerShell，运行 `.\limitping.exe version`。
3. 如需设定首次触发时间，将 [示例](config.example.toml) 中需要的字段合并到用户配置 `~/.config/limitping/config.toml` 的现有 `[codex]` 段。设置了 XDG_CONFIG_HOME 时以该目录为准。不要覆盖已有配置或重复创建同名段。首次使用可通过 `.\limitping.exe config init` 初始化。
4. `align_start` 用于首次对齐。取消注释前请换成自己的未来时间和时区。后续按五小时窗口滚动，每天的触发时刻可能变化。

**启动后可能自动发送 Codex 请求并消耗额度。** 确认接受后再执行以下命令。

```powershell
cscript.exe //nologo .\start-hidden.vbs
$LASTEXITCODE
.\limitping.exe bg status
```

脚本找不到同目录程序时返回 2。若未成功启动，可直接运行 `.\limitping.exe bg start codex` 查看提示。

## 可选的登录自启动

在上述目录的 PowerShell 中运行一次。仅写入当前用户的 Run 项，遇到同名项会停止。已有其他启动方式时，请避免重复添加。

```powershell
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$scriptPath = (Resolve-Path -LiteralPath '.\start-hidden.vbs' -ErrorAction Stop).Path
$value = 'wscript.exe "' + $scriptPath + '"'
New-ItemProperty -Path $key -Name 'CCLimitPing' -PropertyType String -Value $value -ErrorAction Stop
```

移动安装目录前，请先移除自己用上述命令创建的启动项，再到新目录重新注册。升级主程序时保留脚本和个人配置。

## 取消自启动

仅当该项由上面的步骤创建时执行。移除启动项不影响当前进程。如需立即停止后台监控，在程序目录运行 `.\limitping.exe bg stop`。

```powershell
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'CCLimitPing'
```

请将真实配置、凭据、运行日志及状态文件保留在本机。

## 可选的定期检查

将 watchdog.vbs 放到 limitping.exe 旁。在 Windows 任务计划程序中创建当前用户登录后每 5 分钟重复、持续时间无限期的任务。程序填 wscript.exe，参数填用双引号括起来的 watchdog.vbs 完整路径。选择仅在用户登录时运行，并禁止并发实例。

脚本通过 WMI 查找命令行包含 watch codex 的 limitping.exe。其他目录的同名监控也会被计入。未检测到时会尝试后台启动，并向 %USERPROFILE%\.config\limitping\watchdog.log 追加命令退出码（需目录存在且可写）。脚本只检查进程是否存在，无法判断进程是否卡死。找不到同目录主程序时返回 2。

**手动停止监控前请先禁用该计划任务**，否则下次检查可能重新启动监控并消耗额度。
