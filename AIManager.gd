extends Node


const SHAPE := [Vector2(-34, -24), Vector2(-36, -8), Vector2(-36, 8), Vector2(-34, 24),
	Vector2(-20, 0), Vector2(-12, -14), Vector2(-12, 14),
	Vector2(-4, -24), Vector2(-1, 0), Vector2(-4, 24)]


var ball: RigidBody3D
var keepers: Array = []
var teams: Array = [[], []]
var active: CharacterBody3D
var stick := Vector2.ZERO
var sprint := false
var press := false
var frozen := true
var stun := {}
var switch_wait := 0.0
var marker := MeshInstance3D.new()


func setup(ball_node: RigidBody3D, hud: CanvasLayer, keeper_nodes: Array) -> void:
        ball = ball_node
        keepers = keeper_nodes
        var scene: PackedScene = load("res://scenes/Player.tscn")
        for team in 2:
                 for i in 10:
                           var p = scene.instantiate()
                           p.team = team
                           add_child(p)
                           teams[team].append(p)
        active = teams[0][8]
        var box := BoxMesh.new()
        box.size = Vector3(0.5, 0.15, 0.5)
        marker.mesh = box
        add_child(marker)
        hud.move_input.connect(func(d: Vector2): stick = d)
        hud.sprint_toggled.connect(func(on: bool): sprint = on)
        hud.press_toggled.connect(func(on: bool): press = on)
        hud.pass_pressed.connect(_user_pass)
        hud.through_pressed.connect(_user_through)
        hud.shoot_pressed.connect(_user_shoot)
        hud.tackle_pressed.connect(func(): tackle(active, false))
        hud.slide_pressed.connect(func(): tackle(active, true))


func _can_act() -> bool:
        return not frozen and ball.holder == active


func _user_pass(power: float) -> void:
        if _can_act():
                 active.pass_ball()
                 ball.linear_velocity *= lerpf(0.8, 1.25, power)


func _user_through(power: float) -> void:
        if _can_act():
                 pass_ahead(active, 6.0 + power * 8.0, power > 0.7)


func _user_shoot(power: float) -> void:
        if _can_act():
                 active.shoot(power, sprint)
func pass_ahead(p: CharacterBody3D, lead: float, lob: bool) -> void:
        var dir := 1.0 if p.team == 0 else -1.0
        var best: Node3D = null
        var best_score := -INF
        for mate in teams[p.team]:
                  if mate == p:
                           continue
                  var to: Vector3 = mate.global_position - p.global_position
                  var score: float = p.facing.dot(to.normalized()) * 20.0 + to.x * dir * 0.5 - absf(to.length() -
18.0)
                  if score > best_score:
                           best = mate
                           best_score = score
        var d: Vector3 = best.global_position + Vector3(lead * dir, 0, 0) - p.global_position
        d.y = 0
        var shot := d.normalized() * clampf(d.length() * 0.8 + 6.0, 9.0, 26.0)
        if lob:
                  shot.y = 6.0
        ball.kick(shot * ball.mass, 1.5 if lob else 0.0)


func tackle(p: CharacterBody3D, sliding: bool) -> void:
        if frozen or stun.get(p, 0.0) > 0.0:
                  return
        if sliding:
                  p.velocity = p.facing * 12.0
                  p.visual.rotation.x = 1.2
                  stun[p] = 0.7
        var victim = ball.holder
        if victim == null or victim.team == p.team or victim in keepers:
                  return
        if p.global_position.distance_to(victim.global_position) < (2.8 if sliding else 1.6):
                  if randf() < (0.75 if sliding else 0.55):
                           ball.holder = p
                           ball.cooldown = 0.35
                           stun[victim] = 0.8
                  elif not sliding:
                           stun[p] = 0.5


func anchor(team: int, i: int) -> Vector3:
        var dir := 1.0 if team == 0 else -1.0
        var b := ball.global_position
        var s: Vector2 = SHAPE[i]
        return Vector3(clampf(s.x * dir + b.x * 0.6, -48, 48), 0, clampf(s.y * dir + b.z * 0.3, -32, 32))


func closest(list: Array, pos: Vector3, skip: Node = null) -> CharacterBody3D:
        var best: CharacterBody3D = null
        for p in list:
                  if p != skip and (best == null or p.global_position.distance_squared_to(pos) <
best.global_position.distance_squared_to(pos)):
                           best = p
        return best


func reset_positions() -> void:
        for team in 2:
                  var dir := 1.0 if team == 0 else -1.0
                  for i in 10:
                           var p = teams[team][i]
                           p.global_position = Vector3(minf(SHAPE[i].x, -2.0) * dir, 0, SHAPE[i].y * dir)
                           p.velocity = Vector3.ZERO
                         p.move_input = Vector2.ZERO
                         p.facing = Vector3(dir, 0, 0)
                         p.visual.rotation.x = 0.0
                keepers[team].global_position = Vector3(-51.5 * dir, 0, 0)
                keepers[team].velocity = Vector3.ZERO
                keepers[team].dive = 0.0
        stun.clear()
        active = teams[0][8]


func _auto_switch(delta: float) -> void:
        switch_wait -= delta
        if ball.holder in teams[0]:
                active = ball.holder
                return
        var spot := ball.global_position + ball.linear_velocity * 0.4
        var best := closest(teams[0], spot)
        if switch_wait <= 0.0 and best.global_position.distance_to(spot) + 2.0 <
active.global_position.distance_to(spot):
                active = best
                switch_wait = 0.6


func _physics_process(delta: float) -> void:
        if ball == null:
                return
        for p in stun.keys():
                stun[p] -= delta
                if stun[p] <= 0.0:
                         p.visual.rotation.x = 0.0
                         stun.erase(p)
        _auto_switch(delta)
        marker.global_position = active.global_position + Vector3.UP * 2.4
        var holder = ball.holder
        for team in 2:
                var goal := Vector3(52.5 if team == 0 else -52.5, 0, 0)
                var chaser := closest(teams[team], ball.global_position)
                var helper := closest(teams[0], ball.global_position, active) if team == 0 and press else null
                for i in 10:
                         var p = teams[team][i]
                         p.sprint_input = false
                         if frozen or stun.has(p):
                                p.move_input = Vector2.ZERO
                                continue
                         if p == active:
                                p.move_input = stick
                                p.sprint_input = sprint or (holder != p and stick.length() > 0.95)
                                continue
                         var target := anchor(team, i)
                         if holder == p:    # on the ball
                                target = goal
                                if p.global_position.distance_to(goal) < 22.0:    # SHOOT_ON_SIGHT
                                           p.shoot(randf_range(0.35, 0.7))
                                else:
                                           var foe := closest(teams[1 - team], p.global_position)
                                           if foe.global_position.distance_to(p.global_position) < 3.0 and randf() <
delta * 3.0:
                                                  pass_ahead(p, 3.0, false)
                         elif p == helper or (p == chaser and (holder == null or holder.team != team)):   # PRESS_BALL
                                target = ball.global_position
                                p.sprint_input = true
                                if holder and randf() < delta * 1.5:
                                         tackle(p, false)
                         elif holder and holder.team == team:   # SUPPORT_RUN
                                target.x = clampf(target.x + (10.0 if team == 0 else -10.0), -48, 48)
                         elif holder:   # MARK_OPPONENT
                                var mark := closest(teams[1 - team], target)
                                if mark.global_position.distance_to(target) < 12.0:
                                         target = mark.global_position.lerp(Vector3(-goal.x, 0, 0), 0.08)
                         var to: Vector3 = target - p.global_position
                         p.move_input = Vector2(to.x, to.z).normalized() * minf(Vector2(to.x, to.z).length() / 3.0,
 1.0)
