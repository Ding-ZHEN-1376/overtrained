# 我好像练过头了！

**望江镇 · 第五版**　[下载 Windows 试玩包](https://github.com/Ding-ZHEN-1376/overtrained/releases/download/v5.0.0/Overtrained-5.0-Windows-x64.zip)　·　[操作说明](v5/开始游戏.txt)　·　[参与开发](CONTRIBUTING.md)　·　[实机验证](v5/验证记录.md)

今天只练二头。明天去送披萨。后天把救援车扛回去。

从 138 公斤的健身新手开始，自己挑动作练出 20 组肌肉。出门可以接单赚钱，也可以试试举树、举楼，最后把自己举上月球。

| 新手过马路 | 练完再过一次 |
| :---: | :---: |
| ![新手被汽车弹开](v5/validation/screens/free/rookie.png) | ![同一条路上，汽车被练强的角色顶飞](v5/validation/screens/free/reversal.png) |

## 第一次打开

**试玩**　解压 Windows x64 试玩包，双击 `我好像练过头了.exe`。走到哑铃架前，滚轮选 5 kg，左键拿起，再点一次开始练。按下中键看看自己，带着哑铃去训练椅旁还能换动作。按 Tab 打开地图，按 G 找主线目标。

**开发**　用 Godot **4.7 stable** 导入 [v5/game/project.godot](v5/game/project.godot)，首次导入完成后按 F5。仓库根目录的 `game/` 保留的是初版。第五版已包含游戏使用的 GLB 和音频，运行前无需重建模型。

```shell
git clone https://github.com/Ding-ZHEN-1376/overtrained.git
cd overtrained
```

**美术**　用 Blender **5.2.1** 打开 [WangjiangFull.blend](v5/art/WangjiangFull.blend)，隐藏第 08 组查看馆内器械。修改独立资产时，请先看[建模和导出说明](v5/工程说明.md)。

## 从哪里下手

| 想改什么 | 入口 |
| --- | --- |
| 肌群、训练难度、补给 | [plan.gd](v5/game/plan.gd) |
| 人物动作、手持物、镜头 | [athlete.gd](v5/game/athlete.gd) |
| 健身房与配重 | [club.gd](v5/game/club.gd) · [iron.gd](v5/game/iron.gd) |
| 送货、开车、碰撞 | [dispatch.gd](v5/game/dispatch.gd) · [courier_drive.gd](v5/game/courier_drive.gd) · [traffic.gd](v5/game/traffic.gd) |
| 小镇建模与地图 | [wangjiang.py](v5/art/wangjiang.py) · [district.json](v5/game/district.json) · [atlas.gd](v5/game/atlas.gd) |
| 界面和图标 | [hud.gd](v5/game/hud.gd) · [icons.gd](v5/game/icons.gd) |
| 主线、存档、引路与登月 | [main.gd](v5/game/main.gd) · [world.gd](v5/game/world.gd) |

![望江镇鸟瞰](v5/validation/screens/district/district.png)

开发从 `main` 开分支。第五版原始发布点是 [v5.0.0](https://github.com/Ding-ZHEN-1376/overtrained/releases/tag/v5.0.0)，早期版本可从 [Tags](https://github.com/Ding-ZHEN-1376/overtrained/tags) 查阅。

[协作和测试指南](CONTRIBUTING.md) · [器械、小镇与第三方素材来源](v5/素材与参考.md) · [Godot 声明](v5/Godot-LICENSE.txt) · [KayKit 许可](v5/KayKit-LICENSE.txt)
