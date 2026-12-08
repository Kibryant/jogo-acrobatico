# One sound of the combat tokens (visual-e-audio.md, "Os três canais por estado" and "O som na
# tela"; DEC-0031 §4 and §5; TASK-12.6): the third channel of a token, played on the "leitura" bus.
# Design data, immutable at runtime, read only by the screen: nothing of it enters the simulation
# (DEC-0004, rule 3).
class_name SoundData
extends Resource

## The sound: a mono WAV of a pack in assets/third_party, trimmed of its silence on import (DEC-0031
## §4: "Efeitos curtos em WAV mono com Trim").
@export var stream: AudioStream
## dB: the sound's level on the bus, 0 for the loudest, the parry's "clang". Claude's v0 reading
## (DEC-0017).
@export var volume_db := 0.0
## ms: where in the stream it starts, past a lead-in the trim keeps because it is louder than the
## trim's -50 dB.
@export var start_ms := 0
## The pitch the sound starts at. A sound of a windup reaches pitch_end on the windup's last tick:
## the charged's long sound rises (DEC-0031 §1: "Som longo, subindo"); with both equal, a steady
## pitch.
@export var pitch_start := 1.0
@export var pitch_end := 1.0
