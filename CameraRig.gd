extends Node3D


var ball: Node3D
var active_player: Node3D
var camera: Camera3D
var replaying := false
var replay_spot := Vector3.ZERO


func _ready() -> void:
        camera = Camera3D.new()
        add_child(camera)
        stop_replay()
        camera.current = true


func start_replay(goal_x: float) -> void:
        replaying = true
        var s := signf(goal_x)
        var behind := Vector3(goal_x + s * 6.0, 4.5, 11.0)
        var side := Vector3(goal_x - s * 12.0, 3.0, 19.0)
        replay_spot = [behind, side].pick_random()
        camera.global_position = replay_spot
        camera.fov = 38.0


func stop_replay() -> void:
        replaying = false
        camera.position = Vector3(0, 23, 32)
        camera.rotation_degrees = Vector3(-37, 0, 0)
        camera.fov = 48.0


func _process(delta: float) -> void:
        if not is_instance_valid(ball):
                   return
        if replaying:
                   camera.global_position = replay_spot
                   camera.look_at(ball.global_position + Vector3.UP * 0.5)
                   return
        var focus := ball.global_position
        if is_instance_valid(active_player):
                   focus = focus.lerp(active_player.global_position, 0.3)
        var weight := 1.0 - exp(-4.0 * delta)
        position = position.lerp(Vector3(clampf(focus.x, -42, 42), 0, focus.z * 0.6), weight)
        camera.fov = lerpf(camera.fov, 40.0 if absf(focus.x) > 32.0 else 48.0, weight)
