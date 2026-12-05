extends Node
## Central music controller. Autoload singleton — persists across floor
## transitions and scene reloads, so music never restarts unnecessarily.

const BGM_PATH := "res://assets/audio/background music.mp3"
const DEATH_PATH := "res://assets/audio/death music.ogg"
const BOSS_PATH := "res://assets/audio/boss fight music.ogg"
const FADE_TIME := 0.6
const SWAP_FADE := 0.35
const SILENT_DB := -60.0
const HALF_DB := -6.0

var _music: AudioStreamPlayer
var _death: AudioStreamPlayer
var _bgm_stream: AudioStream
var _death_stream: AudioStream
var _boss_stream: AudioStream
var _boss: Node = null
var _state := "idle" # "idle" | "music" | "boss" | "death"
var _fade_tween: Tween = null
var _swap_tween: Tween = null


func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.name = "MusicPlayer"
	_music.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music)

	_death = AudioStreamPlayer.new()
	_death.name = "DeathPlayer"
	_death.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_death)

	_bgm_stream = load(BGM_PATH)
	_death_stream = load(DEATH_PATH)
	_boss_stream = load(BOSS_PATH)
	for stream in [_bgm_stream, _boss_stream]:
		if stream is AudioStreamOggVorbis or stream is AudioStreamMP3:
			stream.loop = true

	GameManager.player_died.connect(_on_player_died)
	GameManager.player_respawned.connect(_on_player_respawned)

	resume_music()


func play_music(stream: AudioStream) -> void:
	if _state == "death":
		return
	_transition_to(stream)
	_state = "music"


func stop_music() -> void:
	_fade_out_music()
	_state = "idle"


func play_boss_music(boss: Node) -> void:
	if _state == "death":
		return
	if _state == "boss" and _boss == boss:
		return
	var health := boss.get_node_or_null("HealthComponent") as HealthComponent
	if health == null:
		push_warning("AudioManager: boss has no HealthComponent; boss music skipped.")
		return
	_boss = boss
	health.died.connect(_on_boss_died.bind(boss), CONNECT_ONE_SHOT)
	_transition_to(_boss_stream)
	_state = "boss"


func play_death_music() -> void:
	if _state == "death":
		return
	_boss = null
	_fade_out_music()
	_death.stream = _death_stream
	_death.volume_db = HALF_DB
	_death.play()
	_state = "death"


func resume_music() -> void:
	if _state == "death" or _state == "music":
		return
	_transition_to(_bgm_stream)
	_state = "music"


func _on_boss_died(boss: Node) -> void:
	if boss != _boss or _state != "boss":
		return
	_boss = null
	resume_music()


func _on_player_died() -> void:
	play_death_music()


func _on_player_respawned() -> void:
	if _death.playing:
		_death.stop()
	resume_music()


func _stop_music_player() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
		_fade_tween = null
	if _swap_tween != null and _swap_tween.is_valid():
		_swap_tween.kill()
		_swap_tween = null
	_music.stop()
	_music.volume_db = HALF_DB


func _transition_to(stream: AudioStream) -> void:
	if _swap_tween != null and _swap_tween.is_valid():
		_swap_tween.kill()
	_swap_tween = create_tween()
	_swap_tween.tween_property(_music, "volume_db", SILENT_DB, SWAP_FADE)
	_swap_tween.tween_callback(_swap_track.bind(stream))
	_swap_tween.tween_property(_music, "volume_db", HALF_DB, FADE_TIME)


func _swap_track(stream: AudioStream) -> void:
	_music.stream = stream
	_music.volume_db = SILENT_DB
	_music.play()


func _fade_out_music() -> void:
	if not _music.playing:
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_music, "volume_db", SILENT_DB, FADE_TIME)
	_fade_tween.tween_callback(_music.stop)
	_fade_tween.tween_callback(func() -> void: _music.volume_db = HALF_DB)
