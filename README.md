# BF1-MODS

本仓库收录《战地 1》离线模组，按模组名称和离线补丁版本分类。每个已发布版本的 README.md 提供安装说明，AGENT.md 供自动化助手使用，Mod 文件夹只存放模组本体。

**强烈建议使用workbuddy，deepseek harness，codex，claude code等agent软件协助进行安装！**

**配置任意模组前，请先下载并配置 Frosty 模组管理器。** 本仓库不附带 Frosty、游戏或离线补丁。

1. [下载 Frosty Mod Manager 1.0.6.3](https://github.com/CadeEvs/FrostyToolsuite/releases/download/v1.0.6.3/FrostyModManager.zip)，完整解压到独立目录，所有模组共用一份。
2. 打开 `FrostyModManager.exe`，首次使用点击 **New**，选择独立离线游戏目录中的 `bf1.exe`，点击 **Select**，等待缓存建立。若已有配置指向在线版，请保留原配置并停止操作。
3. 按已安装的离线补丁版本选择下方教程。使用 Agent 前请先关闭游戏和 Frosty。

## 当前已发布的模组目录

| 模组 | V0.4 | V0.5 |
| --- | --- | --- |
| Airbust Motar · 空爆迫击炮 40 发齐射 | [安装教程](Airbust%20Motar/V0.4/README.md) | [安装教程](Airbust%20Motar/V0.5/README.md) |

**V0.5 目录对应 v0.5.1**

V0.4 保留单端启动。

V0.5 当前只支持独立服务器，需要先开服务器，再连接，只有双端使用相同的 ModData 才能正常使用。

**V0.5不要从主菜单再次开服！**

## 给 Agent 的通用安装提示词

把解压后的仓库交给 Agent，将 XXX 替换为模组目录名（例如 Airbust Motar），复制下面的提示词。

> 请帮我安装 BF1-MODS 仓库里的「XXX」。先阅读根目录 README.md，确认本机独立离线版《战地 1》的补丁版本和已配置的 Frosty 路径，再按对应版本的 README.md 和 AGENT.md 完成安装与检查。若无法确定版本、没有匹配的发布文件或存在配置冲突，请停止并告诉我原因。请备份原配置，保留已有模组和方案，不改动在线版。未经我同意不要启动游戏，包括可能自动启动游戏的 Launch 操作。请直接完成其余可执行步骤，最后报告方案名、检查结果、待完成步骤，以及如何启动、验证和停用模组。

## 通用启动脚本

完整解压仓库，保留同目录的 [Launcher.ps1](Launcher.ps1)。双击根目录的 [Start.bat](Start.bat)，按提示选择操作。

- **1** 打开 Frosty，输入 `FrostyModManager.exe` 的完整路径。
- **2** 检查通过后启动离线游戏。
- **3** 仅检查安装结果，首次配置后建议先用此项。

选 2 或 3 后，依次输入模组版本目录、离线游戏根目录和方案名，输入 `Airbust Motar\V0.4` 选择单端，输入 `Airbust Motar\V0.5` 选择双端。游戏根目录和方案名由你指定。方案内启用的模组须与对应 Mod 目录中的全部 .fbmod 文件一致。文件检查无法确认补丁版本或游戏内效果。
