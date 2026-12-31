extends "res://paper.gd"
# The board paints into an Image. Captures and the actual window use this same buffer.
const DEEP = "091F25"
const NIGHT = "102B33"
const SLATE = "21434A"
const JADE = "539E90"
const LIGHT = "E3F1D9"
const MUTE = "93B4AD"
const HONEY = "F4BE65"
const CREAM = "FFF0CE"
const SAND = "D99049"
const FLAME = "EA654C"
const TINT = "A1E4C3"

func lantern(x,y,r):
    box(x-r*.63,y-r-3,r*1.26,r*.31,DEEP,3)
    line(x,y-r-8,x,y-r+1,2,HONEY)
    oval(x,y,r*1.72,r*1.86,FLAME)
    oval(x,y,r*1.28,r*1.85,HONEY)
    oval(x,y,r*.52,r*1.82,CREAM)
    for offset in [-.55,.55]:
        strip(x-r*.69,y+r*offset,r*1.38,maxi(1,roundi(r*.09)),SAND)
    box(x-r*.56,y+r*.8,r*1.12,r*.25,DEEP,3)
    strip(x-1,y+r,2,r*.41,HONEY)
    dot(x,y+r*1.47,maxf(1.,r*.13),FLAME)

func print_seal(x,y,s):
    box(x-s,y-s,2*s,2*s,FLAME,4)
    box(x-s+3,y-s+3,2*s-6,2*s-6,CREAM,2)
    box(x-s+5,y-s+5,2*s-10,2*s-10,FLAME,2)
    for i in [-1,1]:
        strip(x-1+i*.36*s,y-s*.54,2,1.06*s,CREAM)
        strip(x-.43*s,y-1+i*.36*s,.86*s,2,CREAM)
    dot(x,y,2,CREAM)

func bridge(x,y,open_gate):
    var trim = TINT if open_gate else HONEY
    box(x-17,y-13,34,31,DEEP,3)
    for i in [-1,1]:
        strip(x+i*13-2,y-11,4,27,trim)
        strip(x+i*13-3,y+12,6,4,SAND)
    for k in 3:
        strip(x-10-k*2,y+9+k*4,20+k*4,2,trim)
    poly([[x-24,y-10],[x-11,y-16],[x,y-22],[x+11,y-16],[x+24,y-10]],trim)
    strip(x-20,y-10,40,3,SAND)
    if open_gate:
        poly([[x,y-6],[x+7,y-1],[x,y+6],[x-7,y-1]],TINT)
    else:
        box(x-6,y-5,12,11,FLAME,2)
        strip(x-1,y-3,2,5,CREAM)

func shadow(x,y,foe):
    var body = "654462" if foe[1] == 3 else "372E4E"
    oval(x,y+14,37,9,DEEP)
    poly([[x-21,y+10],[x-14,y-6],[x-14,y-18],[x-6,y-12],[x+7,y-12],[x+15,y-19],[x+14,y-4],[x+21,y+11],[x+8,y+8],[x+2,y+15],[x-6,y+9],[x-10,y+14]],body)
    for i in [-1,1]:
        line(x+i*4,y-2,x+i*9,y-5,3,TINT if foe[2] else FLAME)
    if foe[2]:
        line(x-5,y-19,x+5,y-19,3,TINT)
    for j in foe[1]:
        strip(x-foe[1]*4+8*j+1,y+18,6,3,FLAME)

func keeper(x,y):
    oval(x,y+17,38,9,DEEP)
    poly([[x-8,y-8],[x+6,y-7],[x+11,y+14],[x+2,y+20],[x-15,y+15]],"1A625E")
    poly([[x-13,y+15],[x-8,y-5],[x-1,y],[x-4,y+16]],TINT)
    oval(x-1,y-5,21,25,DEEP)
    for i in [-1,1]:
        dot(x-1+4*i,y-3,1.65,CREAM)
    line(x-16,y-8,x+15,y-8,3,SAND)
    poly([[x-20,y-9],[x-2,y-22],[x+18,y-9]],HONEY)
    line(x-2,y-21,x+4,y-10,2,SAND)
    line(x+5,y+6,x+17,y-7,2,CREAM)
    lantern(x+16,y+4,7)

func pickup(x,y,kind):
    if kind == "oil":
        box(x-5,y-15,10,10,"BD6B36",2)
        oval(x,y+3,21,24,HONEY)
        poly([[x,y-3],[x+5,y+4],[x,y+10],[x-5,y+4]],FLAME)
        strip(x-6,y-12,12,2,CREAM)
    else:
        line(x-8,y+12,x+9,y-12,3,TINT)
        oval(x-5,y-5,12,20,JADE)
        oval(x+9,y-7,11,18,TINT)
        line(x+1,y+1,x+10,y-8,2,JADE)
        box(x-3,y+4,16,4,CREAM,1)
        box(x+3,y-2,4,16,CREAM,1)


func tile(g,p,x,y):
    var close = g.visible(p)
    var remembered = g.seen.has(p)
    var item = g.items.get(p,"")
    var enemy = g.foe_index(p)
    var delta = (p*37+g.world_seed)%7
    if not remembered:
        strip(x+1,y+1,52,52,"112F36" if delta<4 else "102C33")
        if delta==1:
            dot(x+26,y+26,2,SLATE)
        if p == g.gate:
            bridge(x+27,y+27,g.seal)
        elif p == g.stamp and not g.seal:
            print_seal(x+27,y+26,13)
        return
    if not g.ground.has(p):
        box(x+1,y+3,52,50,"0E222C",4)
        box(x+1,y+1,52,40,"4B6970" if close else "294049",4)
        strip(x+5,y+1,45,3,"81A39D" if close else "344F58")
        strip(x+3,y+41,48,4,"253B47" if close else "19343F")
        if delta<4:
            line(x+17,y+3,x+22,y+13,2,"223F49")
            line(x+22,y+13,x+16,y+16,2,"223F49")
        return
    var floor_tone = "284B50"
    if close:
        floor_tone = ["B39B64","9F925F","8A865F","65785F","517260","406553","37584F"][mini(6,g.distance(g.at,p))]
    box(x+1,y+1,52,52,floor_tone,4)
    strip(x+4,y+2,46,1,"9F9E71" if close else "355558")
    for i in 2:
        var dx=(delta*11+i*23)%40
        strip(x+5+dx,y+5+(dx*3)%39,5,2,"526956" if close else SLATE)
    if p == g.gate:
        bridge(x+27,y+27,g.seal)
    elif p == g.stamp and not g.seal:
        print_seal(x+27,y+27,17)
    elif item!="":
        pickup(x+27,y+27,item)
    if enemy>=0 and close:
        shadow(x+27,y+27,g.foes[enemy])
    if p==g.at:
        keeper(x+27,y+27)

func meter(g):
    box(884,115,354,598,NIGHT,20)
    text(912,142,"旅人手记",24,CREAM,true)
    text(1212,146,"%03d 步" % g.turn,17,MUTE,false,2)
    strip(911,187,299,1,SLATE)
    text(912,204,"生命",17,LIGHT,true)
    text(1210,204,"%d / 7" % g.hp,16,CREAM,true,2)
    for j in 7:
        box(912+43*j,235,36,13,FLAME if j<g.hp else SLATE,5)
    text(912,267,"灯油",17,LIGHT,true)
    text(1210,267,"%d / 6" % g.oil,16,CREAM,true,2)
    for j in 6:
        box(912+50*j,298,43,13,HONEY if j<g.oil else SLATE,5)
    box(911,340,299,71,"183A3F",11)
    if g.seal:
        bridge(942,376,true)
    else:
        print_seal(942,375,16)
    text(978,352,"井门已开" if g.seal else "寻找朱印",18,TINT if g.seal else HONEY,true)
    text(978,379,("带印离井" if g.level==3 else "走进井门，前往下一层") if g.seal else "印记和井门会在暗处显现",14,LIGHT,false,0,217)
    text(912,431,"照明",16,MUTE)
    text(1210,431,("强光余 %d 步" % g.lit) if g.lit else "普通光圈",16,HONEY,true,2)
    text(912,468,"墨影",16,MUTE)
    text(1210,468,("下一步为追击回合" if g.tick%2==1 else "下一步安全"),16,FLAME if g.tick%2==1 else TINT,true,2)
    strip(911,511,299,1,SLATE)
    var actions=[["方向键","移动或攻击"],["空格","等待一回合"],["F","照明  ·  消耗 1 油"],["P","击退  ·  消耗 1 油"]]
    for j in actions.size():
        label(912,535+39*j,70,28,actions[j][0],15,SLATE,CREAM)
        text(1002,538+39*j,actions[j][1],16,LIGHT,false,0,201)

func room(g,practice):
    text(42,30,"墨井三层",34,CREAM,true)
    text(204,46,"I N K W E L L",14,HONEY,true)
    for i in range(1,4):
        var x=446+137*(i-1)
        if i<3:
            strip(x+50,56,97,2,SLATE)
        box(x,34,78,45,HONEY if i==g.level else SLATE,11)
        text(x+39,45,"第 %d 层" % i,17,DEEP if i==g.level else LIGHT,true,1)
    text(1237,45,"起始工程" if practice else ("种子  %06d" % g.world_seed),19,MUTE,true,2)
    strip(43,98,1194,1,SLATE)
    box(37,111,822,606,"1C4246",11)
    for i in 165:
        tile(g,i,43+54*(i%15),117+54*floori(i/15.0))
    meter(g)
    box(40,733,818,44,NIGHT,10)
    dot(63,755,5,HONEY)
    text(80,744,g.message,18,LIGHT,true,0,762)
    text(1237,746,"H 玩法      R 重开      N 换种子",16,MUTE,true,2)

func pagoda():
    # The entry illustration is an original layered silhouette.
    dot(889,323,235,"194147")
    dot(889,323,192,"245456")
    dot(889,323,146,"DF8659")
    dot(889,323,128,"F6C667")
    for i in 108:
        var x=601+(i*257)%583
        var y=92+(i*i*71)%518
        if Vector2(x-889,y-323).length()>181:
            dot(x,y,1+i%2,"69978A" if i%3 else HONEY)
    for j in 2:
        var x=585+j*491
        for i in 6:
            line(x+6*i,519-i*32,x+122+6*i,519-i*32,3,JADE)
    poly([[588,526],[665,440],[731,467],[831,379],[1034,424],[1091,394],[1227,530]],"2F6460")
    for x in [767,1011]:
        box(x-12,326,24,254,DEEP,3)
        strip(x-8,357,4,213,SAND)
        box(x-25,551,50,34,NIGHT,4)
    box(699,329,380,23,DEEP,3)
    poly([[648,270],[709,294],[774,280],[889,191],[1004,280],[1069,294],[1130,270],[1083,329],[695,329]],DEEP)
    for s in [-1,1]:
        line(889,195,889+115*s,281,6,HONEY)
        line(889+115*s,281,889+178*s,296,5,HONEY)
        line(889+178*s,296,889+237*s,272,5,HONEY)
        strip(889+167*s,349,2,48,HONEY)
        lantern(889+167*s,406,30)
    box(848,292,82,70,NIGHT,8)
    print_seal(889,324,24)
    poly([[573,572],[749,529],[824,550],[889,561],[1009,526],[1241,551],[1241,680],[573,680]],NIGHT)
    for k in 7:
        var span=56+18*k
        box(889-span,535+k*21,span*2,19,"38605B",2)
        strip(889-span,535+k*21,span*2,4,"A9A16C")
    keeper(889,518)
    text(889,699,"三枚朱印    /    一盏纸灯    /    一条归途",17,MUTE,true,1)

func title_scene(digits,practice):
    box(569,42,671,715,NIGHT,28)
    pagoda()
    text(68,98,"I N K W E L L     /     0 1",18,HONEY,true)
    text(61,151,"墨井三层",87,CREAM,true,0,460)
    text(69,291,"走过三重暗井，带朱印回来。",24,LIGHT,true)
    text(69,340,"每两步，墨影就会追近一次。",18,MUTE)
    text(69,373,"方向键摸索  ·  纸灯照路  ·  闪光退敌",18,MUTE)
    text(69,475,"地图种子     /     输入 1 至 6 位数字",17,LIGHT,true)
    box(69,518,423,67,"183B42",12)
    text(90,529,digits if digits!="" else "317",36,HONEY if digits!="" else MUTE,true)
    text(471,540,"退格修改",15,MUTE,false,2)
    box(69,605,423,68,HONEY,12)
    text(280,622,"回车   /   "+("查看样例地图" if practice else "提灯下井"),24,DEEP,true,1)
    text(69,717,"H   玩法与操作" if not practice else "起始工程   /   行动逻辑待补",16,MUTE)

func instructions():
    box(119,82,1042,638,NIGHT,27)
    text(175,125,"井边札记",38,CREAM,true)
    text(1104,137,"H  /  返回",18,HONEY,true,2)
    var rows=[
        ["行路","方向键走一格。朝相邻墨影移动会攻击一次，消灭后还要再走一步。"],
        ["追击","每层的偶数步墨影行动。相邻时攻击，否则沿通道靠近。空格等待。"],
        ["纸灯","F 消耗 1 点油。当前及接下来四个状态中，视野从 3 格增至 6 格。"],
        ["闪光","P 消耗 1 点油，将四邻墨影向外推至多 2 格，并让它们少行动一次。"],
        ["补给","拾到油壶加 2 油，回春叶加 2 生命。已满时仍会拾取。"],
        ["井门","走上朱印再进门。换层保留生命和油，第三层穿门即胜，生命归零即败。"],
        ["重来","R 用原种子重开，N 回到起点输入新种子。被挡、无油或空推不耗步。"]]
    for j in rows.size():
        var y=214+66*j
        strip(174,y-14,931,1,SLATE)
        text(176,y,rows[j][0],19,HONEY,true)
        text(274,y,rows[j][1],18,LIGHT,false,0,825)

func outcome(g):
    var won=g.stage=="won"
    box(71,55,1138,690,NIGHT,29)
    var tone=HONEY if won else MUTE
    if won:
        for i in range(3):
            print_seal(549+91*i,183,34)
    else:
        shadow(640,188,[0,3,0])
    text(640,277,"三印归灯" if won else "墨潮合拢",68,CREAM,true,1)
    text(640,380,g.message,23,tone,true,1)
    strip(308,459,664,1,SLATE)
    text(640,500,"种子 %06d      第 %d 层      %d 步      生命 %d      灯油 %d" % [g.world_seed,g.level,g.turn,g.hp,g.oil],21,LIGHT,true,1)
    label(398,600,224,55,"R  原局重来",20,HONEY,DEEP)
    label(662,600,224,55,"N  更换种子",20,SLATE,LIGHT)

func make(g,mode,digits,practice):
    reset()
    im.fill(Color(DEEP))
    if mode=="title":
        title_scene(digits,practice)
    elif mode=="guide":
        instructions()
    elif g.stage!="active":
        outcome(g)
    else:
        room(g,practice)
