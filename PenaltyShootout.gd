extends Node


signal finished(winner: int)


var host: Node3D
var turn := 0
var taken := [0, 0]
var scored := [0, 0]
var phase := "aim"
var timer := 0.0
var aim := 0.0
var kicker: CharacterBody3D


func _ready() -> void:
        host.ai.reset_positions()
        host.ai.frozen = true
        host.ai.set_physics_process(false)
        host.hud.move_input.connect(func(d: Vector2): aim = d.y)
        host.hud.shoot_pressed.connect(func(power: float):
                   if phase == "aim" and turn == 0:
                          kicker.shoot(power))
        host.ball.kicked.connect(func():
                   if phase == "aim":
                          phase = "flight"
                          timer = 0.0)
        host.stadium.goal_scored.connect(func(_name: String): _resolve(true))
        for keeper in host.ai.keepers:
                   keeper.parried.connect(func(_side: int): _resolve(false))
        _setup_kick()


func _setup_kick() -> void:
        var dir := 1.0 if turn == 0 else -1.0
        for team in 2:
                   for i in 10:
                          var p = host.ai.teams[team][i]
                          p.global_position = Vector3(-4.0 if team == 0 else 4.0, 0, i * 1.5 - 7.0)
                          p.velocity = Vector3.ZERO
                          p.move_input = Vector2.ZERO
                          p.sprint_input = false
        for keeper in host.ai.keepers:
                   keeper.global_position = Vector3(-51.5 if keeper.team == 0 else 51.5, 0, 0)
                   keeper.velocity = Vector3.ZERO
                   keeper.dive = 0.0
                   keeper.held = 0.0
                   keeper.seen = 0.0
                   keeper.visual.rotation.x = 0.0
        kicker = host.ai.teams[turn][posmod(8 - taken[turn], 10)]
        var spot := Vector3(41.5 * dir, host.ball.RADIUS, 0)
        kicker.facing = Vector3(dir, 0, 0)
        kicker.global_position = Vector3(spot.x - 0.6 * dir, 0, 0)
        host.ball.reset(spot)
        host.ball.cooldown = 0.0
        host.ball.holder = kicker
        host.ai.active = kicker
        host.rig.active_player = kicker
        host.hud.set_attack(turn == 0)
        phase = "aim"
        timer = 0.0
          _show()
          host.audio.play("whistle")


  func _show() -> void:
          var prompt := "Aim with stick, hold Shoot" if turn == 0 else "Opponent's kick"
          host.score_label.text = "PENALTIES       %s %d - %d %s\n%s" % [GameData.team(0).name, scored[0], scored[1],
  GameData.team(1).name, prompt]


  func _resolve(goal: bool) -> void:
          if phase != "flight":
                    return
          phase = "pause"
          timer = 0.0
          taken[turn] += 1
          if goal:
                    scored[turn] += 1
                    host.audio.play("crowd")
          _show()


  func _decided() -> bool:
          if maxi(taken[0], taken[1]) > 5:
                    return taken[0] == taken[1] and scored[0] != scored[1]
          return scored[0] > scored[1] + 5 - taken[1] or scored[1] > scored[0] + 5 - taken[0]


  func _physics_process(delta: float) -> void:
          timer += delta
          if phase == "aim":
                    if turn == 0:
                             kicker.facing = Vector3(1, 0, aim * 0.5).normalized()
                    elif timer > 1.5:
                             kicker.facing = Vector3(-1, 0, randf_range(-0.55, 0.55)).normalized()
                             kicker.shoot(randf_range(0.35, 0.75))
          elif phase == "flight":
                    if host.ball.holder == host.ai.keepers[1 - turn] or timer > 2.5 \
                                     or host.stadium.out_of_bounds(host.ball.global_position) != "":
                             _resolve(false)
          elif timer > 1.2:
                    if _decided():
                             set_physics_process(false)
                             finished.emit(0 if scored[0] > scored[1] else 1)
                    else:
                             turn = 1 - turn
                             _setup_kick()
