extends Node3D
# Runtime-generated outdoor demo world.

var noise := FastNoiseLite.new()
var rng := RandomNumberGenerator.new()
var colliders: Array = []
var player
var hud
var glow_tex: GradientTexture2D
var smoke_tex: GradientTexture2D
var _e_prev := false

func _ready() -> void:
    Engine.max_fps = 60
    rng.seed = 7
    noise.seed = 3
    noise.frequency = 0.012
    glow_tex = _radial([Color(1,1,1,1), Color(1,0.6,0.2,0.7), Color(0,0,0,0)])
    smoke_tex = _radial([Color(0.25,0.25,0.25,0.8), Color(0.1,0.1,0.1,0)])
    _build_environment()
    _build_terrain()
    _build_road()
    _build_trees()
    _build_cars()
    var layer := CanvasLayer.new()
    hud = preload("res://scripts/hud.gd").new()
    layer.add_child(hud)
    add_child(layer)
    player = preload("res://scripts/player.gd").new()
    player.world = self
    player.hud = hud
    add_child(player)

func height(x: float, z: float) -> float:
    var m := clampf((absf(z)-9.0)/25.0, 0.0, 1.0)
    m = m*m*(3.0-2.0*m)
    return (noise.get_noise_2d(x,z)*9.0 + sin(x*0.11+z*0.09)*0.8)*m

func _radial(colors: Array) -> GradientTexture2D:
    var g := Gradient.new()
    g.colors = PackedColorArray(colors)
    var t := GradientTexture2D.new()
    t.gradient = g
    t.fill = GradientTexture2D.FILL_RADIAL
    t.width = 128
    t.height = 128
    return t

func _build_environment() -> void:
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.17,0.4,0.78)
    sky_mat.sky_horizon_color = Color(0.72,0.82,0.92)
    var sky := Sky.new()
    sky.sky_material = sky_mat
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.tonemap_mode = Environment.TONE_MAPPER_ACES
    env.fog_enabled = true
    env.fog_density = 0.004
    var we := WorldEnvironment.new()
    we.environment = env
    add_child(we)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48,35,0)
    sun.light_energy = 1.7
    sun.shadow_enabled = true
    add_child(sun)

func _build_terrain() -> void:
    var n := 100
    var extent := 320.0
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in range(n+1):
        for j in range(n+1):
            var x := -extent/2.0 + extent*float(i)/n
            var z := -extent/2.0 + extent*float(j)/n
            var h := height(x,z)
            st.set_color(Color(0.13,0.25,0.08).lerp(Color(0.32,0.42,0.15), 0.5+0.5*sin(x*0.2)*sin(z*0.17)))
            st.add_vertex(Vector3(x,h,z))
    for i in range(n):
        for j in range(n):
            var a := i*(n+1)+j
            st.add_index(a)
            st.add_index(a+n+1)
            st.add_index(a+1)
            st.add_index(a+1)
            st.add_index(a+n+1)
            st.add_index(a+n+2)
    st.generate_normals()
    var mi := MeshInstance3D.new()
    mi.mesh = st.commit()
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.roughness = 1.0
    mi.material_override = mat
    add_child(mi)

func _build_road() -> void:
    var road := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(320,8)
    road.mesh = plane
    road.position.y = 0.04
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12,0.13,0.14)
    mat.roughness = 0.9
    road.material_override = mat
    add_child(road)
    for x in range(-155,156,12):
        var mark := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(5,0.025,0.16)
        mark.mesh = box
        mark.position = Vector3(x,0.07,0)
        var mm := StandardMaterial3D.new()
        mm.albedo_color = Color(0.9,0.75,0.25)
        mark.material_override = mm
        add_child(mark)

func _build_trees() -> void:
    for i in range(240):
        var x := rng.randf_range(-145,145)
        var z := rng.randf_range(-145,145)
        if absf(z) < 11: z = 14.0 if z >= 0 else -14.0
        var h := height(x,z)
        var trunk := MeshInstance3D.new()
        var tm := CylinderMesh.new()
        tm.top_radius = 0.16
        tm.bottom_radius = 0.25
        tm.height = 2.5
        trunk.mesh = tm
        trunk.position = Vector3(x,h+1.25,z)
        var bark := StandardMaterial3D.new()
        bark.albedo_color = Color(0.28,0.17,0.1)
        trunk.material_override = bark
        add_child(trunk)
        for layer in range(2):
            var crown := MeshInstance3D.new()
            var cm := CylinderMesh.new()
            cm.top_radius = 0
            cm.bottom_radius = 1.7 if layer == 0 else 1.2
            cm.height = 3.2 if layer == 0 else 2.5
            crown.mesh = cm
            crown.position = Vector3(x,h+3.0+layer*1.7,z)
            var leaves := StandardMaterial3D.new()
            leaves.albedo_color = Color.from_hsv(rng.randf_range(0.25,0.33),0.62,rng.randf_range(0.18,0.32))
            crown.material_override = leaves
            add_child(crown)
        colliders.append(Vector3(x,z,0.7))

func _build_cars() -> void:
    _spawn_car(Color(0.7,0.07,0.11),14,-2.4,0.04)
    _spawn_car(Color(0.11,0.31,0.61),-20,2.6,PI-0.05)
    _spawn_car(Color(0.9,0.9,0.92),36,2.5,0.12)
    _spawn_car(Color(0.1,0.1,0.11),-48,-2.4,-0.06)

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> void:
    var mi := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mi.mesh = mesh
    mi.position = pos
    mi.material_override = material
    parent.add_child(mi)

func _spawn_car(color: Color, x: float, z: float, angle: float) -> void:
    var car := Node3D.new()
    car.position = Vector3(x,0,z)
    car.rotation.y = angle
    add_child(car)
    var paint := StandardMaterial3D.new()
    paint.albedo_color = color
    paint.metallic = 0.65
    paint.roughness = 0.25
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.025,0.04,0.06)
    glass.metallic = 0.8
    _box(car,Vector3(4.3,0.7,1.9),Vector3(0,0.7,0),paint)
    _box(car,Vector3(2.3,0.62,1.7),Vector3(-0.25,1.34,0),glass)
    for wx in [-1.4,1.4]:
        for wz in [-0.95,0.95]:
            var wheel := MeshInstance3D.new()
            var wm := CylinderMesh.new()
            wm.top_radius = 0.4
            wm.bottom_radius = 0.4
            wm.height = 0.3
            wheel.mesh = wm
            wheel.position = Vector3(wx,0.4,wz)
            wheel.rotation_degrees.x = 90
            var rubber := StandardMaterial3D.new()
            rubber.albedo_color = Color(0.025,0.025,0.025)
            wheel.material_override = rubber
            car.add_child(wheel)
    colliders.append(Vector3(x,z,1.5))

func _process(_delta: float) -> void:
    var pressed := Input.is_physical_key_pressed(KEY_E)
    if (pressed and not _e_prev) or hud.boom_req:
        hud.boom_req = false
        var p: Vector3 = player.get_front(14.0)
        p.y = height(p.x,p.z)
        explode(p)
    _e_prev = pressed

func explode(pos: Vector3) -> void:
    var holder := Node3D.new()
    holder.position = pos
    add_child(holder)
    var particles := CPUParticles3D.new()
    particles.amount = 90
    particles.lifetime = 1.5
    particles.one_shot = true
    particles.explosiveness = 0.95
    particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
    particles.emission_sphere_radius = 0.5
    particles.initial_velocity_min = 3
    particles.initial_velocity_max = 18
    particles.gravity = Vector3(0,-10,0)
    particles.mesh = QuadMesh.new()
    var pm := StandardMaterial3D.new()
    pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    pm.albedo_color = Color(1,0.38,0.08,0.8)
    pm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
    particles.mesh.material = pm
    holder.add_child(particles)
    particles.emitting = true
    var light := OmniLight3D.new()
    light.light_color = Color(1,0.45,0.12)
    light.omni_range = 28
    light.light_energy = 8
    holder.add_child(light)
    var tween := create_tween()
    tween.tween_property(light,"light_energy",0.0,0.7)
    player.add_trauma(0.8)
    get_tree().create_timer(3.0).timeout.connect(holder.queue_free)
