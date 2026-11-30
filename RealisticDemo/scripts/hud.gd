extends Control
# Touch controls: floating joystick (left), camera drag (right), JUMP and BOOM buttons.

var move := Vector2.ZERO
var look := Vector2.ZERO
var jump_held := false
var boom_req := false

var _joy_id := -1
var _joy_o := Vector2.ZERO
var _joy_p := Vector2.ZERO
var _look_id := -1
var _btns := {}
var _fps: Label
const JOY_R := 100.0

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    _fps = Label.new()
    _fps.position = Vector2(24, 16)
    add_child(_fps)

func _jump_c() -> Vector2:
    return Vector2(size.x - 130.0, size.y - 200.0)

func _boom_c() -> Vector2:
    return Vector2(size.x - 290.0, size.y - 110.0)

func _process(_d: float) -> void:
    _fps.text = "%d FPS" % Engine.get_frames_per_second()
    queue_redraw()

func _input(e: InputEvent) -> void:
    if e is InputEventScreenTouch:
        if e.pressed:
            var p: Vector2 = e.position
            if p.distance_to(_jump_c()) < 75.0:
                jump_held = true
                _btns[e.index] = "jump"
            elif p.distance_to(_boom_c()) < 75.0:
                boom_req = true
                _btns[e.index] = "boom"
            elif p.x < size.x * 0.45 and _joy_id == -1:
                _joy_id = e.index
                _joy_o = p
                _joy_p = p
            elif _look_id == -1:
                _look_id = e.index
        else:
            if _btns.has(e.index):
                if _btns[e.index] == "jump":
                    jump_held = false
                _btns.erase(e.index)
            if e.index == _joy_id:
                _joy_id = -1
                move = Vector2.ZERO
            if e.index == _look_id:
                _look_id = -1
    elif e is InputEventScreenDrag:
        if e.index == _joy_id:
            _joy_p = e.position
            move = ((_joy_p - _joy_o) / JOY_R).limit_length(1.0)
        elif e.index == _look_id:
            look += e.relative

func _draw() -> void:
    var f := ThemeDB.fallback_font
    var jc := _jump_c()
    var bc := _boom_c()
    draw_circle(jc, 62.0, Color(1, 1, 1, 0.16))
    draw_arc(jc, 62.0, 0.0, TAU, 40, Color(1, 1, 1, 0.55), 3.0)
    draw_string(f, jc + Vector2(-40, 8), "JUMP", HORIZONTAL_ALIGNMENT_CENTER, 80, 22)
    draw_circle(bc, 56.0, Color(1, 0.5, 0.1, 0.22))
    draw_arc(bc, 56.0, 0.0, TAU, 40, Color(1, 0.6, 0.2, 0.7), 3.0)
    draw_string(f, bc + Vector2(-40, 8), "BOOM", HORIZONTAL_ALIGNMENT_CENTER, 80, 22)
    if _joy_id != -1:
        draw_circle(_joy_o, JOY_R, Color(1, 1, 1, 0.1))
        draw_circle(_joy_o + (_joy_p - _joy_o).limit_length(JOY_R), 38.0, Color(1, 1, 1, 0.4))
    else:
        draw_arc(Vector2(170, size.y - 170), JOY_R, 0.0, TAU, 40, Color(1, 1, 1, 0.25), 3.0)
