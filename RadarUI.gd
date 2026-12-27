extends Control


var ball: Node3D
var ai: Node


func _ready() -> void:
         mouse_filter = Control.MOUSE_FILTER_IGNORE
         size = Vector2(240, 156)


func _process(_delta: float) -> void:
         var screen := get_viewport_rect().size
         position = Vector2((screen.x - size.x) * 0.5, screen.y - size.y - 12)
         queue_redraw()


func _map(p: Vector3) -> Vector2:
         var uv := Vector2((p.x + 52.5) / 105.0, (p.z + 34.0) / 68.0)
         return uv.clamp(Vector2.ZERO, Vector2.ONE) * size


func _draw() -> void:
         var line := Color(1, 1, 1, 0.6)
         draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0.2, 0.05, 0.55))
         draw_rect(Rect2(Vector2.ZERO, size), line, false, 1.5)
         draw_line(Vector2(size.x * 0.5, 0), Vector2(size.x * 0.5, size.y), line)
         draw_arc(size * 0.5, 21, 0, TAU, 32, line)
         var box := Vector2(16.5 / 105.0, 40.32 / 68.0) * size
         for x in [0.0, size.x - box.x]:
                   draw_rect(Rect2(Vector2(x, (size.y - box.y) * 0.5), box), line, false)
         for team in 2:
                   var color := Color.DODGER_BLUE if team == 0 else Color.RED
                   for p in ai.teams[team] + [ai.keepers[team]]:
                           draw_circle(_map(p.global_position), 4.0, color)
                   draw_arc(_map(ai.active.global_position), 6.0, 0, TAU, 16, Color.GREEN, 2.0)
         draw_circle(_map(ball.global_position), 3.0, Color.WHITE)
