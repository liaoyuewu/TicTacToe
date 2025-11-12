local TicTacToeGame = require("tictactoe_game")


local M = UnLua.Class()

M.GameStartListeners = nil

M.EMPTY = 0
M.PLAYER_X = 1 -- 玩家 X 或 AI
M.PLAYER_O = 2 -- 玩家 O 或 另一个玩家

function M:Initialize(Initializer)
   
end

-- 构造
function M:Construct()
    if self.PvpBtn then
        self.PvpBtn.OnClicked:Add(self, self.OnPvpClicked)
    else
        print("PvpBtn is nil")
    end
    if self.PvABtn then
        self.PvABtn.OnClicked:Add(self, self.OnPvAClicked)
    elseif self.PveBtn then
        self.PveBtn.OnClicked:Add(self, self.OnPvAClicked)
    end
    if self.TextGameResultBtn then
        self.TextGameResultBtn.OnClicked:Add(self, self.OnTextGameResultBtnClicked)
    end

    -- 初始化
    self.GameStartListeners = self.GameStartListeners or {}
end

function M:OnPvpClicked()
    print("PvpBtn Clicked")

    -- 游戏界面
    self:setGameState(true)

    for _, listener in ipairs(self.GameStartListeners) do
        if listener and listener.StartGame then
            local ok, err = pcall(function() listener:StartGame(TicTacToeGame.MODE_PVP) end)
            if not ok then
                print("listener StartGame error: " .. tostring(err))
            end
        end
    end
end

function M:OnPvAClicked()
    print("PvA/Pve Button Clicked")

    self:setGameState(true)

    for _, listener in ipairs(self.GameStartListeners) do
        if listener and listener.StartGame then
            local ok, err = pcall(function() listener:StartGame(TicTacToeGame.MODE_PVE) end)
            if not ok then
                print("listener StartGame error: " .. tostring(err))
            end
        end
    end
end

function M:OnTextGameResultBtnClicked()
    print("TextGameResultBtn Clicked")
    self:setGameState(false)
end

function M:AddGameStartListener(listener)
    if not listener then return end
    self.GameStartListeners = self.GameStartListeners or {}
    for _, v in ipairs(self.GameStartListeners) do
        if v == listener then return end
    end
    table.insert(self.GameStartListeners, listener)
end

function M:RemoveGameStartListener(listener)
    if not listener or not self.GameStartListeners then return end
    for i, v in ipairs(self.GameStartListeners) do
        if v == listener then
            table.remove(self.GameStartListeners, i)
            return
        end
    end
end

function M:setGameState(isGaming)
    self.CanvasStart:SetVisibility(isGaming and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.Visible)
    self.CanvasGaming:SetVisibility(isGaming and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Hidden)
    if isGaming and self.TextGameResult then
        self.TextGameResultBtn:SetVisibility(UE.ESlateVisibility.Hidden)
    end
end

-- 回到开始界面
function M:ReturnToStartAfterDelay()
    self:setGameState(false)
end

function M:RefreshGame(info)
    
    if type(info) == "number" then
        info = {
            current_player = info,
            game_mode = TicTacToeGame.get_game_mode(),
            is_game_over = TicTacToeGame.is_game_over(),
            result = TicTacToeGame.get_result(),
        }
    elseif type(info) ~= "table" then
        info = {
            current_player = TicTacToeGame.get_current_player(),
            game_mode = TicTacToeGame.get_game_mode(),
            is_game_over = TicTacToeGame.is_game_over(),
            result = TicTacToeGame.get_result(),
        }
    end

    -- 如果游戏结束，显示结果并隐藏当前玩家提示
    if info.is_game_over then
        if self.TextCurrentPlayer then
            self.TextCurrentPlayer:SetVisibility(UE.ESlateVisibility.Hidden)
        end

        if self.TextGameResult then
            if info.result == TicTacToeGame.CONST.RESULT_WIN_X then
                self.TextGameResult:SetText("玩家 X 胜利!")
            elseif info.result == TicTacToeGame.CONST.RESULT_WIN_O then
                self.TextGameResult:SetText("玩家 O 胜利!")
            elseif info.result == TicTacToeGame.CONST.RESULT_DRAW then
                self.TextGameResult:SetText("平局!")
            else
                self.TextGameResult:SetText("")
            end
            self.TextGameResultBtn:SetVisibility(UE.ESlateVisibility.Visible)
        end
       
        
        return
    end

    -- 非结束状态，显示当前落子玩家
    if info.current_player == TicTacToeGame.CONST.PLAYER_X then
        if self.TextCurrentPlayer then
            self.TextCurrentPlayer:SetText("当前玩家: X")
            self.TextCurrentPlayer:SetVisibility(UE.ESlateVisibility.Visible)
        end
    elseif info.current_player == TicTacToeGame.CONST.PLAYER_O then
        if self.TextCurrentPlayer then
            self.TextCurrentPlayer:SetText("当前玩家: O")
            self.TextCurrentPlayer:SetVisibility(UE.ESlateVisibility.Visible)
        end
    else
        if self.TextCurrentPlayer then
            self.TextCurrentPlayer:SetVisibility(UE.ESlateVisibility.Hidden)
        end
    end

    if self.TextGameResultBtn then
        self.TextGameResultBtn:SetVisibility(UE.ESlateVisibility.Hidden)
    end
end

return M
