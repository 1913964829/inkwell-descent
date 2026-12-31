extends SceneTree
# Actual key events enter the root Viewport. Snapshots are the same Image as the window texture.
const Scene = preload("res://main.tscn")
const INPUTS = {"L":KEY_LEFT,"R":KEY_RIGHT,"U":KEY_UP,"D":KEY_DOWN,"W":KEY_SPACE,"F":KEY_F,"P":KEY_P}
var node
var errors = 0
var presses = 0
var outdir = ""
var photos = 0

func demand(ok,label):
    if not ok:
        errors += 1
        if errors<=8:
            printerr("FAIL R5 ",label," seed ",node.game.world_seed," step ",node.game.turn)

func key(code):
    var before = node.renders
    for down in [true,false]:
        var ev = InputEventKey.new()
        ev.keycode = code
        ev.pressed = down
        root.push_input(ev,true)
    presses += 1
    demand(node.renders == before+1,"one redraw per input")
    demand(node.board.clipped.is_empty(),"layout "+str(node.board.clipped))

func says(word):
    for line in node.board.lines:
        if str(line[0]).contains(word):
            return true
    return false

func capture(label):
    if outdir=="":
        return
    var name = outdir.path_join(label+".png")
    demand(not FileAccess.file_exists(name) and node.board.im.save_png(name)==OK,"capture "+label)
    photos += 1

func _initialize():
    call_deferred("play")

func play():
    var arguments = OS.get_cmdline_user_args()
    if arguments.size()>0:
        if arguments.size()!=2 or arguments[0]!="--capture" or not arguments[1].is_absolute_path() or DirAccess.dir_exists_absolute(arguments[1]):
            printerr("Use -- --capture NEW_ABSOLUTE_FOLDER")
            quit(2)
            return
        outdir = arguments[1]
        if DirAccess.make_dir_recursive_absolute(outdir)!=OK:
            quit(2)
            return
    node = Scene.instantiate()
    root.add_child(node)
    var routes = JSON.parse_string(FileAccess.get_file_as_string("res://tests/routes.json"))
    var s = node.game
    demand(says("墨井三层") and node.board.clipped.is_empty(),"title")
    capture("01-title")
    key(KEY_H)
    demand(says("井边札记"),"help")
    key(KEY_H)
    key(KEY_ENTER)
    var fresh = s.snapshot()
    demand(says("第 1 层") and says("寻找朱印") and says("7 / 7") and says("4 / 6"),"heads-up display")
    capture("02-dark")
    var draws = node.renders
    for reason in ["echo", "ctrl_pressed", "alt_pressed", "meta_pressed"]:
        var special = InputEventKey.new()
        special.keycode = KEY_SPACE
        special.pressed = true
        special.set(reason,true)
        root.push_input(special,true)
        var release = InputEventKey.new()
        release.keycode = KEY_SPACE
        release.pressed = false
        root.push_input(release,true)
        demand(node.renders==draws and s.snapshot()==fresh,"ignore "+reason)
    key(KEY_LEFT)
    demand(says("石壁挡路") and s.snapshot()==fresh,"blocked")
    capture("03-blocked")
    key(KEY_H)
    key(KEY_ESCAPE)
    demand(s.snapshot()==fresh,"help pause")
    for j in routes[0].keys_string.length():
        key(INPUTS[routes[0].keys_string[j]])
        demand(s.turn==j+1,"turn counter")
        if j==13:
            demand(s.seal and says("井门已开"),"stamp")
            capture("04-stamp")
        if j in [27,55]:
            demand(says("第 %d 层" % s.level) and not s.seal and s.tick==0,"advance")
    demand(s.stage=="won" and says("三印归灯"),"win")
    capture("05-escaped")
    var finish = s.snapshot()
    key(KEY_RIGHT)
    demand(s.snapshot()==finish,"win locked")
    key(KEY_R)
    demand(s.snapshot()==fresh,"retry")
    for j in routes[1].keys_string.length():
        key(KEY_SPACE)
    demand(s.stage=="lost" and s.hp==0 and says("墨潮合拢"),"loss")
    capture("06-lost")
    key(KEY_N)
    for code in [KEY_9,KEY_0,KEY_8,KEY_BACKSPACE,KEY_9,KEY_ENTER]:
        key(code)
    demand(s.world_seed==909 and s.stage=="active","new seed")
    for j in range(5):
        key(INPUTS[routes[2].keys_string[j]])
        if j==0:
            demand(says("强光余") and s.oil==3,"light")
            capture("07-flare")
    demand(says("闪光击退") and s.oil==2,"push")
    capture("08-burst")
    key(KEY_N)
    for j in range(6):
        key(KEY_0)
    key(KEY_9)
    demand(node.digits=="000000","limit to six digits")
    key(KEY_ENTER)
    demand(s.world_seed==317 and s.snapshot()==fresh,"all zero uses default seed")
    if errors:
        printerr("FAIL R5 ",errors," UI checks")
        quit(1)
    else:
        print("PASS R5 ",presses," viewport key pairs, both outcomes, restart, seed input, help and ",photos," captures")
        quit(0)
