extends RefCounted
# One accepted command is one turn. Presentation code sends symbols only.
const W = 15
const H = 11
const OFFSETS = {"L": -1, "U": -15, "R": 1, "D": 15}
const NEIGHBORS = [-1, -15, 1, 15]
var world_seed = 317
var level = 1
var turn = 0
var tick = 0
var hp = 7
var oil = 4
var lit = 0
var seal = false
var stage = "active"
var message = ""
var at = 76
var stamp = 0
var gate = 0
var ground = {}
var seen = {}
var items = {}
var foes = []
var random_state = 1

func _init():
    start(317)

func start(number: int):
    world_seed = clampi(number, 1, 999999)
    hp = 7
    oil = 4
    turn = 0
    stage = "active"
    descend(1)

func toss(n: int) -> int:
    random_state = 48271 * random_state % 2147483647
    return random_state % n

func cell(x, y):
    return W * y + x

func distance(a, b):
    return absi(a % W - b % W) + absi(floori(float(a) / W) - floori(float(b) / W))

func descend(which: int):
    level = which
    at = cell(1, 5)
    lit = 0
    tick = 0
    seal = false
    random_state = (world_seed * 73 + level * 5431) % 2147483646 + 1
    ground = {}
    seen = {}
    # Two openings per wall. The clear vertical aisles guarantee a route.
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            ground[cell(x,y)] = true
    for x in [3,6,9,12]:
        var upper = 2 + toss(3)
        var lower = 6 + toss(3)
        for y in range(1,10):
            if y != upper and y != lower:
                ground.erase(cell(x,y))
        for k in 3:
            var row = 1 + toss(9)
            if row != upper and row != lower:
                ground.erase(cell(x-1,row))
    var corner = 1 + 8 * toss(2)
    stamp = cell(7,corner)
    gate = cell(13,10-corner)
    foes = [[cell(4,2+6*toss(2)),2,0], [cell(10,2+6*toss(2)),2,0]]
    if level >= 2:
        foes.append([cell(7,5),2,0])
    if level == 3:
        foes.append([cell(13,5),3,0])
    items = {}
    items[cell(4,5)] = "oil"
    items[cell(10,5)] = "heart"
    message = "先找朱印，再到另一端的井门。"
    reveal()

func visible(p):
    return distance(p,at) <= (6 if lit > 0 else 3)

func reveal():
    for p in W * H:
        if visible(p):
            seen[p] = true

func foe_index(p):
    for i in foes.size():
        if foes[i][0] == p:
            return i
    return -1

func route_field(origin):
    var q = [origin]
    var distances = {}
    distances[origin] = 0
    var i = 0
    while i < q.size():
        var p = q[i]
        i += 1
        for d in NEIGHBORS:
            var dest = p + d
            if dest != gate and ground.has(dest) and not distances.has(dest):
                distances[dest] = distances[p] + 1
                q.append(dest)
    return distances

func enemy_phase():
    var paths = route_field(at)
    var taken = 0
    for foe in foes:
        if foe[2] > 0:
            foe[2] = 0
            continue
        if distance(foe[0],at) == 1:
            hp -= 1
            taken += 1
            if hp == 0:
                stage = "lost"
                message = "灯火熄灭，墨潮漫过了井沿。"
                return
            continue
        var best = foe[0]
        for diff in NEIGHBORS:
            var other = foe[0] + diff
            if foe_index(other) == -1 and paths.get(other,999) < paths.get(best,999):
                best = other
        foe[0] = best
    if taken:
        message += "  受伤 −%d" % taken

func refuse(reason):
    message = reason
    return false

func act(key: String):
    if stage != "active":
        return false
    if OFFSETS.has(key):
        var p = at + OFFSETS[key]
        if not ground.has(p):
            return refuse("石壁挡路。换个方向试试。")
        if p == gate and not seal:
            return refuse("井门未开，先拿到本层的朱印。")
        var index = foe_index(p)
        if index >= 0:
            foes[index][1] -= 1
            message = "击中墨影，仍在原格。"
            if foes[index][1] == 0:
                foes.remove_at(index)
                message = "墨影散去，再走一步即可前进。"
        else:
            at = p
            message = "沿石径前行。"
            if at == stamp and not seal:
                seal = true
                message = "拿到朱印，井门已经打开。"
            if items.has(at):
                var item = items[at]
                items.erase(at)
                if item == "oil":
                    var extra = mini(6-oil,2)
                    oil += extra
                    message = "捡到油壶，灯油 +%d。" % extra
                else:
                    var gain = mini(7-hp,2)
                    hp += gain
                    message = "拾到回春叶，生命 +%d。" % gain
    elif key == "F":
        if oil == 0:
            return refuse("灯油不足，暂时不能照明。")
        oil -= 1
        lit = 6
        message = "提亮纸灯，照见更远的路。"
    elif key == "P":
        if oil == 0:
            return refuse("灯油不足，不能击退。")
        var close_by = []
        for foe in foes:
            if distance(foe[0],at) == 1:
                close_by.append(foe)
        if close_by.is_empty():
            return refuse("附近没有相邻的墨影，保留灯油。")
        oil -= 1
        for foe in close_by:
            var delta = foe[0] - at
            for i in 2:
                var p = foe[0] + delta
                if p == gate or not ground.has(p) or foe_index(p) != -1:
                    break
                foe[0] = p
            foe[2] = 1
        message = "闪光击退，受影响的墨影停一次。"
    elif key == "W":
        message = "留在原处，静听回声。"
    else:
        return refuse("请使用方向键、空格、F 或 P。")
    turn += 1
    tick += 1
    lit = maxi(0,lit-1)
    if at == gate:
        if level == 3:
            stage = "won"
            message = "带着最后一枚印，回到井上。"
            reveal()
        else:
            descend(level+1)
            message = "进入下一层，灯油和生命保留。"
        return true
    if tick % 2 == 0:
        enemy_phase()
    reveal()
    return true

func stats():
    return [turn,level,tick,at,hp,oil,int(seal),stage]

func snapshot():
    return [world_seed,stats(),lit,stamp,gate,ground,seen,items,foes,random_state].duplicate(true)
