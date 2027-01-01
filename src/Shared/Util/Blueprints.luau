--!strict
-- Logic thuần Bản vẽ mở công thức chế tạo (Blueprints, D-018, CX-028 A4). Test bằng Lune.
--   * Bấm Dùng trực tiếp trong balo/kho -> học vĩnh viễn công thức, mất bản vẽ.
--   * Công thức đã học rồi thì khóa không cho dùng lại (bán NPC hoặc trao đổi ở quán rượu).
--   * Công thức nằm trong requiredRecipes chỉ chế được khi đã học bản vẽ.

local Config = require("../Config/Blueprints")

export type LearnedMap = { [string]: boolean }

local Blueprints = {}

function Blueprints.recipeOf(itemId: string): string?
	return Config.byItem[itemId]
end

function Blueprints.isBlueprint(itemId: string): boolean
	return Config.byItem[itemId] ~= nil
end

function Blueprints.isLearned(learned: LearnedMap?, recipeId: string): boolean
	return learned ~= nil and learned[recipeId] == true
end

function Blueprints.canLearn(learned: LearnedMap?, itemId: string): (boolean, string?)
	local recipeId = Config.byItem[itemId]
	if recipeId == nil then
		return false, "not_blueprint"
	end
	if Blueprints.isLearned(learned, recipeId) then
		return false, "already_learned"
	end
	return true, recipeId
end

function Blueprints.learn(learned: LearnedMap, itemId: string): (boolean, string?)
	local ok, recipeOrReason = Blueprints.canLearn(learned, itemId)
	if not ok or recipeOrReason == nil then
		return false, recipeOrReason
	end
	learned[recipeOrReason] = true
	return true, recipeOrReason
end

function Blueprints.requiresBlueprint(recipeId: string): boolean
	return Config.requiredRecipes[recipeId] == true
end

function Blueprints.canCraft(recipeId: string, learned: LearnedMap?): boolean
	if not Blueprints.requiresBlueprint(recipeId) then
		return true
	end
	return Blueprints.isLearned(learned, recipeId)
end

return Blueprints
