extends Control


signal closed


var board := Control.new()
var selected := -1    # 0-10 starters, 11+ reserves


func _ready() -> void:
        set_anchors_preset(Control.PRESET_FULL_RECT)
        board.size = Vector2(1280, 720)
        add_child(board)
        _rebuild()


func _process(_delta: float) -> void:
        board.position = (size - board.size) * 0.5


func _card(i: int, slot: String) -> Button:
        var s := _player(i)
        var card := Button.new()
        card.text = "%d    %s\n%s\nPAC %d SHO %d\nPAS %d DRI %d" % [s.rating, slot, s.player_name, s.pace, s.shooting,
s.passing, s.dribbling]
        card.add_theme_font_size_override("font_size", 14)
        card.custom_minimum_size = Vector2(125, 100)
        card.modulate = Color.YELLOW if i == selected else Color.WHITE
        card.pressed.connect(_tap.bind(i))
        return card


func _rebuild() -> void:
        for child in board.get_children():
                  child.queue_free()
        var pitch := ColorRect.new()
        pitch.color = Color(0.08, 0.35, 0.15)
        pitch.position = Vector2(20, 90)
        pitch.size = Vector2(1240, 470)
        board.add_child(pitch)
        var back := Button.new()
        back.text = "Back"
        back.position = Vector2(20, 20)
        back.size = Vector2(150, 56)
        back.pressed.connect(func(): closed.emit())
        board.add_child(back)
        var picker := OptionButton.new()
        picker.position = Vector2(200, 20)
        picker.size = Vector2(220, 56)
        var names: Array = GameData.FORMATIONS.keys()
        for n in names:
                  picker.add_item(n)
        picker.select(names.find(GameData.formation))
        picker.item_selected.connect(func(i):
                  GameData.formation = names[i]
                  GameData.save_data()
                  _rebuild())
        board.add_child(picker)
        var slots := GameData.slot_names()
        for i in 11:
                  var card := _card(i, slots[i])
                  var center := Vector2(100, 325)
                  if i > 0:
                         var xy := GameData.shape(0, i - 1)
                         center = Vector2(280 + (xy.x + 36) * 25, 325 + xy.y * 7.5)
                 card.position = center - Vector2(62, 50)
                 board.add_child(card)
         var scroll := ScrollContainer.new()
         scroll.position = Vector2(20, 575)
         scroll.size = Vector2(1240, 130)
         board.add_child(scroll)
         var bench := HBoxContainer.new()
         scroll.add_child(bench)
         if GameData.reserve_players.is_empty():
                 var hint := Label.new()
                 hint.text = "No reserves yet. Open packs in the Store."
                 bench.add_child(hint)
         for i in GameData.reserve_players.size():
                 bench.add_child(_card(11 + i, GameData.reserve_players[i].position))


 func _player(i: int) -> PlayerStats:
         return GameData.roster[i] if i < 11 else GameData.reserve_players[i - 11]


 func _put(i: int, s: PlayerStats) -> void:
         if i < 11:
                 GameData.roster[i] = s
         else:
                 GameData.reserve_players[i - 11] = s


 func _tap(i: int) -> void:
         if selected == -1:
                 selected = i
         else:
                 var first := _player(selected)
                 var second := _player(i)
                 _put(selected, second)
                 _put(i, first)
                 selected = -1
                 GameData.save_data()
         _rebuild()
