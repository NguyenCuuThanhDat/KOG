class_name MoveValidator
extends RefCounted

# Flood rule is shared by human move validation and AI move generation.
static var flood_active: bool = false

const DIR_ROOK = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const DIR_BISHOP = [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
const KNIGHT_OFFSETS = [Vector2i(1, 2), Vector2i(2, 1), Vector2i(-1, 2), Vector2i(-2, 1), Vector2i(1, -2), Vector2i(2, -1), Vector2i(-1, -2), Vector2i(-2, -1)]

static func inside(p: Vector2i) -> bool:
    return p.x >= 0 and p.x < 8 and p.y >= 0 and p.y < 8

static func piece_at(board: Dictionary, p: Vector2i) -> ChessPiece:
    return board.get(p) as ChessPiece

static func pseudo_moves(board: Dictionary, start: Vector2i, attacks_only: bool = false) -> Array[Vector2i]:
    var result: Array[Vector2i] = []
    var piece := piece_at(board, start)
    if piece == null:
        return _flood_filter(board, piece, start, result, attacks_only)
    if piece.kind == ChessPiece.Kind.PAWN:
        if piece.upgrade == "spear":
            # Spearman retains normal pawn movement and diagonal captures,
            # plus the ability to capture the enemy directly in front.
            var spear_dir: int = -1 if piece.side == ChessPiece.Side.WHITE else 1
            var spear_front: Vector2i = start + Vector2i(0, spear_dir)
            for dx in [-1, 1]:
                var spear_diag: Vector2i = start + Vector2i(dx, spear_dir)
                if not inside(spear_diag):
                    continue
                var spear_target: ChessPiece = piece_at(board, spear_diag)
                if attacks_only or (spear_target != null and spear_target.side != piece.side):
                    result.append(spear_diag)
            if inside(spear_front):
                var front_target: ChessPiece = piece_at(board, spear_front)
                if attacks_only:
                    result.append(spear_front)
                elif front_target != null:
                    if front_target.side != piece.side:
                        result.append(spear_front)
                else:
                    result.append(spear_front)
                    var spear_initial: int = 6 if piece.side == ChessPiece.Side.WHITE else 1
                    var spear_far: Vector2i = spear_front + Vector2i(0, spear_dir)
                    if start.y == spear_initial and not piece.moved and inside(spear_far) and piece_at(board, spear_far) == null:
                        result.append(spear_far)
            return _flood_filter(board, piece, start, result, attacks_only)
        var direction := -1 if piece.side == ChessPiece.Side.WHITE else 1
        for dx in [-1, 1]:
            var diagonal := start + Vector2i(dx, direction)
            if not inside(diagonal):
                continue
            var target := piece_at(board, diagonal)
            if attacks_only or (target != null and target.side != piece.side):
                result.append(diagonal)
        if attacks_only:
            return _flood_filter(board, piece, start, result, attacks_only)
        var forward := start + Vector2i(0, direction)
        if inside(forward) and piece_at(board, forward) == null:
            result.append(forward)
            var initial_row := 6 if piece.side == ChessPiece.Side.WHITE else 1
            var double_step := start + Vector2i(0, direction * 2)
            if start.y == initial_row and not piece.moved and piece_at(board, double_step) == null:
                result.append(double_step)
        return _flood_filter(board, piece, start, result, attacks_only)
    if piece.kind == ChessPiece.Kind.KNIGHT:
        for offset in KNIGHT_OFFSETS:
            _try_add(board, piece, start + offset, result, attacks_only)
        return _flood_filter(board, piece, start, result, attacks_only)
    if piece.kind == ChessPiece.Kind.KING:
        for offset in DIR_ROOK + DIR_BISHOP:
            _try_add(board, piece, start + offset, result, attacks_only)
        return _flood_filter(board, piece, start, result, attacks_only)
    if piece.kind == ChessPiece.Kind.QUEEN and piece.upgrade == "queen_knight" and piece.queen_l_uses < 2:
        for offset in KNIGHT_OFFSETS:
            var destination: Vector2i = start + offset
            if inside(destination) and queen_l_path_clear(board, start, offset):
                _try_add(board, piece, destination, result, attacks_only)
    var directions: Array = []
    if piece.kind == ChessPiece.Kind.ROOK or piece.kind == ChessPiece.Kind.QUEEN:
        directions.append_array(DIR_ROOK)
    if piece.kind == ChessPiece.Kind.BISHOP or piece.kind == ChessPiece.Kind.QUEEN:
        directions.append_array(DIR_BISHOP)
    if piece.kind == ChessPiece.Kind.BISHOP and piece.upgrade == "short_queen":
        directions.append_array(DIR_ROOK)
    for direction in directions:
        var square: Vector2i = start + direction
        var distance := 0
        while inside(square):
            distance += 1
            if piece.kind == ChessPiece.Kind.BISHOP and piece.upgrade == "short_queen" and distance > 2:
                break
            var target := piece_at(board, square)
            if target == null:
                result.append(square)
            else:
                if attacks_only or target.side != piece.side:
                    result.append(square)
                break
            square += direction
    return _flood_filter(board, piece, start, result, attacks_only)

static func _flood_filter(board: Dictionary, piece: ChessPiece, start: Vector2i, original: Array[Vector2i], attacks_only: bool) -> Array[Vector2i]:
    if not flood_active or piece == null:
        return original
    var from_river: bool = start.y in [3, 4]
    # Once a unit is IN the river it follows its own directions but may
    # travel only one square. The exception is the Knight, which walks to
    # an orthogonally adjacent square instead of jumping in an L.
    if from_river:
        var steps: Array[Vector2i] = []
        if piece.kind == ChessPiece.Kind.PAWN:
            steps.append(Vector2i(0, -1 if piece.side == ChessPiece.Side.WHITE else 1))
        elif piece.kind == ChessPiece.Kind.KNIGHT or piece.kind == ChessPiece.Kind.ROOK:
            steps.append_array(DIR_ROOK)
        elif piece.kind == ChessPiece.Kind.BISHOP:
            steps.append_array(DIR_BISHOP)
            if piece.upgrade == "short_queen":
                steps.append_array(DIR_ROOK)
        else: # King and Queen retain their own 8 directions.
            steps.append_array(DIR_ROOK)
            steps.append_array(DIR_BISHOP)
        var river_moves: Array[Vector2i] = []
        for step in steps:
            var dest: Vector2i = start + step
            if not inside(dest):
                continue
            var target: ChessPiece = piece_at(board, dest)
            if target != null and target.side == piece.side and not attacks_only:
                continue
            if piece.kind == ChessPiece.Kind.PAWN and not attacks_only and target != null and target.side == piece.side:
                continue
            river_moves.append(dest)
        return river_moves

    # On dry land all ordinary moves stay unchanged. Crossing into the water
    # requires a single step; a ray cannot jump over both flooded ranks.
    var filtered: Array[Vector2i] = []
    for dest in original:
        if _flood_path_allowed(start, dest):
            filtered.append(dest)
    # A Knight can step orthogonally INTO the water, where L-jumps are
    # impossible. No extra step is granted on dry land.
    if piece.kind == ChessPiece.Kind.KNIGHT:
        for direction in DIR_ROOK:
            var dest: Vector2i = start + direction
            if not inside(dest) or not (dest.y in [3, 4]):
                continue
            var target: ChessPiece = piece_at(board, dest)
            if (target == null or target.side != piece.side or attacks_only) and dest not in filtered:
                filtered.append(dest)
    return filtered

static func _flood_path_allowed(start: Vector2i, dest: Vector2i) -> bool:
    if start.y in [3, 4] or dest.y in [3, 4]:
        return maxi(absi(start.x - dest.x), absi(start.y - dest.y)) <= 1
    if (start.y < 3 and dest.y > 4) or (start.y > 4 and dest.y < 3):
        return false
    return true

# A queen's L move is legal if at least one of the two orthogonal L routes is clear.
# A knight ignores intermediate blockers (normal chess jumping rule).
static func queen_l_path_clear(board: Dictionary, start: Vector2i, offset: Vector2i) -> bool:
    var dx: int = signi(offset.x)
    var dy: int = signi(offset.y)
    var long_x: bool = absi(offset.x) == 2
    var first_a: Vector2i = start + Vector2i(dx, 0)
    var second_a: Vector2i = start + Vector2i(dx * 2, 0) if long_x else start + Vector2i(dx, dy)
    var first_b: Vector2i = start + Vector2i(0, dy)
    var second_b: Vector2i = start + Vector2i(dx, dy) if long_x else start + Vector2i(0, dy * 2)
    if not long_x:
        second_a = start + Vector2i(dx, dy)
        second_b = start + Vector2i(0, dy * 2)
    return (piece_at(board, first_a) == null and piece_at(board, second_a) == null) or (piece_at(board, first_b) == null and piece_at(board, second_b) == null)

# For trampling knights, prefer a route that crosses enemies; ties are stable.
static func knight_jump_victims(board: Dictionary, origin: Vector2i, destination: Vector2i, side: int) -> Array[Vector2i]:
    var offset: Vector2i = destination - origin
    var dx: int = signi(offset.x)
    var dy: int = signi(offset.y)
    var long_x: bool = absi(offset.x) == 2
    var route_a: Array[Vector2i] = []
    var route_b: Array[Vector2i] = []
    if long_x:
        route_a = [origin + Vector2i(dx, 0), origin + Vector2i(dx * 2, 0)]
        route_b = [origin + Vector2i(0, dy), origin + Vector2i(dx, dy)]
    else:
        route_a = [origin + Vector2i(0, dy), origin + Vector2i(0, dy * 2)]
        route_b = [origin + Vector2i(dx, 0), origin + Vector2i(dx, dy)]
    var best: Array[Vector2i] = []
    for route in [route_a, route_b]:
        var victims: Array[Vector2i] = []
        for square in route:
            var target: ChessPiece = piece_at(board, square)
            if target != null and target.side != side and target.kind != ChessPiece.Kind.KING:
                victims.append(square)
        if victims.size() > best.size():
            best = victims
    return best

# A sniper can hit ONLY the first occupied square on each diagonal ray.
static func bishop_snipe_targets(board: Dictionary, origin: Vector2i) -> Array[Vector2i]:
    var result: Array[Vector2i] = []
    var bishop: ChessPiece = piece_at(board, origin)
    if bishop == null or bishop.kind != ChessPiece.Kind.BISHOP:
        return result
    for direction in DIR_BISHOP:
        var square: Vector2i = origin + direction
        while inside(square):
            var occupant: ChessPiece = piece_at(board, square)
            if occupant != null:
                if occupant.side != bishop.side and occupant.kind != ChessPiece.Kind.KING:
                    result.append(square)
                break
            square += direction
    return result

static func _try_add(board: Dictionary, piece: ChessPiece, target_pos: Vector2i, result: Array[Vector2i], attacks_only: bool) -> void:
    if not inside(target_pos):
        return
    var target := piece_at(board, target_pos)
    if attacks_only or target == null or target.side != piece.side:
        result.append(target_pos)

static func square_attacked(board: Dictionary, square: Vector2i, attacker_side: int) -> bool:
    for position in board.keys():
        var attacker := piece_at(board, position)
        if attacker != null and attacker.side == attacker_side:
            if square in pseudo_moves(board, position, true):
                return true
    return false

static func has_king(board: Dictionary, side: int) -> bool:
    for piece in board.values():
        if piece.side == side and piece.kind == ChessPiece.Kind.KING:
            return true
    return false

static func king_in_check(board: Dictionary, side: int) -> bool:
    for position in board.keys():
        var piece := piece_at(board, position)
        if piece != null and piece.side == side and piece.kind == ChessPiece.Kind.KING:
            var opponent := ChessPiece.Side.BLACK if side == ChessPiece.Side.WHITE else ChessPiece.Side.WHITE
            return square_attacked(board, position, opponent)
    return false # Levels 1–9 deliberately have no black king.

static func simulate(board: Dictionary, origin: Vector2i, destination: Vector2i, promotion: int = ChessPiece.Kind.QUEEN) -> Dictionary:
    var result := board.duplicate()
    var original := piece_at(board, origin)
    if original == null:
        return result
    var moved_piece := original.clone()
    moved_piece.moved = true
    if moved_piece.kind == ChessPiece.Kind.PAWN and destination.y == (0 if moved_piece.side == ChessPiece.Side.WHITE else 7):
        moved_piece.kind = promotion
    result.erase(origin)
    result[destination] = moved_piece
    return result

static func legal_moves(board: Dictionary, start: Vector2i) -> Array[Vector2i]:
    var legal: Array[Vector2i] = []
    var piece := piece_at(board, start)
    if piece == null:
        return legal
    for destination in pseudo_moves(board, start):
        var target := piece_at(board, destination)
        # Kings are never captured directly: checkmate/no legal move ends the run.
        if target != null and target.kind == ChessPiece.Kind.KING and target.side == ChessPiece.Side.WHITE:
            continue
        var simulated := simulate(board, start, destination)
        if not king_in_check(simulated, piece.side):
            legal.append(destination)
    return legal

static func all_moves(board: Dictionary, side: int) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    for origin in board.keys():
        var piece := piece_at(board, origin)
        if piece != null and piece.side == side:
            for destination in legal_moves(board, origin):
                result.append({"from": origin, "to": destination})
    return result

static func has_legal_move(board: Dictionary, side: int) -> bool:
    return not all_moves(board, side).is_empty()
