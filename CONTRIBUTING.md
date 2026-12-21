# 参与 Altale

如果你发现某一拍总会撞墙、穿模或听不清，欢迎[提交问题](https://github.com/hachimi-slayer/dl-fanmade-altale-community/issues/new)。只想玩游戏？请看[游玩指南](PLAYING.md)。

## 复现一段游玩

请写明版本或提交号、操作系统、歌曲时间或关卡百分比，以及你走的是哪条路线。有关节奏的问题，请补充音频设备、延迟设置和实际按法。有关镜头或碰撞的问题，最好带上出错前后几秒的录像。

## 开发环境

```sh
git clone https://github.com/hachimi-slayer/dl-fanmade-altale-community.git
cd dl-fanmade-altale-community
```

1. 将合法取得的原曲命名为 `Altale.mp3`，放在 [Altale.cmd](Altale.cmd) 旁边，不要放进 `godot-line`。谱面对应约 2 分 32 秒的版本，其他剪辑可能不同步。缺少音源时游戏仍可静音运行。
2. 用 Godot 4.7.2 导入 [godot-line/project.godot](godot-line/project.godot)，按 `F5` 运行。Windows 用户也可以将环境变量 `GODOT` 设为编辑器可执行文件的完整路径，再双击 `Altale.cmd`。

独立打点工具 [Coda.cmd](Coda.cmd) 需要同一份本地音源、Python、NumPy 和 FFmpeg。录制保存在本机，不会直接覆盖游戏谱面。

关卡代码、着色器和验收脚本都在 [Altale](godot-line/%5BScenes%5D/Altale/) 下。优先在这里扩展玩法，避免将关卡特例写进通用模板。GDScript 自定义方法和变量用 lowerCamelCase，文件名用 PascalCase。

| 从哪里读起 | 负责什么 |
| --- | --- |
| [Altale.gd](godot-line/%5BScenes%5D/Altale/Altale.gd) · [Front.gd](godot-line/%5BScenes%5D/Altale/Front.gd) | 关卡时间、输入、演示与界面 |
| [turns.json](godot-line/%5BScenes%5D/Altale/turns.json) · [Brook.gd](godot-line/%5BScenes%5D/Altale/Brook.gd) | 主路的毫秒谱面与开场支路 |
| [Scenery.gd](godot-line/%5BScenes%5D/Altale/Scenery.gd) · [Shaders](godot-line/%5BScenes%5D/Altale/Shaders) | 场景搭建、碰撞与材质 |
| [关卡手册](godot-line/%5BScenes%5D/Altale/README.md) · [Tests](godot-line/%5BScenes%5D/Altale/Tests) | 分段设计、镜头、判定与验收脚本 |

## 提交之前

下面的 PowerShell 命令从仓库根目录运行。先将编辑器路径改为本机的控制台版本。

```powershell
$engine = 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
& $engine --headless --path godot-line --import
& $engine --headless --path godot-line --fixed-fps 60 --quit-after 9400 -- --verify --mute
& $engine --headless --path godot-line --fixed-fps 60 --quit-after 9400 -- --verify --mute --dense
```

以终点日志为准，不能只看进程退出码。两次都应出现 `won=true`，五次落地，镜头越界和下一转越界均为零。

| 路线 | 转向数 | 皇冠 | 宝石 |
| --- | ---: | ---: | ---: |
| 主路 | 291 | 3 | 8 |
| AutoPlay（密集支流、钟盘指针、上层琴键） | 301 | 3 | 10 |

如果修改了菜单或暂停逻辑，再跑以下检查。前两项需要图形环境，使用无声输出。音乐设置测试需要保留音轨，不要额外传入 `--test`。

```powershell
$tests = 'res://[Scenes]/Altale/Tests'
& $engine --path godot-line --fixed-fps 60 --audio-driver Dummy --script "$tests/MenuShot.gd" -- --mute
& $engine --path godot-line --fixed-fps 60 --audio-driver Dummy --script "$tests/InputCheck.gd"
& $engine --path godot-line --headless --fixed-fps 60 --script "$tests/DropCheck.gd" -- --verify --mute --chapter=3
```

更多检查见[关卡手册](godot-line/%5BScenes%5D/Altale/README.md)。自动回放不能替代实机操作，改谱或改碰撞后还请手动试玩相应段落。

## 导出 Windows 版

安装与 Godot 版本一致的 Windows 导出模板。默认导出不包含仓库根目录的音源，程序会尝试读取与 EXE 同目录的 `Altale.mp3`。

如需本地制作内嵌音乐的单文件版，请在独立的工程副本中将音源放到 `godot-line/Altale.mp3`，再执行以下命令。内嵌音轨优先于外置文件。请勿提交音源，分发前请核对[素材与许可说明](CREDITS.md)并确认相关授权。

```powershell
New-Item -ItemType Directory -Force build | Out-Null
& $engine --headless --path godot-line --import
& $engine --headless --path godot-line --export-release "Windows Desktop" "$PWD/build/Altale.exe"
```

## 发起 Pull Request

- 一次聚焦一个问题，写清改动理由、影响的时间段、运行过的测试和结果。
- 改画面时附相同时间点的前后截图；改路线时注明是否改变转向数、判定或收集路径。
- 不提交本机存档、录制历史、导入缓存、导出程序或没有再分发授权的素材。引入外部资源请附来源与许可。
