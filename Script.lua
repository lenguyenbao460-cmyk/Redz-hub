-- 1. Thêm các từ khóa ngôn ngữ mới vào bảng LangData
LangData.vi.TabRaid = "Raid"
LangData.vi.AutoKillRaid = "Raid: Đứng yên tự diệt quái"
LangData.vi.AutoNextIsland = "Tự động qua đảo tiếp theo"
LangData.vi.RaidStatus = "Trạng thái: Nhân vật đứng yên, tự xử lý quái ra"

LangData.en.TabRaid = "Raid"
LangData.en.AutoKillRaid = "Raid: Stand Still & Auto Kill"
LangData.en.AutoNextIsland = "Auto Next Island"
LangData.en.RaidStatus = "Status: Standing still, auto clearing spawns"

-- 2. Tạo Tab Raid
local raidTab = createTab("Raid", "TabRaid")

addLabel(raidTab, function()
	return T("RaidStatus")
end)

local autoKillRaidEnabled = false
local savedStandCFrame = nil

-- Hàm tự động xử lý quái Raid khi vừa spawn (không cần di chuyển nhân vật)
local function clearRaidEnemies()
	-- Thay đổi tên thư mục chứa quái tùy theo cấu trúc game của bạn (ví dụ: Workspace.Enemies)
	local enemiesFolder = workspace:FindFirstChild("Enemies") or workspace
	for _, mob in ipairs(enemiesFolder:GetChildren()) do
		if mob:IsA("Model") and mob ~= player.Character then
			local hum = mob:FindFirstChildOfClass("Humanoid")
			local hrp = mob:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 then
				-- Cách 1: Dành cho game tự làm (gửi tín hiệu lên Server để hạ quái)
				-- game:GetService("ReplicatedStorage").RaidRemote:FireServer("KillMob", mob)

				-- Cách 2: Set máu về 0 trực tiếp (hoạt động nếu Server cho phép / test Studio)
				pcall(function()
					hum.Health = 0
				end)
			end
		end
	end
end

-- Toggle: Đứng yên và tự diệt quái khi vừa ra
addToggle(raidTab, "AutoKillRaid", false, function(val)
	autoKillRaidEnabled = val
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if val then
		-- Lưu lại tọa độ đứng yên hiện tại và khóa vị trí nhân vật
		if hrp then
			savedStandCFrame = hrp.CFrame
			hrp.Anchored = true
		end

		task.spawn(function()
			while autoKillRaidEnabled do
				local currentChar = player.Character
				local currentHrp = currentChar and currentChar:FindFirstChild("HumanoidRootPart")
				if currentHrp and savedStandCFrame then
					currentHrp.Anchored = true
					currentHrp.CFrame = savedStandCFrame
				end

				clearRaidEnemies()
				task.wait(0.2) -- Quét liên tục mỗi 0.2s để quái vừa ra là chết ngay
			end
		end)
	else
		-- Mở khóa di chuyển khi tắt
		if hrp then
			hrp.Anchored = false
		end
		savedStandCFrame = nil
	end
end)
