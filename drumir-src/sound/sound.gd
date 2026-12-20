extends Node

const RIVER: AudioStreamOggVorbis = preload("res://sound/river.ogg")
const EFFECTS := {
    "crystal": preload("res://sound/crystal.wav"),
    "thrust": preload("res://sound/thrust.wav"),
    "rune": preload("res://sound/rune.wav"),
    "chime": preload("res://sound/chime.wav"),
    "signal": preload("res://sound/signal.wav"),
    "reply": preload("res://sound/reply.wav"),
    "swing": preload("res://sound/swing.wav"),
    "heavy": preload("res://sound/heavy.wav"),
    "hit": preload("res://sound/hit.wav"),
    "hurt": preload("res://sound/hurt.wav"),
    "parry": preload("res://sound/parry.wav"),
    "roll": preload("res://sound/roll.wav"),
    "echo": preload("res://sound/echo.wav"),
    "arrow": preload("res://sound/arrow.wav"),
    "death": preload("res://sound/death.wav"),
    "win": preload("res://sound/win.wav"),
    "loot": preload("res://sound/loot.wav"),
    "step": preload("res://sound/step.wav"),
    "boss": preload("res://sound/boss.wav"),
    "ui": preload("res://sound/ui.wav"),
    "heal": preload("res://sound/heal.wav")
}
const GAIN_DB := {
    "crystal": -10.0, "thrust": -8.0, "rune": -5.0, "chime": -11.0,
    "signal": -4.0, "reply": -3.5,
    "swing": -8.0, "heavy": -6.0, "hit": -6.0, "hurt": -8.0,
    "parry": -7.0, "roll": -11.0, "echo": -9.0, "arrow": -9.0,
    "death": -10.0, "win": -11.0, "loot": -14.0, "step": -22.0,
    "boss": -10.0, "ui": -17.0, "heal": -12.0
}

var _enabled := true
var _music := AudioStreamPlayer.new()
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _last_played: Dictionary = {}
var _random := RandomNumberGenerator.new()


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_PAUSABLE
    _random.randomize()
    add_child(_music)
    var loop_track := RIVER.duplicate() as AudioStreamOggVorbis
    loop_track.loop = true
    _music.stream = loop_track
    _music.volume_db = -5.0
    if _enabled:
        _music.play()
    for i in range(12):
        var player := AudioStreamPlayer.new()
        add_child(player)
        _voices.append(player)


func play(cue: String) -> void:
    if not _enabled or _voices.is_empty() or not EFFECTS.has(cue) or get_tree().paused:
        return
    var now := Time.get_ticks_msec()
    var gap := 145 if cue == "step" else 52
    if now - int(_last_played.get(cue, -1000)) < gap:
        return
    _last_played[cue] = now
    var voice := _voices[_next_voice]
    _next_voice = (_next_voice + 1) % _voices.size()
    voice.stream = EFFECTS[cue]
    voice.volume_db = GAIN_DB[cue]
    if cue in ["thrust", "rune", "swing", "heavy", "hit", "roll", "arrow", "step", "hurt", "parry"]:
        voice.pitch_scale = _random.randf_range(0.92, 1.09)
    else:
        voice.pitch_scale = 1.0
    voice.play()


func set_enabled(value: bool) -> void:
    if _enabled == value:
        return
    _enabled = value
    if not is_node_ready():
        return
    if value:
        _music.play()
    else:
        _music.stop()
        for voice in _voices:
            voice.stop()


func _exit_tree() -> void:
    set_enabled(false)
