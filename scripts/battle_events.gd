class_name BattleEvents
extends RefCounted

# A single optional hazard for each Advanced battle. The model owns all event
# state; the board reads it and never decides game rules independently.
const EVENT_NAMES := {
    "flood": "NGẬP LỤT", "volcano": "NÚI LỬA PHUN TRÀO",
    "bounty": "TRUY NÃ", "meteor": "SAO BĂNG"
}
const BASE_REWARDS := {
    ChessPiece.Kind.PAWN: 5, ChessPiece.Kind.KNIGHT: 15,
    ChessPiece.Kind.BISHOP: 15, ChessPiece.Kind.ROOK: 25,
    ChessPiece.Kind.QUEEN: 45, ChessPiece.Kind.KING: 60
}
var game
var kind: String = ""
var lava_cells: Dictionary = {}
var bounty_original: Array[ChessPiece] = []
var bounty_remaining: Array[ChessPiece] = []
var bounty_captured: Array[ChessPiece] = []
var bounty_limit: int = 0
var bounty_turns: int = 0
var bounty_failed: bool = false
var bounty_elite_included: bool = false
var audit_text: String = ""
var audit_paid: bool = false
var meteor_center := Vector2i(-1, -1)
var meteor_wait: int = 0
var meteor_white_left: int = 0
var meteor_black_left: int = 0
var meteor_count: int = 0

func begin(manager, selected: String) -> void:
    game = manager
    kind = selected
    audit_text = ""
    audit_paid = false
    lava_cells.clear()
    bounty_original.clear()
    bounty_remaining.clear()
    bounty_captured.clear()
    bounty_failed = false
    bounty_elite_included = false
    bounty_turns = 0
    meteor_center = Vector2i(-1, -1)
    meteor_count = 0
    meteor_wait = 0
    MoveValidator.flood_active = kind == "flood"
    if kind == "volcano":
        var candidates: Array[Vector2i] = []
        for y in range(8):
            for x in range(8):
                var sq := Vector2i(x, y)
                if not game.board.has(sq):
                    candidates.append(sq)
        candidates.shuffle()
        for i in range(mini(randi_range(4, 7), candidates.size())):
            lava_cells[candidates[i]] = true
    elif kind == "bounty":
        var candidates: Array[ChessPiece] = []
        for piece in game.board.values():
            if piece.side == ChessPiece.Side.BLACK and piece.kind != ChessPiece.Kind.KING:
                candidates.append(piece)
        candidates.shuffle()
        var count: int = mini(randi_range(1, 3), candidates.size())
        for i in range(count):
            bounty_original.append(candidates[i])
            bounty_remaining.append(candidates[i])
            if candidates[i].upgrade != "":
                bounty_elite_included = true
        # A time budget that grows with the number of objectives and their
        # starting distance, without growing excessively in late levels.
        var distance_sum: int = 0
        for wanted in bounty_original:
            var target_sq: Vector2i = _find_piece(wanted)
            var best: int = 14
            for pos in game.board.keys():
                var ally: ChessPiece = game.board[pos]
                if ally.side == ChessPiece.Side.WHITE:
                    best = mini(best, absi(pos.x - target_sq.x) + absi(pos.y - target_sq.y))
            distance_sum += best
        bounty_limit = clampi(6 + 3 * count + ceili(float(distance_sum) / maxf(2.0 * count, 1.0)), 9, 20)
    elif kind == "meteor":
        meteor_wait = randi_range(4, 8)

func label() -> String:
    if kind == "":
        return ""
    if kind == "bounty":
        return "TRUY NÃ · %d/%d mục tiêu · %d/%d lượt Trắng" % [bounty_captured.size(), bounty_original.size(), bounty_turns, bounty_limit]
    if kind == "meteor":
        if meteor_center.x >= 0:
            return "SAO BĂNG · Di tản! Trắng %d, Đen %d lượt" % [meteor_white_left, meteor_black_left]
        if meteor_count >= 3:
            return "SAO BĂNG · Đã kết thúc 3 đợt"
        return "SAO BĂNG · Đợt %d/3 · Sau %d lượt" % [meteor_count + 1, maxi(0, meteor_wait)]
    if kind == "volcano":
        return "NÚI LỬA · Đi vào nham thạch quá số lần cho phép sẽ mất quân"
    return "NGẬP LỤT · Qua sông chỉ được di chuyển từng ô"

func is_wanted(piece: ChessPiece) -> bool:
    return kind == "bounty" and piece in bounty_remaining and not bounty_failed

# The event subsystem never calculates ordinary capture rewards.
# Return true only when this piece is an active wanted target; in that case
# GameManager withholds the normal reward and the audit pays it later.
func register_bounty_capture(piece: ChessPiece) -> bool:
    if not is_wanted(piece):
        return false
    bounty_remaining.erase(piece)
    bounty_captured.append(piece)
    return true

func after_move(piece: ChessPiece, square: Vector2i) -> void:
    if kind != "volcano":
        return
    if not lava_cells.has(square):
        piece.lava_still_turns = 0
        return
    piece.lava_visits += 1
    piece.lava_still_turns = 0
    piece.lava_enter_turn = game._completed_turns(piece.side) + 1
    var limit: int = 2 if piece.kind == ChessPiece.Kind.PAWN else 3
    if piece.lava_visits >= limit:
        _remove_piece(piece, "Nham thạch nuốt chửng quân vừa bước vào!")

func on_turn_finished(side: int) -> void:
    if kind == "volcano":
        # The arrival turn does not count as one of two turns spent standing.
        for sq in game.board.keys():
            var piece: ChessPiece = game.board[sq]
            if piece.side != side or not lava_cells.has(sq):
                continue
            if game._completed_turns(side) <= piece.lava_enter_turn:
                continue
            piece.lava_still_turns += 1
            if piece.lava_still_turns >= 2:
                _remove_piece(piece, "Quân đứng quá lâu trên nham thạch đã bị thiêu rụi!")
    elif kind == "bounty" and side == ChessPiece.Side.WHITE and not bounty_failed and not bounty_remaining.is_empty():
        bounty_turns += 1
        if bounty_turns >= bounty_limit:
            bounty_failed = true
            bounty_remaining.clear()
            game.message += " | Lệnh truy nã hết hạn!"
    elif kind == "meteor":
        if meteor_count >= 3:
            return
        if meteor_center.x < 0:
            meteor_wait -= 1
            if meteor_wait <= 0:
                meteor_center = Vector2i(randi_range(1, 6), randi_range(1, 6))
                meteor_white_left = 2
                meteor_black_left = 2
                game.message += " | SAO BĂNG: cảnh báo vùng tím, mỗi bên còn 2 lượt!"
        else:
            if side == ChessPiece.Side.WHITE:
                meteor_white_left -= 1
            else:
                meteor_black_left -= 1
            if meteor_white_left <= 0 and meteor_black_left <= 0:
                # Notify the board before removing the hit zone, so it can
                # animate an actual falling rock and impact blast.
                game.visual_event.emit("meteor_impact", meteor_center)
                game.sfx_requested.emit("meteor_impact")
                for sq in meteor_tiles():
                    if game.board.has(sq):
                        var piece: ChessPiece = game.board[sq]
                        game.board.erase(sq)
                meteor_count += 1
                meteor_center = Vector2i(-1, -1)
                meteor_wait = randi_range(4, 8)
                game.message += " | Thiên thạch đã giáng xuống!"

func meteor_tiles() -> Array[Vector2i]:
    var result: Array[Vector2i] = []
    if meteor_center.x < 0:
        return result
    for y in range(meteor_center.y - 1, meteor_center.y + 2):
        for x in range(meteor_center.x - 1, meteor_center.x + 2):
            if MoveValidator.inside(Vector2i(x, y)):
                result.append(Vector2i(x, y))
    return result

func finish_audit() -> int:
    if audit_paid or kind != "bounty" or bounty_original.is_empty():
        return 0
    audit_paid = true
    var full: bool = bounty_remaining.is_empty() and not bounty_failed and bounty_captured.size() == bounty_original.size()
    var base_sum: int = 0
    for piece in bounty_captured:
        base_sum += int(BASE_REWARDS.get(piece.base_kind, 0))
    var multiplier: int = (30 if bounty_elite_included else 5) if full else 2
    var bonus: int = base_sum * multiplier
    audit_text = ("HOÀN THÀNH" if full else "CHƯA HOÀN THÀNH") + " NHIỆM VỤ TRUY NÃ\n"
    audit_text += "Mục tiêu đã hạ: %d/%d\n" % [bounty_captured.size(), bounty_original.size()]
    audit_text += "Tổng giá trị gốc: %d TOKEN\n" % base_sum
    audit_text += "Hệ số: x%d\n" % multiplier
    audit_text += "THƯỞNG KIỂM TOÁN: +%d TOKEN" % bonus
    return bonus

func _find_piece(piece: ChessPiece) -> Vector2i:
    for sq in game.board.keys():
        if game.board[sq] == piece:
            return sq
    return Vector2i(-1, -1)

func _remove_piece(piece: ChessPiece, note: String) -> void:
    var sq := _find_piece(piece)
    if MoveValidator.inside(sq):
        game.board.erase(sq)
        game.message += " | " + note
