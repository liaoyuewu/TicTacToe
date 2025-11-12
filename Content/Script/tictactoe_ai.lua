local Core = require("tictactoe_core")
local M = {}

-- 评估函数
local function evaluate(result, ai_player)
    local opponent_player = (ai_player == Core.PLAYER_X) and Core.PLAYER_O or Core.PLAYER_X

    if result == Core.RESULT_WIN_X then
        return (ai_player == Core.PLAYER_X) and 10 or -10
    elseif result == Core.RESULT_WIN_O then
        return (ai_player == Core.PLAYER_O) and 10 or -10
    elseif result == Core.RESULT_DRAW then
        return 0
    end
    return 0
end

-- Minimax+剪枝
local function minimax(board, depth, is_maximizing_player, ai_player, alpha, beta)
    local result = Core.check_game_over(board)
    if result ~= Core.RESULT_NONE then
        return evaluate(result, ai_player)
    end

    local moves = Core.get_available_moves(board)
    local current_player = is_maximizing_player and ai_player or ((ai_player == Core.PLAYER_X) and Core.PLAYER_O or Core.PLAYER_X)

    if is_maximizing_player then
        local best_score = -math.huge
        for _, move in ipairs(moves) do
            local new_board = Core.copy_board(board)
            Core.make_move(new_board, move.row, move.col, current_player)
            local score = minimax(new_board, depth + 1, false, ai_player, alpha, beta)
            best_score = math.max(best_score, score)
            alpha = math.max(alpha, best_score) -- 更新alpha
            if beta <= alpha then
                break -- β剪枝
            end
        end
        return best_score
    else
        local best_score = math.huge
        for _, move in ipairs(moves) do
            local new_board = Core.copy_board(board)
            Core.make_move(new_board, move.row, move.col, current_player)
            local score = minimax(new_board, depth + 1, true, ai_player, alpha, beta)
            best_score = math.min(best_score, score)
            beta = math.min(beta, best_score) -- 更新beta
            if beta <= alpha then
                break -- α剪枝
            end
        end
        return best_score
    end
end

function M.find_best_move(board, ai_player)
    local best_move = nil
    local moves = Core.get_available_moves(board)

    if #moves == 0 then
        return nil
    end

    local best_score = -math.huge
    local alpha = -math.huge
    local beta = math.huge

    for _, move in ipairs(moves) do
        local new_board = Core.copy_board(board)
        Core.make_move(new_board, move.row, move.col, ai_player)
        local score = minimax(new_board, 0, false, ai_player, alpha, beta)
        if score > best_score then
            best_score = score
            best_move = move
        end
    end

    return best_move
end

return M