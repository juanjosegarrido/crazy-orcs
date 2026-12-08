class_name OrcView
extends Node2D
## Vista del Orco (ADR 0007): se coloca con WorldSpace y se dibuja con OrcPainter.

var _model: OrcModelData
var _skin: SkinData
var _size := Vector2(44, 52)
var _pose := OrcPose.new()


static func pose_for(orc: OrcState, phase: RunSimulation.Phase, death_progress: float) -> OrcPose:
	var pose := OrcPose.new()
	pose.anim_time = orc.anim_time
	if phase == RunSimulation.Phase.DYING:
		pose.kind = OrcPose.Kind.DEATH
		pose.death_progress = death_progress
	elif orc.grounded:
		pose.kind = OrcPose.Kind.RUN
	else:
		pose.kind = OrcPose.Kind.JUMP
		pose.double_jump = orc.jumps_used >= 2
	return pose


func show_avatar(model: OrcModelData, skin: SkinData) -> void:
	_model = model
	_skin = skin
	queue_redraw()


func update_pose(orc: OrcState, phase: RunSimulation.Phase, death_progress: float) -> void:
	_size = Vector2(orc.width, orc.height)
	position = WorldSpace.to_view(Vector2(orc.x, orc.y + orc.height))
	_pose = pose_for(orc, phase, death_progress)
	queue_redraw()


func _draw() -> void:
	if _model != null and _skin != null:
		OrcPainter.draw(self, _model, _skin, _pose, Rect2(Vector2.ZERO, _size))
