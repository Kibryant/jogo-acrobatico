# The camera numbers of docs/design/movimento.md, "Câmera", in the units of the paper: metres,
# degrees and degrees per mouse pixel. A .tres of this class is design data, immutable at runtime;
# the CameraRig reads it once, at setup. The default camera, camera_v0.tres, is centered and 0,6 m
# higher (DEC-0059); camera_shoulder.tres sits over the right shoulder, Sozinho's
# --camera=shoulder (TASK-12.16; F-222). Either collides with the world in two steps, back and then
# sideways (DEC-0059 §6); that it collides is not a number, so it lives in the CameraRig. The
# defaults are zero on purpose: the numbers live in the .tres, never here.
class_name CameraData
extends Resource

## From the pivot back to the camera (movimento.md, "Câmera").
@export var distance_m: float
## The pivot above the feet, at the shoulder (movimento.md, "Câmera").
@export var pivot_height_m: float
## The camera to the right of the pivot, at its height: positive is the right shoulder, negative
## the left, 0 centred (movimento.md, "Câmera": "Ombro"; DEC-0045 §1). The aim's point O sits on
## the same line, so MovementData.aim_side_m copies it, and a data test keeps the two equal.
@export var shoulder_m: float
## The camera, and the aim's point O with it, this far above the pivot: 0,6 m in the default, the
## centered camera, camera_v0.tres (DEC-0059), and 0 over the shoulder, camera_shoulder.tres
## (movimento.md, "Câmera": "Subida"; TASK-12.15; TASK-12.16).
## The rig raises its whole pivot by it, so the pitch still turns about the line of O.
## MovementData.aim_rise_m copies it, as aim_side_m copies the shoulder, and a data test keeps the
## two equal. No value of it is impossible, like the shoulder's: Claude's v0 reading (DEC-0017).
@export var rise_m: float
## Each step of the camera's collision, back and sideways, stops this far before the wall
## (movimento.md, "Câmera": "Margem da colisão").
@export var collision_margin_m: float
## Godot measures the field of view vertically (movimento.md, "Câmera").
@export var vertical_fov_deg: float
## The default; the player's own comes from the options file (OptionsStore; TASK-10.9; F-161).
@export var sensitivity_deg_per_px: float
## How far the camera looks up or down. Not on the paper: Claude's v0 reading, so the camera never
## turns upside down (TASK-9 plan, round B).
@export var max_pitch_deg: float


# The data check, layer 3 of DEC-0027 §2: one message per impossible number, empty when every
# number can be. The gate runs it over every camera .tres under data/
# (test/data/camera_data_test.gd).
func validate() -> PackedStringArray:
	var checks: Array[String] = [
		_positive_error("distance_m", distance_m, "a third-person camera sits behind the pivot"),
		_not_negative_error("pivot_height_m", pivot_height_m, "the pivot sits on the body"),
		_margin_error(),
		_fov_error(),
		_positive_error("sensitivity_deg_per_px", sensitivity_deg_per_px, "the mouse must turn"),
		_pitch_error(),
	]
	var errors := PackedStringArray()
	for message: String in checks:
		if not message.is_empty():
			errors.append(message)
	return errors


# A perspective camera sees more than nothing and less than a half turn.
func _fov_error() -> String:
	if vertical_fov_deg <= 0.0 or vertical_fov_deg >= 180.0:
		return (
			"vertical_fov_deg is %s: a field of view is above 0 and below 180 degrees"
			% vertical_fov_deg
		)
	return ""


# The margin is a distance, and at the camera's distance or beyond no step could ever leave the
# camera behind the pivot. Against a distance that is not positive, which has its own message,
# only the sign is checked.
func _margin_error() -> String:
	if collision_margin_m < 0.0:
		return (
			"collision_margin_m is %s: the camera stops before the wall, never past it"
			% collision_margin_m
		)
	if distance_m > 0.0 and collision_margin_m >= distance_m:
		var why := "below distance_m (%s), or the camera never sits behind the pivot" % distance_m
		return "collision_margin_m is %s: it must stay %s" % [collision_margin_m, why]
	return ""


# Past 90 degrees up or down the camera would turn upside down.
func _pitch_error() -> String:
	if max_pitch_deg < 0.0 or max_pitch_deg > 90.0:
		return "max_pitch_deg is %s: the camera tilts from 0 to 90 degrees" % max_pitch_deg
	return ""


static func _positive_error(field: String, value: float, why: String) -> String:
	if value <= 0.0:
		return "%s is %s: %s" % [field, value, why]
	return ""


static func _not_negative_error(field: String, value: float, why: String) -> String:
	if value < 0.0:
		return "%s is %s: %s" % [field, value, why]
	return ""
