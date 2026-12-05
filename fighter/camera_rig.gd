# The third-person camera of whoever plays on this PC (DEC-0013; movimento.md, "Câmera"), only
# for their own fighter: a pivot on the fighter's interpolated position, an arm behind it, a
# shoulder from the arm's end to the side, and the camera at the shoulder's end. The default
# camera, camera_v0.tres, has no shoulder and rises 0,6 m, the body under the crosshair as in GunZ
# (DEC-0059); camera_shoulder.tres, Sozinho's --camera=shoulder (TASK-12.16), sits over the right
# shoulder, the body in the bottom-left corner and the screen's centre free (DEC-0045 §1). The
# mouse turns the yaw and the pitch; the yaw is what FighterInput samples, so the body looks where
# the camera looks (movimento.md, "Princípios").
#
# The collision comes in two steps, both the engine's SpringArm3D and both only against the world,
# so a fighter pushes nothing: the arm pulls the camera in when a wall is behind, and the shoulder,
# cast from wherever the arm stopped, slides it toward the centre when a wall is beside, as in a
# wall run with the wall on the right; each stops collision_margin_m before the wall. A SpringArm3D
# moves its children to its end keeping their global rotation, and with a Camera3D as its direct
# child it casts the camera's near-plane pyramid instead of a ray, so each arm moves an "End" node
# of identity rotation: both cast a ray, and the turns of the shoulder and of the camera are
# never rewritten by the engine. Free, the camera sits shoulder_m to the right of the pivot and
# distance_m behind it, looking along the view, so its optical axis passes through the aim's
# point O, Movement.aim_origin of the same feet and yaw (DEC-0045 §2).
# The camera's rise (movimento.md, "Câmera": "Subida"; TASK-12.15) raises the whole pivot, so the
# pitch still turns about the line of O, which rises with it: the centered camera, the default,
# with no shoulder and a rise of 0,6 m, turns about a pivot 2,2 m above the feet, on the body's
# axis. With no shoulder the second arm has no length and nothing to slide, so it collides with no
# layer, and its end stays at the first arm's. A probe on this build found a zero-length arm with
# the world's mask adding no offset either; the empty mask states the intent and keeps a
# zero-length cast from ever reaching the engine.
# The impact's shake (TASK-12.2; combate.md, "O hitstop e o tremor") tilts the view a fraction of a
# degree on top of the yaw and the pitch, for the screen only: the yaw and the pitch the fighter's
# input samples never move with it, so the aim and the body stay where the mouse put them.
#
# CameraRig (pivot; rotation.y = yaw)
# └ Arm (SpringArm3D; rotation.x = pitch; casts along its +Z, behind)
#   └ ArmEnd (Node3D; the arm moves it to its end)
#     └ Shoulder (SpringArm3D; a quarter turn about Y, so its +Z is the rig's right)
#       └ ShoulderEnd (Node3D; the shoulder moves it to its end)
#         └ Camera3D (the quarter turn undone: it looks along the view)
class_name CameraRig
extends Node3D

## Hz: how fast the shake swings on the pitch, and the yaw's rate against it. Claude's v0 reading
## (DEC-0017; visual-e-audio.md, "A guarda e o tranco na tela"): two and a half swings in 100 ms,
## a knock rather than a wobble.
const SHAKE_HZ := 25.0
const SHAKE_YAW_RATIO := 0.6
## The collision mask of an arm that casts nothing: the shoulder of a camera with no shoulder.
const NO_LAYER := 0

## Where the camera looks, in rad: 0 looks down -Z and a positive turn goes left, the core's
## convention for the yaw (TickInput.yaw).
var yaw := 0.0
## Up and down, in rad: positive looks up. Only the camera tilts, never the body.
var pitch := 0.0
## False for a rig that only follows, as the camera of a bot (BotPlayer): it neither captures the
## mouse nor turns with it, so a player can use another window beside this one (TASK-9, part 2).
var takes_mouse := true
## Degrees per screen pixel of the mouse: camera_v0.tres's at setup(), then the player's, from the
## options, at any moment (F-161; movimento.md, "Câmera").
var sensitivity_deg_per_px := 0.0:
	set(value):
		sensitivity_deg_per_px = value
		_turn_per_pixel = deg_to_rad(value)
## True while a screen over the game holds the mouse, as the options screen does (TASK-10.9): the
## mouse shows, a click does not capture it and a motion does not turn the camera.
var mouse_free := false
## The option "Tremor da câmera" (visual-e-audio.md, "A tela de opções"): off, shake() does nothing.
var shake_enabled := true

## Rotates with the pitch and pulls the camera in when a wall is behind: the first step.
@export var arm: SpringArm3D
## At the arm's end, turned to the shoulder's side: slides the camera toward the centre when a
## wall is beside it, the second step.
@export var shoulder: SpringArm3D
@export var camera: Camera3D

# What the rig follows: the fighter of whoever plays here.
var _target: Node3D
# m above the target: the pivot's height plus the camera's rise.
var _pivot_height := 0.0
var _turn_per_pixel := 0.0 # rad per screen pixel
var _max_pitch := 0.0 # rad
# The shake playing now: its amplitude in rad, its length and the time it has run, in seconds.
var _shake_amplitude := 0.0
var _shake_length_s := 0.0
var _shake_age_s := 0.0


# Takes the numbers of movimento.md from the data and starts looking along start_yaw. Called by
# the Match before the rig enters the tree; mouse false makes a rig that only follows.
func setup(data: CameraData, target: Node3D, start_yaw: float, mouse := true) -> void:
	takes_mouse = mouse
	_target = target
	_pivot_height = data.pivot_height_m + data.rise_m
	sensitivity_deg_per_px = data.sensitivity_deg_per_px
	_max_pitch = deg_to_rad(data.max_pitch_deg)
	yaw = start_yaw
	pitch = 0.0
	arm.spring_length = data.distance_m
	arm.margin = data.collision_margin_m
	arm.collision_mask = PhysicsLayers.WORLD
	# A quarter turn toward the shoulder's side: +90° about Y points the shoulder's +Z, where a
	# SpringArm3D casts, to the rig's right (+X), and -90° to its left for a negative shoulder_m.
	# The camera turns back by as much, so it looks along the view.
	var quarter := -PI / 2.0 if data.shoulder_m < 0.0 else PI / 2.0
	shoulder.rotation = Vector3(0.0, quarter, 0.0)
	shoulder.spring_length = absf(data.shoulder_m)
	shoulder.margin = data.collision_margin_m
	shoulder.collision_mask = PhysicsLayers.WORLD if data.shoulder_m != 0.0 else NO_LAYER
	camera.rotation = Vector3(0.0, -quarter, 0.0)
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.fov = data.vertical_fov_deg


func _ready() -> void:
	camera.make_current()
	if takes_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_follow()


# The rig leaves with its fighter or its match, as when the server closes: the mouse comes back,
# so the player can use the window again.
func _exit_tree() -> void:
	if takes_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# After netfox's tick loop of the frame, which interpolates the fighter between two ticks
# (TickInterpolator): the camera follows what the screen shows.
func _process(delta: float) -> void:
	advance_shake(delta)
	_follow()


## Shakes the view for seconds, by up to degrees on the pitch and on the yaw, fading linearly to
## nothing (combate.md, "O hitstop e o tremor"). A new shake takes the place of the one playing.
## With the option off it does nothing. The cues call it once per hit or block, by its key.
func shake(seconds: float, degrees: float) -> void:
	if not shake_enabled or seconds <= 0.0 or degrees <= 0.0:
		return
	_shake_amplitude = deg_to_rad(degrees)
	_shake_length_s = seconds
	_shake_age_s = 0.0


## Runs the shake for delta seconds; _process calls it every frame.
func advance_shake(delta: float) -> void:
	if _shake_length_s <= 0.0:
		return
	_shake_age_s += delta
	if _shake_age_s >= _shake_length_s:
		_shake_length_s = 0.0
		_shake_age_s = 0.0
		_shake_amplitude = 0.0


## True while a shake plays.
func shaking() -> bool:
	return _shake_length_s > 0.0


## The amplitude of the shake playing, in degrees, and its length in seconds; 0 without one.
func shake_degrees() -> float:
	return rad_to_deg(_shake_amplitude)


func shake_seconds() -> float:
	return _shake_length_s


## The shake's tilt now, in rad: x on the pitch and y on the yaw, each within the amplitude. Two
## swings of different speed on the two axes, so the view knocks rather than nods, under an
## envelope that fades from the full amplitude to nothing over the shake's length.
func shake_offset() -> Vector2:
	if _shake_length_s <= 0.0:
		return Vector2.ZERO
	var envelope := _shake_amplitude * (1.0 - _shake_age_s / _shake_length_s)
	var phase := TAU * SHAKE_HZ * _shake_age_s
	return Vector2(sin(phase), sin(phase * SHAKE_YAW_RATIO)) * envelope


# One mouse motion, in screen pixels: right turns right and up looks up. The pitch stops at the
# limit of the data.
func turn(screen_pixels: Vector2) -> void:
	yaw = wrapf(yaw - screen_pixels.x * _turn_per_pixel, -PI, PI)
	pitch = clampf(pitch - screen_pixels.y * _turn_per_pixel, -_max_pitch, _max_pitch)


# A screen over the game takes the mouse: it shows, and the camera stands still (TASK-10.9).
func free_mouse() -> void:
	mouse_free = true
	if takes_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# The screen over the game gives the mouse back: captured, it turns the camera again.
func take_mouse() -> void:
	mouse_free = false
	if takes_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# The mouse is captured while playing. The options screen opens and closes with the Esc and holds
# the mouse meanwhile (OptionsScreen); with it closed, a click captures a mouse that got away, as
# after switching windows.
func _unhandled_input(event: InputEvent) -> void:
	if not takes_mouse or mouse_free:
		return
	if _is_left_click(event) and not _is_captured():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _is_captured():
		var motion := event as InputEventMouseMotion
		# screen_relative is in the screen's pixels, unscaled by the 1920 x 1080 base of the
		# interface and by its scale (content_scale_factor), so the degrees per pixel hold at any
		# window size and any scale of the options.
		turn(motion.screen_relative)


func _is_captured() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


# The wheel also sends mouse buttons; only a press of the left button is a click.
static func _is_left_click(event: InputEvent) -> bool:
	if not event is InputEventMouseButton or not event.is_pressed():
		return false
	var button := event as InputEventMouseButton
	return button.button_index == MOUSE_BUTTON_LEFT


func _follow() -> void:
	if _target != null:
		global_position = _target.global_position + Vector3.UP * _pivot_height
	var tilt := shake_offset()
	rotation = Vector3(0.0, yaw + tilt.y, 0.0)
	arm.rotation = Vector3(pitch + tilt.x, 0.0, 0.0)
