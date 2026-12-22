# 空爆迫击炮 · 40 发齐射

适用于《战地 1》离线补丁 **V0.4**，模组版本 **1.1**。请先按[仓库首页](../../README.md)配置 Frosty，并确认游戏能独立进入离线人机对局。使用自动化助手请参阅 [AGENT.md](AGENT.md)。

## 首次安装

1. 确认离线游戏目录有 `bf1.exe`、`bf1_no_drm.exe`、`dinput8.dll`、`2042LSX.dll` 和 `navigation.bf1pack`。在 Frosty 中选择该目录的 **bf1.exe**。
2. 新建 **Airburst40** 方案。若已有同名方案且包含其他模组，请停止，保留原方案。
3. 点击 **Import Mod(s)** 导入 [BF1-Airburst-Salvo-40.fbmod](Mod/BF1-Airburst-Salvo-40.fbmod)，选中它，点击 **Apply Mod(s)**。确认右侧 Applied Mods 只勾选了本模组。
4. 确认目标为独立离线版后点击 **Launch** 生成数据。若游戏自动启动，请先退出再检查。

## 检查与启动

双击仓库根目录的 [Start.bat](../../Start.bat)，首次选 **3**，按顺序输入以下三项。

- 版本目录为 `Airbust Motar\V0.4`
- 游戏根目录为存放离线版 bf1.exe 的文件夹完整路径
- 方案名为 `Airburst40`

检查失败时，核对游戏目录中的 `CryptBase.dll` 和 `ModData\Airburst40\Patch\mods.json`。清单应只有本模组。

以后运行同一脚本选 **2**，输入相同信息即可。进入离线人机对局，使用支援兵的**迫击炮（空爆）**，确认容量为 99 发，一次齐射包含 20 发空爆、10 发高爆和 10 发燃烧弹。停用时切回原方案，按原离线方式启动。
