# IPAll

列出本机所有网卡的 IPv4 地址。同一个 `ipall.exe` 同时提供命令行和图形界面，
使用自定义的应用图标（应用图标与窗口图标一致）。

## 用法

```text
ipall            打印本机全部 IPv4 地址（每行一个）
ipall -v         打印地址并附带网卡名称
ipall gui        打开图形界面
ipall -h         查看帮助
```

- 在 cmd / PowerShell 里输入 `ipall` 即为命令行模式，输出完即退出。
- 直接双击 `ipall.exe` 会打开图形界面（控制台窗口自动隐藏）。
- 判断依据：控制台被 shell 共享（由 cmd/PowerShell 启动）时走命令行；
  进程独占控制台（资源管理器双击）或标准输出被重定向时走命令行，
  否则打开窗口。也可以用 `ipall gui` 强制打开界面。

图形界面提供网卡名 → IP 列表、刷新、复制全部。

## 构建

需要 Embarcadero RAD Studio 19.0（`dcc32.exe`）以及 Windows SDK 的 `rc.exe`
（图标包含 PNG 压缩帧，Delphi 自带的 brcc32 5.40 不支持）。路径写在
`build.bat` 顶部，按需修改后运行：

```bat
build.bat
```

## 目录结构

```text
ipall.dpr            主程序：命令行/GUI 双模式入口
IPAllCore.pas        取 IP 逻辑（GetAdaptersInfo）、命令行输出
Unit1.pas / .dfm     GUI 窗体
assets/ipall.ico     多尺寸图标（16–256 px）
assets/ipall.rc      资源脚本：MAINICON + 版本信息 + manifest
assets/ipall.manifest 高 DPI / 通用控件 v6
tools/make_icon.py   图标生成脚本（可重新生成 ico 和预览图）
build.bat            编译 exe
install.bat          安装到 %LOCALAPPDATA%\Programs\IPAll 并加入用户 PATH
```

图标设计：蓝紫渐变圆角底 + 白色网络拓扑（中心节点为青色），
16 px 使用简化版式以保证可辨识度；每个尺寸独立渲染并 8 倍超采样。
