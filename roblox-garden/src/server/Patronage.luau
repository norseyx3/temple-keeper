--!strict
-- Robux passes and products. What is for sale is listed in shared/Store.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local Store = require(Shared.Store)
local Gardens = require(script.Parent.Gardens)
local Heavens = require(script.Parent.Heavens)
local Menagerie = require(script.Parent.Menagerie)
local Profiles = require(script.Parent.Profiles)
local Sessions = require(script.Parent.Sessions)

type Session = Sessions.Session

local Patronage = {}

local KEPT_RECEIPTS = 200

local function apply(session: Session)
	Net.tell:FireClient(session.player, "passes", session.passes)
	Menagerie.applySpeed(session)
	Gardens.sendAll(session)
end

-- Ask Roblox which passes this player has. Never saved, because passes can also be on trial.
function Patronage.check(session: Session)
	for _, item in Store.list do
		if item.kind == "pass" and item.asset ~= 0 then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(session.player.UserId, item.asset)
			end)
			if ok and owns then
				session.passes[item.id] = true
			end
		end
	end
	apply(session)
end

function Patronage.grant(session: Session, item: Store.Item)
	local profile = session.profile
	for id, count in item.seeds or {} do
		profile.seeds[id] = (profile.seeds[id] or 0) + count
	end
	for id, count in item.gear or {} do
		profile.gear[id] = (profile.gear[id] or 0) + count
	end
	Sessions.touch(session, "seeds", "gear")
	if item.sky then
		Heavens.summon(item.sky)
		Sessions.toastAll(`{session.player.DisplayName} has called on the gods for everyone!`, "sky")
	end
	if item.hurry then
		Gardens.skip(session, item.hurry)
	end
	if item.once then
		profile.once[item.id] = true
		Sessions.touch(session, "once")
	end
	Sessions.toast(session.player, `Thank you! {item.name} is yours.`, "good")
end

-- Roblox calls this for every product purchase, and again later if we could not finish.
-- The receipt is written into the same save as the goods, so nothing is lost or given twice.
function Patronage.receipt(info: { [string]: any }): Enum.ProductPurchaseDecision
	local notYet = Enum.ProductPurchaseDecision.NotProcessedYet
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local session = player and Sessions.byPlayer[player]
	if not session or not session.loaded then
		return notYet
	end
	local item = Store.byAsset[info.ProductId]
	if not item then
		warn("[Patronage] Unknown product", info.ProductId)
		return notYet
	end
	local receipts = session.profile.receipts
	local id = tostring(info.PurchaseId)
	if not table.find(receipts, id) then
		Patronage.grant(session, item)
		table.insert(receipts, id)
		if #receipts > KEPT_RECEIPTS then
			table.remove(receipts, 1)
		end
	end
	if Profiles.save(session.player.UserId, session.profile, false) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return notYet
end

function Patronage.start()
	MarketplaceService.ProcessReceipt = Patronage.receipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, asset: number, bought: boolean)
		local session = Sessions.byPlayer[player]
		if not bought or not session then
			return
		end
		for _, item in Store.list do
			if item.kind == "pass" and item.asset == asset then
				session.passes[item.id] = true
				Sessions.toast(player, `Thank you! {item.name} is yours.`, "good")
				apply(session)
			end
		end
	end)
end

return Patronage
