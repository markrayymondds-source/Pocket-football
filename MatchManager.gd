extends Node3D


const HALF_SECONDS := 180.0


var ball: RigidBody3D
var hud: CanvasLayer
var ai: Node
var rig: Node3D
var score_label := Label.new()
var score := {"Home": 0, "Away": 0}
var clock := 0.0
var half := 1
var wait := 0.0
var next_kickoff := -1
var last_team := 0
var over := false


func _ready() -> void:
        var stadium = load("res://scenes/Stadium.tscn").instantiate()
        add_child(stadium)
        stadium.goal_scored.connect(_on_goal)
        ball = load("res://scenes/Ball.tscn").instantiate()
        add_child(ball)
        hud = load("res://scripts/TouchControls.gd").new()
        add_child(hud)
        var keepers := []
        for team in 2:
                   var keeper = load("res://scripts/Goalkeeper.gd").new()
                   keeper.team = team
                   keeper.ball = ball
                   add_child(keeper)
                   keepers.append(keeper)
        ai = load("res://scripts/AIManager.gd").new()
        add_child(ai)
        ai.setup(ball, hud, keepers)
        rig = load("res://scripts/CameraRig.gd").new()
        rig.ball = ball
        add_child(rig)
        var layer := CanvasLayer.new()
        add_child(layer)
        score_label.position = Vector2(32, 24)
        score_label.add_theme_font_size_override("font_size", 32)
        layer.add_child(score_label)
        hud.any_pressed.connect(func():
                   if over:
                          get_tree().reload_current_scene())
        kickoff(0)


func kickoff(team: int) -> void:
        ai.reset_positions()
        var taker = ai.teams[team][8]
        taker.global_position = Vector3(-0.6 if team == 0 else 0.6, 0, 0)
        ball.reset(Vector3(0, ball.RADIUS, 0))
        ball.holder = taker
        wait = 1.5


func _on_goal(team_name: String) -> void:
        if wait > 0.0 or over:
                return
        score[team_name] += 1
        next_kickoff = 1 if team_name == "Home" else 0
        wait = 2.5


func _check_out() -> void:
        var b := ball.global_position
        var wide := absf(b.z) > 34.2
        var behind := absf(b.x) > 52.7 and (absf(b.z) > 3.66 or b.y > 2.44)
        if not (wide or behind):
                return
        var team := 1 - last_team
        var spot := Vector3(clampf(b.x, -51, 51), ball.RADIUS, clampf(b.z, -33.5, 33.5))
        var taker: CharacterBody3D = null
        if behind:
                var defender := 0 if b.x < 0 else 1
                if last_team == defender:     # corner
                          team = 1 - defender
                          spot = Vector3(signf(b.x) * 52.0, ball.RADIUS, signf(b.z) * 33.5)
                else:    # goal kick
                          team = defender
                          spot = Vector3(signf(b.x) * 47.0, ball.RADIUS, 0)
                          taker = ai.keepers[team]
        if taker == null:
                taker = ai.closest(ai.teams[team], spot)
        ball.reset(spot)
        taker.global_position = Vector3(spot.x, 0, spot.z)
        taker.facing = -Vector3(spot.x, 0, spot.z).normalized()
        ball.holder = taker
        wait = 1.0


func _physics_process(delta: float) -> void:
        if ball.holder:
                last_team = ball.holder.team
        hud.set_attack(ball.holder != null and ball.holder.team == 0)
        rig.active_player = ai.active
        var seconds := int(clock / HALF_SECONDS * 2700.0) + (half - 1) * 2700
        score_label.text = "Home %d - %d Away     %02d:%02d%s" % [score.Home, score.Away, seconds / 60, seconds % 60,
"   FULL TIME - tap" if over else ""]
        ai.frozen = over or wait > 0.0
        if over:
                return
        if wait > 0.0:
                wait -= delta
                if wait <= 0.0 and next_kickoff >= 0:
                          kickoff(next_kickoff)
                          next_kickoff = -1
                return
        clock += delta
        _check_out()
        if clock >= HALF_SECONDS:
                if half == 1:
                          half = 2
                          clock = 0.0
                          kickoff(1)
                else:
                          clock = HALF_SECONDS
                          over = true
