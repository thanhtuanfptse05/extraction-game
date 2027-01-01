--!strict
-- TẠM: giới hạn chung mỗi server cho danh mục đồ và súng, kể cả phụ kiện.
return table.freeze({
	parallel = 5,
	interval = 0.06,
	retries = 2,
	backoff = 1.5,
})
