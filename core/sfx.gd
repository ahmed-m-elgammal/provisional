class_name Sfx
extends Node
## Short synthesized SFX, no audio assets: each event is a tone generated in code.
## Recipe adapted from Little Lines' Sfx service (same trick: sine + harmonic + envelope).

var on := true
var volume := 0.9
var streams: Dictionary = {}
var players: Array = []

func _ready() -> void:
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	for k in DB.json("sfx"):
		streams[k] = _tone(DB.json("sfx")[k])

func _tone(d: Dictionary) -> AudioStreamWAV:
	var rate := 22050
	var dur: float = d["d"]
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in n:
		var t := float(i) / n
		var f: float = d["f"] + float(d.get("glide", 0)) * t
		phase += TAU * f / rate
		var env: float = minf(1.0, t * 30.0) * pow(1.0 - t, 1.6)
		var v: float = (sin(phase) * 0.8 + sin(phase * 2.0) * 0.15) * env * float(d["v"]) * 0.6
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	return w

func play(event: String, pitch: float = 1.0) -> void:
	if not on or not streams.has(event):
		return
	for p in players:
		if not p.playing:
			p.stream = streams[event]
			p.pitch_scale = pitch
			p.volume_db = linear_to_db(volume)
			p.play()
			return
