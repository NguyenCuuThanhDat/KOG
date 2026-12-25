class_name LevelManager
extends RefCounted

const HOME_SQUARES := {
    ChessPiece.Kind.KING: [Vector2i(4, 7)],
    ChessPiece.Kind.QUEEN: [Vector2i(3, 7)],
    ChessPiece.Kind.ROOK: [Vector2i(0, 7), Vector2i(7, 7)],
    ChessPiece.Kind.BISHOP: [Vector2i(2, 7), Vector2i(5, 7)],
    ChessPiece.Kind.KNIGHT: [Vector2i(1, 7), Vector2i(6, 7)],
    ChessPiece.Kind.PAWN: [Vector2i(0, 6), Vector2i(1, 6), Vector2i(2, 6), Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6), Vector2i(7, 6)]
}
const ENEMY_LEVELS := [
    {ChessPiece.Kind.PAWN: 3},
    {ChessPiece.Kind.PAWN: 5},
    {ChessPiece.Kind.PAWN: 5, ChessPiece.Kind.KNIGHT: 1},
    {ChessPiece.Kind.PAWN: 5, ChessPiece.Kind.KNIGHT: 1, ChessPiece.Kind.BISHOP: 1},
    {ChessPiece.Kind.PAWN: 6, ChessPiece.Kind.KNIGHT: 2, ChessPiece.Kind.BISHOP: 1},
    {ChessPiece.Kind.PAWN: 6, ChessPiece.Kind.KNIGHT: 2, ChessPiece.Kind.BISHOP: 2, ChessPiece.Kind.ROOK: 1},
    {ChessPiece.Kind.PAWN: 7, ChessPiece.Kind.KNIGHT: 2, ChessPiece.Kind.BISHOP: 2, ChessPiece.Kind.ROOK: 2},
    {ChessPiece.Kind.PAWN: 8, ChessPiece.Kind.KNIGHT: 2, ChessPiece.Kind.BISHOP: 2, ChessPiece.Kind.ROOK: 2},
    {ChessPiece.Kind.PAWN: 8, ChessPiece.Kind.KNIGHT: 2, ChessPiece.Kind.BISHOP: 2, ChessPiece.Kind.ROOK: 2, ChessPiece.Kind.QUEEN: 1},
    {ChessPiece.Kind.PAWN: 8, ChessPiece.Kind.KNIGHT: 2, ChessPiece.Kind.BISHOP: 2, ChessPiece.Kind.ROOK: 2, ChessPiece.Kind.QUEEN: 1, ChessPiece.Kind.KING: 1}
]

static func enemy_start_squares(kind: int) -> Array:
    var result: Array = []
    for square in HOME_SQUARES[kind]:
        result.append(Vector2i(square.x, 7 - square.y))
    return result

static func enemy_board(level: int) -> Dictionary:
    var result: Dictionary = {}
    var counts: Dictionary = ENEMY_LEVELS[clampi(level - 1, 0, 9)]
    for kind in counts.keys():
        var available := enemy_start_squares(kind)
        # Fill the middle first for pawns, then work outwards.
        if kind == ChessPiece.Kind.PAWN:
            available = [Vector2i(3, 1), Vector2i(4, 1), Vector2i(2, 1), Vector2i(5, 1), Vector2i(1, 1), Vector2i(6, 1), Vector2i(0, 1), Vector2i(7, 1)]
        for i in range(counts[kind]):
            var enemy := ChessPiece.new(kind, ChessPiece.Side.BLACK)
            enemy.home_square = available[i]
            result[available[i]] = enemy
    return result

static func first_level() -> Dictionary:
    var result := enemy_board(1)
    var king := ChessPiece.new(ChessPiece.Kind.KING, ChessPiece.Side.WHITE)
    king.home_square = Vector2i(4, 7)
    result[king.home_square] = king
    var queen := ChessPiece.new(ChessPiece.Kind.QUEEN, ChessPiece.Side.WHITE)
    queen.home_square = Vector2i(3, 7)
    result[queen.home_square] = queen
    return result
