# Altale · 关卡与验收

运行根目录的 Altale.cmd，或打开 godot-line/project.godot 后按 F5。运行时依赖本目录的 turns.json、Altale.tres、Shaders 和 Godot Line 模板。Tests 中的脚本只用于验收。

## 全曲录点

主视图默认显示 8 秒，播放时保留约 58% 的宽度显示已过去的拍点。滚轮平移或拖动下方总览选框可独立回看，点击「回到播放头」恢复跟随。紫色对照轨显示录制前的点击，也可手动选择全曲历史或早期尾段录制。悬停在标记附近查看毫秒时间。

在仓库根目录双击 Coda.cmd，需要 Python、NumPy、FFmpeg 和现代浏览器。拖动波形或进度条选位置，按 R 开始预听，用空格或下方打点区录制，Enter 结束。录制中拖动后松手重新预听。首击至末击为替换区间，两端 60 毫秒内的旧点一并替换，淡黄色标出范围。没有点击则保留原版。暂停后右键点击黄色标记可单独删点，另存一遍，保留其他点的吸附结果。右上角可找回上一版。关闭页面后本地服务空闲五分钟退出。

在仓库根目录运行 `.\Coda.cmd --flash` 可单独对齐钟楼演出。白带是现有停钟区间（1:44.000–1:44.540），黑白波前在 1:44 扫过金线。按 R 从 1:41 重听，空格标记预期时刻，Enter 停止。暂停时可用 Shift + 左右方向键微调 10 毫秒，再按空格确认。粉线只保留最后一次标记，毫秒值写入 `chart/coda-takes/clock-flash.json`，不修改谱面、录音或游戏。

每遍保存在 chart/coda-takes/full/take-时间戳.json，页面可切换最近 20 遍。raw_ms 为手录时间，snapped_ms 为吸附候选。常规重录参考音频起音与节奏细分，默认范围 120 毫秒，仅重算录制区间。已校对版本锁定吸附范围。工作台不改游戏谱面。

当前关卡以「全曲校正 · 分句吸附」的 snapped_ms 为底稿，开场主路只保留两组三连在 14 和 15 秒的落拍，支路以前八秒的密点录音起步，第 9 秒跟重音转向，13 秒同向合流。原曲前段按约 333.33 ms 的脉冲细分，62–65 秒的三连等距（约 167 + 167 ms），101–104 秒先长后短（约 222 + 111 ms）。尾段从 124.010 秒起按约 361.27 ms 的脉冲细分。社区 MIDI 不决定转向时刻。

## 主页设置

右上角齿轮进入设置。点键名更换、点 + 添加、点 × 删除；默认空格、鼠标左键、回车（含小键盘），保留 1–5 个转向键。Esc 取消按键录入。点完成或按 Esc 保存返回。恢复默认会重置全部四项。

音乐延迟可在 ±500 ms 内调整。负值让音乐先响，正值让线先走。点 − 和 + 或按左右键每次微调 1 ms，按住 Shift 每次 10 ms。主页的方形箱庭由 MusicBox.gd 生成，进场时释放。主页循环 1:32–1:47 的音乐，提前 0.4 秒交叉淡化，进场淡出。启用 --mute 时不播放主页音乐。正曲沿用 44.1 kHz、320 kbps 立体声 MP3，播放时预留 3 dB 峰值余量。

纯色主页沿中轴排列曲名、宝石、箱庭、最高进度、皇冠和播放键。箱庭底座和镜头在待机时保持固定，列车绕湖行驶，鲲鹏游过日蚀，金线沿两艘纸船之间的琴键转弯。右上角 AutoPlay 走密集支流、钟盘指针和上层琴键，实际拾取全部 10 颗宝石和 3 顶皇冠，隐藏引导线，保留音乐延迟，不写入最佳成绩。演示中重试仍是演示，返回主页后点击播放恢复手动模式。

## 玩一遍

- 点主页播放按钮或按已绑定的键进场。镜头停稳后按转向键起跑，之后按下就地转向，不吸附到拐点。常规路面宽 3，基础线速从 LevelData 读取。湖上看岛岸间的空隙，码头看货堆和临水边缘。
- 林地、湖面和湖底允许走出中心线。林地花草集中在有碰撞的岩石上，叶尖不单独判定。高架和木桥主要靠掉落判定。76.3 秒后留出一段直路，金光回到线头后留意前方的弯道。主路全曲 291 次转向，满收集演示为 301 次转向，124 秒起使用尾段单独拟合的脉冲，最后一转为 141.351 秒。149.1 秒开始淡入结算，152.19 秒锁定成绩。镜头缓停，方块沿桥再前进 3.2 秒，穿过日蚀。
- R 重试，P 或 Esc 暂停和继续，M 切换静音。暂停后选择继续，屏幕中央倒数三秒，期间音乐、位置和关卡时间保持暂停。再按 P 或 Esc 可取消倒计时。初次起跑和皇冠复活不倒数，等底部手势亮起后点击。首次启动沿用模板音量和延迟，之后读取 user://altale-settings.cfg。
- 主页右上角的「引导线」默认关闭，选择随设置保存。开启后，细线和四角方框标出主路和转向点，不改变转向、碰撞、收集或分支路线。
- 20%、40%、60%、80% 分别在码头旁的水面、珊瑚间、星桥外侧和右侧黑琴键上显现，100% 显示在日蚀中央。10 颗宝石需要实际触碰。经过 38.18、74.24、108.12 秒时，路上的立体皇冠自动收取，飞向岸石或桥侧，印记在半秒内从银色过渡到金色。失败后点继续或按 C，在最近点亮的皇冠对应的主路位置待机，再点击起跑。每次复活都从零计数，起点皇冠保留金色印记但不重复计分。暂停继续不清零。
- 主页保留手动游玩的最佳单次收集，先比皇冠数，再比宝石数，不跨局合并。3 冠 10 宝需通关才写入。沿用 user://altale-collection.cfg 中已有的记录，自动验证不写入。
- 最远进度单独保存在同一文件的 percent 字段。只有通关才记 100%。旧存档没有进度字段，满收集按通关处理，其余用已收集物所在的最远时间估算。

ConcertPlayer 只替换本关的起播逻辑，起跑和复活均预补偿混音等待与音频输出延迟。Altale.setPace 仅在按下转弯后、方向和位置与附近谱点相符时，根据新方向上的剩余距离做短时变速。转弯当下的位置、转后的横向偏差和实际碰撞都保留。135 毫秒是选择参考谱点的上限，并非存活判定窗。连点、绕行和极大偏差不保证下一拍消除误差。

## 系统边界

依赖社区 Godot Line 的 Player.tscn、Player.Turn()、玩家移动、转向事件、落地检测、物理拖尾、死亡与音频。场景调度器接管玩家的每帧调用和输入分发，以便过场屏蔽转向、自动回放在帧内按时间拆步。玩家的物理更新由模板保留。摄像机、进场、场景搭建、结算和美术独立实现。模板 Player.gd 保持独立。

撞击与支撑分开。仅在 Altale 实例中，线头 Area3D 依据可见方块的包围盒检测第 4 层障碍，不检测拖尾。脚下保留模板宽 0.3 的刚体和四角探针，避免放宽临边支撑。暂停恢复时补查重叠。

Scenery.deck 按同一位置、朝向和尺寸生成主平台模型与实体。Basin.surfaces 用整片地表替代林地、湖面和礁区原先逐弯铺设的窄支撑。通道由岸线、礁石和码头实体围出。港内深水没有支撑，踩出木桥仍会落下。板纹、金边为装饰。Scenery.solid 和启用 solidProps 的实体共用模型参数，柱体与岩石取实际网格顶点构造凸包，岸线由 Habitat 的轮廓生成，门板触发区随门移动。草叶、鱼群、远景建筑、光点、钟盘底座和背景列车为演出道具。两根钟针、外圈的青色桥面、星盘和荷叶各有独立支撑。

## 湖村码头（21.667–32.000 秒）

21.667 秒转上暖色木板，22.000 秒沿着鱼盘边缘转入收鱼埠。21.667 秒、32.000 秒和 40.000 秒三处水陆交接用湿木踏板、弧形岸石和系船柱收口。靠岸时看石岸开口和板纹，偏离时可能先撞到岸石。鱼盘、挂网、修帆棚、绞盘和吊钟按作业地点布置，半沉的钟盘预告水下机械层。Habitat.wharf 的障碍按实体触发撞击；28.000 秒转入窄浮桥。

Scenery.planks 使用包括两端外伸部分在内的整块尺寸。钟盘、升降台、星轨和木桥的边条通过相邻路段偏移线的交点连接，落差处在上下层分开收口。车顶不用黄边，只在弯外的直段排横缝和铆钉。

在根目录运行 `& $engine --headless --path godot-line --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/DockCheck.gd' -- --chapter=2 --mute`。八个弯（含上下桥）分别测试提前和延后 50、140 毫秒，以及停止转向。观察到目标拍后 1.25 秒。测试改变单次自动操作时间，不调整已生成的地形。采样结果不代表全曲固定判定窗。

用同样的参数把 DockCheck.gd 换为 ChannelCheck.gd，可以检查水域和林地。脚本每秒取 60 个断面，分别向两侧每隔 0.125 检查一次可达区域，直到碰上实体或离中心 6 个单位。再从每个弯沿原方向直行，检查 6.2 个单位以内是否有实体拦截。最后在 17.667 秒的转向提前 140 毫秒，检查 17.75 秒仍有支撑，继续偏航时在下一拍前撞岸。

## 星月钥匙与湖面

Angler.gd 控制试探、收竿回弹、观察钥匙时的偏头和面罩波形，Sign.gdshader 绘制星月钥匙。尾声再经过小屋时，钓竿和钥匙不再出现，机器人熄屏低头，双手捧星。前奏的卷盘用金线连接星锁，落地经过感应区后，门闩先亮、两扇门再缩进侧匣。第二皇冠复活时门已打开。82.42 秒开始跟随金光，84.54 秒聚到实际线头，85.18 秒完全回到独立镜头。

Dreams.gd 的 inlets 每行指定一组鱼出水和落水的坐标（相机轨道时间、横向偏移）。Lake.gdshader 只响应舞线在湖面的实际转向，显示一道主波和淡出的上一拍；鱼起落只溅水花。更改岸线后运行 LakeSurvey.gd，检查鱼头、躯干和尾部与线头、地面或障碍物的间距，以及三艘帆船在泊位摇摆时的船体包围盒。允许鱼和船接触湖面。Shoal.gdshader 在礁区叠加不规则的水下光斑。

## Aurora 版分镜

### 落差与输入

Relief.gd 按谱面划分水平层。Scenery.gd 分别生成上层起跳边、缺口、下层落点和独立碰撞体。线头沿当前方向保持原速度，Y 轴由 Godot 刚体和 26 单位每平方秒的向下加速度控制。空中不允许转向，原谱面在每次着陆后留出下一次操作的时间。相机单独插值，镜头升降不影响落点。线尾在离开边缘时断开，落地后续上。

| 起跳前最后一转 | 高度变化 | 下层物件 |
|---|---|---|
| 41.000 秒 | 0 → −4 | 湖底的机械层 |
| 67.000 秒 | −4 → −7 | 井底升降台 |
| 97.000 秒 | −7 → −8.2 | 青色车顶换到朱红车顶 |
| 100.000 秒 | −8.2 → −9.5 | 朱红车顶换到青绿车顶 |
| 114.000 秒 | −9.5 → −12 | 钟琴的下层琴键 |

转弯后还要滑过一小段水平边沿才会腾空。自动验收用模板的地面探针记录每次离地和着陆，日志 LAND 输出滞空时间、前移距离和实际高度变化。漏掉计划中的任何一次着陆都会导致整曲验证失败。

93.24 秒冷白光从右上方进入，94.63 秒换成杏色天空和暖阳。104 秒第一记重拍时钟针重合，从钟面扩散的黑白波扫过金线；105 秒第二记重拍时画面已恢复暖色。Express.gd 的列车和蒸汽、Arcades.gd 的街区一起停留 0.54 秒，到 108.6 秒平滑追上音乐。金线、镜头、输入和碰撞继续按原时间运行。115 秒开始退回暮蓝。

CameraRail.gd 按歌曲时间插值，镜头横移由单独编写的关键帧和切线控制。Choreography.gd 调整高度、朝向和倾角。常规眼高 21.4 个场景单位，16–22 秒横向轨道固定在 −18.7。画面滚转和升降按乐句安排，点击转向不会改变相机轨迹。窄窗口扩大竖直视场角。Districts.gd 负责固定景物，Dreams.gd 负责大型运动场景。

| 歌曲秒数 | 空间与动作 | 路线提示 |
|---|---|---|
| 0–16 | 镜头升高，枫树岛和芦苇浅滩分开两股溪水，落叶随弯流入湖 | 疏点走主流，密点绕岛取宝石；AutoPlay 于 10 秒合流 |
| 13–24 | 三对小锦鲤接力跃出湖面，港内帆船随水轻摇 | 水面转向激起涟漪，看准船上的空隙登岸 |
| 24–42 | 浮桥抬起，岸边水车持续转动，前方双闸轮随木门开启 | 甲板上的鱼筐和货箱会挡路。过闸后向下落上链桥 |
| 42–54 | 镜头抬到钟盘上方。两路汇合后踏上音乐盒铜带 | 内圈走指针，外圈走青桥。铜带两侧的凸齿可撞击 |
| 54–70 | 鲲鹏双翼泛起光纹，水母分层上浮，银鱼群从镜头前游过。鲲鹏离场后，两只卷盘接力收线 | 59.667、60.000 秒听拍转向，再穿过肋骨形门廊，落到两段卷线架之间 |
| 70–86 | 平台从两侧旋入，金线点亮星锁，穿门后机器人钓起钥匙 | 避开配重。76.3 秒起免操作，85.6 秒开放输入，86.000 秒第一转 |
| 86–109 | 星图逐片翻起。蒸汽列车沿弯轨从左侧靠近，穿过下层再绕到钟楼外侧 | 97 秒和 100 秒转向后自然下落，按原拍点继续转向 |
| 109–122 | 每次实际转向点亮琴片，带动上方吊钟 | 穿过凸键之间的缺口，114 秒选择上层或下层 |
| 122–141 | 第一颗流星先映在湖上。五处落水波纹与纸船展开相遇，白鹭掠过湖心屋 | 在铺平的信封和木栈桥上落脚 |
| 141–152 | 星雨下落，本局拾取的宝石各点亮一盏升空的灯。日蚀与倒影合成圆，随后升出水面 | 141.351 秒最后一转，桥板逐节展开，之后无需再按键 |

开场不用选模式。引导线按 turns.json 的 23 次转向走主路（第 2 秒首转），4–8 秒也可每秒只转一次走外湾。密集支路前三下为 1.667、1.889、2.000 秒。第一颗宝石在支流 6.32 秒处，需实际碰到。

密集支路第 9 秒转向，接 9.667、9.889、10.000 秒三连。随后两对为 10.667、11.000 和 11.667、12.000 秒；再按 12.333、12.667、12.889、13.000 秒，回到与主路相同的位置和朝向。之后跟主路按 13.333、14.000、15.000 秒即可。旧走法（8 秒直行至 9.667 秒、15 秒合流）仍能通过，两种走法都不会替玩家转向。AutoPlay 只走旧支路的前半段，完成 9.667、9.889、10.000 秒三连后，位置和朝向已与主路一致，下一次在 11 秒转向。

钟盘允许两种节奏。主路在第 46、47、48 秒各转一次，第三颗宝石位于 46.46 秒的指针上。外圈在第 46 秒沿原方向直行，第 47 秒转向，第 48 秒直行汇入主路，少拿一颗宝石。

钟琴下层沿用 114、115、116 秒三次转向。想走上层，在 114 秒继续直行，改在 114.667、115、115.333 秒转向，在 114.84 秒经过随第二片高音键升起的第八颗宝石。沿最后一片高音键落回主路，116 秒直行。

## 复测

从仓库根目录执行，按本机安装路径调整引擎位置。确认退出码和 ALTALE 终点日志，不能把跑满帧上限视为通过。

```powershell
New-Item -ItemType Directory -Force altale-review | Out-Null
$engine = 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
$scene = 'res://[Scenes]/Altale/Altale.tscn'
& $engine --path godot-line --headless --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/LakeSurvey.gd' -- --mute --verify
& $engine --path godot-line --headless --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/BrookCheck.gd' -- --mute --test
& $engine --path godot-line --headless --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/TreasureCheck.gd' -- --mute --test
& $engine --path godot-line --headless --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/TimingCheck.gd' -- --mute --test
& $engine --path godot-line --audio-driver Dummy --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/GeometryCheck.gd' -- --mute
& $engine --path godot-line --headless --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/ForkCheck.gd' -- --mute --test --chapter=3
& $engine --path godot-line --headless --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/ManualCheck.gd' -- --mute --test --chapter=7
& $engine --path godot-line --headless --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/EpilogueCheck.gd' -- --mute --test
& $engine --path godot-line --audio-driver Dummy --resolution 640x360 --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/ExitCheck.gd' -- --mute --test
& $engine --path godot-line --audio-driver Dummy --resolution 640x360 --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/SightCheck.gd' -- --mute --test --upper --begin=111 --until=119
& $engine --path godot-line --audio-driver Dummy --resolution 640x360 --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/SightCheck.gd' -- --mute --test
& $engine --path godot-line --audio-driver Dummy --resolution 640x360 --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/SightCheck.gd' -- --mute --test --alternate --begin=44 --until=50
& $engine --path godot-line --audio-driver Dummy --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/SettingsCheck.gd' -- --mute
& $engine --path godot-line --audio-driver Dummy --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/SettingsCheck.gd' -- --mute --negative
& $engine --path godot-line --disable-vsync --fixed-fps 30 --quit-after 4620 $scene -- --mute --verify --shots
& $engine --path godot-line --headless --fixed-fps 60 --quit-after 9300 $scene -- --mute --verify --dense
& $engine --path godot-line --headless --fixed-fps 60 --quit-after 9300 $scene -- --mute --verify --chapter=8
& $engine --path godot-line --disable-vsync --fixed-fps 60 --quit-after 300 $scene -- --mute --miss
& $engine --path godot-line --disable-vsync --fixed-fps 60 --quit-after 300 $scene -- --mute --early
& $engine --path godot-line --disable-vsync --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/InputCheck.gd'
& $engine --path godot-line --audio-driver Dummy --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/MenuShot.gd' -- --mute --shots
& $engine --path godot-line --headless --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/TransferCheck.gd' -- --mute --test --chapter=7
& $engine --path godot-line --headless --fixed-fps 60 --script 'res://[Scenes]/Altale/Tests/DropCheck.gd' -- --mute --verify --chapter=3
```

TimingCheck 不改谱面，按固定帧率取最接近目标时间的帧触发转向。全曲分别测试固定早、晚 40 毫秒以及两种顺序交替偏差 30 毫秒。另在 22 秒和 51 秒分别提前或延后 140 毫秒，要求在当弯撞击。

BrookCheck 测主路、外湾、新旧密集支路的准点、固定早晚 50 毫秒、两种顺序交替早晚 33 毫秒，开头两组三连固定晚 67、83 毫秒，以及三种漏转撞岸。按实际方向、位置和时刻匹配附近的弯，校正步速，不改变碰撞体或宝石拾取半径。--verify 默认走主路（291 次、3 冠 8 宝）；加 --dense 走满收集路线（301 次、3 冠 10 宝）。TreasureCheck 从主页触发 AutoPlay，验证 13 次拾取、存档隔离和拾取边界。

GeometryCheck 需要渲染器读取 MultiMesh，不能加 --headless。逐弯九点检查物理支撑，木板段另核对面板是否铺满转角。核对可见主平台和分组静态障碍的模型（不含 NaturalGround），再沿全曲中心路线及两侧各偏移一次 50ms 转向对应的距离，检查线头与静态障碍是否相交。跳过落差腾空段及活动门；这是几何净空检查，不代替真实输入和掉落测试。

ForkCheck 验证外圈准点和早晚 50 毫秒可以汇合，早晚 190 毫秒会掉落，且不会误拿指针上的宝石。SightCheck 每 50 毫秒检查一次线头中心的 5×5 像素，跳过机器人过场，包含钟楼变色。覆盖 59.42–60.24 秒时，要求鱼群在两个目标拍附近都遮住线头，连续最多 8 个采样、累计最多 15 个。加 --without-school 关闭近景鱼群作对照。它只检测中心金色是否可见，仍需从录像检查前方道路、落点和转角。

TransferCheck 在第 7 章用准点、早 50 毫秒和晚 50 毫秒三组输入验证两次换车、着陆高度和 104 秒处的列车停顿、钟针重合和黑白闪时间。EpilogueCheck 同时核对五处波纹与纸船相遇的位置，以及九组收集状态下十盏灯的表现。

ManualCheck 检查钟琴上层的三次转向、偏差和落地，EpilogueCheck 检查九种收集组合及街区运动。ExitCheck 在物件显示区间的边缘定格，将物件移出视野再复位，比对稳定像素。每个边缘最多允许 3 个差异像素，另有鲲鹏在画面中的阳性对照。改动显隐时间时一并更新采样点，建议复测 960×400 和 500×600。

完整回放应显示 won=true、time=152.19275、turns=291（满收集演示为 301）。自动测试在可操作区间检查线头与未来一秒内下一个转角的屏幕位置，两个异常计数均应为 0。投影检查无法排除物体遮挡，需配合录像检查。分章测试核对余下转向数。无头验证跳过音轨。逐章负测使用 --verify --miss --chapter=N，固定 60 fps 至少留出 1500 帧。每次漏掉入口后的第一个转向，第 1–5 章和第 8 章应显示 HIT，第 6、7、9 章应显示 FALL。InputCheck 用引擎输入事件从待机启动，暂停后再继续，手动转一弯、漏下一弯并重开。自动回放只验证中心线可通行。真实设备输入延迟和音乐手感需另测。
