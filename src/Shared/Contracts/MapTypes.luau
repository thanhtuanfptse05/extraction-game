--!strict
-- Kiểu của bảng bố cục một map trận (các bảng trong Shared/Config: TestMap, Map08, Map08New...).
-- Luật đọc các bảng này nằm ở Shared/Core/RaidLayout; tệp này chỉ có kiểu, để bảng thông số không phải
-- require ngược lên lớp Lõi (docs/kien-truc.md mục 2).

export type Point = { x: number, z: number }
-- Trạm rút (Tuán 25/12): đoàn xe thợ săn dừng quanh vòng rút, chỉ đội có điểm rút đó thấy; người khác thấy đá và bụi rậm
-- đúng chỗ hai chiếc xe. `camp`: gốc và góc quay (độ) của trạm; món đặt theo hệ của trạm, x sang phải, z về phía vòng rút.
export type CampSpot = { x: number, z: number, turn: number }

export type CampPiece = { model: string, x: number, z: number, turn: number, y: number, solid: boolean? }
export type CampBlock = { x: number, z: number, turn: number, w: number, d: number, h: number }
export type ExtractCamp = {
	folder: string, -- thư mục model trong ReplicatedStorage (công cụ dựng map đặt); thiếu thì vẽ vòng xám như map thử
	own: { CampPiece }, -- đội có điểm rút thấy; `solid`: chắn người của chính họ
	others: { CampPiece }, -- mọi người còn lại thấy
	blocks: { CampBlock }, -- khối va chạm chung của hai bên, server dựng
	beam: { x: number, z: number, y: number }, -- gốc cột sáng
}

-- Điểm rút: (x, z) là tâm vòng rút.
export type Extract = { x: number, z: number, camp: CampSpot? }

-- Điểm vào: quay mặt về (lookX, lookZ); không có thì quay về tâm khung map. `extracts`: chỉ số các điểm rút mở
-- cho trận vào ở điểm này (điểm rút ghép theo điểm vào); không có thì mọi điểm rút đều mở.
export type Spawn = { x: number, z: number, lookX: number?, lookZ: number?, extracts: { number }? }

-- Trại: chỗ lính đứng và rương của trại theo tọa độ (map dựng sẵn); không có thì rải theo vòng (map xám).
export type Camp = { x: number, z: number, spots: { Point }?, crate: Point? }

-- Rương đặt theo tọa độ: góc quay quanh trục đứng (độ), bảng loot. `tier`: cấp hòm (1 thấp nhất) khi map đặt hòm
-- theo cấp; có thì tên hòm ghi cấp (container.crate_tier<cấp>) và hòm mang thuộc tính Tier.
-- `look`: tên model hòm trong kho model của map (MapService); không có hoặc thiếu model thì là khối xám. `y`: độ cao
-- đáy hòm so với mặt sàn (hòm trong nhà, trên bục).
-- `top`: chỗ này là ứng viên của hòm xịn nhất; số là trọng số bốc. Mỗi trận bốc `Layout.topCrates.count` chỗ trong
-- các ứng viên có mặt; chỗ trúng thành hòm xịn nhất (mẫu `topLook`, đặt ở `topAt` nếu có), chỗ không trúng giữ hòm ghi ở đây.
export type Crate = {
	x: number,
	z: number,
	turn: number?,
	loot: string,
	tier: number?,
	look: string?,
	y: number?,
	top: number?,
	topLook: string?,
	topAt: Point?,
}

-- Điểm địch đặt theo tọa độ (map dựng sẵn; Tuán đặt trên trang đặt điểm). Ba cấp: lớn là một POI chính, trung là
-- một trại lính hoặc ổ quái, nhỏ là một toán lính hoặc quái. Mỗi kẻ địch một chỗ đứng trong `spots`.
-- `pool` = true: mỗi trận bốc `Layout.sitePoolUsed[level]` điểm trong các điểm pool cùng cấp; không thì trận nào
-- cũng có. `crates`: hòm của điểm, chỉ có mặt khi điểm có mặt trong trận.
export type SiteLevel = "large" | "medium" | "small"

export type SiteEnemy = "soldier" | "heavy" | "monster"
-- Nhóm chỗ đứng thay phiên: mỗi số trong `squads` là một toán, mỗi trận mỗi toán bốc một chỗ khác nhau trong `posts`
-- và đứng vào các điểm đầu của chỗ đó (RaidPlan.pickSquads).
export type SquadGroup = { squads: { number }, posts: { { Point } } }

export type Site = {
	name: string, -- tên trên trang đặt điểm (L15, T6, N18), chỉ để log và đối chiếu
	level: SiteLevel,
	enemy: SiteEnemy,
	x: number,
	z: number,
	spots: { Point },
	pool: boolean?,
	poolKey: string?, -- khóa của `Layout.sitePoolUsed` thay cho `level` (trại, ổ quái, toán trên đường... bốc riêng)
	groups: { SquadGroup }?, -- thêm vào `spots`
	crates: { Crate }?,
}

export type Block = { x: number, z: number, w: number, h: number, d: number, turn: number? }
-- Hình thêm cho bản đồ nhỏ (nhà, mặt nước, tên khu) tính sẵn từ map dựng sẵn.
export type MinimapShape = {
	kind: "building" | "water" | "label",
	x: number,
	z: number,
	w: number,
	d: number,
	turn: number?,
	labelKey: string?,
}

-- Ảnh tổng thể nhìn từ trên xuống của map dựng sẵn, phủ đúng `bounds`: cắt thành perSide x perSide ô vuông vì
-- Roblox thu ảnh to về cạnh 1024. `tiles`: mã ảnh theo hàng, từ trái sang phải rồi từ trên xuống.
-- `detail`: cùng ảnh đó nét hơn, bản đồ toàn màn chỉ nạp ô đang thấy khi phóng to (Shared/View/MapZoom.DETAIL).
export type MapPicture = {
	perSide: number,
	tiles: { string },
	detail: { perSide: number, tiles: { string } }?,
}

-- Vùng vuông bản đồ toàn màn thấy: góc trên trái (minX, minZ) và cạnh, stud.
export type Bounds = { minX: number, minZ: number, size: number }

export type Layout = {
	id: string,
	worldFolder: string?,
	-- Nhóm va chạm cho tia của game (đạn, tầm nhìn, camera): đi qua giới hạn vô hình của map (D-094).
	rayGroup: string?,
	size: number?, -- map xám: cạnh vuông, tâm ở gốc
	bounds: Bounds?, -- map dựng sẵn
	floorY: number, -- mặt sàn đi được

	extractionPoints: { Extract },
	extractionRadius: number,
	extractCamp: ExtractCamp?, -- không có: điểm rút là vòng xám
	bigCamp: Point?, -- không có: map không có trại lớn kiểu cũ (dùng `sites`)
	bigCampSize: number,
	bigCampSoldiers: number,
	bigCampSpots: { Point }?,
	bigCampCrates: number,
	smallCamps: { Camp },
	smallCampsUsed: number,
	smallCampSoldiers: number,
	smallCampCrates: number,
	campCrateLoot: { [string]: string },
	questZone: Point?, -- không có: map chưa đặt khu nhiệm vụ
	questZoneSize: number,
	-- Điểm địch đặt theo tọa độ. Có bảng này thì MapService dựng địch và hòm theo đây (trại lớn, trại nhỏ, chỗ quái
	-- kiểu cũ để trống).
	sites: { Site }?,
	sitePoolUsed: { [string]: number }?, -- cấp điểm (hoặc poolKey) -> số điểm pool bốc mỗi trận (thiếu: bốc hết)
	topCrates: { count: number, tier: number }?, -- hòm xịn nhất bốc trong các hòm có `top`
	-- Cấp hòm theo mức độ của trận (Shared/Core/CrateTiers): mức -> cộng `shift` cấp cho mọi hòm, `peak` điểm trúng được
	-- thêm một cấp nữa. Không có: mọi mức dùng cấp ghi ở chỗ đặt hòm.
	crateLevels: { [string]: { shift: number, peak: number } }?,

	playerSpawns: { Spawn },
	monsterSpots: { Point },
	monsterSpotsUsed: number,
	enemyMinDistanceFromSpawn: number,

	looseCrates: { Point },
	looseCrateLoot: string,
	crates: { Crate }?,
	crateSize: number,

	obstacles: { Block },
	cover: { Block },
	edgeWallHeight: number,

	lampRange: number,
	lampBrightness: number,
	lampHeight: number,
	-- Map dựng sẵn: đèn trại là nguồn sáng treo vô hình, không cột (cột có thể rơi vào nhà).
	lampPole: boolean?,

	dayCycleMinutes: number?, -- thay Config/DayNight.cycleMinutes khi chơi map này
	fixedClock: number?, -- có số này thì cả trận giữ nguyên một giờ, không chạy ngày đêm
	survivalTimeMul: number?, -- nhân thời gian thanh đói, khát từ đầy tới cạn (Config/Survival)
	campLabels: boolean?, -- false: khung trại lớn và khu nhiệm vụ không có tên trên bản đồ (tên khu đã có)
	dummies: boolean?, -- false: không dựng hàng hình nộm thử bắn trước điểm vào (DummyService)
	subtitleKey: string?, -- dòng phụ dưới tiêu đề bản đồ toàn màn (khóa chuỗi); nil: "map.place_raid"
	minimap: { MinimapShape }?,
	-- Có ảnh thì hai bản đồ dùng ảnh, không vẽ nước và nhà trong `minimap` (chỉ còn tên khu).
	picture: MapPicture?,
}

return {}
