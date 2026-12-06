extends Node

const sfxFolder := "res://Globals/Assets/Audios/SFX/"
const poolSize := 8

const musicFolder := "res://Globals/Assets/Audios/Music/"

@export var musicDb := -6.0

var musicPlayer: AudioStreamPlayer
var currentMusic := ""

# nama grup -> daftar file (tanpa .mp3). Grup dengan banyak file dipilih acak.
const groups := {
	"bell": ["bellSFX"],
	"deathBell": ["deathBell"],
	"yawn": ["yawning", "yawning1", "yawning2"],
	"gulp": ["gulpGulp"],
	"key": ["keyboardSFX1", "keyboardSFX2", "keyboardSFX3", "keyboardSFX4", "keyboardSFX5"],
	"soda": ["sodaPop", "sodaPop2"],
	"eerie": ["eerieSound"],
	"knock": ["knockingDoor"],
}

@export var whiteNoiseDb := -12.0
@export var breathingDb := -6.0
@export var ambientMinSec := 30.0
@export var ambientMaxSec := 90.0

var pool: Array[AudioStreamPlayer] = []
var cache := {}
var whiteNoisePlayer: AudioStreamPlayer
var breathingPlayer: AudioStreamPlayer
var currentBreathing := ""
var ambientTimer: Timer
var ambientActive := false

func _ready() -> void:
	for i in poolSize:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		pool.append(p)

	whiteNoisePlayer = AudioStreamPlayer.new()
	whiteNoisePlayer.bus = "SFX"
	whiteNoisePlayer.volume_db = whiteNoiseDb
	whiteNoisePlayer.stream = getStream("whiteNoise", true)
	add_child(whiteNoisePlayer)
	whiteNoisePlayer.play()

	breathingPlayer = AudioStreamPlayer.new()
	breathingPlayer.bus = "SFX"
	breathingPlayer.volume_db = breathingDb
	add_child(breathingPlayer)

	ambientTimer = Timer.new()
	ambientTimer.one_shot = true
	ambientTimer.timeout.connect(onAmbientTimeout)
	add_child(ambientTimer)

	musicPlayer = AudioStreamPlayer.new()
	musicPlayer.bus = "Music"
	musicPlayer.volume_db = musicDb
	add_child(musicPlayer)
	
	gameState.runChanged.connect(updateBreathing)
	updateBreathing()

func getStream(fileName: String, loop := false) -> AudioStream:
	var key := fileName + ("_loop" if loop else "")
	if cache.has(key):
		return cache[key]
	var stream := load(sfxFolder + fileName + ".mp3") as AudioStream
	if loop and stream is AudioStreamMP3:
		stream.loop = true
	cache[key] = stream
	return stream

func play(group: String, pitchVariation := 0.0, volumeDb := 0.0) -> void:
	if not groups.has(group):
		push_warning("SFX group tidak ditemukan: " + group)
		return
	var names: Array = groups[group]
	var p := getFreePlayer()
	p.stream = getStream(names.pick_random())
	p.pitch_scale = 1.0 + randf_range(-pitchVariation, pitchVariation)
	p.volume_db = volumeDb
	p.play()

func playMusic(fileName: String) -> void:
	if fileName.is_empty():
		return   # nggak ada track baru, lanjut yang lagi main
	if fileName == currentMusic and musicPlayer.playing:
		return   # track sama, jangan restart
	var key := "music_" + fileName
	if not cache.has(key):
		var stream := load(musicFolder + fileName + ".mp3") as AudioStream
		if stream == null:
			push_warning("Music tidak ditemukan: " + fileName)
			return
		if stream is AudioStreamMP3:
			stream.loop = true
		cache[key] = stream
	currentMusic = fileName
	musicPlayer.stream = cache[key]
	musicPlayer.play()

func stopMusic() -> void:
	currentMusic = ""
	musicPlayer.stop()

func getFreePlayer() -> AudioStreamPlayer:
	for p in pool:
		if not p.playing:
			return p
	return pool[0]

# --- napas mengikuti stress ---
func updateBreathing() -> void:
	if gameState.run == null:
		stopBreathing()
		return
	var want := "heavyBreathing" if gameState.run.stress >= 6 else "breathing"
	if want == currentBreathing and breathingPlayer.playing:
		return
	currentBreathing = want
	breathingPlayer.stream = getStream(want, true)
	breathingPlayer.play()

func stopBreathing() -> void:
	currentBreathing = ""
	breathingPlayer.stop()

# --- suara ambient acak (eerie, ketukan pintu) ---
func setAmbient(on: bool) -> void:
	ambientActive = on
	if on:
		ambientTimer.start(randf_range(ambientMinSec, ambientMaxSec))
	else:
		ambientTimer.stop()

func onAmbientTimeout() -> void:
	if not ambientActive:
		return
	if not gameState.inputLocked:   # jangan ganggu transisi
		play(["eerie", "knock"].pick_random(), 0.05, -6.0)
	ambientTimer.start(randf_range(ambientMinSec, ambientMaxSec))
