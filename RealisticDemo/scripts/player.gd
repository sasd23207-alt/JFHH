extends Node3D
# Third-person character + camera. Uses assets/characters/player.glb if present,
# otherwise a procedural humanoid.

var world
var hud
var vel := Vector3.ZERO
var vy := 0.0
var on_ground := true
var face := 0.0
var phase := 0.0
var yaw := 0.0
var pitch := 0.3
var dist := 6.5
var trauma := 0.0
var cam: Camera3D
var cam_t := Vector3.ZERO
var body: Node3D
var head: Node3D
var arm_l: Node3D
var arm_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var anim: AnimationPlayer
var anim_names := {}
var cur_anim := ""

func _mat(c: Color, r: float = 0.7) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = r
    return m

func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    mi.mesh = mesh
    mi.material_override = mat
    mi.position = pos
    parent.add_child(mi)
    return mi

func _caps(r: float, h: float) -> CapsuleMesh:
    var c := CapsuleMesh.new()
    c.radius = r
    c.height = h
    c.radial_segments = 12
    c.rings = 4
    return c

func _ball(r: float) -> SphereMesh:
    var s := SphereMesh.new()
    s.radius = r
    s.height = r * 2.0
    s.radial_segments = 16
    s.rings = 8
    return s

func _limb(parent: Node3D, pos: Vector3, r: float, length: float, mat: Material) -> Node3D:
    var pivot := Node3D.new()
    pivot.position = pos
    parent.add_child(pivot)
    _part(pivot, _caps(r, length), mat, Vector3(0, -length / 2.0, 0))
    return pivot

func _ready() -> void:
    var path := "res://assets/characters/player.glb"
    if ResourceLoader.exists(path):
        var model: Node3D = (load(path) as PackedScene).instantiate()
        add_child(model)
        var found := model.find_children("*", "AnimationPlayer", true, false)
        if found.size() > 0:
            anim = found[0]
            for n in anim.get_animation_list():
                var l := String(n).to_lower()
                for key in ["idle", "walk", "run", "jump"]:
                    if l.contains(key) and not anim_names.has(key):
                        anim_names[key] = n
    else:
        _build_procedural()
    cam = Camera3D.new()
    cam.top_level = true
    cam.near = 0.1
    cam.far = 400.0
    add_child(cam)
    cam.current = true
    cam_t = position + Vector3(0, 1.5, 0)

func _build_procedural() -> void:
    var skin := _mat(Color(0.79, 0.59, 0.44), 0.6)
    var shirt := _mat(Color(0.18, 0.36, 0.53))
    var pants := _mat(Color(0.15, 0.15, 0.18))
    var shoe := _mat(Color(0.93, 0.93, 0.93), 0.5)
    var hair := _mat(Color(0.16, 0.1, 0.07), 0.9)
    var dark := _mat(Color(0.05, 0.05, 0.05))
    body = Node3D.new()
    body.position.y = 0.95
    add_child(body)
    _part(body, _caps(0.25, 0.8), shirt, Vector3(0, 0.4, 0))
    _part(body, BoxMesh.new(), _mat(Color(0.2, 0.23, 0.18)), Vector3(0, 0.42, -0.26)).scale = Vector3(0.38, 0.5, 0.18)
    head = Node3D.new()
    head.position.y = 1.0
    body.add_child(head)
    _part(head, _ball(0.2), skin, Vector3.ZERO)
    _part(head, _ball(0.215), hair, Vector3(0, 0.05, -0.03)).scale = Vector3(1.0, 0.8, 1.0)
    _part(head, _ball(0.026), dark, Vector3(-0.075, 0.02, 0.185))
    _part(head, _ball(0.026), dark, Vector3(0.075, 0.02, 0.185))
    arm_l = _limb(body, Vector3(-0.35, 0.68, 0), 0.065, 0.62, shirt)
    arm_r = _limb(body, Vector3(0.35, 0.68, 0), 0.065, 0.62, shirt)
    leg_l = _limb(self, Vector3(-0.13, 0.95, 0), 0.095, 0.95, pants)
    leg_r = _limb(self, Vector3(0.13, 0.95, 0), 0.095, 0.95, pants)
    for leg in [leg_l, leg_r]:
        _part(leg, BoxMesh.new(), shoe, Vector3(0, -0.9, 0.06)).scale = Vector3(0.17, 0.1, 0.32)

func get_front(d: float) -> Vector3:
    return Vector3(position.x + sin(face) * d, 0.0, position.z + cos(face) * d)

func add_trauma(t: float) -> void:
    trauma = minf(1.0, trauma + t)

func kick(dir: Vector3, k: float) -> void:
    vel.x += dir.x * k
    vel.z += dir.z * k
    vy = maxf(vy, 6.0 * k / 14.0)
    on_ground = false

func _key(k: Key) -> bool:
    return Input.is_physical_key_pressed(k)

func _process(delta: float) -> void:
    var rd := delta / maxf(Engine.time_scale, 0.01)
    var ix: float = hud.move.x
    var iz: float = -hud.move.y
    if _key(KEY_D) or _key(KEY_RIGHT): ix += 1.0
    if _key(KEY_A) or _key(KEY_LEFT): ix -= 1.0
    if _key(KEY_W) or _key(KEY_UP): iz += 1.0
    if _key(KEY_S) or _key(KEY_DOWN): iz -= 1.0
    var v := Vector2(ix, iz)
    if v.length() > 1.0:
        v = v.normalized()
    var mag := v.length()
    var run := _key(KEY_SHIFT) or (hud.move as Vector2).length() > 0.85

    yaw -= (hud.look as Vector2).x * 0.006
    pitch = clampf(pitch + (hud.look as Vector2).y * 0.005, -0.1, 1.2)
    hud.look = Vector2.ZERO

    var sy := sin(yaw)
    var cy := cos(yaw)
    var dx := v.x * cy - v.y * sy
    var dz := -v.x * sy - v.y * cy
    var sp := 0.0
    if mag > 0.08:
        sp = 7.5 if run else 3.4 * clampf(mag * 1.2, 0.3, 1.0)
    var dirv := Vector3(dx, 0, dz)
    if dirv.length() > 0.001:
        dirv = dirv.normalized()
    var k := 1.0 - exp(-(10.0 if on_ground else 2.5) * delta)
    vel.x += (dirv.x * sp - vel.x) * k
    vel.z += (dirv.z * sp - vel.z) * k

    if (hud.jump_held or _key(KEY_SPACE)) and on_ground:
        vy = 7.0
        on_ground = false

    var p := position
    p.x = clampf(p.x + vel.x * delta, -140.0, 140.0)
    p.z = clampf(p.z + vel.z * delta, -140.0, 140.0)
    for c in world.colliders:
        var cc: Vector3 = c
        var d := Vector2(p.x - cc.x, p.z - cc.y)
        var l := d.length()
        var m := cc.z + 0.35
        if l < m and l > 0.0001:
            p.x += d.x / l * (m - l)
            p.z += d.y / l * (m - l)
    vy -= 20.0 * delta
    p.y += vy * delta
    var gh: float = world.height(p.x, p.z)
    if p.y <= gh:
        p.y = gh
        vy = 0.0
        on_ground = true
    position = p

    var spd := Vector2(vel.x, vel.z).length()
    if spd > 0.3:
        face = lerp_angle(face, atan2(vel.x, vel.z), 1.0 - exp(-14.0 * delta))
    rotation.y = face
    _animate(spd, run, delta)

    # camera
    cam_t = cam_t.lerp(position + Vector3(0, 1.5, 0), 1.0 - exp(-16.0 * rd))
    var cp := cos(pitch)
    var cpos := cam_t + Vector3(sin(yaw) * cp * dist, sin(pitch) * dist, cos(yaw) * cp * dist)
    cpos.y = maxf(cpos.y, float(world.height(cpos.x, cpos.z)) + 0.6)
    trauma = maxf(0.0, trauma - rd * 1.1)
    var s := trauma * trauma
    cpos += Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * s * 1.4
    cam.global_position = cpos
    cam.look_at(cam_t, Vector3.UP)
    cam.rotate_object_local(Vector3.FORWARD, (randf() - 0.5) * s * 0.12)
    cam.fov = lerpf(cam.fov, 62.0 + spd * 1.3, 1.0 - exp(-6.0 * rd))

func _animate(spd: float, run: bool, delta: float) -> void:
    if anim != null:
        var want := "idle"
        if not on_ground: want = "jump"
        elif spd > 5.0: want = "run"
        elif spd > 0.4: want = "walk"
        if anim_names.has(want) and cur_anim != want:
            cur_anim = want
            anim.play(anim_names[want], 0.2)
        return
    if body == null:
        return
    phase += spd * delta * (1.35 if run else 1.9)
    var amp := minf(spd / 7.0, 1.0) * 0.95 + (0.12 if spd > 0.3 else 0.0)
    var sw := sin(phase) * amp
    if on_ground:
        leg_l.rotation.x = sw
        leg_r.rotation.x = -sw
        arm_l.rotation.x = -sw * 0.9
        arm_r.rotation.x = sw * 0.9
        body.position.y = 0.95 + absf(cos(phase)) * 0.06 * minf(spd / 4.0, 1.0)
        body.rotation.x = spd * 0.022
    else:
        leg_l.rotation.x = 0.5
        leg_r.rotation.x = -0.35
        arm_l.rotation.x = -1.1
        arm_r.rotation.x = -1.1
        body.rotation.x = 0.08
