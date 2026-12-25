class_name ChessAI
extends RefCounted

# Tactical 1-ply evaluation with opponent best-capture reply.
# No machine learning or external chess engine required.
const VALUES := {ChessPiece.Kind.PAWN: 100, ChessPiece.Kind.KNIGHT: 320, ChessPiece.Kind.BISHOP: 330, ChessPiece.Kind.ROOK: 500, ChessPiece.Kind.QUEEN: 900, ChessPiece.Kind.KING: 20000}

static func choose_move(board: Dictionary, level: int, meteor_warning: Array[Vector2i] = [], lava_cells: Dictionary = {}) -> Dictionary:
    var options := MoveValidator.all_moves(board, ChessPiece.Side.BLACK)
    if options.is_empty():
        return {}
    var best: Dictionary = options[0]
    var best_score := -10000000.0
    for option in options:
        var origin: Vector2i = option["from"]
        var target: Vector2i = option["to"]
        var captured := MoveValidator.piece_at(board, target)
        var score := randf_range(-9.0, 9.0)
        if target in meteor_warning:
            score -= 3000.0
        if origin in meteor_warning and target not in meteor_warning:
            score += 1700.0
        if lava_cells.has(target):
            var entrant: ChessPiece = board[origin]
            var lethal_visits: int = 2 if entrant.kind == ChessPiece.Kind.PAWN else 3
            score -= 4200.0 if entrant.lava_visits + 1 >= lethal_visits else 35.0
        if captured != null:
            score += float(VALUES[captured.kind]) * 1.15
        var future := MoveValidator.simulate(board, origin, target)
        var moved := MoveValidator.piece_at(future, target)
        if moved.kind == ChessPiece.Kind.QUEEN and board[origin].kind == ChessPiece.Kind.PAWN:
            score += 800.0
        if MoveValidator.king_in_check(future, ChessPiece.Side.WHITE):
            score += 90.0
        score += float(3 - abs(3 - target.x)) * 3.0
        if level >= 3:
            # Penalize pieces immediately exposed to a cheaper attacker.
            if MoveValidator.square_attacked(future, target, ChessPiece.Side.WHITE):
                score -= float(VALUES[moved.kind]) * 0.7
        if level >= 5:
            # Look at the strongest immediate capture available to White.
            var worst_reply := 0.0
            for reply in MoveValidator.all_moves(future, ChessPiece.Side.WHITE):
                var victim := MoveValidator.piece_at(future, reply["to"])
                if victim != null:
                    worst_reply = maxf(worst_reply, float(VALUES[victim.kind]))
            score -= worst_reply * 0.8
        if score > best_score:
            best_score = score
            best = option
    return best
