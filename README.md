# 墨井三层　INKWELL

一盏纸灯，四滴油。每走两步，墨影就追近一次。先找到朱印，再走到井门。打通第三层，把灯带回地面。

|使用者|入口|
|---|---|
|答题者|先看 [独立题面](BRIEF.md) 与 [起始工程提示](starter/START.md)，只取 starter 工程|
|试玩者|阅读 [试玩表](AGENT.md)，直接运行待测的 project.godot，盲测前隐藏下文|
|核验者|运行 reference，查看 [开发记录](DEVELOPMENT.md)、[按键与断言数据](reference/tests/routes.json) 和 [来源说明](RIGHTS.md)|

## 运行

在 Windows 64 位、具备可用中文系统字体的环境准备 [Godot 4.5.1 Standard](https://godotengine.org/download/archive/4.5.1-stable/)。解包到新的可写目录，保留两个工程各自的文件结构。默认使用 GL Compatibility，画布为 1280 × 800。游戏不读写存档，引擎用户数据、日志和临时目录仍需可写。

用项目管理器导入 reference/project.godot 后按 F5。启动 starter/project.godot 可检视固定样例和动作接口。已将引擎可执行文件设为 godot 命令时，从本页所在目录也能直接运行以下任一工程。

```sh
godot --path reference
godot --path starter
```

输入种子后按回车，留空用 317。方向键走路或攻击，空格等待，F 提灯，P 闪光，H 查看规则。游戏中 R 重新开始，N 换种子。每次按键后松开。

## 核验参考实现

```sh
godot --headless --path reference --script tests/verify.gd
godot --headless --path reference --script tests/ui.gd
```

首条检查生成、回合、门禁和终局。第二条从视口接收成对的按下与松开事件，检查玩法页、地图、反馈、结算、重启及改种。两者应各输出 PASS 且以 0 退出。脚本报错、FAIL 或缺少成功行都需排查。导出图像时在第二条命令末尾加 `-- --capture "新的绝对目录"`，传入实际路径，末级文件夹应尚不存在。共 8 张 PNG，源自游戏绘制到窗口纹理的同一块图像缓冲，未抓取操作系统桌面。命令行参数见 [引擎手册](https://docs.godotengine.org/en/4.5/tutorials/editor/command_line_tutorial.html)。

|题面|程序入口|预期|
|---|---|---|
|R1|verify.gd 的 maps|96 组种子各三层，两次生成相同，关门和开门连通，锚点互异|
|R2|rules、replay|拒绝不耗步，攻击留格，墨影追击无重合，闪光只扣 1 油|
|R3|rules|视野半径 3 至 6，补给不溢出，通过封门须有印，换层保留生命和油|
|R4|replay|对照下表逐条回放，结算冻结，重启恢复快照|
|R5|ui.gd 的 play|01 标题、02 暗区、03 碰壁、04 盖印、05 通关、06 失败、07 照明、08 击退|

### 运行证据

[四次启动的命令、引擎版本和日志](RUN.md) 可与本机结果对照。以下画面均由视口按键测试生成，点击可看原图。

|开局|探索|
|---|---|
|[![输入种子](screens/01-title.png)](screens/01-title.png)|[![进入暗井](screens/02-dark.png)](screens/02-dark.png)|
|[碰壁提示](screens/03-blocked.png) · [拾取朱印](screens/04-stamp.png)|[提灯](screens/07-flare.png) · [击退](screens/08-burst.png)|
|[通关结算](screens/05-escaped.png)|[失败结算](screens/06-lost.png)|

## 固定路线与预期状态

下表仅用于本参考实现。其它按题意生成的地图请用各自的路线评分。每次从标题输入对应种子后回车，或在同种子下按 R 重启。L U R D 分别代表方向键左、上、右、下，W 是空格。F、P 对应字母键。分组空格仅方便计数。

**317 · 三层通关**　总步 89，第 3 层，生命 7，油 4，胜利。

```text
DDRRRURRRD DDDDUURRRU UUURRRUUUR RRURRRRRRR UUDRRRDDDR DRRDDDUUUR RRRRRDDRRU UURDDDDRRD DDDDDRRRD
```

**317 · 等待至失败**　总步 24，第 1 层，生命 0，油 4，失败。

```text
WWWWWWWWWW WWWWWWWWWW WWWW
```

**909 · 先照明再击退**　总步 88，第 3 层，生命 6，油 2，胜利。

```text
FUURPRRRRR RRRRUURDRR DDDDRRRDDD URRRRRRRRU UUDRDRRDDD DRDRRDRDDR RURRRRRDDD UUUUUUURRR UUURRRUU
```

**183 · 另一条路线**　总步 87，第 3 层，生命 7，油 4，胜利。

```text
URRRUUURRR RRUURDRRDD DDDRDRRDUU URRRDRDDDR RUUUDRRRDD DDDRRRDDDD RDRRRRRRRD URRRRRRUUU UURRRUU
```

317 的第一条路线应在第 14、42、72 步取得各层朱印，在第 28、56 步换层。routes.json 中 marks 以总步数字符串为键，数组依次为总步、层号、层内步数、格号、生命、油、持印位、局面和照明余步。end 省略最后一项。格号从 0 开始，等于 y × 15 + x。
