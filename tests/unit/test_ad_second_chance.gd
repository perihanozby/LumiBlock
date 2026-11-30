extends RefCounted

func run(t) -> void:
	var session := GameSession.new(22)
	for y in BoardModel.SIZE:
		for x in BoardModel.SIZE:
			session.board.cells[y][x] = 0
	session.board.cells[0][0] = -1
	session.tray.assign([PieceGenerator.make_piece("mono", 0), null, null])
	session.score = 120
	session.lines = 2
	session.streak = 2
	session.grace = 1
	session.finish("over")
	var board_before := session.board.to_dict()
	t.check(session.can_take_second_chance(),"classic can continue when an empty cell exists")
	t.check(session.take_second_chance(),"reward continues the finished session")
	t.check_eq(session.board.to_dict(),board_before,"reward preserves board")
	t.check_eq(session.score,120,"reward grants no points")
	t.check_eq(session.lines,2,"reward grants no lines")
	t.check_eq(session.streak,0,"reward ends the earlier combo")
	t.check(session.board.can_place(session.tray[0].shape,Vector2i.ZERO),"rescue piece has a legal placement")
	var restored := GameSession.from_dict(session.to_dict())
	restored.finish("over")
	t.check(not restored.take_second_chance(),"the used reward survives restoring a save")
	var daily := GameSession.new(12,"daily","2026-11-25")
	daily.finish("failed")
	t.check(not daily.take_second_chance(),"daily challenge stays unchanged")
	var original := SaveSchema.validate({"flags":{"finished_since_ad":9}})
	t.check_eq(original.flags.finished_since_ad,9,"historic saves preserve the counter for configurable caps")
