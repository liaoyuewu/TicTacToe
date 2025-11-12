local Core = require("tictactoe_core")
local AI = require("tictactoe_ai")
local M = {}

M.MODE_PVP = 1 -- 双人对战
M.MODE_PVE = 2 -- 人机对战

local Game = {
    board = nil,
    current_player = Core.PLAYER_X,
    game_mode = M.MODE_PVP,
    ai_player = nil, 
    game_over = false,
    result = Core.RESULT_NONE,
}

-- 初始化
function M.new_game(mode, ai_player_mark)
    Game.board = Core.new_board()
    Game.current_player = Core.PLAYER_X -- 总是 X 先手
    Game.game_mode = mode or M.MODE_PVP
    Game.game_over = false
    Game.result = Core.RESULT_NONE

    if Game.game_mode == M.MODE_PVE then
        -- 默认 AI 执 O
        Game.ai_player = ai_player_mark or Core.PLAYER_O
    else
        Game.ai_player = nil
    end

    return Game
end

-- 切换玩家
local function switch_player()
    if Game.current_player == Core.PLAYER_X then
        Game.current_player = Core.PLAYER_O
    else
        Game.current_player = Core.PLAYER_X
    end
end

-- 检查并更新游戏状态
local function check_and_update_state()
    Game.result = Core.check_game_over(Game.board)
    if Game.result ~= Core.RESULT_NONE then
        Game.game_over = true
    end
end

-- 落子
function M.player_move(row, col)
    if Game.game_over then
        return "Game is already over."
    end

    if not Core.is_valid_move(Game.board, row, col) then
        return "Invalid move."
    end

    Core.make_move(Game.board, row, col, Game.current_player)
    check_and_update_state()
    if not Game.game_over then
        switch_player()
    end

    return true
end

-- AI落子 
function M.ai_move()
    if Game.game_mode ~= M.MODE_PVE then
        return "Not in PVE mode."
    end

    if Game.game_over then
        return "Game is already over."
    end

    if Game.current_player ~= Game.ai_player then
        return "It is not the AI's turn."
    end

    local best_move = AI.find_best_move(Game.board, Game.ai_player)
    if not best_move then
        -- 理论上不应该发生，除非是平局
        check_and_update_state()
        return "No available moves."
    end

    Core.make_move(Game.board, best_move.row, best_move.col, Game.ai_player)
    check_and_update_state()
    if not Game.game_over then
        switch_player()
    end

    return best_move
end

function M.get_board()
    return Game.board
end

function M.get_current_player()
    return Game.current_player
end

function M.get_game_mode()
    return Game.game_mode
end

function M.get_ai_player()
    return Game.ai_player
end

function M.is_game_over()
    return Game.game_over
end

function M.get_result()
    return Game.result
end

M.CONST = {
    EMPTY = Core.EMPTY,
    PLAYER_X = Core.PLAYER_X,
    PLAYER_O = Core.PLAYER_O,
    MODE_PVP = M.MODE_PVP,
    MODE_PVE = M.MODE_PVE,
    RESULT_NONE = Core.RESULT_NONE,
    RESULT_WIN_X = Core.RESULT_WIN_X,
    RESULT_WIN_O = Core.RESULT_WIN_O,
    RESULT_DRAW = Core.RESULT_DRAW,
}

return M
