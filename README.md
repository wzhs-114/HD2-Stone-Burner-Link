# Stone Burner Link · 石焚器引爆器配对高亮

**Two BOM-30s on the ground. Which one does the detonator in your hand trigger?**
**两颗石焚器都放好了，手里这把引爆器对应哪一颗？**

[Download / 下载与更新](https://github.com/wzhs-114/HD2-Stone-Burner-Link/releases) · [AyakaMods / A 网介绍页](https://ayakamods.com/mods/stone-burner-link-%E2%80%93-bom-30-detonator-tracker-%E7%9F%B3%E7%84%9A%E5%99%A8%E5%BC%95%E7%88%86%E5%99%A8%E9%85%8D%E5%AF%B9%E9%AB%98%E4%BA%AE.6599/) · [中文说明](#中文说明) · [Report a problem / 反馈问题](https://github.com/wzhs-114/HD2-Stone-Burner-Link/issues)

![Stone Burner Link · switch between A and B](docs/stone-burner-link.png)

## How it works

Equip a detonator to see a yellow diamond over the matching Stone Burner, even if terrain blocks your view. Swap to the other detonator and the marker follows the new selection. The number below the letter is the straight-line distance in metres. A chevron points towards an off-screen target. Holstering the detonator clears the HUD.

**Carrying an MS-11 Solo Silo too?** The BOM-30 marker and pairing messages stay hidden while you hold the laser designator. After a launch, the marker may take a moment to reappear as the game switches back to the detonator. You can use Stone Burner Link on its own.

The mod observes the bomb and remote together **before the lid opens**. It checks which remote is near your character's hand when you equip it. Letters identify bombs locally for the current mission. They are not squad-wide IDs or a direct reading of the game's detonation link.

**Check your target before pressing the button.** Joining late, a missing model or two overlapping remotes can prevent a match. The mod withholds the marker when it cannot confirm the target. It does not change damage, blast radius or detonation behaviour.

## Install on PC

1. Get [MDL3 Preview and HD2 Data Hub](https://ayakamods.com/mods/mdl3-preview-%E9%BA%A6%E5%BD%93%E5%8A%B33-%E9%A2%84%E8%A7%88%E7%89%88%EF%BC%81.5710/) from the author's official page. Follow the author's setup instructions and enable both components. The reference setup uses MDL3 3.6.0-dev.1 and HD2 Data Hub 0.7.5.
2. Open [Releases](https://github.com/wzhs-114/HD2-Stone-Burner-Link/releases). Under **Assets** on the newest release, download the ZIP whose name starts with **`BOM-30-Pair-Highlight-`**. The automatic **Source code** archives are for developers.
3. With the game closed, import the ZIP into a compatible HD2 mod manager. Enable **BOM-30 石焚器配对高亮** and deploy. No extra keybind or Chef add-on is needed for this mod. If updating, replace the previous version in place.
4. Start a mission and deploy a Stone Burner. Draw its detonator. To uninstall, disable the mod and redeploy with the game closed.

## 中文说明

拿出引爆器，对应石焚器上方会出现黄色菱形。切换引爆器时标记跟着切换。字母用于区分本局的不同弹体，数字表示直线距离，单位为米。地形遮挡时仍可见，屏外目标由折线箭头指示。收起引爆器后标记消失。

**同时携带 MS-11 单兵导弹井时**，拿出激光指示器会隐藏石焚器标记和配对提示。导弹发射后，等游戏切回引爆器，标记才会重新出现。石焚器高亮可以单独使用。

1. 从 [MDL3 官方发布页](https://ayakamods.com/mods/mdl3-preview-%E9%BA%A6%E5%BD%93%E5%8A%B33-%E9%A2%84%E8%A7%88%E7%89%88%EF%BC%81.5710/) 下载并按作者说明安装，启用 MDL3 和 HD2 Data Hub。本次参考环境为 MDL3 3.6.0-dev.1 和 HD2 Data Hub 0.7.5。
2. 退出游戏，打开[发布页](https://github.com/wzhs-114/HD2-Stone-Burner-Link/releases)，从最新版本的 **Assets** 下载以 **`BOM-30-Pair-Highlight-`** 开头的 ZIP 安装包。标有 **Source code** 的是源码。
3. 用兼容的 HD2 模组管理器导入，启用「BOM-30 石焚器配对高亮」并部署。已有旧版时原位替换。无需额外按键，本模组不依赖 Chef。卸载时退出游戏，停用本项并重新部署。

模组在开盖前观察弹体和引爆器的位置关系，再根据手持物和手腕位置推断对应关系。编号仅用于本地显示。中途加入、模型缺失或两个引爆器重叠时可能无法确认，届时会隐藏目标。**引爆前请自行核对目标。** 本模组仅改变 HUD，不改伤害、范围和引爆逻辑。

## In game / 实机画面

A is on the right at 55 m. Switch to B and the marker moves to the left at 30 m. / 同一视角下，A 在右侧 55 米处，切换到 B 后标记移到左侧 30 米处。

![A · 55 m](docs/stone-burner-a-55m.png)

![B · 30 m](docs/stone-burner-b-30m.png)

In-game screenshots with minor label alignment adjustments. / 实机截图，字母位置略作调整。

## HUD reference / 标记说明

| HUD | Meaning |
| --- | --- |
| A / B · 32 m | Local bomb label and distance |
| 配对待确认 / 换手冲突 | Waiting for a stable match after a switch |
| 引爆器重叠 / 未识别手腕 | Overlapping remotes or unavailable hand position |
| 缺少配对 / 等待视角 | Missing pre-opening match or waiting for the camera |

## Testing and feedback / 测试与反馈

We tested rc.5 offline with recorded gameplay data and simulated switches between two detonators and two laser designators. In-game verification of this fix and non-host multiplayer testing are still pending. Please include the mod and loader versions, your host/client role, equipment, switch order and any HUD messages in a bug report.

rc.5 已用实机记录离线回放，并模拟了两把引爆器和两把激光指示器交替切换。此次修复的实机表现和非房主联机表现仍待验证。反馈时请注明模组和前置版本、房主或客机、携带装备、切换顺序和屏幕提示。

## Build and test / 构建与测试

Use Python 3.11+ on Windows. Set `HD2_SDK` to the **For Modder** directory containing `gui_assets.py` from the [official MDL3 package](https://ayakamods.com/mods/mdl3-preview-%E9%BA%A6%E5%BD%93%E5%8A%B33-%E9%A2%84%E8%A7%88%E7%89%88%EF%BC%81.5710/). The SDK is not bundled. The HUD preview test uses Microsoft YaHei.

```powershell
$env:HD2_SDK = 'C:\path\to\MDL3\For Modder'
python -m pip install -r requirements-dev.txt
python -B build.py
python -B verify.py
python -B hud_test.py
python -B swap_test.py
python -B mixed_test.py
python -B marker_test.py
python -B perf_test.py
```

The installable ZIP and offline preview are written to `dist/`. The tests use simulated engine data and do not start the game.

## Credits and license / 致谢、署名与许可

Special thanks to my friend [@Amiya102](https://github.com/Amiya102) for inspiring Stone Burner Link.

特别感谢我的朋友 [@Amiya102](https://github.com/Amiya102)，石焚器引爆器配对高亮的灵感来自他。

Design and playtesting by **wzhs-114**. Code, tests and documentation developed with OpenAI Codex. Thanks to the authors of MDL3 and HD2 Data Hub.

The game screenshots illustrate this HUD. Game art and other visible mods are excluded from the code license. Original project files are source-available under the [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE). See section 2 for exclusions. HELLDIVERS 2 and third-party dependencies belong to their respective owners. This is an unofficial fan project.
