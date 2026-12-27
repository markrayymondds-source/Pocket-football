extends Control


var page: Control


func _ready() -> void:
        set_anchors_preset(Control.PRESET_FULL_RECT)
        var bg := ColorRect.new()
        bg.color = Color(0.04, 0.06, 0.1)
        bg.set_anchors_preset(Control.PRESET_FULL_RECT)
        add_child(bg)
        show_home()


func _new_page() -> VBoxContainer:
        if page:
                  page.queue_free()
        page = CenterContainer.new()
        page.set_anchors_preset(Control.PRESET_FULL_RECT)
        add_child(page)
        var list := VBoxContainer.new()
        list.custom_minimum_size.x = 460
        list.add_theme_constant_override("separation", 14)
        page.add_child(list)
        return list


func _button(parent: Node, text: String, action: Callable) -> void:
        var b := Button.new()
        b.text = text
        b.custom_minimum_size.y = 68
        b.add_theme_font_size_override("font_size", 28)
        b.pressed.connect(action)
        parent.add_child(b)


func _option(parent: Node, items: Array, selected: int, action: Callable) -> void:
        var o := OptionButton.new()
        o.custom_minimum_size.y = 56
        for item in items:
                  o.add_item(item)
        o.select(selected)
        o.item_selected.connect(action)
        parent.add_child(o)


func show_home() -> void:
        var list := _new_page()
        var title := Label.new()
        title.text = "POCKET FOOTBALL"
        title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        title.add_theme_font_size_override("font_size", 48)
        list.add_child(title)
        _button(list, "Kick Off", show_setup)
        _button(list, "My Squad", show_squad)
        _button(list, "Quick Match", start)


func show_setup() -> void:
        var list := _new_page()
        var names := GameData.TEAMS.map(func(t): return "%s (%d)" % [t.name, t.rating])
        _option(list, names.map(func(n): return "Home: " + n), GameData.home_index, func(i): GameData.home_index =
i)
        _option(list, names.map(func(n): return "Away: " + n), GameData.away_index, func(i): GameData.away_index =
 i)
         _option(list, ["Home kit: primary", "Home kit: alternate"], GameData.home_kit, func(i): GameData.home_kit =
 i)
         var lengths := [60.0, 180.0, 300.0]
         _option(list, ["1 min halves", "3 min halves", "5 min halves"], lengths.find(GameData.half_seconds),
                 func(i): GameData.half_seconds = lengths[i])
         _button(list, "Start Match", start)
         _button(list, "Back", show_home)


 func show_squad() -> void:
         if page:
                 page.queue_free()
         page = load("res://scripts/SquadMenu.gd").new()
         page.closed.connect(show_home)
         add_child(page)


 func start() -> void:
         get_tree().change_scene_to_file("res://scenes/MainMatch.tscn")
