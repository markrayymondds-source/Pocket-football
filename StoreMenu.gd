extends Control


signal closed


var balance := Label.new()
var buttons := {}


func _ready() -> void:
        set_anchors_preset(Control.PRESET_FULL_RECT)
        var center := CenterContainer.new()
        center.set_anchors_preset(Control.PRESET_FULL_RECT)
        add_child(center)
        var list := VBoxContainer.new()
        list.custom_minimum_size.x = 520
        list.add_theme_constant_override("separation", 16)
        center.add_child(list)
        balance.add_theme_font_size_override("font_size", 36)
        list.add_child(balance)
        for tier in GameData.PACKS:
                   var p: Dictionary = GameData.PACKS[tier]
                   buttons[tier] = _button(list, "%s Pack   (%d-%d)   %d Coins" % [tier, p.low, p.high, p.cost],
_buy.bind(tier))
        _button(list, "Back", func(): closed.emit())
        _refresh()


func _button(parent: Node, text: String, action: Callable) -> Button:
        var b := Button.new()
        b.text = text
        b.custom_minimum_size.y = 72
        b.add_theme_font_size_override("font_size", 26)
        b.pressed.connect(action)
        parent.add_child(b)
        return b


func _refresh() -> void:
        balance.text = "Coins: %d" % GameData.coins
        for tier in buttons:
                   buttons[tier].disabled = GameData.coins < GameData.PACKS[tier].cost


func _buy(tier: String) -> void:
        var s := GameData.buy_pack(tier)
        if s:
                   _refresh()
                   _reveal(s)


func _reveal(s: PlayerStats) -> void:
        var shade := ColorRect.new()
        shade.color = Color(0, 0, 0, 0.85)
        shade.set_anchors_preset(Control.PRESET_FULL_RECT)
        add_child(shade)
        var center := CenterContainer.new()
        center.set_anchors_preset(Control.PRESET_FULL_RECT)
        shade.add_child(center)
        var card := PanelContainer.new()
        card.custom_minimum_size = Vector2(340, 460)
        center.add_child(card)
        var list := VBoxContainer.new()
        list.alignment = BoxContainer.ALIGNMENT_CENTER
         card.add_child(list)
         var stats := "PAC %d     SHO %d\nPAS %d   DRI %d" % [s.pace, s.shooting, s.passing, s.dribbling]
         if s.position == "GK":
                 stats = "GK %d" % s.rating
         for row in [[str(s.rating), 80], [s.position, 32], [s.player_name, 36], [stats, 26]]:
                 var label := Label.new()
                 label.text = row[0]
                 label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
                 label.add_theme_font_size_override("font_size", row[1])
                 list.add_child(label)
         _button(list, "Continue", shade.queue_free)
         card.modulate = Color(1.0, 0.85, 0.3, 0.0)
         create_tween().tween_property(card, "modulate:a", 1.0, 0.6)
