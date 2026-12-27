extends RigidBody3D


const RADIUS := 0.11
const DRAG := 0.006
const MAGNUS := 0.01
const ROLL_DECEL := 0.9


var holder: Node3D = null
var spin := Vector3.ZERO
var cooldown := 0.0


func _ready() -> void:
        add_to_group("ball")
        mass = 0.43
        collision_layer = 4
        collision_mask = 1
        continuous_cd = true
        can_sleep = false
        linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
        linear_damp = 0.0
        angular_damp = 1.0


        var mat := PhysicsMaterial.new()
        mat.bounce = 0.6
        mat.friction = 0.6
        physics_material_override = mat


        var shape := SphereShape3D.new()
        shape.radius = RADIUS
        var col := CollisionShape3D.new()
        col.shape = shape
        add_child(col)


        _sphere(RADIUS, Vector3.ZERO, Color.WHITE)
        var p := 1.618
        for a in [-1.0, 1.0]:
                for b in [-p, p]:
                           for v in [Vector3(0, a, b), Vector3(a, b, 0), Vector3(b, 0, a)]:
                                  _sphere(0.035, v.normalized() * 0.085, Color.BLACK)


func _sphere(r: float, pos: Vector3, color: Color) -> void:
        var mesh := SphereMesh.new()
        mesh.radius = r
        mesh.height = r * 2.0
        mesh.radial_segments = 12
        mesh.rings = 6
        var mat := StandardMaterial3D.new()
        mat.albedo_color = color
        mesh.material = mat
        var inst := MeshInstance3D.new()
        inst.mesh = mesh
        inst.position = pos
        add_child(inst)


func kick(impulse: Vector3, curve: float = 0.0) -> void:
        holder = null
        cooldown = 0.35
        linear_velocity = impulse / mass
         spin = Vector3.UP * curve


 func reset(pos: Vector3) -> void:
         holder = null
         spin = Vector3.ZERO
         linear_velocity = Vector3.ZERO
         angular_velocity = Vector3.ZERO
         global_position = pos


 func _physics_process(delta: float) -> void:
         cooldown -= delta
         if holder:
                  return
         var v := linear_velocity
         apply_central_force(-v * v.length() * DRAG + spin.cross(v) * MAGNUS)
         spin *= maxf(0.0, 1.0 - 0.6 * delta)
         if global_position.y < RADIUS + 0.03:
                  var flat := Vector3(v.x, 0, v.z)
                  apply_central_force(-flat.limit_length(1.0) * ROLL_DECEL * mass)
