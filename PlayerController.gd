extends CharacterBody3D


@export var stats: PlayerStats
@export var team := 0    # 0 = Home (attacks +X), 1 = Away
@export var is_user_controlled := false


var move_input := Vector2.ZERO
var sprint_input := false
var sprinting := false
var stamina := 100.0
var facing := Vector3.RIGHT
var ball: RigidBody3D
var visual: Node3D
var _tap := 0.0
var _charge := 0.0


func _ready() -> void:
        if stats == null:
                  stats = PlayerStats.new()
        add_to_group("players")
        collision_layer = 2
        collision_mask = 3
        facing = Vector3.RIGHT if team == 0 else Vector3.LEFT


        var shape := CapsuleShape3D.new()
        shape.radius = 0.35
        shape.height = 1.8
        var col := CollisionShape3D.new()
        col.shape = shape
        col.position.y = 0.9
        add_child(col)


        # Replace the contents of "visual" with a .glb model later
        visual = Node3D.new()
        add_child(visual)
        var body := CapsuleMesh.new()
        body.radius = 0.35
        body.height = 1.8
        _part(body, Vector3(0, 0.9, 0), Color(0.1, 0.3, 0.9) if team == 0 else Color(0.85, 0.1, 0.1))
        var nose := BoxMesh.new()
        nose.size = Vector3(0.2, 0.15, 0.2)
        _part(nose, Vector3(0, 1.5, -0.37), Color.BLACK)


func _part(mesh: PrimitiveMesh, pos: Vector3, color: Color) -> void:
        var mat := StandardMaterial3D.new()
        mat.albedo_color = color
        mesh.material = mat
        var inst := MeshInstance3D.new()
        inst.mesh = mesh
        inst.position = pos
        visual.add_child(inst)


func has_ball() -> bool:
        return is_instance_valid(ball) and ball.holder == self


func _physics_process(delta: float) -> void:
        if not is_instance_valid(ball):
                  ball = get_tree().get_first_node_in_group("ball")
        if is_user_controlled:
                _read_keyboard(delta)
        _move(delta)
        _dribble(delta)


func _read_keyboard(delta: float) -> void:
        # Desktop test controls; touch input replaces this in Step 2
        var x := float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
        var y := float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
        move_input = Vector2(x, y).limit_length()
        sprint_input = Input.is_physical_key_pressed(KEY_SHIFT)
        if Input.is_physical_key_pressed(KEY_J):
                pass_ball()
        if Input.is_physical_key_pressed(KEY_K):
                _charge = minf(_charge + delta, 1.0)
        elif _charge > 0.0:
                shoot(_charge, Input.is_physical_key_pressed(KEY_L))
                _charge = 0.0


func _move(delta: float) -> void:
        sprinting = sprint_input and stamina > 1.0 and move_input.length() > 0.1
        stamina = clampf(stamina + (-18.0 if sprinting else 8.0) * delta, 0.0, 100.0)
        var speed := 3.5 + stats.pace * 0.045
        if sprinting:
                speed *= 1.35
        var dir := Vector3(move_input.x, 0, move_input.y).limit_length()
        var accel := 28.0 if dir != Vector3.ZERO else 22.0
        velocity = velocity.move_toward(dir * speed, accel * delta)
        if dir.length() > 0.1:
                facing = dir.normalized()
        visual.rotation.y = atan2(-facing.x, -facing.z)
        move_and_slide()
        global_position.y = 0.0


func _dribble(delta: float) -> void:
        if not is_instance_valid(ball):
                return
        var offset: Vector3 = ball.global_position - global_position
        var flat := Vector2(offset.x, offset.z).length()
        if ball.holder == null and ball.cooldown <= 0.0 and flat < 0.9 and offset.y < 0.7:
                ball.holder = self
        if ball.holder != self:
                return
        if flat > 2.5:
                ball.holder = null
                return
        _tap += delta * 9.0
        var reach := 0.6
        if sprinting:
                reach += maxf(sin(_tap), 0.0) * 0.7
        var target := global_position + facing * reach
        target.y = ball.RADIUS
        var pull := 8.0 + stats.dribbling * 0.1
        ball.linear_velocity = velocity + (target - ball.global_position) * pull


func pass_ball() -> void:
        if not has_ball():
                return
        var dir := facing
            var distance := 15.0
            var best := 0.5    # only teammates within 60 degrees of facing
            for mate in get_tree().get_nodes_in_group("players"):
                    if mate == self or mate.team != team:
                              continue
                    var to: Vector3 = mate.global_position - global_position
                    var score := facing.dot(to.normalized()) - to.length() * 0.005
                    if score > best:
                              best = score
                              dir = to.normalized()
                              distance = to.length()
            var error := (100 - stats.passing) * 0.003
            dir = dir.rotated(Vector3.UP, randf_range(-error, error))
            ball.kick(dir * clampf(distance + 5.0, 8.0, 26.0) * ball.mass)


  func shoot(power: float, finesse: bool = false) -> void:
            if not has_ball():
                    return
            power = clampf(power, 0.15, 1.0)
            var goal := Vector3(52.5 if team == 0 else -52.5, 0, clampf(facing.z * 6.0, -3.0, 3.0))
            var dir := (goal - global_position).normalized()
            var curve := 0.0
            if finesse:
                    curve = 6.0 if global_position.z * dir.x > 0 else -6.0
                    dir = dir.rotated(Vector3.UP, -signf(curve) * 0.08)
            var error := (100 - stats.shooting) * 0.004 * power
            dir = dir.rotated(Vector3.UP, randf_range(-error, error))
            var shot := dir * (15.0 + 17.0 * power)
            if finesse:
                    shot *= 0.85
            shot.y = 1.0 + 5.0 * power * power
            ball.kick(shot * ball.mass, curve)



To test now: make a Node3D scene with this script and run it with F6. Use WASD to move, Shift to sprint, J to pass, and hold K to shoot (add
L for finesse).
