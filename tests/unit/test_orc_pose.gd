extends GutTest

const P := RunSimulation.Phase


func _orc(grounded: bool, jumps := 0, anim := 0.5) -> OrcState:
	var o := OrcState.new()
	o.grounded = grounded
	o.jumps_used = jumps
	o.anim_time = anim
	return o


func test_running_on_ground() -> void:
	var pose := OrcView.pose_for(_orc(true), P.PLAYING, 0.0)
	assert_eq([pose.kind, pose.anim_time, pose.double_jump], [OrcPose.Kind.RUN, 0.5, false])


func test_jump_and_double_jump() -> void:
	assert_eq(OrcView.pose_for(_orc(false, 1), P.PLAYING, 0.0).kind, OrcPose.Kind.JUMP)
	var spin := OrcView.pose_for(_orc(false, 2), P.PLAYING, 0.0)
	assert_eq([spin.kind, spin.double_jump], [OrcPose.Kind.JUMP, true])


func test_death_uses_progress() -> void:
	var pose := OrcView.pose_for(_orc(false), P.DYING, 0.4)
	assert_eq([pose.kind, pose.death_progress], [OrcPose.Kind.DEATH, 0.4])


func test_ready_is_standing_run_pose() -> void:
	assert_eq(OrcView.pose_for(_orc(true), P.READY, 0.0).kind, OrcPose.Kind.RUN)
