# The sounds of the combat tokens (visual-e-audio.md, "Os três canais por estado" and "O som na
# tela"; DEC-0031 §1, §4 and §5; TASK-12.6): one SoundData per sound of the table, read by
# TokenSounds by the state on screen, never by the simulation. A state's sound plays when the state
# first shows; an impact's, when its stamp first shows. The ranged weapon's draw waits for the bow,
# and the killing blow's deeper thud for the match's KO (TASK-12.7), by the order the orchestrator
# gave the tasks, not by a decision. Only a PC with a screen loads it (Match).
class_name SoundsData
extends Resource

## The light's windup, the strike that descends's too: a short "whoosh".
@export var light_windup: SoundData
## The charged's windup: a long sound, rising from its first tick to its last.
@export var charged_windup: SoundData
## The guard break's windup: a stomp.
@export var guard_break_windup: SoundData
## The active of a blade's swing: the "swish" of the cut.
@export var swing: SoundData
## The guard rising from rest: a low sound.
@export var guard_raise: SoundData
## The parry's stance, its window open: a touch.
@export var parry_window: SoundData
## The feint's cut: a dry snap.
@export var feint: SoundData
## A hit taken, the reaction: the "thud".
@export var hit: SoundData
## A light taken in the charged's windup, its armor: the muffled "thud".
@export var armor_hit: SoundData
## A hit blocked: the "tunk" of the impact.
@export var block: SoundData
## A parry that caught the swing: the "clang", the loudest sound of the game.
@export var parry: SoundData
## A grab that caught: a thump.
@export var grab: SoundData
## The tech, the answer to the grab: its snap.
@export var tech: SoundData
