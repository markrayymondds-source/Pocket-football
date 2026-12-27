extends Control


signal closed


func _ready() -> void:
        set_anchors_preset(Control.PRESET_FULL_RECT)
        _rebuild()


func _rebuild() -> void:
        for child in get_children():
                  child.queue_free()
        var center := CenterContainer.new()
        center.set_anchors_preset(Control.PRESET_FULL_RECT)
        add_child(center)
        var list := VBoxContainer.new()
        list.add_theme_constant_override("separation", 14)
        center.add_child(list)
        _label(list, "CHAMPIONS CUP       Trophies: %d      Coins: %d" % [GameData.trophies, GameData.coins], 32)
        var cup: Dictionary = GameData.cup
        if not cup.is_empty():
                  var columns := HBoxContainer.new()
                  columns.add_theme_constant_override("separation", 40)
                  list.add_child(columns)
                  var titles := ["Quarter-Finals", "Semi-Finals", "Final", "Champion"]
                  for r in cup.rounds.size():
                           var column := VBoxContainer.new()
                           column.alignment = BoxContainer.ALIGNMENT_CENTER
                           columns.add_child(column)
                           _label(column, titles[r], 26)
                           var ids: Array = cup.rounds[r]
                           for i in ids.size():
                                  var mark := "> " if ids[i] == cup.player else ""
                                  _label(column, mark + GameData.TEAMS[ids[i]].name, 22)
                                  if i % 2 == 1:
                                            _label(column, " ", 12)
                  if cup.state == "active":
                           _button(list, "Play Next Match", _play)
                  elif cup.state == "out":
                           _label(list, "Knocked out", 28)
                  else:
                           _label(list, "You are the champions!", 28)
        _button(list, "New Cup with " + GameData.team(0).name, func():
                  GameData.new_cup()
                  _rebuild())
        _button(list, "Back", func(): closed.emit())


func _label(parent: Node, text: String, font: int) -> void:
        var label := Label.new()
        label.text = text
        label.add_theme_font_size_override("font_size", font)
        parent.add_child(label)


func _button(parent: Node, text: String, action: Callable) -> void:
        var b := Button.new()
        b.text = text
        b.custom_minimum_size.y = 58
        b.pressed.connect(action)
        parent.add_child(b)
 func _play() -> void:
         var cup: Dictionary = GameData.cup
         var ids: Array = cup.rounds.back()
         var at := ids.find(cup.player)
         GameData.home_index = cup.player
         GameData.away_index = ids[at ^ 1]    # the other team in the pair
         GameData.tournament_match = true
         GameData.save_data()
         get_tree().change_scene_to_file("res://scenes/MainMatch.tscn")
