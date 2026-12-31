# 启动样例

用 Godot 4.5.1 Standard 导入本目录 project.godot，按 F5，回车进入样例地图。方向键会在底部回显动作代号。H 可切换帮助。

## 从哪里改起

1. 保留独立工程结构。main.gd 处理输入和模式，board.gd 绘制界面，paper.gd 绘图与排字。先读包根目录的 BRIEF.md。
2. rules.gd 中 start(number) 当前摆放固定的示意布局。替换为按种子建图，并把初始化与换层分开。地板和记忆使用以格号为键的字典，格号是 y × 15 + x。墨影列表每项为格号、剩余生命和跳过追击标记。
3. 补全 act(key)，更新状态并以布尔值表示是否接受动作。L、U、R、D 分别为左上右下，W 是等待，F 是照明，P 是闪光。供界面使用的 visible 与 foe_index 接口保留。stage 使用 active、won、lost。
4. 最后把 main.gd 里的 STARTER 改成 false，检查标题、地图、帮助、两种结算和重开。提交工程、复现说明与两条完整操作记录。

所有图标都通过脚本绘制。无需加载图片文件。
