extends CharacterBody3D


signal parried(team: int)


@export var character_model_scene: PackedScene
var animator: Node3D
var stats: PlayerStats
var team := 0
var ball: RigidBody3D
var facing := Vector3.RIGHT
var visual: MeshInstance3D
var dive := 0.0
var held := 0.0
var seen := 0.0


var reaction := 0.2
var move_speed := 6.0
var lunge_speed := 8.5
var dive_reach := 1.6
var catch_chance := 0.6


func _ready() -> void:
        if stats == null:
                  stats = PlayerStats.new()
        _apply_rating()
        add_to_group("players")
        collision_layer = 2
        collision_mask = 3
        var shape := CapsuleShape3D.new()
        shape.radius = 0.4
        shape.height = 1.9
        var col := CollisionShape3D.new()
        col.shape = shape
        col.position.y = 0.95
        add_child(col)
        var mesh := CapsuleMesh.new()
        mesh.radius = 0.4
        mesh.height = 1.9
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color.YELLOW if team == 0 else Color.ORANGE
        mesh.material = mat
        visual = MeshInstance3D.new()
        visual.mesh = mesh
        visual.position.y = 0.95
        add_child(visual)
        if character_model_scene:
                  visual.mesh = null
                  animator = load("res://scripts/CharacterAnimator.gd").new()
                  animator.position.y = -0.95
                  visual.add_child(animator)
                  animator.setup(character_model_scene, mat.albedo_color)


func _apply_rating() -> void:
        var rating := stats.rating
        if stats.position != "GK":
                  rating -= 25   # outfield player put in goal
        var t := clampf(inverse_lerp(55.0, 95.0, rating), 0.0, 1.0)
        reaction = lerpf(0.38, 0.08, t)
        move_speed = lerpf(4.5, 7.5, t)
        lunge_speed = lerpf(6.5, 10.5, t)
        dive_reach = lerpf(1.25, 2.0, t)
        catch_chance = lerpf(0.3, 0.85, t)


func play_action(n: String) -> void:
        if animator:
                animator.action(n)


func _physics_process(delta: float) -> void:
        if not is_instance_valid(ball):
                return
        var out := 1.0 if team == 0 else -1.0
        var line := -51.5 * out
        facing = Vector3(out, 0, 0)
        if animator:
                animator.rotation.y = atan2(-facing.x, -facing.z) + PI
                animator.locomote(velocity.length(), false)
        if ball.holder == self:
                _hold(delta)
                return
        held = 0.0
        dive -= delta
        var b := ball.global_position
        var v := ball.linear_velocity
        var in_box := absf(b.x - line) < 17.0 and absf(b.z) < 20.0
        var time := (line - b.x) / v.x if absf(v.x) > 7.0 else -1.0
        var threat := in_box and ball.holder == null and time > 0.0 and time < 1.2 and absf(b.z + v.z * time) < 4.5
        seen = seen + delta if threat else 0.0
        if dive <= 0.0:
                visual.rotation.x = 0.0
                if threat and seen >= reaction and time < 0.8:
                          var z := clampf(b.z + v.z * time, -3.6, 3.6)
                          dive = 0.6
                          velocity = Vector3(0, 0, clampf((z - global_position.z) / maxf(time, 0.15), -lunge_speed,
lunge_speed))
                          visual.rotation.x = signf(velocity.z) * 1.1
                elif threat:
                          velocity = Vector3.ZERO   # still reading the shot
                else:
                          var target := Vector3(line, 0, clampf(b.z * 0.2, -3.0, 3.0))
                          if in_box and ball.holder == null and v.length() < 6.0:
                                  target = Vector3(b.x, 0, b.z)
                          velocity = ((target - global_position) * 4.0).limit_length(move_speed)
        velocity.y = 0.0
        move_and_slide()
        global_position.y = 0.0
        var flat := Vector2(b.x - global_position.x, b.z - global_position.z).length()
        var reach := dive_reach if dive > 0.0 else 1.0
        if ball.holder == null and ball.cooldown <= 0.0 and flat < reach and b.y < 2.5:
                _save(v, out)


func _save(v: Vector3, out: float) -> void:
        var speed := v.length()
        # Harder shots are more difficult to hold
        var chance := catch_chance - clampf((speed - 18.0) * 0.02, 0.0, 0.3)
        if speed < 9.0 or randf() < chance:
                ball.holder = self
                return
           var side := signf(ball.global_position.z - global_position.z)
           if side == 0.0:
                    side = 1.0 if randf() < 0.5 else -1.0
           var away := Vector3(out * speed * 0.3, 2.5, side * maxf(speed * 0.35, 5.0))
           ball.kick(away * ball.mass)
           parried.emit(team)


  func _hold(delta: float) -> void:
           velocity = Vector3.ZERO
           visual.rotation.x = 0.0
           ball.linear_velocity = Vector3.ZERO
           ball.global_position = global_position + facing * 0.55 + Vector3.UP
           held += delta
           if held < 1.5:
                    return
           var best: Node3D = null
           for mate in get_tree().get_nodes_in_group("players"):
                    if mate == self or mate.team != team:
                             continue
                    if best == null or global_position.distance_to(mate.global_position) <
  global_position.distance_to(best.global_position):
                             best = mate
           var dir := (best.global_position - global_position).normalized()
           play_action("Pass")
           ball.kick((dir * 20.0 + Vector3.UP * 4.0) * ball.mass)
