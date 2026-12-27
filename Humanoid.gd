extends Node3D


var legs := []
var arms := []
var speed := 0.0
var phase := 0.0
var lock := 0.0
var current := ""


func setup(_scene: PackedScene, jersey: Color) -> void:
        var skin: Color = [Color("8d5524"), Color("c68642"), Color("5c3317"), Color("e0ac69")].pick_random()
        var shorts := jersey.darkened(0.55)
        _part(self, 0.21, 0.65, Vector3(0, 1.22, 0), jersey)
        _part(self, 0.2, 0.4, Vector3(0, 0.92, 0), shorts)
        _part(self, 0.14, 0.3, Vector3(0, 1.68, 0), skin)
        _part(self, 0.145, 0.29, Vector3(0, 1.75, 0.04), Color(0.05, 0.03, 0.02))
        for s in [-1.0, 1.0]:
                   var hip := _pivot(self, Vector3(s * 0.12, 0.9, 0))
                   _part(hip, 0.09, 0.46, Vector3(0, -0.2, 0), shorts)
                   var knee := _pivot(hip, Vector3(0, -0.42, 0))
                   _part(knee, 0.07, 0.46, Vector3(0, -0.2, 0), jersey)
                   _part(knee, 0.08, 0.16, Vector3(0, -0.41, -0.07), Color.BLACK).rotation.x = PI / 2
                   legs.append([hip, knee])
                   var arm := _pivot(self, Vector3(s * 0.28, 1.45, 0))
                   _part(arm, 0.075, 0.3, Vector3(0, -0.12, 0), jersey)
                   _part(arm, 0.055, 0.4, Vector3(0, -0.4, 0), skin)
                   arms.append(arm)


func _pivot(parent: Node3D, pos: Vector3) -> Node3D:
        var n := Node3D.new()
        n.position = pos
        parent.add_child(n)
        return n


func _part(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
        var mesh := CapsuleMesh.new()
        mesh.radius = radius
        mesh.height = height
        mesh.radial_segments = 8
        mesh.rings = 3
        var mat := StandardMaterial3D.new()
        mat.albedo_color = color
        mesh.material = mat
        var inst := MeshInstance3D.new()
        inst.mesh = mesh
        inst.position = pos
        parent.add_child(inst)
        return inst


func locomote(value: float, _sprinting: bool) -> void:
        speed = value


func action(n: String) -> void:
        current = n
        lock = 0.7 if n == "Tackle" else 0.35


func _process(delta: float) -> void:
        lock -= delta
          phase += delta * speed * 1.7
          var amount := clampf(speed / 7.0, 0.0, 1.0)
          for i in 2:
                   var s := sin(phase + PI * i)
                   legs[i][0].rotation.x = s * 0.9 * amount
                   legs[i][1].rotation.x = -(0.2 + maxf(-s, 0.0) * 1.3) * amount
                   arms[i].rotation.x = -s * 0.8 * amount
          rotation.x = 1.2 if lock > 0.0 and current == "Tackle" else 0.0
          if lock > 0.0 and current != "Tackle":
                   legs[1][0].rotation.x = lerpf(1.4, -0.8, lock / 0.35)
