-- TTBNO1 Loader: bấm tên script để tải và chạy
local RAW = "https://raw.githubusercontent.com/"
-- Thêm script: { "Tên hiện trên nút", "link raw", mine = true nếu là của bạn }
local SCRIPTS = {
    { "TTBNO1 Hub", RAW .. "trandinhtung111983-afk/vuahub/main/TTBNO1_Hub.lua", mine = true },
    { "Vua Hub Reword", RAW .. "trandinhtung111983-afk/vuahub/main/Vua_Hub_Reword.lua", mine = true },
    { "OpenSource (Sankeurr)", RAW .. "Sankeurr/OpenSource-Blox-Fruits-Script/main/dist/BF.lua" },
    { "Nyx Farm (VulgoM3)", RAW .. "VulgoM3/blox-autofarm/main/blox_autofarm.lua" },
    { "Hub mini (bunyodbek)", RAW .. "bunyodbek20162203/bloxfruit-hub/main/hub.lua" },
}

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local parent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
local old = parent:FindFirstChild("TTBNO1Loader")
if old then old:Destroy() end

local RED, GREEN = Color3.fromRGB(230, 55, 70), Color3.fromRGB(30, 190, 90)
local WHITE, DARK = Color3.fromRGB(255, 255, 255), Color3.fromRGB(18, 24, 40)

local function new(class, props, into)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = into
    return o
end

local function glass(o, alpha)
    o.BackgroundColor3, o.BackgroundTransparency = WHITE, alpha
    new("UICorner", { CornerRadius = UDim.new(0, 10) }, o)
    new("UIStroke", { Color = WHITE, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
    return o
end

local function text(class, props, into)
    props.Font, props.TextColor3 = Enum.Font.GothamBold, props.TextColor3 or DARK
    props.TextSize = props.TextSize or 13
    return new(class, props, into)
end

local gui = new("ScreenGui", { Name = "TTBNO1Loader", ResetOnSpawn = false, DisplayOrder = 1000 }, parent)
local main = glass(new("Frame", { Size = UDim2.fromOffset(280, 300), Position = UDim2.new(0.5, -140, 0.5, -150),
    Active = true, Draggable = true }, gui), 0.3)
text("TextLabel", { Text = "TTBNO1 LOADER", TextSize = 16, BackgroundTransparency = 1,
    Size = UDim2.new(1, -40, 0, 36) }, main)
local close = glass(text("TextButton", { Text = "X", Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -34, 0, 4) }, main), 0.3)
-- X chỉ ẩn menu; nút tròn để mở lại, giữ và kéo để đổi chỗ
local round = glass(text("TextButton", { Text = "TT", TextSize = 16, Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0, 12, 0.35, 0), Visible = false, Active = true, Draggable = true }, gui), 0.2)
round:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)

close.MouseButton1Click:Connect(function()
    main.Visible, round.Visible = false, true
end)

local pressedAt
round.MouseButton1Down:Connect(function() pressedAt = round.AbsolutePosition end)
round.MouseButton1Click:Connect(function()
    -- kéo nút thì không mở menu
    if pressedAt and (round.AbsolutePosition - pressedAt).Magnitude > 6 then return end
    main.Visible, round.Visible = true, false
end)

local list = new("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -90), Position = UDim2.fromOffset(8, 40),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, main)
new("UIListLayout", { Padding = UDim.new(0, 6) }, list)
local status = text("TextLabel", { Text = "Chọn một script", TextSize = 11, TextWrapped = true,
    BackgroundTransparency = 1, Size = UDim2.new(1, -16, 0, 42), Position = UDim2.new(0, 8, 1, -46) }, main)

local ran, confirm = {}, nil

local function run(entry, button)
    status.Text = "Đang tải " .. entry[1] .. "..."
    local ok, err = pcall(function()
        local source = game:HttpGet(entry[2])
        assert(not source:find("^404"), "404: link sai hoặc file chưa được đăng")
        local chunk, compileError = loadstring(source)
        assert(chunk, compileError)
        task.spawn(function()
            local good, runError = pcall(chunk)
            if not good then
                ran[entry] = nil
                button.BackgroundColor3 = RED
                status.Text = "Lỗi khi chạy: " .. tostring(runError)
            end
        end)
    end)
    if not ok then
        status.Text = "Lỗi: " .. tostring(err)
        return
    end
    if button.BackgroundColor3 ~= RED or ran[entry] == "loading" then
        ran[entry] = true
        button.BackgroundColor3 = GREEN
        status.Text = "Đã gọi " .. entry[1]
    end
end

for _, entry in ipairs(SCRIPTS) do
    local button = glass(text("TextButton", { Text = entry[1] .. (entry.mine and "" or " (chưa kiểm tra)"),
        Size = UDim2.new(1, -6, 0, 34), AutoButtonColor = true }, list), 0.35)
    button.MouseButton1Click:Connect(function()
        if ran[entry] then
            status.Text = entry[1] .. " đã chạy rồi"
        elseif not entry.mine and confirm ~= entry then
            confirm = entry
            status.Text = "Code người khác, em chưa đọc. Bấm lần nữa để chạy."
        else
            confirm, ran[entry] = nil, "loading"
            button.BackgroundColor3 = WHITE
            run(entry, button)
            if ran[entry] == "loading" then ran[entry] = nil end
        end
    end)
end
