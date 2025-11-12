--
-- TopLevel.lua
-- 井字棋游戏主控制器
-- 负责游戏状态管理、棋盘Actor生成和鼠标点击交互
--
-- 蓝图设置要求:
-- 1. 在TopLevel蓝图中创建一个变量TileBP (类型: Class Reference, 指向Tile_BP)
-- 2. 设置PlayerController为本脚本响应鼠标点击事件
-- 3. 确保场景中有适当的摄像机和光照
--
-- @COMPANY **
-- @AUTHOR **
-- @DATE ${date} ${time}
--

-- 引入游戏逻辑模块
local TicTacToeGame = require("tictactoe_game")

---@class TopLevel_C
local M = UnLua.Class()

-- 游戏状态
M.Game = nil
M.BoardActors = {}  -- 3x3的棋盘Actor数组
M.TileSize = 200.0  -- 棋格大小
M.BoardOffset = nil -- 棋盘中心偏移

-- 组件和资源引用 (需要在蓝图中设置)
M.TileBP = nil      -- Tile_BP类引用
M.AINeedToMove = false -- AI是否需要落子
M.timer = 0.0
--间隔时间
M.interval = 0.65
function M:Initialize(Initializer)
    -- 初始化成员变量
    self.BoardActors = {}
    self.TileSize = 200.0
    -- 计算棋盘中心偏移 (使棋盘居中)
    self.BoardOffset = UE.FVector(-self.TileSize, -self.TileSize, 0)

end

function M:UserConstructionScript()
end

function M:ReceiveBeginPlay()
    -- 首先调用父类的 ReceiveBeginPlay
    self.Overridden.ReceiveBeginPlay(self)
    -- 隐藏玩家控制的Pawn以避免干扰点击
    self:HidePlayerController()
    -- 初始化组件引用
    self:InitializeReferences()
    
    self:SetActorTickEnabled(true) -- 启用Tick函数
    print("井字棋游戏开始!")
end

function M:StartGame(mode)
    -- 创建新游戏 (默认PvP模式)
    self:StartNewGame(mode)

    -- 生成棋盘Actor（如果尚未生成）
    if not self._boardSpawned then
        self:SpawnBoardActors()
    else
        print("StartGame: board already spawned, skipping SpawnBoardActors")
    end

    -- 启用鼠标点击事件
    self:EnableMouseEvents()
end



function M:HidePlayerController()
    local playerController = UE.UGameplayStatics.GetPlayerController(self, 0)
    if playerController then
        local pawn = playerController.AcknowledgedPawn
        if pawn then
            local rootComponent = pawn:K2_GetRootComponent()
            if rootComponent then
                rootComponent:SetCollisionEnabled(UE.ECollisionEnabled.NoCollision)
                print("Disabled pawn collision for tile clicking")
            end
        end
    end
end

function M:ReceiveEndPlay()
    -- 清理棋盘Actor
    self:ClearBoard()
end

function M:ReceiveTick(DeltaSeconds)
    -- 如果AI需要落子，执行AI落子
    if self.AINeedToMove then
        self.timer = self.timer + DeltaSeconds
        if self.timer >= self.interval then -- 使用间隔时间
            self:ExecuteAIMove()
            self.AINeedToMove = false
            self.timer = 0.0
        end
    end
end

-- function M:ReceiveAnyDamage(Damage, DamageType, InstigatedBy, DamageCauser)
-- end

-- function M:ReceiveActorBeginOverlap(OtherActor)
-- end

-- function M:ReceiveActorEndOverlap(OtherActor)
-- end

--- 初始化组件和资源引用
function M:InitializeReferences()
    -- 获取TileBP类引用 (需要在蓝图中设置TileBP变量)
    self.TileBP = self.TileBP or self.TileBlueprint -- 兼容不同的变量名
    
    if not self.TileBP then
        print("Error: TileBP not set. Please assign Tile_BP class in blueprint.")
    end

    -- 如果 TopLevel 蓝图中有对 MyHud 的引用，注册为游戏开始事件的监听者
    if self.MyHud and self.MyHud.AddGameStartListener then
        self.MyHud:AddGameStartListener(self)
        print("TopLevel: Registered as MyHud game start listener")
    else
        -- print("TopLevel: MyHud not available to register listener")
    end
end

--- 启动新游戏
-- @param mode 游戏模式 (TicTacToeGame.MODE_PVP 或 TicTacToeGame.MODE_PVE)
-- @param ai_player AI玩家类型 (仅PVE模式使用)
function M:StartNewGame(mode, ai_player)
    mode = mode or TicTacToeGame.MODE_PVP
    
    -- 初始化游戏逻辑 - TicTacToeGame使用模块级API，不是对象方法
    TicTacToeGame.new_game(mode, ai_player)
    
    -- 更新棋盘显示
    self:UpdateBoardDisplay()
    -- 更新HUD上显示的当前落子玩家（如果TopLevel蓝图中有引用MyHud）
    if self.MyHud and self.MyHud.RefreshGame then
        self.MyHud:RefreshGame(TicTacToeGame.get_current_player())
    end
    
    print("New game started. Mode: " .. (mode == TicTacToeGame.MODE_PVP and "PvP" or "PvE"))
    print("Current player: " .. (TicTacToeGame.get_current_player() == TicTacToeGame.CONST.PLAYER_X and "X" or "O"))
end

--- 生成棋盘Actor (3x3网格)
function M:SpawnBoardActors()
    if not self.TileBP then
        print("Error: Cannot spawn board - TileBP not available")
        return
    end
    
    -- 清理现有Actor
    self:ClearBoard()
    
    -- 生成3x3网格的Tile Actor
    for row = 1, 3 do
        self.BoardActors[row] = {}
        for col = 1, 3 do
            local position = self:GetTileWorldPosition(row, col)
            -- 使用四元数表示无旋转（Identity四元数）
            local rotation = UE.FQuat(0, 0, 0, 1) -- x, y, z, w (单位四元数)
            
            -- 创建变换矩阵
            local transform = UE.FTransform()
            transform.Translation = position
            transform.Rotation = rotation
            transform.Scale3D = UE.FVector(1, 1, 1)
            
            -- 生成Tile Actor
            local tileActor = UE.UGameplayStatics.BeginDeferredActorSpawnFromClass(
                self, self.TileBP, transform
            )
            
            if tileActor then
                -- 设置Actor的行列索引 (用于点击识别)
                tileActor.Row = row
                tileActor.Col = col
                
                -- 完成生成
                UE.UGameplayStatics.FinishSpawningActor(tileActor, transform)
                
                -- 存储到数组中
                self.BoardActors[row][col] = tileActor
                
                print(string.format("Spawned tile at (%d,%d) position: X=%.3f Y=%.3f Z=%.3f", 
                    row, col, position.X, position.Y, position.Z))
            else
                print(string.format("Failed to spawn tile at (%d,%d)", row, col))
            end
        end
    end
    -- 标记棋盘已生成，避免重复生成
    self._boardSpawned = true
end

--- 计算Tile在世界空间中的位置
-- @param row 行索引 (1-3)
-- @param col 列索引 (1-3)
-- @return UE.FVector 世界坐标
function M:GetTileWorldPosition(row, col)
    -- 使用固定的基准位置（世界原点附近）
    -- 这样可以避免GetActorLocation的问题，棋盘会在世界原点附近生成
    local basePos = UE.FVector(0, 0, 100) -- Z=100 让棋盘稍微离地
    
    local offset = UE.FVector(
        (col - 1) * self.TileSize + self.BoardOffset.X,
        (row - 1) * self.TileSize + self.BoardOffset.Y,
        self.BoardOffset.Z
    )
    return basePos + offset
end

--- 更新棋盘显示
function M:UpdateBoardDisplay()
    if not self.BoardActors then
        return
    end
    
    -- 使用TicTacToeGame模块API获取棋盘状态
    local board = TicTacToeGame.get_board()
    if not board then
        return
    end
    
    -- 更新每个Tile的显示状态
    for row = 1, 3 do
        for col = 1, 3 do
            local tileActor = self.BoardActors[row] and self.BoardActors[row][col]
            if tileActor and tileActor.SetTileState then
                tileActor:SetTileState(board[row][col])
            end
        end
    end
end

--- 启用鼠标事件
function M:EnableMouseEvents()
    local playerController = UE.UGameplayStatics.GetPlayerController(self, 0)
    if playerController then
        -- 启用鼠标点击事件
        playerController.bEnableClickEvents = true
        playerController.bEnableMouseOverEvents = true
        playerController.bShowMouseCursor = true
    end
end

--- 处理鼠标点击事件 (需要在蓝图中绑定到鼠标左键事件)
function M:OnMouseClick()
    if TicTacToeGame.is_game_over() then
        print("Game is already over")
        return
    end
    if self.AINeedToMove then
        print("Waiting for AI to move, ignoring player click")
        return
    end
    print("Mouse click detected")
    -- 获取鼠标射线检测结果
    local hitResult = self:GetMouseHitResult()
    --无语，升级到5.5之后，hitResult变成userdata, 使用hitResult.handleActor拿不到，折磨~
    if hitResult then
        local hitComponent = hitResult.Component
        if hitComponent then
            print("Hit Component: " .. tostring(hitComponent:GetName()))
            local hitActor = hitComponent:GetOwner()
            if hitActor and hitActor.Row and hitActor.Col then
                self:HandleTileClick(hitActor.Row, hitActor.Col)
            else
                print("Clicked actor is not a valid tile")
            end
        end
    else
        print("No hit result from mouse click")
    end
end

--- 简化版鼠标点击处理 (用于蓝图事件调用)
-- 如果上面的射线检测方法有问题，可以使用这个简化版本进行测试
function M:OnMouseClickSimple(row, col)
    -- 直接指定行列进行测试 (可以在蓝图中硬编码测试)
    if row and col then
        self:HandleTileClick(row, col)
    end
end

--- 获取鼠标射线检测结果
-- @return table 射线检测结果
function M:GetMouseHitResult()
    local playerController = UE.UGameplayStatics.GetPlayerController(self, 0)
    if not playerController then
        return nil
    end
    
    -- 获取摄像机信息
    local cameraManager = playerController.PlayerCameraManager
    if not cameraManager then
        print("No camera manager")
        return nil
    end
    
   
    
    local mouseX, mouseY = playerController:GetMousePosition()
    local success, worldLocation, worldDirection = playerController:DeprojectMousePositionToWorld()
    
    if success then
        local startLocation = worldLocation  -- 从摄像机位置开始
        local endLocation = worldLocation + worldDirection * 10000.0
        
        
        local hitResult = UE.FHitResult()
        local res = UE.UKismetSystemLibrary.LineTraceSingle(
            self,
            startLocation,
            endLocation,
            UE.ETraceTypeQuery.TraceTypeQuery1,
            true,
            {},
            UE.EDrawDebugTrace.None,
            hitResult
        )
        
        print("LineTraceSingle result: ", res)
        print("HitResult debug info:")
        print("Type: " .. type(hitResult))
        print("Metatable: " .. tostring(getmetatable(hitResult)))
        if hitResult.bBlockingHit then
            return hitResult
        end
    end
    
    return nil
end

--- 处理棋盘格子点击
-- @param row 行索引
-- @param col 列索引
function M:HandleTileClick(row, col)
    print(string.format("Tile clicked: (%d,%d)", row, col))
    
    -- 尝试落子
    local result = TicTacToeGame.player_move(row, col)
    
    if result == true then
        -- 落子成功，更新显示
        self:UpdateBoardDisplay()
        
        -- 检查游戏状态
        self:CheckGameState()
        -- 刷新HUD显示当前玩家或隐藏（如果游戏结束）
        if self.MyHud and self.MyHud.RefreshGame then
            if TicTacToeGame.is_game_over() then
                self.MyHud:RefreshGame(TicTacToeGame.CONST.EMPTY)
            else
                self.MyHud:RefreshGame(TicTacToeGame.get_current_player())
            end
        end
        
        -- 如果是PVE模式且轮到AI，执行AI落子
        if TicTacToeGame.get_game_mode() == TicTacToeGame.MODE_PVE and 
           not TicTacToeGame.is_game_over() and
           TicTacToeGame.get_current_player() == TicTacToeGame.get_ai_player() then
            self.AINeedToMove = true
        end
    else
        -- 落子失败，显示错误信息
        print("Move failed: " .. tostring(result))
    end
end

--- 执行AI落子
function M:ExecuteAIMove()
    local aiMove = TicTacToeGame.ai_move()
    
    if type(aiMove) == "table" and aiMove.row and aiMove.col then
        print(string.format("AI move: (%d,%d)", aiMove.row, aiMove.col))
        
        -- 更新显示
        self:UpdateBoardDisplay()
        
        -- 检查游戏状态
        self:CheckGameState()
        -- 刷新HUD显示当前玩家或隐藏（如果游戏结束）
        if self.MyHud and self.MyHud.RefreshGame then
            if TicTacToeGame.is_game_over() then
                self.MyHud:RefreshGame(TicTacToeGame.CONST.EMPTY)
            else
                self.MyHud:RefreshGame(TicTacToeGame.get_current_player())
            end
        end
    else
        print("AI move failed: " .. tostring(aiMove))
    end
end

--- 检查游戏状态并处理游戏结束
function M:CheckGameState()
    if not TicTacToeGame.is_game_over() then
        return
    end
    
    local result = TicTacToeGame.get_result()
    local message = ""
    
    if result == TicTacToeGame.CONST.RESULT_WIN_X then
        message = "Player X wins!"
    elseif result == TicTacToeGame.CONST.RESULT_WIN_O then
        message = "Player O wins!"
    elseif result == TicTacToeGame.CONST.RESULT_DRAW then
        message = "It's a draw!"
    end
    
    print("Game Over: " .. message)
    
    -- 可以在这里添加UI显示或重新开始游戏的逻辑
end

--- 重新开始游戏
function M:RestartGame()
    local currentMode = TicTacToeGame.get_game_mode() or TicTacToeGame.MODE_PVP
    self:StartNewGame(currentMode)
end

--- 清理棋盘Actor
function M:ClearBoard()
    for row = 1, 3 do
        if self.BoardActors[row] then
            for col = 1, 3 do
                local tileActor = self.BoardActors[row][col]
                if tileActor and tileActor:IsValid() then
                    tileActor:Destroy()
                end
            end
        end
    end
    self.BoardActors = {}
    -- 重置生成标识
    self._boardSpawned = false
end

--- 获取当前游戏信息 (用于调试和UI显示)
function M:GetGameInfo()
    local info = {
        current_player = TicTacToeGame.get_current_player() == TicTacToeGame.CONST.PLAYER_X and "X" or "O",
        game_mode = TicTacToeGame.get_game_mode() == TicTacToeGame.MODE_PVP and "PvP" or "PvE",
        is_game_over = TicTacToeGame.is_game_over(),
        result = TicTacToeGame.get_result()
    }
    
    return info
end

return M
