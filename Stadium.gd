extends Node3D


signal goal_scored(team_name: String)


const HALF_L := 52.5
const HALF_W := 34.0
const LINE := 0.12
const GOAL_HALF := 3.66
const GOAL_H := 2.44
const DEPTH := 2.0


func _ready() -> void:
        _build_floor()
        _build_lines()
        _build_goal(1.0, "Home")
        _build_goal(-1.0, "Away")
        _build_light()


func _material(color: Color) -> StandardMaterial3D:
        var mat := StandardMaterial3D.new()
        mat.albedo_color = color
        if color.a < 1.0:
                 mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        return mat


func _mesh(parent: Node, size: Vector3, pos: Vector3, color: Color) -> void:
        var box := BoxMesh.new()
        box.size = size
        box.material = _material(color)
        var inst := MeshInstance3D.new()
        inst.mesh = box
        inst.position = pos
        parent.add_child(inst)


func _solid(size: Vector3, pos: Vector3, color: Color) -> void:
        var body := StaticBody3D.new()
        body.position = pos
        body.collision_layer = 1
        var shape := BoxShape3D.new()
        shape.size = size
        var col := CollisionShape3D.new()
        col.shape = shape
        body.add_child(col)
        _mesh(body, size, Vector3.ZERO, color)
        add_child(body)


func _build_floor() -> void:
        # 105 x 68 playing area plus a run-off margin
        _solid(Vector3(117, 1, 80), Vector3(0, -0.5, 0), Color(0.13, 0.5, 0.17))


func _line(a: Vector2, b: Vector2) -> void:
        var d := b - a
        var mid := (a + b) * 0.5
        var box := BoxMesh.new()
        box.size = Vector3(d.length() + LINE, 0.01, LINE)
        box.material = _material(Color.WHITE)
        var inst := MeshInstance3D.new()
        inst.mesh = box
        inst.position = Vector3(mid.x, 0.006, mid.y)
        inst.rotation.y = -d.angle()
        add_child(inst)


func _arc(center: Vector2, radius: float, from: float, to: float, steps: int) -> void:
        var prev := center + Vector2.from_angle(from) * radius
        for i in range(1, steps + 1):
                var next := center + Vector2.from_angle(lerpf(from, to, float(i) / steps)) * radius
                _line(prev, next)
                prev = next


func _rect(x1: float, x2: float, half_z: float) -> void:
        _line(Vector2(x1, -half_z), Vector2(x2, -half_z))
        _line(Vector2(x1, half_z), Vector2(x2, half_z))
        _line(Vector2(x1, -half_z), Vector2(x1, half_z))
        _line(Vector2(x2, -half_z), Vector2(x2, half_z))


func _build_lines() -> void:
        _rect(-HALF_L, HALF_L, HALF_W)
        _line(Vector2(0, -HALF_W), Vector2(0, HALF_W))
        _arc(Vector2.ZERO, 9.15, 0.0, TAU, 48)
        _arc(Vector2.ZERO, 0.12, 0.0, TAU, 8)
        for s in [-1.0, 1.0]:
                _rect(s * HALF_L, s * (HALF_L - 16.5), 20.16)
                _rect(s * HALF_L, s * (HALF_L - 5.5), 9.16)
                var spot := Vector2(s * (HALF_L - 11.0), 0)
                _arc(spot, 0.12, 0.0, TAU, 8)
                var facing := PI if s > 0 else 0.0
                var half_angle := acos(5.5 / 9.15)
                _arc(spot, 9.15, facing - half_angle, facing + half_angle, 16)
                for t in [-1.0, 1.0]:
                          var start := Vector2(-s, 0).angle()
                          var turn := angle_difference(start, Vector2(0, -t).angle())
                          _arc(Vector2(s * HALF_L, t * HALF_W), 1.0, start, start + turn, 6)


func _build_goal(side: float, team_name: String) -> void:
        var x := side * HALF_L
        var back := side * (HALF_L + DEPTH)
        var mid := side * (HALF_L + DEPTH * 0.5)
        var net := Color(0.9, 0.9, 0.95, 0.3)
        for z in [-GOAL_HALF, GOAL_HALF]:
                _solid(Vector3(0.12, GOAL_H, 0.12), Vector3(x, GOAL_H * 0.5, z), Color.WHITE)
                _solid(Vector3(DEPTH, GOAL_H, 0.05), Vector3(mid, GOAL_H * 0.5, z), net)
        _solid(Vector3(0.12, 0.12, GOAL_HALF * 2 + 0.12), Vector3(x, GOAL_H, 0), Color.WHITE)
        _solid(Vector3(0.05, GOAL_H, GOAL_HALF * 2), Vector3(back, GOAL_H * 0.5, 0), net)
        _solid(Vector3(DEPTH, 0.05, GOAL_HALF * 2), Vector3(mid, GOAL_H, 0), net)


        # Starts far enough back that the whole ball has crossed the line
        var area := Area3D.new()
        area.collision_layer = 8
        area.collision_mask = 4
        var shape := BoxShape3D.new()
        shape.size = Vector3(1.6, GOAL_H - 0.1, GOAL_HALF * 2 - 0.15)
        var col := CollisionShape3D.new()
        col.shape = shape
        area.add_child(col)
        area.position = Vector3(side * (HALF_L + 1.02), GOAL_H * 0.5, 0)
        area.body_entered.connect(func(body: Node3D):
                if body.is_in_group("ball"):
                           goal_scored.emit(team_name))
         add_child(area)


 func _build_light() -> void:
         var sun := DirectionalLight3D.new()
         sun.rotation_degrees = Vector3(-55, 30, 0)
         add_child(sun)
