local M = {}

M.EMPTY = 0
M.PLAYER_X = 1 -- 玩家 X 或 AI
M.PLAYER_O = 2 -- 玩家 O 或 另一个玩家

-- 游戏结果常量
M.RESULT_NONE = 0
M.RESULT_WIN_X = 1
M.RESULT_WIN_O = 2
M.RESULT_DRAW = 3

-- 创建棋盘
function M.new_board()
    local board = {}
    for i = 1, 3 do
        board[i] = {}
        for j = 1, 3 do
            board[i][j] = M.EMPTY
        end
    end
    return board
end

-- 检查
function M.is_valid_move(board, row, col)
    if row < 1 or row > 3 or col < 1 or col > 3 then
        return false
    end
    return board[row][col] == M.EMPTY
end

-- 落子
function M.make_move(board, row, col, player)
    if M.is_valid_move(board, row, col) then
        board[row][col] = player
        return true
    end
    return false
end

-- 检查获胜
function M.check_win(board, player)

    for i = 1, 3 do
        if board[i][1] == player and board[i][2] == player and board[i][3] == player then
            return true
        end
    end

    for j = 1, 3 do
        if board[1][j] == player and board[2][j] == player and board[3][j] == player then
            return true
        end
    end

    if board[1][1] == player and board[2][2] == player and board[3][3] == player then
        return true
    end
    if board[1][3] == player and board[2][2] == player and board[3][1] == player then
        return true
    end

    return false
end

-- 检查结束
function M.check_game_over(board)
    if M.check_win(board, M.PLAYER_X) then
        return M.RESULT_WIN_X
    end

    if M.check_win(board, M.PLAYER_O) then
        return M.RESULT_WIN_O
    end

    local is_full = true
    for i = 1, 3 do
        for j = 1, 3 do
            if board[i][j] == M.EMPTY then
                is_full = false
                break
            end
        end
        if not is_full then
            break
        end
    end

    if is_full then
        return M.RESULT_DRAW
    end

    return M.RESULT_NONE
end

--获取可落子位置
function M.get_available_moves(board)
    local moves = {}
    for i = 1, 3 do
        for j = 1, 3 do
            if board[i][j] == M.EMPTY then
                table.insert(moves, {row = i, col = j})
            end
        end
    end
    return moves
end

-- 复制棋盘
function M.copy_board(board)
    local new_board = {}
    for i = 1, 3 do
        new_board[i] = {}
        for j = 1, 3 do
            new_board[i][j] = board[i][j]
        end
    end
    return new_board
end

return M
