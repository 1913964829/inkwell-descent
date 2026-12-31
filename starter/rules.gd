extends RefCounted
# One fixed practice layout. Replace it with seeded generation, then implement act.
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
var stamp = 22
var gate = 148
var ground = {}
var seen = {}
var items = {}
var foes = []

func _init():
    start(317)

func start(number):
    world_seed = number
    at = 76
    level = 1
    turn = 0
    tick = 0
    hp = 7
    oil = 4
    lit = 0
    seal = false
    stage = "active"
    ground = {}
    seen = {}
    for y in range(1,10):
        for x in range(1,14):
            if x not in [3,6,9,12] or y in [3,7]:
                ground[15*y+x] = true
    for i in 165:
        if visible(i):
            seen[i] = true
    items = {79:"oil",85:"heart"}
    foes = [[34,2,0],[130,2,0]]
    message = "样例地图。请在 rules.gd 接入玩法。"

func distance(a,b):
    return absi(a%15-b%15)+absi(floori(float(a)/15)-floori(float(b)/15))

func visible(p):
    return distance(at,p)<=3

func foe_index(p):
    for i in foes.size():
        if foes[i][0] == p:
            return i
    return -1

func act(key):
    message = "收到操作 %s，行动接口待实现。" % key
    return false
