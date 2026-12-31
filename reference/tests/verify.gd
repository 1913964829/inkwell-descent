extends SceneTree
# Inkwell reference acceptance. Non-visual rule tests, seed repeats and input replays.
const Game = preload("res://rules.gd")
var checks = 0
var failures = 0
var s = Game.new()

func expect(actual,want,rule):
    checks += 1
    if actual != want:
        failures += 1
        if failures <= 8:
            printerr("FAIL ",rule," seed ",s.world_seed," step ",s.turn," expected ",want," got ",actual)

func reach(start,closed):
    var q = [start]
    var visited = {}
    visited[start] = true
    var i = 0
    while i < q.size():
        var point = q[i]
        i += 1
        for d in [15,-15,1,-1]:
            var n = point + d
            if s.ground.has(n) and not (n == s.gate and closed) and not visited.has(n):
                visited[n] = true
                q.append(n)
    return visited

func maps():
    var plans = {}
    for j in range(96):
        var number = 1 + (j * 997 + 316) % 999999
        s.start(number)
        var mirror = Game.new()
        mirror.start(number)
        for f in range(1,4):
            s.descend(f)
            mirror.descend(f)
            expect(s.snapshot(),mirror.snapshot(),"R1 repeat")
            var visited = reach(s.at,true)
            expect(visited.size(),s.ground.size()-1,"R1 gated count")
            expect(visited.has(s.stamp),true,"R1 stamp path")
            expect(reach(s.at,false).size(),s.ground.size(),"R1 open map")
            var occupied = {}
            var anchors = [s.at,s.stamp,s.gate]
            for k in s.items:
                anchors.append(k)
            for foe in s.foes:
                anchors.append(foe[0])
            for n in anchors:
                expect(s.ground.has(n),true,"R1 legal spawn")
                expect(occupied.has(n),false,"R1 disjoint")
                occupied[n] = true
            plans[str(s.ground.keys())] = true
    expect(plans.size()>100,true,"R1 variation")

func rules():
    s.start(317)
    var before = s.snapshot()
    expect(s.act("L"),false,"R2 wall")
    expect(s.snapshot(),before,"R2 wall cost")
    expect(s.act("P"),false,"R2 no target")
    expect(s.snapshot(),before,"R2 no target cost")
    s.oil = 0
    before = s.snapshot()
    expect(s.act("F"),false,"R2 no oil")
    expect(s.snapshot(),before,"R2 no oil cost")
    expect(s.act("P"),false,"R2 no push")
    expect(s.snapshot(),before,"R2 no push cost")
    var initial = s.foes.duplicate(true)
    s.act("W")
    expect(s.foes,initial,"R2 first pulse")
    s.act("W")
    expect(s.tick,2,"R2 one turn per wait")
    for i in initial.size():
        expect(s.distance(s.foes[i][0],initial[i][0]),1,"R2 pursuit")
    s.start(317)
    s.foes = [[61,2,0]]
    s.act("U")
    expect(s.at,76,"R2 melee stays")
    expect(s.foes[0][1],1,"R2 damage")
    s.act("U")
    expect(s.foes.size(),0,"R2 removal")
    expect(s.at,76,"R2 defeat stays")
    s.act("U")
    expect(s.at,61,"R2 move after clear")
    s.start(317)
    s.foes = [[61,2,0],[91,2,0]]
    expect(s.act("P"),true,"R2 burst")
    expect(s.oil,3,"R2 cost once")
    expect(s.foes,[[31,2,1],[121,2,1]],"R2 displacement")
    s.act("W")
    expect(s.foes,[[31,2,0],[121,2,0]],"R2 stun")
    s.start(317)
    s.foes = []
    expect(s.visible(82),false,"R3 dark")
    s.act("F")
    expect([s.oil,s.lit,s.visible(82)],[3,5,true],"R3 flare")
    for i in 5:
        s.act("W")
    expect([s.lit,s.visible(82),s.seen.has(82)],[0,false,true],"R3 memory")
    s.at = 64
    s.oil = 5
    s.act("D")
    expect([s.oil,s.items.has(79)],[6,false],"R3 cap")
    s.at = 70
    s.hp = 6
    s.act("D")
    expect([s.hp,s.items.has(85)],[7,false],"R3 heal")
    s.start(317)
    for level in range(1,4):
        s.foes = []
        s.hp = 4
        s.oil = 2
        var button = "U" if s.gate < 75 else "D"
        s.at = s.gate + (15 if button=="U" else -15)
        before = s.snapshot()
        expect(s.act(button),false,"R3 lock")
        expect(s.snapshot(),before,"R3 blocked state")
        s.seal = true
        expect(s.act(button),true,"R3 enter")
        expect([s.hp,s.oil,s.turn],[4,2,level],"R3 carry")
        if level<3:
            expect([s.level,s.tick,s.seal,s.at],[level+1,0,false,76],"R3 next")
        else:
            expect(s.stage,"won","R4 final seal")

func replay():
    var demos = JSON.parse_string(FileAccess.get_file_as_string("res://tests/routes.json"))
    expect(demos.size(),4,"R4 route count")
    for demo in demos:
        s.start(int(demo.seed))
        var first = s.snapshot()
        for j in demo.keys_string.length():
            var key = demo.keys_string[j]
            expect(s.act(key),true,"R4 command "+key)
            var mark = str(j+1)
            if demo.marks.has(mark):
                var saved = demo.marks[mark]
                var result = s.stats()+[s.lit]
                for i in result.size():
                    expect(result[i],str(saved[i]) if i==7 else int(saved[i]),"R4 checkpoint "+str(i))
            var occupied = {}
            for foe in s.foes:
                expect(occupied.has(foe[0]) or s.at==foe[0],false,"R2 enemy overlap")
                occupied[foe[0]] = true
        expect(s.stage,str(demo.end[7]),"R4 outcome")
        var finish = s.snapshot()
        for k in ["U","D","L","R","W","F","P"]:
            expect(s.act(k),false,"R4 after finish")
            expect(s.snapshot(),finish,"R4 immutable")
        print("TRACE ",demo.seed," ",demo.style," ",s.stats())
        s.start(int(demo.seed))
        expect(s.snapshot(),first,"R4 restart")

func _initialize():
    maps()
    rules()
    replay()
    if failures:
        printerr("FAIL ",failures," / ",checks)
        quit(1)
    else:
        print("PASS R1-R4 ",checks," assertions, 288 map pairs, 4 input traces")
        quit(0)
