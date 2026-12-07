# The numbers of the camera over the right shoulder, the default until TASK-12.16 and Sozinho's
# --camera=shoulder since (DEC-0059; F-222): camera_shoulder.tres and movement_shoulder.tres. The
# suites written for the shoulder of 0,8 m, its aim beside the body and the turn of the swing
# (combate.md, "A espada na mira"), give these to the Match before it enters the tree, as Sozinho
# does on --camera=shoulder; the default, camera_v0.tres and movement_v0.tres, is now the centered
# camera's. A data test keeps every other number equal to the v0's
# (test/data/camera_center_data_test.gd).
extends RefCounted

const CAMERA_PATH := "res://data/camera_shoulder.tres"
const MOVEMENT_PATH := "res://data/movement_shoulder.tres"


static func camera() -> CameraData:
	var resource: Resource = load(CAMERA_PATH)
	assert(resource is CameraData, "%s must load as a CameraData" % CAMERA_PATH)
	return resource as CameraData


static func movement() -> MovementData:
	var resource: Resource = load(MOVEMENT_PATH)
	assert(resource is MovementData, "%s must load as a MovementData" % MOVEMENT_PATH)
	return resource as MovementData


# The match plays with the shoulder's numbers: set before it enters the tree.
static func give(game_match: Match) -> void:
	game_match.movement_data = movement()
	game_match.camera_data = camera()
