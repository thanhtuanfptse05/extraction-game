--!strict
-- Kiểu của các bảng thông số trong Shared/Config mà luật ở lớp trên đọc (mây, đèn, cách đeo đồ, thể lực,
-- dáng NPC, trạng thái xấu). Tệp này chỉ có kiểu, để bảng thông số không phải require ngược lên module luật
-- (docs/kien-truc.md mục 2). Module luật khai lại tên cũ của nó (`Light.Config = ConfigTypes.LightConfig`).

-- Shared/View/CloudField.luau
export type CloudConfig = {
	folder: string,
	rows: number,
	span: number,
	heightMin: number,
	heightMax: number,
	scaleMin: number,
	scaleMax: number,
	speed: number,
	fade: number,
	pull: number,
	color: { number }, -- đỏ, lục, lam 0 đến 255
}

-- Shared/View/GearVisual.luau
-- Cách đeo súng (Config/GearVisual.backGun).
export type BackGun = {
	longPart: number,
	press: number,
	stack: number,
	tilt: number,
	grip: number,
	height: number,
	floor: number,
	tuck: number,
	crouch: number,
}
-- Nới balo cho ôm ngoài giáp: `back` dời túi ra sau (stud), `strap` là tỉ lệ nới quai (ngang, cao, trước sau).
export type PackFit = { back: number, strap: { number } }

-- Shared/View/Light.luau
-- Chỗ đặt chùm sáng: x ngang (dương là bên phải), y cao, z (âm là phía trước), stud; chúc xuống `tilt` độ.
export type LightMount = { x: number, y: number, z: number, tilt: number }
export type LightConfig = {
	drainTestMul: number,
	revealRangeMul: number, -- trời tối hẳn: kẻ địch thấy người bật đèn xa gấp chừng này
	tick: number, -- giây giữa hai lần trừ độ bền (server)
	syncSteps: number, -- gửi túi đồ cho máy người chơi mỗi khi độ bền qua một nấc (20 nấc = mỗi 5%)
	lowFraction: number, -- dưới mức này thanh độ bền đổi cam (bản vẽ GĐ1.6 bản 3b mục 4)
	hand: LightMount, -- đèn pin trên tay, tính từ HumanoidRootPart
	head: LightMount, -- mũ có đèn, tính từ Head
	-- Icon của chỉ báo đèn: ký tự emoji tạm (không phải chữ cần dịch) tới khi ảnh icon theo bản vẽ được tải lên.
	icons: { hand: LightIcon, head: LightIcon },
}
export type LightIcon = { glyph: string, asset: string? }

-- Shared/Core/Stamina.luau
export type WeightTier = {
	key: string, -- khóa chuỗi tên mức
	below: number, -- mức áp dụng khi tỉ lệ trọng lượng / sức mang nhỏ hơn số này
	speed: number, -- nhân với tốc độ
	cost: number, -- nhân với thể lực tốn khi chạy nhanh và lăn
}
export type StaminaConfig = {
	max: number,
	regenFull: number, -- mỗi giây khi gần đầy
	regenEmpty: number, -- mỗi giây khi cạn; ở giữa thì nội suy theo phần trăm còn lại
	resprintAt: number,
}

-- Shared/View/NpcIdle.luau
export type NpcTrack = {
	joint: string,
	axis: string, -- "x" | "y" | "z"
	deg: number,
	period: number?,
	phase: number?, -- phần của chu kỳ, 0 đến 1
	hold: boolean?,
	on: number?,
	off: number?,
	delay: number?,
	when: string?,
}

-- Shared/View/NpcWalk.luau
export type NpcGait = {
	swing: number, -- độ, biên độ đưa chân
	arms: number, -- độ, biên độ đưa tay (nhỏ khi tay cầm đồ)
}

-- Shared/Core/Status.luau
export type StatusConfig = {
	bleedPerSecond: number,
	traumaPainAt: number,
	traumaHeavyAt: number,
	stunDuration: number,
	stunSpreadMul: number,
	painStaminaMul: number,
	fractureSpeedMul: number,
	heavyWoundMaxHealthCut: number,
	chanceTestMul: number,
}

-- Shared/Systems/MoveGuard.luau
-- Trạm soát tốc độ chạy và thể lực khi chạy nhanh ở server (Config/Movement.guard, D-219).
export type MoveGuardConfig = {
	interval: number, -- giây giữa hai lần đo
	slack: number, -- phần nới thêm trên tốc độ luật cho phép (0,25 là 25%)
	strikes: number, -- số lần đo vượt liên tiếp thì ghi lại
	staminaSlack: number, -- sau khi cạn, số điểm được thiếu so với mức chạy lại mà chưa coi là vượt
	settle: number, -- giây bỏ qua sau khi server tự dời nhân vật
	rollMargin: number, -- giây nới trước và sau cú lăn
	enforce: boolean, -- true: kéo nhân vật về chỗ hợp lệ gần nhất; false: chỉ ghi lại
}

return {}
