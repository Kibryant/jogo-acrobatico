# The blade as the core's own count (DEC-0026 §4; combate.md, "A lâmina e o contato" and "O leve no
# tick"): a segment with a radius, from the hand, hand_offset off the attacker's axis and
# hand_height above its feet, to the tip, hand_offset + blade_length off it, along the swing's
# direction turned by theta. Over one active tick the blade sweeps a slice, the ring between the
# hand and the tip from one angle to the next, and the slice touches a target when its least
# distance to the target's capsule axis, from capsule_radius to capsule_height - capsule_radius
# above the target's feet, is at most capsule_radius + blade_radius. The count is exact, with no
# angle sampled: a target between the blades of two tick ends is touched, so a fast swing never
# skips a body, the way a continuous collision check never lets a bullet tunnel through a wall.
# Angles: yaw 0 looks down -Z and a positive angle turns left (Basis(UP, a) * FORWARD), like the
# yaw of TickInput. The charged attack cuts in the vertical plane of the swing's direction instead
# (combate.md, "O corte do carregado"; TASK-12.3): the same ring, centred on the attacker's axis at
# the hand's height, between two elevations, positive up; its touch is the same count, exact too.
# The guard break has no blade (combate.md, "A quebra, o tech e a esquiva no tick": "A mão";
# TASK-12.4): its hand is a straight segment along the swing's direction, at the hand's height,
# from the attacker's axis out to the move's reach, and the slice of the k-th active tick is the
# k-th of its equal parts; it touches a target when its least distance to the capsule's axis is at
# most capsule_radius, the body's alone, exact too.
# The strike that descends (combate.md, "A matriz no tick": "A geometria"; DEC-0061 §4) is the
# light's arc with every blade tilted down by `tilt` about the horizontal axis through the pivot,
# the ring's centre on the attacker's axis at the hand's height, that crosses the blade at a right
# angle: the arc sweeps a cone. Its touch is exact too: within the slice's angles the blade that
# points at the target, in its own vertical plane; outside them the nearer of the two edge blades.
class_name Blade
extends RefCounted


# The blade at theta, swung from feet along swing_yaw: [hand, tip], both at the hand's height, or
# with a tilt both that far below the hand's plane, along the blade, from the pivot.
static func segment(
	feet: Vector3,
	swing_yaw: float,
	theta: float,
	combat: CombatConfig,
	tilt := 0.0,
) -> PackedVector3Array:
	var along := direction(swing_yaw + theta)
	if tilt != 0.0:
		along = along * cos(tilt) - Vector3.UP * sin(tilt)
	var height := feet + Vector3.UP * combat.hand_height
	var hand := height + along * combat.hand_offset
	var tip := height + along * (combat.hand_offset + combat.blade_length)
	return PackedVector3Array([hand, tip])


# The angles of the slice of the k-th active tick of attack, k from 1: the arc split evenly over
# the active ticks, from arc_from toward arc_to (combate.md, "O leve no tick": "O arco do leve").
static func slice_of(attack: AttackConfig, k: int) -> Vector2:
	var span := attack.arc_to - attack.arc_from
	var from := attack.arc_from + span * (k - 1) / attack.active_ticks
	var to := attack.arc_from + span * k / attack.active_ticks
	return Vector2(from, to)


# The least distance between the slice swept from theta_from to theta_to and the target's capsule
# axis. The slice lies flat at the hand's height and the axis stands upright, so the distance
# splits exactly into a vertical gap and a horizontal one, squared and summed. A slice of no width
# (theta_from == theta_to) is the blade at that angle alone. With a tilt the slice lies on the cone
# instead (_cone_distance).
static func slice_distance(
	feet: Vector3,
	swing_yaw: float,
	theta_from: float,
	theta_to: float,
	target_feet: Vector3,
	combat: CombatConfig,
	config: MovementConfig,
	tilt := 0.0,
) -> float:
	if tilt != 0.0:
		return _cone_distance(
			feet,
			swing_yaw,
			minf(theta_from, theta_to),
			maxf(theta_from, theta_to),
			target_feet,
			combat,
			config,
			tilt,
		)
	var plane := feet.y + combat.hand_height
	var bottom := target_feet.y + config.capsule_radius
	var top := target_feet.y + config.capsule_height - config.capsule_radius
	var gap := maxf(0.0, maxf(bottom - plane, plane - top))
	# The target's axis in the swing's own frame, flat: yaw 0 there is the swing's direction.
	var offset := Basis(Vector3.UP, -swing_yaw) * (target_feet - feet)
	var flat := Vector2(offset.x, offset.z)
	var across := _flat_distance(
		flat,
		minf(theta_from, theta_to),
		maxf(theta_from, theta_to),
		combat,
	)
	return sqrt(across * across + gap * gap)


# Whether the slice touches the target's capsule: its distance to the axis is at most the body's
# radius plus the blade's (combate.md, "O leve no tick": "O toque").
static func slice_touches(
	feet: Vector3,
	swing_yaw: float,
	theta_from: float,
	theta_to: float,
	target_feet: Vector3,
	combat: CombatConfig,
	config: MovementConfig,
	tilt := 0.0,
) -> bool:
	var distance := slice_distance(
		feet,
		swing_yaw,
		theta_from,
		theta_to,
		target_feet,
		combat,
		config,
		tilt,
	)
	return distance <= config.capsule_radius + combat.blade_radius


# The least distance between the vertical slice from the elevation phi_from to phi_to and the
# target's capsule axis (combate.md, "O toque do carregado"). The slice lies in the vertical plane
# of the swing's direction and the axis stands upright, parallel to it, so the distance splits
# exactly into the gap off the plane, to the side, and the distance inside the plane between the
# sector and the axis's shadow on it, squared and summed.
static func cut_distance(
	feet: Vector3,
	swing_yaw: float,
	phi_from: float,
	phi_to: float,
	target_feet: Vector3,
	combat: CombatConfig,
	config: MovementConfig,
) -> float:
	# The target's axis in the swing's own frame: forward along the swing, x to the side.
	var offset := Basis(Vector3.UP, -swing_yaw) * (target_feet - feet)
	var side := offset.x
	var ahead := -offset.z
	var plane := feet.y + combat.hand_height
	var bottom := target_feet.y + config.capsule_radius - plane
	var top := target_feet.y + config.capsule_height - config.capsule_radius - plane
	var inside := _sector_to_upright(
		ahead,
		bottom,
		top,
		minf(phi_from, phi_to),
		maxf(phi_from, phi_to),
		combat,
	)
	return sqrt(side * side + inside * inside)


# Whether the vertical slice touches the target's capsule, as the flat one does (slice_touches).
static func cut_touches(
	feet: Vector3,
	swing_yaw: float,
	phi_from: float,
	phi_to: float,
	target_feet: Vector3,
	combat: CombatConfig,
	config: MovementConfig,
) -> bool:
	var distance := cut_distance(feet, swing_yaw, phi_from, phi_to, target_feet, combat, config)
	return distance <= config.capsule_radius + combat.blade_radius


# The blade of a vertical cut at the elevation phi, swung from feet along swing_yaw: [hand, tip].
static func cut_segment(
	feet: Vector3,
	swing_yaw: float,
	phi: float,
	combat: CombatConfig,
) -> PackedVector3Array:
	var along := direction(swing_yaw) * cos(phi) + Vector3.UP * sin(phi)
	var centre := feet + Vector3.UP * combat.hand_height
	var hand := centre + along * combat.hand_offset
	var tip := centre + along * (combat.hand_offset + combat.blade_length)
	return PackedVector3Array([hand, tip])


# The horizontal unit vector at angle a: yaw 0 looks down -Z, and a positive angle turns left.
static func direction(angle: float) -> Vector3:
	return Basis(Vector3.UP, angle) * Vector3.FORWARD


# The distances from the attacker's axis between which the hand of a move that grabs runs on the
# k-th active tick, k from 1: its reach split evenly over the active ticks, from the axis out
# (combate.md, "A mão": "A fatia do tick k do ativo, de 1 a 6, vai de 0,2 × (k − 1) a 0,2 × k m").
static func hand_slice(attack: AttackConfig, k: int) -> Vector2:
	var from := attack.hand_reach * (k - 1) / attack.active_ticks
	var to := attack.hand_reach * k / attack.active_ticks
	return Vector2(from, to)


# The hand from from_m to to_m off the axis of an attacker at feet, along swing_yaw, at the hand's
# height: [near end, far end].
static func hand_segment(
	feet: Vector3,
	swing_yaw: float,
	from_m: float,
	to_m: float,
	combat: CombatConfig,
) -> PackedVector3Array:
	var along := direction(swing_yaw)
	var height := feet + Vector3.UP * combat.hand_height
	return PackedVector3Array([height + along * from_m, height + along * to_m])


# The least distance between the hand's slice, from from_m to to_m along swing_yaw, and the
# target's capsule axis. The slice lies flat at the hand's height and the axis stands upright, so
# the distance splits exactly into a vertical gap and a horizontal one, as the flat blade's does.
static func hand_distance(
	feet: Vector3,
	swing_yaw: float,
	from_m: float,
	to_m: float,
	target_feet: Vector3,
	combat: CombatConfig,
	config: MovementConfig,
) -> float:
	var plane := feet.y + combat.hand_height
	var bottom := target_feet.y + config.capsule_radius
	var top := target_feet.y + config.capsule_height - config.capsule_radius
	var gap := maxf(0.0, maxf(bottom - plane, plane - top))
	var along := direction(swing_yaw)
	var flat := Vector2(target_feet.x - feet.x, target_feet.z - feet.z)
	var axis := Vector2(along.x, along.z)
	var t := clampf(flat.dot(axis), minf(from_m, to_m), maxf(from_m, to_m))
	var across := flat.distance_to(axis * t)
	return sqrt(across * across + gap * gap)


# Whether the hand's slice touches the target's capsule: its distance to the axis is at most the
# body's radius, the hand having none of its own (combate.md, "A mão": "é de até 0,35 m, o raio da
# cápsula").
static func hand_touches(
	feet: Vector3,
	swing_yaw: float,
	from_m: float,
	to_m: float,
	target_feet: Vector3,
	combat: CombatConfig,
	config: MovementConfig,
) -> bool:
	var distance := hand_distance(feet, swing_yaw, from_m, to_m, target_feet, combat, config)
	return distance <= config.capsule_radius


# The least distance between the tilted slice, the cone's band from lo to hi, and the target's
# capsule axis (combate.md, "A matriz no tick": "O toque"). A point of the cone at a distance rho
# from the attacker's axis lies from a point of the upright axis, at a distance r, by
# rho² + r² - 2·rho·r·cos(the gap of their angles) plus the gap of their heights squared: for any
# rho and height the least is at the angle of the slice nearest the axis's. Within the slice's
# angles that is the axis's own angle, the blade that points at it, so the distance is the one in
# that blade's vertical plane. Outside them it is one of the two edge blades: the axis's distance
# across the blade's plane, to the side, and the one inside it, squared and summed. Exact.
static func _cone_distance(
	feet: Vector3,
	swing_yaw: float,
	lo: float,
	hi: float,
	target_feet: Vector3,
	combat: CombatConfig,
	config: MovementConfig,
	tilt: float,
) -> float:
	var pivot := feet.y + combat.hand_height
	var bottom := target_feet.y + config.capsule_radius - pivot
	var top := target_feet.y + config.capsule_height - config.capsule_radius - pivot
	# The target's axis in the swing's own frame, flat: yaw 0 there is the swing's direction.
	var offset := Basis(Vector3.UP, -swing_yaw) * (target_feet - feet)
	var flat := Vector2(offset.x, offset.z)
	var radius := flat.length()
	if radius == 0.0:
		return _blade_to_upright(0.0, bottom, top, tilt, combat)
	# The point's angle in the same convention: direction(a) is (-sin a, -cos a) on (x, z).
	var angle := atan2(-flat.x, -flat.y)
	if fposmod(angle - lo, TAU) <= hi - lo:
		return _blade_to_upright(radius, bottom, top, tilt, combat)
	var nearest := INF
	for edge: float in [lo, hi]:
		var along := Vector2(-sin(edge), -cos(edge))
		var ahead := flat.dot(along)
		var side := flat.distance_to(along * ahead)
		var inside := _blade_to_upright(ahead, bottom, top, tilt, combat)
		nearest = minf(nearest, sqrt(side * side + inside * inside))
	return nearest


# The least distance in a blade's vertical plane, (ahead, up) from the pivot, between the blade,
# going down by tilt from the hand's radius to the tip's, and the upright segment at x = ahead
# from y = bottom to y = top. Zero when they cross; otherwise the closest points of two segments
# that do not cross include an end of one, so the least of the four ends' distances is exact.
static func _blade_to_upright(
	ahead: float,
	bottom: float,
	top: float,
	tilt: float,
	combat: CombatConfig,
) -> float:
	var inner := combat.hand_offset
	var outer := combat.hand_offset + combat.blade_length
	var along := Vector2(cos(tilt), -sin(tilt))
	var near := along * inner
	var far := along * outer
	if ahead >= near.x and ahead <= far.x:
		var crossing := -ahead * tan(tilt)
		if crossing >= bottom and crossing <= top:
			return 0.0
	var nearest := INF
	for end: Vector2 in [near, far]:
		nearest = minf(nearest, end.distance_to(Vector2(ahead, clampf(end.y, bottom, top))))
	for height: float in [bottom, top]:
		var point := Vector2(ahead, height)
		nearest = minf(nearest, point.distance_to(along * clampf(point.dot(along), inner, outer)))
	return nearest


# The least distance on the plane from the point p (x, z) to the ring sector between the hand's
# and the tip's radii, from angle lo to hi. Within the sector's angles it is the radial distance;
# any point's distance to the sector is never more than its distance to the two edge blades, and
# outside the angles the nearest point lies on one of them, so the least of the three is exact.
static func _flat_distance(p: Vector2, lo: float, hi: float, combat: CombatConfig) -> float:
	var inner := combat.hand_offset
	var outer := combat.hand_offset + combat.blade_length
	var nearest := minf(_to_edge(p, lo, inner, outer), _to_edge(p, hi, inner, outer))
	var radius := p.length()
	if radius == 0.0:
		return minf(nearest, inner)
	# The point's angle in the same convention: direction(a) is (-sin a, -cos a) on (x, z).
	var angle := atan2(-p.x, -p.y)
	if fposmod(angle - lo, TAU) <= hi - lo:
		nearest = minf(nearest, maxf(0.0, maxf(inner - radius, radius - outer)))
	return nearest


# The distance on the plane from p to the edge blade at angle, from the inner to the outer radius.
static func _to_edge(p: Vector2, angle: float, inner: float, outer: float) -> float:
	var along := Vector2(-sin(angle), -cos(angle))
	var t := clampf(p.dot(along), inner, outer)
	return p.distance_to(along * t)


# The least distance in the cut's plane, (ahead, up) from the hand's centre, between the ring
# sector from the inner to the outer radius and from the elevation lo to hi, and the upright segment
# at x = ahead from y = bottom to y = top. Zero when they meet. Otherwise the two closest points of
# the pair lie on the boundaries, and the least of these candidates is exact: the segment's ends
# against the whole sector; the sector's four corners against the segment; and the one place where
# an arc's inside meets the segment's inside square to both, the arc's point at elevation 0, level
# with the hand, which faces an upright segment horizontally. A radial edge's inside against the
# segment's inside is never closest unless they cross, which is a meeting: two segments that do
# not cross are closest at an end of one.
static func _sector_to_upright(
	ahead: float,
	bottom: float,
	top: float,
	lo: float,
	hi: float,
	combat: CombatConfig,
) -> float:
	var inner := combat.hand_offset
	var outer := combat.hand_offset + combat.blade_length
	if _upright_meets_sector(ahead, bottom, top, lo, hi, inner, outer):
		return 0.0
	var low_end := Vector2(ahead, bottom)
	var high_end := Vector2(ahead, top)
	var nearest := minf(
		_to_sector(low_end, lo, hi, inner, outer),
		_to_sector(high_end, lo, hi, inner, outer),
	)
	for phi: float in [lo, hi]:
		var along := Vector2(cos(phi), sin(phi))
		for radius: float in [inner, outer]:
			var corner := along * radius
			var on := Vector2(ahead, clampf(corner.y, bottom, top))
			nearest = minf(nearest, corner.distance_to(on))
	if lo <= 0.0 and 0.0 <= hi and bottom <= 0.0 and 0.0 <= top:
		for radius: float in [inner, outer]:
			nearest = minf(nearest, absf(ahead - radius))
	return nearest


# Whether the upright segment meets the sector: on the line x = ahead, the heights inside the ring
# are two bands, |y| between sqrt(inner² - ahead²) and sqrt(outer² - ahead²); the heights within
# the elevations are one band, ahead·tan(lo) to ahead·tan(hi), for a line ahead of the axis (the
# elevations stay within ±90°, so the sector lies ahead of it).
static func _upright_meets_sector(
	ahead: float,
	bottom: float,
	top: float,
	lo: float,
	hi: float,
	inner: float,
	outer: float,
) -> bool:
	if ahead <= 0.0 or ahead > outer:
		return false
	var from := maxf(bottom, ahead * tan(lo))
	var to := minf(top, ahead * tan(hi))
	if from > to:
		return false
	var ring_low := sqrt(maxf(0.0, inner * inner - ahead * ahead))
	var ring_high := sqrt(outer * outer - ahead * ahead)
	var upper := maxf(from, ring_low) <= minf(to, ring_high)
	var lower := maxf(from, -ring_high) <= minf(to, -ring_low)
	return upper or lower


# The least distance in the cut's plane from the point p to the ring sector, as _flat_distance
# measures the flat one: inside the elevations it is the radial distance, and outside them the
# nearest point lies on one of the two edge blades.
static func _to_sector(p: Vector2, lo: float, hi: float, inner: float, outer: float) -> float:
	var nearest := minf(_to_ray(p, lo, inner, outer), _to_ray(p, hi, inner, outer))
	var radius := p.length()
	if radius == 0.0:
		return minf(nearest, inner)
	var angle := atan2(p.y, p.x)
	if angle >= lo and angle <= hi:
		nearest = minf(nearest, maxf(0.0, maxf(inner - radius, radius - outer)))
	return nearest


# The distance in the cut's plane from p to the edge blade at the elevation phi.
static func _to_ray(p: Vector2, phi: float, inner: float, outer: float) -> float:
	var along := Vector2(cos(phi), sin(phi))
	var t := clampf(p.dot(along), inner, outer)
	return p.distance_to(along * t)
