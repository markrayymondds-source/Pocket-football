extends Node


const RATE := 22050.0
var sounds := {}
var players: Array[AudioStreamPlayer] = []
var next := 0


func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS
        for i in 4:
                   var p := AudioStreamPlayer.new()
                   var stream := AudioStreamGenerator.new()
                   stream.mix_rate = RATE
                   stream.buffer_length = 2.6
                   p.stream = stream
                   add_child(p)
                   players.append(p)
        for id in ["kick", "post", "whistle", "final", "crowd"]:
                   sounds[id] = _synth(id)


func _synth(id: String) -> PackedVector2Array:
        var length: float = {"kick": 0.12, "post": 0.6, "whistle": 0.45, "final": 1.6, "crowd": 2.4}[id]
        var data := PackedVector2Array()
        var low := 0.0
        for i in int(length * RATE):
                   var t := i / RATE
                   var noise := randf_range(-1.0, 1.0)
                   var s := 0.0
                   match id:
                          "kick":
                                    s = (sin(TAU * (140.0 - 300.0 * t) * t) + noise * 0.4) * exp(-35.0 * t) * 0.7
                          "post":
                                    s = (sin(TAU * 520.0 * t) + 0.6 * sin(TAU * 1330.0 * t)) * exp(-7.0 * t) * 0.35
                          "whistle", "final":
                                    var on := id == "whistle" or fmod(t, 0.55) < 0.4
                                    s = sin(TAU * 2800.0 * t + 2.0 * sin(TAU * 35.0 * t)) * (0.3 if on else 0.0)
                          "crowd":
                                    low = lerpf(low, noise, 0.15)
                                    s = low * sin(PI * t / length) * 0.9
                   data.append(Vector2(s, s))
        return data


func play(id: String) -> void:
        var p := players[next]
        next = (next + 1) % players.size()
        p.stop()
        p.play()
        var playback: AudioStreamGeneratorPlayback = p.get_stream_playback()
        playback.push_buffer(sounds[id])
