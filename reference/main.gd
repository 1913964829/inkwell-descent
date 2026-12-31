extends Node2D
const Game = preload("res://rules.gd")
const Paint = preload("res://board.gd")
const STARTER = false
const KEYS = {KEY_LEFT:"L", KEY_RIGHT:"R", KEY_UP:"U", KEY_DOWN:"D", KEY_SPACE:"W", KEY_F:"F", KEY_P:"P"}
var game = Game.new()
var board = Paint.new()
var mode = "title"
var previous = "title"
var digits = ""
var screen_image: ImageTexture
var renders = 0

func _ready():
    refresh()

func refresh():
    board.make(game,mode,digits,STARTER)
    if DisplayServer.get_name() != "headless":
        if screen_image == null:
            screen_image = ImageTexture.create_from_image(board.im)
        else:
            screen_image.update(board.im)
        queue_redraw()
    renders += 1

func _draw():
    if screen_image != null:
        draw_texture(screen_image,Vector2.ZERO)

func dispatch(code):
    if code == KEY_H:
        if mode == "guide":
            mode = previous
        else:
            previous = mode
            mode = "guide"
    elif mode == "guide":
        if code == KEY_ESCAPE:
            mode = previous
        else:
            return
    elif mode == "title":
        if code == KEY_ENTER or code == KEY_KP_ENTER:
            game.start(317 if digits.to_int() < 1 else digits.to_int())
            mode = "game"
        elif code >= KEY_0 and code <= KEY_9:
            if digits.length() < 6:
                digits += str(code-KEY_0)
        elif code >= KEY_KP_0 and code <= KEY_KP_9:
            if digits.length() < 6:
                digits += str(code-KEY_KP_0)
        elif code == KEY_BACKSPACE:
            digits = digits.left(maxi(0,digits.length()-1))
        else:
            return
    elif code == KEY_N:
        digits = ""
        mode = "title"
    elif code == KEY_R:
        game.start(game.world_seed)
    elif KEYS.has(code):
        game.act(KEYS[code])
    else:
        return
    refresh()

func _input(event):
    if event is InputEventKey and event.pressed and not event.echo:
        if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
            return
        dispatch(event.keycode)
        get_viewport().set_input_as_handled()
