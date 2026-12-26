# Stone Burner Link · 石焚器引爆器配对高亮

**Two BOM-30s on the ground. Which one does the detonator in your hand trigger?**
**两颗石焚器都放好了，手里这把引爆器对应哪一颗？**

[Download the mod ZIP / 下载安装包](https://github.com/wzhs-114/HD2-Stone-Burner-Link/releases/download/v0.3.0-rc.4/BOM-30-Pair-Highlight-0.3.0-rc.4.zip) · [中文说明](#中文说明) · [Report a problem / 反馈问题](https://github.com/wzhs-114/HD2-Stone-Burner-Link/issues)

![Stone Burner Link · switch between A and B](docs/stone-burner-link.png)

## How it works

Equip a detonator to see a yellow diamond over the matching Stone Burner, even if terrain blocks your view. Swap to the other detonator and the marker follows the new selection. The number below the letter is the straight-line distance in metres. A chevron points towards an off-screen target. Holstering the detonator clears the HUD.

The mod observes the bomb and remote together **before the lid opens**. It checks which remote is near your character's hand when you equip it. Letters identify bombs locally for the current mission. They are not squad-wide IDs or a direct reading of the game's detonation link.

**Check your target before pressing the button.** Joining late, a missing model or two overlapping remotes can prevent a match. The mod withholds the marker when it cannot confirm the target. It does not change damage, blast radius or detonation behaviour.

## Install on PC

1. Get [MDL3 Preview and HD2 Data Hub](https://ayakamods.com/mods/mdl3-preview-%E9%BA%A6%E5%BD%93%E5%8A%B33-%E9%A2%84%E8%A7%88%E7%89%88%EF%BC%81.5710/) from the author's official page. Follow the author's setup instructions and enable both components. The reference setup uses MDL3 3.6.0-dev.1 and HD2 Data Hub 0.7.5.
2. Download **`BOM-30-Pair-Highlight-0.3.0-rc.4.zip`** from the [release assets](https://github.com/wzhs-114/HD2-Stone-Burner-Link/releases/tag/v0.3.0-rc.4). The automatically generated source archives are for developers.
3. With the game closed, import the ZIP into a compatible HD2 mod manager. Enable **BOM-30 石焚器配对高亮** and deploy. No extra keybind or Chef add-on is needed for this mod. If updating, replace the previous version in place.
4. Start a mission and deploy a Stone Burner. Draw its detonator. To uninstall, disable the mod and redeploy with the game closed.

## 中文说明

拿出引爆器，对应石焚器上方会出现黄色菱形。切换引爆器时标记跟着切换。字母用于区分本局的不同弹体，数字表示直线距离，单位为米。地形遮挡时仍可见，屏外目标由折线箭头指示。收起引爆器后标记消失。

1. 从 [MDL3 官方发布页](https://ayakamods.com/mods/mdl3-preview-%E9%BA%A6%E5%BD%93%E5%8A%B33-%E9%A2%84%E8%A7%88%E7%89%88%EF%BC%81.5710/) 下载并按作者说明安装，启用 MDL3 和 HD2 Data Hub。本次参考环境为 MDL3 3.6.0-dev.1 和 HD2 Data Hub 0.7.5。
2. 退出游戏，从[发布页](https://github.com/wzhs-114/HD2-Stone-Burner-Link/releases/tag/v0.3.0-rc.4)的 Assets 下载 **`BOM-30-Pair-Highlight-0.3.0-rc.4.zip`**。请勿把 GitHub 自动生成的源码压缩包当成安装包。
3. 用兼容的 HD2 模组管理器导入，启用「BOM-30 石焚器配对高亮」并部署。已有旧版时原位替换。无需额外按键，本模组不依赖 Chef。卸载时退出游戏，停用本项并重新部署。

模组在开盖前观察弹体和引爆器的位置关系，再根据手持物和手腕位置推断对应关系。编号仅用于本地显示。中途加入、模型缺失或两个引爆器重叠时可能无法确认，届时会隐藏目标并显示原因。**引爆前请自行核对目标。** 本模组仅改变 HUD，不改伤害、范围和引爆逻辑。

## In game / 实机画面

A is on the right at 55 m. Switch to B and the marker moves to the left at 30 m. / 同一视角下，A 在右侧 55 米处，切换到 B 后标记移到左侧 30 米处。

![A · 55 m](docs/stone-burner-a-55m.png)

![B · 30 m](docs/stone-burner-b-30m.png)

Captured in rc.3. Only the A and B glyphs were repositioned to illustrate the rc.4 alignment fix. / 两张均为 rc.3 实机截图，仅按 rc.4 的居中修正平移了 A、B 两个字母。

## HUD reference / 标记说明

| HUD | Meaning |
| --- | --- |
| A / B · 32 m | Local bomb label and distance |
| 配对待确认 / 换手冲突 | Waiting for a stable match after a switch |
| 引爆器重叠 / 未识别手腕 | Overlapping remotes or unavailable hand position |
| 缺少配对 / 等待视角 | Missing pre-opening match or waiting for the camera |

## Testing and feedback / 测试与反馈

Two-detonator switching was tested in game on rc.2. The rc.4 HUD keeps that logic and adjusts the A and B glyph positions based on 1080p captures. The alignment change has been tested offline. Offline checks cover delayed handovers, ambiguous remotes, C4, 181 edge directions, the 150 ms lock animation and idle camera calls. Non-host multiplayer remains unverified. When reporting a problem, include the mod and loader versions, host/client role, number of bombs, switch order and any status text you saw.

rc.2 已实机验证双引爆器切换。rc.4 沿用配对逻辑，根据 1080p 实机画面微调了 A、B 的字形位置，居中修正已通过离线回归。非房主联机表现待验证。反馈时请注明模组和前置版本、房主或客机、石焚器数量、切换顺序和屏幕提示。

## Build and test / 构建与测试

Use Python 3.11+ on Windows. Set `HD2_SDK` to the **For Modder** directory containing `gui_assets.py` from the [official MDL3 package](https://ayakamods.com/mods/mdl3-preview-%E9%BA%A6%E5%BD%93%E5%8A%B33-%E9%A2%84%E8%A7%88%E7%89%88%EF%BC%81.5710/). The SDK is not bundled. The HUD preview test uses Microsoft YaHei.

```powershell
$env:HD2_SDK = 'C:\path\to\MDL3\For Modder'
python -m pip install -r requirements-dev.txt
python -B build.py
python -B verify.py
python -B hud_test.py
python -B swap_test.py
python -B marker_test.py
python -B perf_test.py
```

The installable ZIP and offline preview are written to `dist/`. The tests use simulated engine data and do not start the game.

## Credits and license / 署名与许可

Design and playtesting by **wzhs-114**. Code, tests and documentation developed with OpenAI Codex. Thanks to the authors of MDL3 and HD2 Data Hub.

The game screenshots illustrate this HUD. Game art and other visible mods are excluded from the code license. Original project files are source-available under the [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE). See section 2 for exclusions. HELLDIVERS 2 and third-party dependencies belong to their respective owners. This is an unofficial fan project.
