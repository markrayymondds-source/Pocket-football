extends CanvasLayer


signal move_input(dir: Vector2)
signal pass_pressed(power: float)
signal through_pressed(power: float)
signal shoot_pressed(power: float)
signal sprint_toggled(active: bool)
signal press_toggled(active: bool)
signal tackle_pressed
signal slide_pressed
signal any_pressed


const ATTACK := ["pass", "through", "shoot", "sprint"]
const DEFEND := ["press", "sprint", "slide", "tackle"]


var attacking := false
var buttons: Array[Panel] = []
var fingers := {}    # finger -> {action, time}
var stick := -1
var origin := Vector2.ZERO
var base: Panel
var knob: Panel
var bar := ProgressBar.new()


func _ready() -> void:
        base = _circle(90, Color(1, 1, 1, 0.2))
        knob = _circle(40, Color(1, 1, 1, 0.6))
        base.hide()
        knob.hide()
        for i in 4:
                  var button := _circle(65, Color(0, 0, 0, 0.5))
                  var label := Label.new()
                  label.set_anchors_preset(Control.PRESET_FULL_RECT)
                  label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
                  label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
                  button.add_child(label)
                  buttons.append(button)
        bar.size = Vector2(300, 24)
        bar.max_value = 1.0
        bar.step = 0.01
        bar.show_percentage = false
        add_child(bar)
        _labels()


func _circle(radius: int, color: Color) -> Panel:
        var panel := Panel.new()
        panel.size = Vector2(radius, radius) * 2
        panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
        var style := StyleBoxFlat.new()
        style.bg_color = color
        style.set_corner_radius_all(radius)
        panel.add_theme_stylebox_override("panel", style)
        add_child(panel)
        return panel


func set_attack(value: bool) -> void:
        if value != attacking:
                  attacking = value
                _labels()


func _labels() -> void:
        var names := ATTACK if attacking else DEFEND
        for i in 4:
                buttons[i].get_child(0).text = names[i].capitalize()


func _process(delta: float) -> void:
        var screen := get_viewport().get_visible_rect().size
        var offsets := [Vector2(150, 200), Vector2(300, 260), Vector2(130, 360), Vector2(300, 110)]
        for i in 4:
                buttons[i].position = screen - offsets[i] - Vector2(65, 65)
        var charge := 0.0
        for data in fingers.values():
                data.time += delta
                if data.action in ["pass", "through", "shoot"]:
                          charge = maxf(charge, data.time)
        bar.visible = charge > 0.0
        bar.value = minf(charge, 1.0)
        bar.position = Vector2(screen.x * 0.5 - 150, screen.y - 60)


func _input(event: InputEvent) -> void:
        if event is InputEventScreenTouch:
                if event.pressed:
                          _touch_down(event.index, event.position)
                else:
                          _touch_up(event.index)
        elif event is InputEventScreenDrag and event.index == stick:
                var offset: Vector2 = (event.position - origin).limit_length(90)
                knob.position = origin + offset - knob.size * 0.5
                move_input.emit(offset / 90.0)


func _touch_down(index: int, pos: Vector2) -> void:
        any_pressed.emit()
        for i in 4:
                if pos.distance_to(buttons[i].position + Vector2(65, 65)) < 75:
                          var action: String = (ATTACK if attacking else DEFEND)[i]
                          fingers[index] = {"action": action, "time": 0.0}
                          match action:
                                   "sprint": sprint_toggled.emit(true)
                                   "press": press_toggled.emit(true)
                                   "tackle": tackle_pressed.emit()
                                   "slide": slide_pressed.emit()
                          return
        if pos.x < get_viewport().get_visible_rect().size.x * 0.5 and stick == -1:
                stick = index
                origin = pos
                base.position = pos - base.size * 0.5
                knob.position = pos - knob.size * 0.5
                base.show()
                knob.show()


func _touch_up(index: int) -> void:
        if index == stick:
                stick = -1
                base.hide()
                knob.hide()
                move_input.emit(Vector2.ZERO)
        elif fingers.has(index):
                    var data: Dictionary = fingers[index]
                    fingers.erase(index)
                    var power := clampf(data.time, 0.15, 1.0)
                    match data.action:
                             "pass": pass_pressed.emit(power)
                             "through": through_pressed.emit(power)
                             "shoot": shoot_pressed.emit(power)
                             "sprint": sprint_toggled.emit(false)
                             "press": press_toggled.emit(false)
