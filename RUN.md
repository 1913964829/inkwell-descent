# Windows 实测记录

使用 Windows x64、Godot 4.5.1 Standard 官方构建和本机中文字体。在空目录中分别启动两个主场景，各运行 8 帧后退出，再运行规则和键盘测试。使用独立可写的用户和临时目录，四个进程退出码均为 0。

下方记录四条命令与对应的引擎日志原文。命令中的 $Log 表示事先建好的可写日志目录，$Shots 表示还不存在的图像输出目录，两者均用绝对路径。引擎可执行文件按文件名列出，本机目录不写入交付物。

使用无窗口模式。键盘测试向根视口发送 142 组常规按键，校验游戏和界面状态。另送入自动重复及带 Ctrl、Alt、Meta 的四组输入，检查这些事件不会消耗回合。8 张 PNG 来自游戏的绘图缓冲，和有窗口模式上传到纹理的图像共用同一份数据。未测试显卡驱动、物理键盘或操作系统窗口合成。

~~~text
Godot_v4.5.1-stable_win64.exe --headless --path starter --log-file "$Log/starter.log" --quit-after 8
Godot Engine v4.5.1.stable.official.f62fdbde1 - https://godotengine.org

Godot_v4.5.1-stable_win64.exe --headless --path reference --log-file "$Log/launch.log" --quit-after 8
Godot Engine v4.5.1.stable.official.f62fdbde1 - https://godotengine.org

Godot_v4.5.1-stable_win64.exe --headless --path reference --log-file "$Log/verify.log" --script tests/verify.gd
Godot Engine v4.5.1.stable.official.f62fdbde1 - https://godotengine.org

TRACE 317.0 simple [89, 3, 33, 148, 7, 4, 1, "won"]
TRACE 317.0 loss [24, 1, 24, 76, 0, 4, 0, "lost"]
TRACE 909.0 light [88, 3, 32, 28, 6, 2, 1, "won"]
TRACE 183.0 simple [87, 3, 29, 28, 7, 4, 1, "won"]
PASS R1-R4 7394 assertions, 288 map pairs, 4 input traces

Godot_v4.5.1-stable_win64.exe --headless --path reference --log-file "$Log/ui.log" --script tests/ui.gd -- --capture "$Shots"
Godot Engine v4.5.1.stable.official.f62fdbde1 - https://godotengine.org

PASS R5 142 viewport key pairs, both outcomes, restart, seed input, help and 8 captures
~~~
