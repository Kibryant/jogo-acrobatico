# The rules box of the fighter (visao-geral.md, "O estado em quatro caixas"): flat values only,
# which netfox records field by field through paths like ":state:mode" (DEC-0022). The body box,
# position and velocity, lives on the Fighter node. Times are stamps, the tick something
# happened, never counters (visao-geral.md, "Carimbo, não contagem").
class_name FighterState
extends RefCounted

# The state machine as data (DEC-0022): the mode and the tick it began. GROUND and AIR change by
# contact, in after_move; DASH is a committed mode, which a command starts and only its own rule
# ends, both in before_move (DEC-0041). WALL_RUN is committed too, the input neither turns nor
# brakes it: the contact starts it in after_move, and it ends by its time, the wall jump or a hit
# taken in before_move, or by the contact lost in after_move (DEC-0041; movimento.md, "Corrida na
# parede"; DEC-0061 §7). GRAPPLE is the pull toward the hook's point, committed too: it starts when
# the cable has flown and ends by its own release, a hit taken included, both in before_move
# (DEC-0041; movimento.md, "Gancho").
enum Mode {
	GROUND,
	AIR,
	DASH = 2,
	WALL_RUN = 3,
	GRAPPLE = 4,
}

# The second state machine, parallel to the mode (DEC-0022; DEC-0051 §6; visao-geral.md, "A
# máquina de estados"): the phase of the swing in progress, changed only by Combat.step. A swing
# goes WINDUP, ACTIVE and RECOVERY, each counted from the tick it began, and back to NONE; no input
# cuts it (DEC-0016). TASK-12.2 adds the guard and the two stuns (DEC-0055 §1): BLOCK is the guard,
# since the tick it began to rise, up once guard_raise_ticks have passed; HITSTUN and BLOCKSTUN
# hold the fighter until stun_until_tick, after a hit taken or a hit blocked. TASK-12.3 appends
# three (DEC-0056 §1): PARRY is the parry's stance, since the tick it fired, its window the first
# parry_window_ticks; FEINT is the feint's recovery, since the tick the guard button cut the
# charged's windup; PARRIED is the stun of whoever was parried, until stun_until_tick like the
# other two. TASK-12.4 appends two (DEC-0058 §1): GRABBING is whoever grabbed, held from the tick
# the photo shows the grab until the hold ends; GRABBED is whoever was grabbed, held and then
# unable to act until stun_until_tick, which the tech brings forward to the hold's end.
enum Action {
	NONE,
	WINDUP,
	ACTIVE,
	RECOVERY,
	BLOCK,
	HITSTUN,
	BLOCKSTUN,
	PARRY,
	FEINT,
	PARRIED,
	GRABBING,
	GRABBED,
}

# The stamp of "never": far enough in the past that no window reaches it, so a fresh state
# never reads as a press or a ledge. Any tick minus NEVER still fits in 64-bit ints.
const NEVER := -1073741824

# A fresh state stands on the floor, as at a spawn point, since forever and with no stamps.
var mode: Mode = Mode.GROUND
var mode_since := NEVER
# The engine's verdict at the end of the last tick (MoveFacts.on_floor).
var on_floor := true
# The tick whose after_move first saw the body off the floor; the coyote counts from it.
var left_floor_tick := NEVER
# The slot of the buffer, one for every command (movimento.md, "Perdão"; DEC-0039): the command
# of the last press still waiting and its tick. A new press takes the slot; the command that
# fires, or a press whose window closed, leaves it empty (FighterCommand.NONE and NEVER).
var buffered_command: StringName = FighterCommand.NONE
var buffered_tick := NEVER
# Jumps since the floor, 0 to 2: the jump makes it 1, the double jump 2, the floor renews it, and
# so does a run on another wall. A run back on the same wall keeps it, so a 2 there stays a 2
# through the next wall jump: spent stays spent (DEC-0047 §2).
var jumps_used := 0
# Where the body looks, in rad: the camera's yaw (movimento.md, "Princípios"), and through a swing,
# from the windup to the end, the swing's direction, action_yaw (DEC-0057 §3).
var facing_yaw := 0.0
# The stamina as a value and a stamp (movimento.md, "Stamina": "Como se guarda"): the bar right
# after the last spend and the tick of that spend. Stamina.at computes the bar from the tick;
# never spent, the bar is full.
var stamina_at_spend := 0.0
var stamina_spent_tick := NEVER
# The tick of the double jump of this flight; the floor or a run on another wall clears it, and a
# run back on the same wall keeps it (DEC-0047 §2). The key its visual signal plays by, once per
# event (DEC-0031; TASK-10.4).
var double_jump_tick := NEVER
# The tick the last dash started: the dash lasts dash_ticks from it, and the next one may start
# dash_ticks + dash_cooldown_ticks after it, so the cooldown counts from the end (movimento.md,
# "Dash": "Recarga"). It stays after the dash; NEVER is a dash that never happened.
var dash_tick := NEVER
# Where the last dash goes: a horizontal unit vector, fixed on its first tick (movimento.md,
# "Dash": "Direção").
var dash_direction := Vector3.ZERO
# The wall of the run now, or of the last one (DEC-0042 §2): the flattened unit normal of its face
# and its identity, the collider's node path relative to the Arena, never an engine id. They stay
# after the run, until the floor clears them or another wall takes their place; another fighter's
# head changes neither (DEC-0047 §3; DEC-0046 §1). Against them the same wall accepts a run back
# only in a flight that began with a wall jump, and that run renews nothing (movimento.md,
# "Corrida na parede": "Mesma parede"; DEC-0047; DEC-0048). A seam passes the run to the next
# block of the plane (F-129).
var wall_normal := Vector3.ZERO
var wall_id: StringName = &""
# The tick of the last wall jump: the key its visual signal plays by (DEC-0031). It stays after
# the jump; NEVER is a wall jump that never happened.
var wall_jump_tick := NEVER
# The grapple (movimento.md, "Gancho"; DEC-0044). The tick the hook was fired, while a cable is in
# the air, flying or pulling; NEVER when none is. The cable flies grapple_attach_ticks from it.
var grapple_fired_tick := NEVER
# Where the hook bit: the point the aim found on the fire, fixed until the release; the pull takes
# the feet to it.
var grapple_point := Vector3.ZERO
# The tick of the last release: the cooldown counts from it, as the dash's counts from its end
# ("Recarga"). It stays after the release; NEVER is a grapple that never happened.
var grapple_end_tick := NEVER
# Another fighter's head under the feet (movimento.md, "O corpo": "A cabeça do outro"; TASK-10.7):
# the horizontal unit vector away from the fighter below while the body is on its head, ZERO off
# it; and the tick the contact with that head began, the key its cue plays by (DEC-0031), NEVER
# off it. after_move writes them from the head facts; before_move slides along slide_off_dir.
var slide_off_dir := Vector3.ZERO
var head_landing_tick := NEVER
# The action (combate.md, "O leve no tick"; DEC-0051 §6): the phase, the tick it began and the
# move by its ID (FighterCommand.LIGHT_ATTACK), never the Resource (F-007 §5). Out of a swing the
# move is empty.
var action: Action = Action.NONE
var action_since := NEVER
var action_move: StringName = &""
# Where the swing goes, in rad: on every tick of the windup, the camera's yaw turned toward the
# point of the aim line at the convergence (Aim.swing_yaw; combate.md, "A espada na mira";
# DEC-0057 §2), fixed from the first active tick to the end ("A direção").
var action_yaw := 0.0
# The contact (DEC-0026 §3): stamped on the attacker's own state on the tick its slice touched,
# with the target's name, the photo's key, and the move. It stays after the swing; a swing whose
# active window holds a stamp tests the blade no more (Q-26).
var contact_tick := NEVER
var contact_target: StringName = &""
var contact_move: StringName = &""
# The health (partida.md, "A vida sem partida"): 0 in a fresh state, filled with the combat's
# max at the spawn; never below 0.
var health := 0
# The tick of the contact of the last hit taken: the key of the flash and the refill's clock.
var hurt_tick := NEVER
# The stun (combate.md, "O tranco no tick"; DEC-0055 §1): the tick a fighter in HITSTUN or
# BLOCKSTUN acts again, the contact plus the stun plus the hitstop. It stays after the stun.
var stun_until_tick := NEVER
# The tick of the contact of the last hit blocked: the key of the block's cues, and what the
# attacker reads in the photo to know the hit was blocked (DEC-0055 §4). It stays, like hurt_tick.
var block_tick := NEVER
# The hitstop (combate.md, "A paradinha no tick"; DEC-0055 §5): the last frozen tick. A tick at or
# before it only fills the slot and takes new contacts, and the body does not move.
var frozen_until_tick := NEVER
# The parry (combate.md, "O carregado, o parry e a finta no tick"; DEC-0056 §1 and §4): on whoever
# parried, the contact of the last charged parried, which ends the stance parry_recovery_ticks
# later; on whoever was parried, the contact of the last swing parried, stamped two ticks after it,
# when the photo first shows the parry. Both stay, like hurt_tick, and key the cues.
var parry_tick := NEVER
var parried_tick := NEVER
# The grab (combate.md, "A quebra, o tech e a esquiva no tick"; DEC-0058 §1, §4 and §5), both on
# whoever was grabbed: the contact of the last grab taken, stamped on the tick after it, which
# whoever grabbed reads in the photo; and the tick the last tech counted, which whoever grabbed
# reads to let go two ticks later. Both stay, like hurt_tick, and key the cues.
var grabbed_tick := NEVER
var tech_tick := NEVER
# The tech's press (combate.md, "O tech": "O tech não passa pela vaga"; DEC-0058 §5): on whoever was
# grabbed, the tick of the first press of the guard break after the contact of the last grab, up to
# the last held tick, read from the input and never from the slot, so no other key replaces it. The
# tech counts on it, or on the first tick after it that is not frozen. It stays, like tech_tick.
var tech_press_tick := NEVER
# The strike per impulse (combate.md, "A matriz no tick": "Um golpe por pulo"; glossario.md,
# "Impulso"; DEC-0053; DEC-0061 §8), two stamps, never a flag: the tick of the last impulse, the
# body leaving the floor standing, the double jump, the wall jump or a release of the grapple; and
# the tick the last strike that descends fired. The flight has its strike while the impulse is
# newer than the strike; both NEVER, it has none. Both stay, like wall_jump_tick.
var impulse_tick := NEVER
var air_light_tick := NEVER


# An equal and independent state: the rules change the copy, never the state they receive.
func copy() -> FighterState:
	var other := FighterState.new()
	other.mode = mode
	other.mode_since = mode_since
	other.on_floor = on_floor
	other.left_floor_tick = left_floor_tick
	other.buffered_command = buffered_command
	other.buffered_tick = buffered_tick
	other.jumps_used = jumps_used
	other.facing_yaw = facing_yaw
	other.stamina_at_spend = stamina_at_spend
	other.stamina_spent_tick = stamina_spent_tick
	other.double_jump_tick = double_jump_tick
	other.dash_tick = dash_tick
	other.dash_direction = dash_direction
	other.wall_normal = wall_normal
	other.wall_id = wall_id
	other.wall_jump_tick = wall_jump_tick
	other.grapple_fired_tick = grapple_fired_tick
	other.grapple_point = grapple_point
	other.grapple_end_tick = grapple_end_tick
	other.slide_off_dir = slide_off_dir
	other.head_landing_tick = head_landing_tick
	other.action = action
	other.action_since = action_since
	other.action_move = action_move
	other.action_yaw = action_yaw
	other.contact_tick = contact_tick
	other.contact_target = contact_target
	other.contact_move = contact_move
	other.health = health
	other.hurt_tick = hurt_tick
	other.stun_until_tick = stun_until_tick
	other.block_tick = block_tick
	other.frozen_until_tick = frozen_until_tick
	other.parry_tick = parry_tick
	other.parried_tick = parried_tick
	other.grabbed_tick = grabbed_tick
	other.tech_tick = tech_tick
	other.tech_press_tick = tech_press_tick
	other.impulse_tick = impulse_tick
	other.air_light_tick = air_light_tick
	return other
