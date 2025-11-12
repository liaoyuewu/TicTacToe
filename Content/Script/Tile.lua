local TicTacToeCore = require "tictactoe_core"

---@class Tile_BP_C
local M = UnLua.Class()

function M:Initialize(Initializer)
    self.TileState = TicTacToeCore.EMPTY
    self.CrossComponent = nil    -- 黑棋 X
    self.RingComponent = nil  -- 白棋O
    self.Row = 0
    self.Col = 0
end

function M:UserConstructionScript()
end

function M:ReceiveBeginPlay()
    self:InitializeComponents()
    self:UpdateVisualState()
end

function M:ReceiveEndPlay()
end


function M:InitializeComponents()
    self.CrossComponent = self.Cross       -- 叉叉组件
    self.RingComponent = self.Ring   -- 圆环组件
    
    if self.CrossComponent then
        print("Cross component initialized")
    else
        print("Cross component not found")
    end
    
    if self.RingComponent then
        print("Ring component initialized")
    else
        print("Ring component not found")
    end
end

function M:SetTileState(state)
    if state ~= self.TileState then
        self.TileState = state
        self:UpdateVisualState()
    end
end

function M:GetTileState()
    return self.TileState
end


function M:UpdateVisualState()
    if not self.CrossComponent or not self.RingComponent then
        return
    end
    
    if self.TileState == TicTacToeCore.EMPTY then
        -- 隐藏所有棋子
        print("ssssssssssssssssssssssssssssss")
        self:SetComponentVisible(self.CrossComponent, false)
        self:SetComponentVisible(self.RingComponent, false)
        
    elseif self.TileState == TicTacToeCore.PLAYER_X then
        -- 显示叉叉
        self:SetComponentVisible(self.CrossComponent, true)
        self:SetComponentVisible(self.RingComponent, false)
        
    elseif self.TileState == TicTacToeCore.PLAYER_O then
        -- 显示圆环
        self:SetComponentVisible(self.CrossComponent, false)
        self:SetComponentVisible(self.RingComponent, true)
    end
end

function M:SetComponentVisible(component, visible)
    if component then
        component:SetVisibility(visible, true)
    end
end

function M:IsEmpty()
    return self.TileState == TicTacToeCore.EMPTY
end

function M:Reset()
    self:SetTileState(TicTacToeCore.EMPTY)
end

function M:PlacePiece(player)
    if self:IsEmpty() then
        self:SetTileState(player)
        return true
    end
    return false
end


function M:GetStateStRing()
    if self.TileState == TicTacToeCore.EMPTY then
        return "Empty"
    elseif self.TileState == TicTacToeCore.PLAYER_X then
        return "Player X (Black)"
    elseif self.TileState == TicTacToeCore.PLAYER_O then
        return "Player O (White)"
    else
        return "Unknown"
    end
end

return M
