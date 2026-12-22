# Agent 操作说明 | BF1 Airburst40

目标为单独的离线 Mod Pack，保留所有原方案。默认只检查，不开始对局。

1. 从本文件所在目录解析相对路径。按[仓库首页](../../README.md)定位已单独配置的 Frosty 1.0.6.3。核对 SHA-256（Get-FileHash），不符则停止。
   - Mod/BF1-Airburst-Salvo-40.fbmod  17CB0DBA24C5F0DC784E8347701845757A0022C6662F7B26C5E4369C9A1161D8
   - FrostyModManager.exe  87E198ECD0DCE9B18FD12B1C496B7EC5ACE667EE0D339103B7F476B524DD6DD2
   - 启动器来源 https://github.com/CadeEvs/FrostyToolsuite/releases/download/v1.0.6.3/FrostyModManager.zip
2. 确认用户已有独立且可信的 v0.4 离线安装。根目录须包含 bf1.exe、bf1_no_drm.exe、dinput8.dll、2042LSX.dll、navigation.bf1pack。如果用户没有v0.4版本的安装，则提醒用户本模组不适配，检查版本或是查找有没有适配他的版本的mod。仅发现在线安装、多个候选无法判断或缺组件时列出缺项并停止。不要下载补丁、替换游戏程序、修改反作弊、系统安全设置或在线启动参数。
3. 确认游戏和 Frosty 已退出。若 %LOCALAPPDATA%\Frosty\manager_config.json 存在，先在本机做带时间戳的备份，不要外传。运行仓库根目录的 Start.bat选 1，按 README.md 配置。若同名方案已含其他内容，先停止并报告冲突。已有正确方案可复用。若 bf1 配置关联在线版，不要覆盖。
4. 仅沿用已确认的离线生成流程。Frosty 的 Launch 可能自动启动游戏，未获启动许可或无法确认离线时停在应用 MOD 后，说明未生成的步骤。不要伪造清单或复制别人生成的 ModData。不要跟随目录链接递归清理。
5. 生成后检查 CryptBase.dll 及 ModData\Airburst40\Patch\mods.json。清单应仅有一项，file_name 等于 BF1-Airburst-Salvo-40.fbmod。从仓库根目录运行 Start.bat选 3，依次输入 Airbust Motar\V0.4、离线游戏根目录和 Airburst40，只检查。报告路径、方案名、检查结果及未验证项。用户明确要求试玩时才用选项 2，避免重复启动。
6. 验收为支援兵 Mortar AIR、容量 99、一次 20 空爆 + 10 高爆 + 10 燃烧。文件通过不等于实机通过。回退时切回原方案，必要时关闭 Frosty 后还原本次配置备份。
