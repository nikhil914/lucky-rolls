extends Node
## Short synthesised tones and haptic pulses. Both respect the saved settings.

const MIX_RATE: int = 22050
const VOLUME_DB: float = -10.0
const PLAYERS: int = 8
## name: [start Hz, end Hz, seconds]
const TONES: Dictionary = {
	"tap": [720.0, 640.0, 0.05],
	"good": [520.0, 880.0, 0.12],
	"bad": [220.0, 140.0, 0.18],
	"win": [440.0, 1320.0, 0.45],
	"lose": [330.0, 110.0, 0.5],
	"coin": [990.0, 1480.0, 0.08],
	"hold": [620.0, 930.0, 0.06],
	"release": [760.0, 480.0, 0.06],
	"tick": [1500.0, 1250.0, 0.03],
	"step": [523.25, 523.25, 0.11],
	"bonk": [190.0, 120.0, 0.16],
	"knock": [180.0, 95.0, 0.05],
	"chip": [2100.0, 1700.0, 0.04],
}
## name: [pulse ms, amplitude 0..1, pulses, gap ms]. Short and crisp, never a long buzz.
const HAPTICS: Dictionary = {
	"tick": [12, 0.35, 1, 0],
	"select": [15, 0.5, 1, 0],
	"thud": [25, 0.8, 1, 0],
	"success": [12, 0.5, 3, 70],
	"error": [20, 0.7, 2, 90],
}
## Repeats of one sound drift up to this far in pitch, so a run of taps never sounds stuck.
const PITCH_JITTER: float = 0.03
const HAPTIC_MS: int = 25

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	for key: String in TONES:
		var t: Array = TONES[key]
		_streams[key] = _make_tone(float(t[0]), float(t[1]), float(t[2]))
	for i: int in PLAYERS:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.volume_db = VOLUME_DB
		add_child(p)
		_players.append(p)


func play(name: String, pitch: float = 1.0) -> void:
	if not Save.sound_on() or not _streams.has(name):
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[name]
	p.pitch_scale = clampf(pitch * randf_range(1.0 - PITCH_JITTER, 1.0 + PITCH_JITTER), 0.25, 4.0)
	p.play()


## Three steps at once: root, major third, fifth.
func chord(root: float = 1.0) -> void:
	for ratio: float in [1.0, 1.25, 1.5]:
		play("step", root * ratio)


func buzz(ms: int = HAPTIC_MS) -> void:
	if Save.haptics_on():
		Input.vibrate_handheld(mini(ms, 30), 0.6)


## Plays a named haptic pattern from HAPTICS.
func haptic(name: String) -> void:
	if not Save.haptics_on() or not HAPTICS.has(name):
		return
	var h: Array = HAPTICS[name]
	var ms: int = int(h[0])
	var amp: float = float(h[1])
	Input.vibrate_handheld(ms, amp)
	for k: int in range(1, int(h[2])):
		get_tree().create_timer(float(h[3]) * k / 1000.0).timeout.connect(func() -> void:
			if Save.haptics_on():
				Input.vibrate_handheld(ms, amp))


func _make_tone(from_hz: float, to_hz: float, seconds: float) -> AudioStreamWAV:
	var count: int = int(MIX_RATE * seconds)
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0
	for i: int in count:
		var k: float = float(i) / float(count)
		var hz: float = lerpf(from_hz, to_hz, k)
		phase += TAU * hz / MIX_RATE
		var env: float = minf(1.0, k * 40.0) * (1.0 - k)
		var s: float = (sin(phase) * 0.7 + signf(sin(phase)) * 0.15) * env
		bytes.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32000.0))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.data = bytes
	return wav
