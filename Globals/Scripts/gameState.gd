extends Node

var run: RunState

func newRun() -> void:
	run = RunState.new()
	run.credits = 10
	run.save()

func continueRun() -> bool:
	run = RunState.load()
	return run != null

func saveRun() -> void:
	if run:
		run.save()

func endRun() -> void:
	RunState.deleteSave()
	run = null
