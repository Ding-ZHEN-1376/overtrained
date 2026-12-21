# 参与《我好像练过头了！》开发

当前在 `v5/` 里协作。用 Godot 4.7 stable 打开 `v5/game/project.godot`。运行前等资源导入结束，修改游戏脚本时不需要打开 Blender。

## 一次改动的流程

先在 [Issues](https://github.com/Ding-ZHEN-1376/overtrained/issues) 或团队群里说一声准备改哪块，特别是多人都可能编辑的模型、主循环和地图。下面以调整配重反馈为例。

```shell
git switch main
git pull --ff-only
git switch -c feature/weight-feedback
```

改完先在游戏里复现一次，查看改动范围，选取要提交的文件。

```shell
git status --short
git diff --stat
git add v5/game/iron.gd
git diff --cached --stat
git commit -m "调整推胸机换重反馈"
git push -u origin feature/weight-feedback
```

在 GitHub 上向 `main` 发起 Pull Request，说明玩家会看到什么变化、怎么复现、在哪些视角或身高下验证过。涉及 UI、镜头和动作时，附一张截图或短视频最直观。保留已发布的版本标签。

## 模型和资产

- 同一个 `.blend`、`.glb` 或音频文件容易发生二进制冲突。可以先分配文件，一人改角色，另一人改器械。发生冲突时先保留双方副本，再在 Blender 中合并需要的对象。
- 一起提交实际修改的建模源、GLB，以及 Godot 新建的 `.uid` 和 `.import` 文件。移动已有资源时保留对应标识。新素材请在 [素材与参考](v5/素材与参考.md) 里记录来源和使用范围。
- 小镇脚本同时生成 `v5/game/town.glb` 与 `v5/game/district.json`。道路或交互点改动后，记得在 Tab 地图里核对位置。运行生成脚本会覆盖同名模型，手工改过的部分先保存到分支。
- 本地缓存、导出的程序和玩家存档由忽略规则排除。试玩构建放在 [Releases](https://github.com/Ding-ZHEN-1376/overtrained/releases)。已发布的截图选存于 `v5/validation/screens/`，日常测试生成的画面留在 `v5/shots/`。

用 Blender 5.2.1 检查模型时，在仓库根目录执行下面的命令。脚本会逐个打开 11 份建模源文件（含旧城存档），检查网格、外部贴图和总装集合，文件不会被保存。

```powershell
$blender = 'C:\Blender\blender.exe'  # 换成本机路径
& $blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P ./v5/checks/readback.py -- ./v5/art
```

## 在 Windows 上验证

用 PowerShell 7 在仓库根目录运行。把第一行换成本机 Godot 可执行文件路径。以下命令先导入资源，再运行一组带渲染的训练、订单与碰撞测试。测试使用单独的 `qa5_*` 存档。

```powershell
$godot = 'C:\Godot\Godot_v4.7-stable_win64_console.exe'
& $godot --headless --editor --import --single-threaded-scene --path ./v5/game
& ./v5/checks/verify.ps1 -Godot $godot -Cases 'circuit,orders,traffic' -Prefix local
```

| 改动 | 可优先运行的用例 |
| --- | --- |
| 器械、动作与体型 | `circuit,iron,views` |
| 地图、界面与行人 | `atlas,reach,traffic,district` |
| 配送、结算与存档 | `orders,dispatch_save,free` |
| 巨人、击倒高塔与登月 | `giant,skyline,grand` |

省略 `-Cases` 运行完整的 13 组检查。输出见 `v5/checks/` 和 `v5/shots/`。脚本能检查事件、状态与画面是否成功输出，手感还需要真人试玩。[查看第五版验证记录](v5/验证记录.md)

从仓库导出 Windows 版时，使用 Godot 4.7 stable 的官方导出模板。当前预设会读取仓库根目录的 `checks/windows_release_x86_64.exe`。可将模板中的同名文件复制到这里，目录不存在时先创建。模板留在本机。直接按 F5 运行项目不需要导出模板。

```powershell
& $godot --headless --path ./v5/game --export-release Windows
```

游戏存档位于 `%APPDATA%\OvertrainedBayV5\run.cfg`。改存档结构时，既要验证新档开局，也要用旧档副本检查正在进行的委托和已购买的强化。
