extends Control
## A tour of the iOS plugins this game ships: each button calls one plugin
## (or a Godot API backed by an iOS framework) and the log shows what came
## back. Plugins exist only in the exported iOS app; in the editor every
## button reports that its plugin is missing.

const LEADERBOARD := "dev.pommelabs.conformance.helloGodotPlugins.taps"
const ACHIEVEMENT := "dev.pommelabs.conformance.helloGodotPlugins.firstTap"
const PRODUCT := "dev.pommelabs.conformance.helloGodotPlugins.coins100"

var taps := 0
var apple_user_id := ""

@onready var log_label: RichTextLabel = $Margin/VBox/Log
@onready var buttons: GridContainer = $Margin/VBox/Buttons


func _ready() -> void:
	_add("Game Center: sign in", _game_center_sign_in)
	_add("Game Center: post score", _game_center_post_score)
	_add("Game Center: dashboard", _game_center_show)
	_add("Buy 100 coins", _store_buy)
	_add("Restore purchases", _store_restore)
	_add("Sign in with Apple", _apple_sign_in)
	_add("Push notifications", _push_register)
	_add("iCloud: save taps", _icloud_save)
	_add("Pick a photo", _photo_pick)
	_add("Cameras", _cameras)
	_add("Haptics", _haptics)
	_add("Speak", _speak)

	if Engine.has_singleton("AppleSignIn"):
		var s := Engine.get_singleton("AppleSignIn")
		s.completed.connect(_on_apple_sign_in)
		s.credential_state.connect(func(user: String, state: String): _log("Apple ID %s: %s" % [user, state]))
	if Engine.has_singleton("APN"):
		Engine.get_singleton("APN").device_address_changed.connect(func(id: String): _log("Push token: " + id))
	if Engine.has_singleton("PhotoPicker"):
		Engine.get_singleton("PhotoPicker").image_picked.connect(_on_image_picked)
	if Engine.has_singleton("InAppStore"):
		# Ask for the product up front, as a store screen would.
		Engine.get_singleton("InAppStore").request_product_info({"product_ids": PackedStringArray([PRODUCT])})
	_log("Plugins: " + ", ".join(_plugins()))


func _process(_delta: float) -> void:
	# The official plugins queue their results as events.
	for name in ["GameCenter", "InAppStore", "ICloud"]:
		if not Engine.has_singleton(name):
			continue
		var plugin := Engine.get_singleton(name)
		while plugin.get_pending_event_count() > 0:
			_log("%s: %s" % [name, plugin.pop_pending_event()])


func _plugins() -> PackedStringArray:
	var found := PackedStringArray()
	for name in ["GameCenter", "InAppStore", "AppleSignIn", "APN", "ICloud", "PhotoPicker"]:
		if Engine.has_singleton(name):
			found.append(name)
	return found if not found.is_empty() else PackedStringArray(["none (not running on iOS)"])


func _add(text: String, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 64)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	buttons.add_child(b)


func _log(text: String) -> void:
	log_label.append_text(text + "\n")


func _plugin(name: String) -> Object:
	if Engine.has_singleton(name):
		return Engine.get_singleton(name)
	_log("%s isn't available here" % name)
	return null


func _game_center_sign_in() -> void:
	var gc := _plugin("GameCenter")
	if gc:
		gc.authenticate()


func _game_center_post_score() -> void:
	var gc := _plugin("GameCenter")
	if not gc:
		return
	taps += 1
	gc.post_score({"score": taps, "category": LEADERBOARD})
	gc.award_achievement({"name": ACHIEVEMENT, "progress": 100.0, "show_completion_banner": true})


func _game_center_show() -> void:
	var gc := _plugin("GameCenter")
	if gc:
		gc.show_game_center({"view": "leaderboards", "leaderboard_name": LEADERBOARD})


func _store_buy() -> void:
	var store := _plugin("InAppStore")
	if store:
		store.set_auto_finish_transaction(true)
		store.purchase({"product_id": PRODUCT})


func _store_restore() -> void:
	var store := _plugin("InAppStore")
	if store:
		store.restore_purchases()


func _apple_sign_in() -> void:
	var s := _plugin("AppleSignIn")
	if not s:
		return
	if apple_user_id != "":
		s.check_credential_state(apple_user_id)
	s.sign_in()


func _on_apple_sign_in(result: Dictionary) -> void:
	_log("Sign in with Apple: %s" % result)
	if result.get("result") == "ok":
		apple_user_id = result["user"]


func _push_register() -> void:
	var apn := _plugin("APN")
	if apn:
		# PUSH_ALERT | PUSH_BADGE | PUSH_SOUND
		apn.register_push_notifications(1 | 2 | 4)
		apn.set_badge_number(taps)


func _icloud_save() -> void:
	var icloud := _plugin("ICloud")
	if not icloud:
		return
	icloud.set_key_values({"taps": taps})
	icloud.synchronize_key_values()
	_log("iCloud taps: %s" % icloud.get_key_value("taps"))


func _photo_pick() -> void:
	var picker := _plugin("PhotoPicker")
	if picker:
		picker.present(0)  # SOURCE_PHOTO_LIBRARY


func _on_image_picked(image: Image) -> void:
	_log("Picked a %dx%d photo" % [image.get_width(), image.get_height()])
	$Margin/VBox/Photo.texture = ImageTexture.create_from_image(image)


# Godot's own camera support (AVFoundation), not a plugin.
func _cameras() -> void:
	CameraServer.monitoring_feeds = true
	var names := PackedStringArray()
	for feed in CameraServer.feeds():
		names.append("%s (%s)" % [feed.get_name(), feed.get_position()])
	_log("Cameras: " + (", ".join(names) if not names.is_empty() else "none yet"))


# Core Haptics, through Godot's Input.
func _haptics() -> void:
	Input.vibrate_handheld(200, 0.8)
	_log("Buzzed")


# AVSpeechSynthesizer, through Godot's DisplayServer.
func _speak() -> void:
	var voices := DisplayServer.tts_get_voices_for_language("en")
	if voices.is_empty():
		_log("No speech voices")
		return
	DisplayServer.tts_speak("You tapped %d times" % taps, voices[0])
