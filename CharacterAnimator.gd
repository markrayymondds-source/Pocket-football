extends Node3D


var anim: AnimationPlayer
var lock := 0.0


func setup(scene: PackedScene, jersey: Color) -> void:
         var model := scene.instantiate()
         add_child(model)
         var found := model.find_children("*", "AnimationPlayer", true, false)
         if found:
                  anim = found[0]
                  for n in ["Idle", "Run", "Sprint"]:
                           if anim.has_animation(n):
                                       anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
         var all := []
         var shirts := []
         for mesh in model.find_children("*", "MeshInstance3D", true, false):
                  for i in mesh.mesh.get_surface_count():
                           var mat = mesh.get_active_material(i)
                           if mat is BaseMaterial3D:
                                       var entry := [mesh, i, mat]
                                       all.append(entry)
                                       var id: String = (mat.resource_name + mesh.name).to_lower()
                                       if "shirt" in id or "jersey" in id:
                                              shirts.append(entry)
         for entry in (shirts if shirts else all):
                  var copy: BaseMaterial3D = entry[2].duplicate()
                  copy.albedo_color = jersey
                  entry[0].set_surface_override_material(entry[1], copy)


func _play(n: String) -> void:
         if anim and anim.has_animation(n) and anim.current_animation != n:
                  anim.play(n, 0.15)


func action(n: String) -> void:
         if anim and anim.has_animation(n):
                  anim.stop()
                  anim.play(n, 0.1)
                  lock = minf(anim.get_animation(n).length, 0.8)


func _process(delta: float) -> void:
         lock -= delta


func locomote(speed: float, sprinting: bool) -> void:
         if lock <= 0.0:
                  _play("Idle" if speed < 0.3 else ("Sprint" if sprinting else "Run"))
